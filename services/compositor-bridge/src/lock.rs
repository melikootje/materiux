// SPDX-License-Identifier: GPL-3.0-or-later
//! Whether the session is locked, from logind's LockedHint on the system
//! bus. LockedHint is set by the locker, so this is only as trustworthy
//! as the lock implementation; it is a refusal signal, not a boundary.
//! Unknown counts as locked (fail closed).

use zbus::Connection;

pub enum LockSource {
    /// Explicitly none: development sessions with no logind session and no
    /// lock. Logged at start; never chosen by default.
    None,
    Logind { session: String },
}

pub async fn is_locked(src: &LockSource, system: Option<&Connection>) -> bool {
    match src {
        LockSource::None => false,
        LockSource::Logind { session } => match locked_hint(session, system).await {
            Ok(v) => v,
            Err(e) => {
                eprintln!("compositor-bridge: lock state unknown ({e}); refusing");
                true
            }
        },
    }
}

async fn locked_hint(session: &str, system: Option<&Connection>) -> zbus::Result<bool> {
    let conn = system.ok_or_else(|| zbus::Error::Failure("no system bus".into()))?;
    let reply = conn
        .call_method(
            Some("org.freedesktop.login1"),
            "/org/freedesktop/login1",
            Some("org.freedesktop.login1.Manager"),
            "GetSession",
            &(session,),
        )
        .await?;
    let path: zbus::zvariant::OwnedObjectPath = reply.body().deserialize()?;
    let reply = conn
        .call_method(
            Some("org.freedesktop.login1"),
            path.as_str(),
            Some("org.freedesktop.DBus.Properties"),
            "Get",
            &("org.freedesktop.login1.Session", "LockedHint"),
        )
        .await?;
    let v: zbus::zvariant::OwnedValue = reply.body().deserialize()?;
    bool::try_from(v).map_err(zbus::Error::from)
}
