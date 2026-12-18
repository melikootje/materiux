// SPDX-License-Identifier: GPL-3.0-or-later
//! materiux-compositor-bridged: serves org.materiux.Compositor1 (see
//! org.materiux.Compositor1.xml and README.md) over MangoWM's IPC.
//!
//! Development stage: it runs on the session bus as the session user, and
//! Mango's socket is still reachable by every process of that user, so it
//! is not yet a security boundary. It does what the boundary will need:
//! it owns the compositor connection, checks each caller's UID through the
//! bus daemon, validates every argument, refuses changes while locked, and
//! never forwards caller text to the compositor.

mod lock;
mod mango;
mod model;
mod policy;

use std::collections::HashMap;
use std::path::PathBuf;
use std::sync::Arc;
use std::time::Duration;

use tokio::io::AsyncBufReadExt;
use tokio::sync::RwLock;
use zbus::fdo::DBusProxy;
use zbus::message::Header;
use zbus::object_server::SignalEmitter;
use zbus::zvariant::{OwnedValue, Value};
use zbus::{interface, Connection};

use lock::LockSource;
use model::{TagPlan, Window, Workspaces};
use policy::{Refusal, Request};

const PATH: &str = "/org/materiux/Compositor1";
const NAME: &str = "org.materiux.Compositor1";

#[derive(Debug, zbus::DBusError)]
#[zbus(prefix = "org.materiux.Compositor1.Error")]
enum Error {
    #[zbus(error)]
    ZBus(zbus::Error),
    AccessDenied(String),
    Locked(String),
    InvalidArgs(String),
    NotSupported(String),
    Unavailable(String),
    Failed(String),
}

impl From<Refusal> for Error {
    fn from(r: Refusal) -> Self {
        match r {
            Refusal::InvalidArgs(s) => Error::InvalidArgs(s),
            Refusal::NotSupported(s) => Error::NotSupported(s),
        }
    }
}

#[derive(Default)]
struct State {
    windows: Vec<Window>,
    workspaces: Workspaces,
    clients_live: bool,
    tags_live: bool,
}

struct Config {
    plan: TagPlan,
    socket: Option<PathBuf>,
    runtime_dir: PathBuf,
    allowed_uids: Vec<u32>,
    lock: LockSource,
}

struct Bridge {
    cfg: Arc<Config>,
    state: Arc<RwLock<State>>,
    system: Option<Connection>,
}

fn ov(v: impl Into<Value<'static>>) -> OwnedValue {
    v.into().try_to_owned().expect("plain values have no fds")
}

impl Bridge {
    async fn authorize(&self, hdr: &Header<'_>, conn: &Connection) -> Result<(), Error> {
        let sender = hdr.sender().ok_or_else(|| Error::AccessDenied("no sender".into()))?;
        let uid = DBusProxy::new(conn)
            .await?
            .get_connection_unix_user(sender.clone().into())
            .await
            .map_err(|e| Error::AccessDenied(format!("caller unknown: {e}")))?;
        if policy::uid_allowed(uid, &self.cfg.allowed_uids) {
            Ok(())
        } else {
            eprintln!("compositor-bridge: refused caller {sender} (uid {uid})");
            Err(Error::AccessDenied(format!("uid {uid} may not use the compositor bridge")))
        }
    }

    async fn change(&self, hdr: &Header<'_>, conn: &Connection, req: Request) -> Result<(), Error> {
        self.authorize(hdr, conn).await?;
        if lock::is_locked(&self.cfg.lock, self.system.as_ref()).await {
            return Err(Error::Locked("the session is locked".into()));
        }
        if !self.state.read().await.clients_live {
            return Err(Error::Unavailable("no compositor connection".into()));
        }
        let path = mango::socket_path(self.cfg.socket.as_deref(), &self.cfg.runtime_dir)
            .ok_or_else(|| Error::Unavailable("no compositor socket".into()))?;
        let answer = mango::request(&path, &req.command(self.cfg.plan))
            .await
            .map_err(|e| Error::Unavailable(e.to_string()))?;
        mango::dispatch_result(&answer).map_err(Error::Failed)
    }

    async fn known(&self, id: u32) -> Result<(), Error> {
        let s = id.to_string();
        if self.state.read().await.windows.iter().any(|w| w.id == s) {
            Ok(())
        } else {
            Err(Error::InvalidArgs(format!("no window {id}")))
        }
    }
}

#[interface(name = "org.materiux.Compositor1")]
impl Bridge {
    async fn list_windows(
        &self,
        #[zbus(header)] hdr: Header<'_>,
        #[zbus(connection)] conn: &Connection,
    ) -> Result<Vec<HashMap<String, OwnedValue>>, Error> {
        self.authorize(&hdr, conn).await?;
        let st = self.state.read().await;
        Ok(st
            .windows
            .iter()
            .map(|w| {
                HashMap::from([
                    ("id".to_owned(), ov(w.id.clone())),
                    ("appId".to_owned(), ov(w.app_id.clone())),
                    ("title".to_owned(), ov(w.title.clone())),
                    ("workspace".to_owned(), ov(w.workspace)),
                    ("focused".to_owned(), ov(w.focused)),
                    ("visible".to_owned(), ov(w.visible)),
                ])
            })
            .collect())
    }

