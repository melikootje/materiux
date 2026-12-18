// SPDX-License-Identifier: GPL-3.0-or-later
//! MangoWM's IPC socket: one request line per connection; `get` and
//! `dispatch` answer one JSON line, `watch` streams JSON lines.

use std::path::{Path, PathBuf};
use std::time::Duration;
use tokio::io::{AsyncBufReadExt, AsyncWriteExt, BufReader};
use tokio::net::UnixStream;

/// The socket: MANGO_INSTANCE_SIGNATURE if set, else the newest
/// `mango-*.sock` in the runtime directory. Resolved again on every
/// connection, because the name carries the compositor's PID.
pub fn socket_path(explicit: Option<&Path>, runtime_dir: &Path) -> Option<PathBuf> {
    if let Some(p) = explicit {
        return Some(p.to_owned());
    }
    let mut best: Option<(std::time::SystemTime, PathBuf)> = None;
    for e in std::fs::read_dir(runtime_dir).ok()?.flatten() {
        let name = e.file_name();
        let name = name.to_string_lossy();
        if !(name.starts_with("mango-") && name.ends_with(".sock")) {
            continue;
        }
        let Ok(t) = e.metadata().and_then(|m| m.modified()) else { continue };
        if best.as_ref().is_none_or(|(bt, _)| t > *bt) {
            best = Some((t, e.path()));
        }
    }
    best.map(|(_, p)| p)
}

pub async fn connect(path: &Path, line: &str) -> std::io::Result<BufReader<UnixStream>> {
    let mut s = UnixStream::connect(path).await?;
    s.write_all(line.as_bytes()).await?;
    Ok(BufReader::new(s))
}

/// Send one request and read its one-line answer.
pub async fn request(path: &Path, line: &str) -> std::io::Result<String> {
    let fut = async {
        let mut r = connect(path, line).await?;
        let mut out = String::new();
        r.read_line(&mut out).await?;
        Ok::<_, std::io::Error>(out)
    };
    tokio::time::timeout(Duration::from_secs(2), fut)
        .await
        .map_err(|_| std::io::Error::new(std::io::ErrorKind::TimedOut, "compositor did not answer"))?
}

/// Mango answers a dispatch with `{"success":true}` or `{"error":"..."}`.
pub fn dispatch_result(answer: &str) -> Result<(), String> {
    let v: serde_json::Value =
        serde_json::from_str(answer.trim()).map_err(|_| format!("unreadable answer: {:?}", answer.trim()))?;
    if v.get("success").and_then(serde_json::Value::as_bool) == Some(true) {
        return Ok(());
    }
    Err(v.get("error").and_then(serde_json::Value::as_str).unwrap_or("compositor refused").to_owned())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn dispatch_answers() {
        assert_eq!(dispatch_result("{\"success\":true}\n"), Ok(()));
        assert_eq!(dispatch_result("{\"error\":\"no client found\"}\n"), Err("no client found".into()));
        assert!(dispatch_result("").is_err());
    }

    #[test]
    fn newest_socket_wins() {
        let dir = std::env::temp_dir().join(format!("mxbridge-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        std::fs::write(dir.join("mango-1.sock"), "").unwrap();
        std::thread::sleep(Duration::from_millis(20));
        std::fs::write(dir.join("mango-2.sock"), "").unwrap();
        std::fs::write(dir.join("wayland-0"), "").unwrap();
        assert_eq!(socket_path(None, &dir), Some(dir.join("mango-2.sock")));
        assert_eq!(socket_path(Some(Path::new("/x")), &dir), Some(PathBuf::from("/x")));
        std::fs::remove_dir_all(&dir).unwrap();
        assert_eq!(socket_path(None, &dir), None);
    }
}
