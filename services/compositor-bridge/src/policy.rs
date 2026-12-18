// SPDX-License-Identifier: GPL-3.0-or-later
//! What a caller may ask for, before anything reaches the compositor.
//! Requests become fixed Mango dispatch commands built from validated
//! values only: no caller text is forwarded as IPC.

use crate::model::TagPlan;

#[derive(Debug, PartialEq, Eq)]
pub enum Refusal {
    InvalidArgs(String),
    NotSupported(String),
}

/// A Mango client id: decimal, non-zero, fits u32. Returned normalised.
pub fn window_id(id: &str) -> Result<u32, Refusal> {
    if id.is_empty() || id.len() > 10 || !id.bytes().all(|b| b.is_ascii_digit()) {
        return Err(Refusal::InvalidArgs(format!("not a window id: {id:?}")));
    }
    match id.parse::<u32>() {
        Ok(n) if n > 0 => Ok(n),
        _ => Err(Refusal::InvalidArgs(format!("not a window id: {id:?}"))),
    }
}

pub fn workspace(index: u32, plan: TagPlan) -> Result<u32, Refusal> {
    if (1..=plan.workspace_count).contains(&index) {
        Ok(index)
    } else {
        Err(Refusal::InvalidArgs(format!("no workspace {index} (1..={})", plan.workspace_count)))
    }
}

/// Materiux layout names (SHELL_UX_SPEC §11) and the Mango layout each
/// maps to. "float" has no Mango layout (floating is per window), so it is
/// refused rather than approximated.
pub fn layout(name: &str) -> Result<&'static str, Refusal> {
    match name {
        "focused" => Ok("monocle"),
        "split" => Ok("tile"),
        "float" => Err(Refusal::NotSupported("float layout is not available on this compositor".into())),
        _ => Err(Refusal::InvalidArgs(format!("unknown layout: {name:?}"))),
    }
}

/// A state-changing request, as the line sent to Mango's socket.
pub enum Request {
    Activate(u32),
    Close(u32),
    ShowDesktop,
    SwitchWorkspace(u32),
    MoveToWorkspace(u32, u32),
    SetLayout(&'static str),
}

impl Request {
    pub fn command(&self, plan: TagPlan) -> String {
        match self {
            Request::Activate(id) => format!("dispatch focusid client,{id}\n"),
            Request::Close(id) => format!("dispatch killclient client,{id}\n"),
            Request::ShowDesktop => format!("dispatch view,{}\n", plan.desktop_tag),
            Request::SwitchWorkspace(i) => format!("dispatch view,{i}\n"),
            Request::MoveToWorkspace(id, i) => format!("dispatch tagsilent,{i} client,{id}\n"),
            Request::SetLayout(l) => format!("dispatch setlayout,{l}\n"),
        }
    }
}

/// Who may call. A caller's UID comes from the bus daemon, never from the
/// caller.
pub fn uid_allowed(uid: u32, allowed: &[u32]) -> bool {
    allowed.contains(&uid)
}

#[cfg(test)]
mod tests {
    use super::*;
    const PLAN: TagPlan = TagPlan { workspace_count: 4, desktop_tag: 9 };

    #[test]
    fn window_ids_are_plain_numbers() {
        assert_eq!(window_id("42"), Ok(42));
        for bad in ["", "0", "-1", "4 2", "1,2", "1\n", "client,1", "99999999999", "4294967296", "１"] {
            assert!(window_id(bad).is_err(), "{bad:?} accepted");
        }
        assert_eq!(window_id("4294967295"), Ok(u32::MAX));
    }

    #[test]
    fn workspaces_stay_in_range_and_the_desktop_tag_is_not_one() {
        assert_eq!(workspace(1, PLAN), Ok(1));
        assert_eq!(workspace(4, PLAN), Ok(4));
        assert!(workspace(0, PLAN).is_err());
        assert!(workspace(9, PLAN).is_err());
    }

    #[test]
    fn layouts_are_an_allowlist() {
        assert_eq!(layout("focused"), Ok("monocle"));
        assert_eq!(layout("split"), Ok("tile"));
        assert!(matches!(layout("float"), Err(Refusal::NotSupported(_))));
        for bad in ["tile", "monocle", "focused\nquit", "", "split,1"] {
            assert!(matches!(layout(bad), Err(Refusal::InvalidArgs(_))), "{bad:?}");
        }
    }

    #[test]
    fn commands_are_fixed_lines() {
        assert_eq!(Request::Activate(7).command(PLAN), "dispatch focusid client,7\n");
        assert_eq!(Request::Close(7).command(PLAN), "dispatch killclient client,7\n");
        assert_eq!(Request::ShowDesktop.command(PLAN), "dispatch view,9\n");
        assert_eq!(Request::SwitchWorkspace(3).command(PLAN), "dispatch view,3\n");
        assert_eq!(Request::MoveToWorkspace(7, 2).command(PLAN), "dispatch tagsilent,2 client,7\n");
        assert_eq!(Request::SetLayout("tile").command(PLAN), "dispatch setlayout,tile\n");
    }

    #[test]
    fn only_listed_uids_may_call() {
        assert!(uid_allowed(1000, &[1000]));
        assert!(!uid_allowed(1001, &[1000]));
        assert!(!uid_allowed(0, &[]));
    }
}