    async fn list_workspaces(
        &self,
        #[zbus(header)] hdr: Header<'_>,
        #[zbus(connection)] conn: &Connection,
    ) -> Result<(Vec<HashMap<String, OwnedValue>>, u32, bool), Error> {
        self.authorize(&hdr, conn).await?;
        let st = self.state.read().await;
        let list = st
            .workspaces
            .list
            .iter()
            .map(|w| {
                HashMap::from([
                    ("index".to_owned(), ov(w.index)),
                    ("windows".to_owned(), ov(w.windows)),
                    ("active".to_owned(), ov(w.active)),
                ])
            })
            .collect();
        Ok((list, st.workspaces.active, st.workspaces.desktop_shown))
    }

    async fn get_capabilities(
        &self,
        #[zbus(header)] hdr: Header<'_>,
        #[zbus(connection)] conn: &Connection,
    ) -> Result<HashMap<String, bool>, Error> {
        self.authorize(&hdr, conn).await?;
        let st = self.state.read().await;
        let live = st.clients_live && st.tags_live;
        Ok(["enumerate", "activate", "close", "desktop", "workspaces", "moveToWorkspace", "layouts", "events"]
            .iter()
            .map(|k| (k.to_string(), live))
            .collect())
    }

    async fn activate(&self, #[zbus(header)] hdr: Header<'_>, #[zbus(connection)] conn: &Connection,
                      window_id: &str) -> Result<(), Error> {
        let id = policy::window_id(window_id)?;
        self.known(id).await?;
        self.change(&hdr, conn, Request::Activate(id)).await
    }

    async fn close(&self, #[zbus(header)] hdr: Header<'_>, #[zbus(connection)] conn: &Connection,
                   window_id: &str) -> Result<(), Error> {
        let id = policy::window_id(window_id)?;
        self.known(id).await?;
        self.change(&hdr, conn, Request::Close(id)).await
    }

    async fn show_desktop(&self, #[zbus(header)] hdr: Header<'_>, #[zbus(connection)] conn: &Connection)
                          -> Result<(), Error> {
        self.change(&hdr, conn, Request::ShowDesktop).await
    }

    async fn switch_workspace(&self, #[zbus(header)] hdr: Header<'_>, #[zbus(connection)] conn: &Connection,
                              index: u32) -> Result<(), Error> {
        let i = policy::workspace(index, self.cfg.plan)?;
        self.change(&hdr, conn, Request::SwitchWorkspace(i)).await
    }

    async fn move_to_workspace(&self, #[zbus(header)] hdr: Header<'_>, #[zbus(connection)] conn: &Connection,
                               window_id: &str, index: u32) -> Result<(), Error> {
        let id = policy::window_id(window_id)?;
        let i = policy::workspace(index, self.cfg.plan)?;
        self.known(id).await?;
        self.change(&hdr, conn, Request::MoveToWorkspace(id, i)).await
    }

    async fn set_layout(&self, #[zbus(header)] hdr: Header<'_>, #[zbus(connection)] conn: &Connection,
                        name: &str) -> Result<(), Error> {
        let l = policy::layout(name)?;
        self.change(&hdr, conn, Request::SetLayout(l)).await
    }

    #[zbus(signal)]
    async fn windows_changed(emitter: &SignalEmitter<'_>) -> zbus::Result<()>;
    #[zbus(signal)]
    async fn workspaces_changed(emitter: &SignalEmitter<'_>) -> zbus::Result<()>;
    #[zbus(signal)]
    async fn capabilities_changed(emitter: &SignalEmitter<'_>) -> zbus::Result<()>;
}

#[derive(Clone, Copy)]
enum Stream {
    Clients,
    Tags,
}

/// Follow one Mango watch stream for ever: update the state, send the
/// invalidation signal, and on loss clear the state rather than keep it.
async fn follow(kind: Stream, cfg: Arc<Config>, state: Arc<RwLock<State>>, conn: Connection) {
    let iface = conn.object_server().interface::<_, Bridge>(PATH).await.expect("interface registered");
    let emitter = iface.signal_emitter();
    let line = match kind {
        Stream::Clients => "watch all-clients\n",
        Stream::Tags => "watch all-tags\n",
    };
    loop {
        if let Some(path) = mango::socket_path(cfg.socket.as_deref(), &cfg.runtime_dir) {
            match mango::connect(&path, line).await {
                Ok(mut r) => {
                    let mut buf = String::new();
                    while matches!(r.read_line(&mut buf).await, Ok(n) if n > 0) {
                        let mut st = state.write().await;
                        let was_live = st.clients_live && st.tags_live;
                        let changed = match kind {
                            Stream::Clients => model::parse_clients(&buf).map(|w| {
                                st.clients_live = true;
                                let c = st.windows != w;
                                st.windows = w;
                                c
                            }),
                            Stream::Tags => model::parse_tags(&buf, cfg.plan, st.workspaces.active).map(|w| {
                                st.tags_live = true;
                                let c = st.workspaces != w;
                                st.workspaces = w;
                                c
                            }),
                        };
                        let now_live = st.clients_live && st.tags_live;
                        drop(st);
                        if changed == Some(true) {
                            let _ = match kind {
                                Stream::Clients => Bridge::windows_changed(emitter).await,
                                Stream::Tags => Bridge::workspaces_changed(emitter).await,
                            };
                        }
                        if was_live != now_live {
                            let _ = Bridge::capabilities_changed(emitter).await;
                        }
                        buf.clear();
                    }
                    eprintln!("compositor-bridge: {} stream ended", line.trim());
                }
                Err(e) => eprintln!("compositor-bridge: {}: {e}", path.display()),
            }
        }
        {
            let mut st = state.write().await;
            let was_live = st.clients_live && st.tags_live;
            match kind {
                Stream::Clients => {
                    st.clients_live = false;
                    st.windows.clear();
                }
                Stream::Tags => {
                    st.tags_live = false;
                    st.workspaces = Workspaces::default();
                }
            }
            drop(st);
            let _ = match kind {
                Stream::Clients => Bridge::windows_changed(emitter).await,
                Stream::Tags => Bridge::workspaces_changed(emitter).await,
            };
            if was_live {
                let _ = Bridge::capabilities_changed(emitter).await;
            }
        }
        tokio::time::sleep(Duration::from_secs(1)).await;
    }
}

fn usage() -> ! {
    eprintln!(
        "usage: materiux-compositor-bridged [--session|--system] --allow-uid UID... \
         (--lock-session ID | --no-lock-source) [--mango-socket PATH] \
         [--workspaces N] [--desktop-tag N]"
    );
    std::process::exit(2)
}

fn parse_args() -> (bool, Config) {
    let mut system_bus = false;
    let mut allowed = Vec::new();
    let mut lock = None;
    let mut socket = None;
    let mut plan = TagPlan { workspace_count: 4, desktop_tag: 9 };
    let mut args = std::env::args().skip(1);
    let num = |v: Option<String>| v.and_then(|s| s.parse::<u32>().ok()).unwrap_or_else(|| usage());
    while let Some(a) = args.next() {
        match a.as_str() {
            "--session" => system_bus = false,
            "--system" => system_bus = true,
            "--allow-uid" => allowed.push(num(args.next())),
            "--lock-session" => lock = Some(LockSource::Logind { session: args.next().unwrap_or_else(|| usage()) }),
            "--no-lock-source" => lock = Some(LockSource::None),
            "--mango-socket" => socket = Some(PathBuf::from(args.next().unwrap_or_else(|| usage()))),
            "--workspaces" => plan.workspace_count = num(args.next()),
            "--desktop-tag" => plan.desktop_tag = num(args.next()),
            _ => usage(),
        }
    }
    // Both must be stated: no caller is allowed by default, and running
    // without a lock source is a visible choice, not a fallback.
    let Some(lock) = lock else { usage() };
    if allowed.is_empty() || plan.workspace_count == 0 || plan.desktop_tag <= plan.workspace_count {
        usage();
    }
    let runtime_dir = std::env::var_os("XDG_RUNTIME_DIR")
        .map(PathBuf::from)
        .unwrap_or_else(|| PathBuf::from(format!("/run/user/{}", unsafe_uid())));
    let socket = socket.or_else(|| std::env::var_os("MANGO_INSTANCE_SIGNATURE").map(PathBuf::from));
    (system_bus, Config { plan, socket, runtime_dir, allowed_uids: allowed, lock })
}

fn unsafe_uid() -> u32 {
    // The owner of /proc/self is our real UID; avoids a libc dependency.
    use std::os::unix::fs::MetadataExt;
    std::fs::metadata("/proc/self").map(|m| m.uid()).unwrap_or(0)
}

#[tokio::main(flavor = "current_thread")]
async fn main() -> zbus::Result<()> {
    let (system_bus, cfg) = parse_args();
    if matches!(cfg.lock, LockSource::None) {
        eprintln!("compositor-bridge: WARNING no lock source: changes are never refused as locked (development only)");
    }
    let cfg = Arc::new(cfg);
    let state = Arc::new(RwLock::new(State::default()));
    let system = match &cfg.lock {
        LockSource::Logind { .. } => Some(Connection::system().await?),
        LockSource::None => None,
    };
    let bridge = Bridge { cfg: cfg.clone(), state: state.clone(), system };
    let builder = if system_bus { zbus::connection::Builder::system()? } else { zbus::connection::Builder::session()? };
    let conn = builder.name(NAME)?.serve_at(PATH, bridge)?.build().await?;
    eprintln!("compositor-bridge: serving {NAME} on the {} bus, uids {:?}",
              if system_bus { "system" } else { "session" }, cfg.allowed_uids);
    tokio::spawn(follow(Stream::Clients, cfg.clone(), state.clone(), conn.clone()));
    tokio::spawn(follow(Stream::Tags, cfg.clone(), state.clone(), conn.clone()));
    tokio::signal::ctrl_c().await.ok();
    Ok(())
}
