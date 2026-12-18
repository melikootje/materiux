// SPDX-License-Identifier: GPL-3.0-or-later
//! The compositor state the bridge serves, read from MangoWM's IPC JSON.
//! Parsing is strict about types and drops what it cannot read.

use serde_json::Value;

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Window {
    pub id: String,
    pub app_id: String,
    pub title: String,
    pub workspace: u32,
    pub focused: bool,
    pub visible: bool,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Workspace {
    pub index: u32,
    pub windows: u32,
    pub active: bool,
}

#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Workspaces {
    pub list: Vec<Workspace>,
    pub active: u32,
    pub desktop_shown: bool,
}

/// How Materiux uses Mango tags: workspaces are tags 1..=count, one at a
/// time; the desktop is a further tag kept empty (SHELL_UX_SPEC §6).
#[derive(Clone, Copy, Debug)]
pub struct TagPlan {
    pub workspace_count: u32,
    pub desktop_tag: u32,
}

fn as_u32(v: &Value) -> Option<u32> {
    v.as_u64().and_then(|n| u32::try_from(n).ok())
}

/// `{"clients":[...]}` from `get all-clients` or `watch all-clients`.
pub fn parse_clients(line: &str) -> Option<Vec<Window>> {
    let v: Value = serde_json::from_str(line).ok()?;
    let clients = v.get("clients")?.as_array()?;
    Some(
        clients
            .iter()
            .filter_map(|c| {
                let id = as_u32(c.get("id")?)?;
                if id == 0 {
                    return None;
                }
                let workspace = c
                    .get("tags")
                    .and_then(Value::as_array)
                    .and_then(|t| t.first())
                    .and_then(as_u32)
                    .unwrap_or(0);
                Some(Window {
                    id: id.to_string(),
                    app_id: c.get("appid").and_then(Value::as_str).unwrap_or("").to_owned(),
                    title: c.get("title").and_then(Value::as_str).unwrap_or("").to_owned(),
                    workspace,
                    focused: c.get("is_focused").and_then(Value::as_bool).unwrap_or(false),
                    visible: c.get("is_visible").and_then(Value::as_bool).unwrap_or(false),
                })
            })
            .collect(),
    )
}

/// `{"all_tags":[{"monitor":..,"tags":[...]}]}`, first monitor only (the
/// phone has one). `previous_active` keeps the workspace the user came
/// from while the desktop is shown (workspace 1 if there was none).
pub fn parse_tags(line: &str, plan: TagPlan, previous_active: u32) -> Option<Workspaces> {
    let v: Value = serde_json::from_str(line).ok()?;
    let tags = v.get("all_tags")?.as_array()?.first()?.get("tags")?.as_array()?;
    let mut list = Vec::new();
    let mut active = 0;
    for t in tags {
        let Some(index) = t.get("index").and_then(as_u32) else { continue };
        let is_active = t.get("is_active").and_then(Value::as_bool).unwrap_or(false);
        if is_active {
            active = index;
        }
        if (1..=plan.workspace_count).contains(&index) {
            let windows = t.get("client_count").and_then(as_u32).unwrap_or(0);
            list.push(Workspace { index, windows, active: is_active });
        }
    }
    let desktop_shown = active == plan.desktop_tag;
    let active = if desktop_shown { previous_active.max(1) } else { active };
    Some(Workspaces { list, active, desktop_shown })
}

#[cfg(test)]
mod tests {
    use super::*;

    const PLAN: TagPlan = TagPlan { workspace_count: 4, desktop_tag: 9 };

    #[test]
    fn clients_are_read_with_their_first_tag() {
        let line = r#"{"clients":[{"id":7,"appid":"foot","title":"meliko@materiux:~","tags":[2],"is_focused":true,"is_visible":true},
                       {"id":0,"appid":"bad","tags":[1]},{"appid":"no id"},{"id":"8"},
                       {"id":9,"appid":"x","title":"y","tags":[],"is_focused":false,"is_visible":false}]}"#;
        let w = parse_clients(line).unwrap();
        assert_eq!(w.len(), 2);
        assert_eq!(w[0], Window { id: "7".into(), app_id: "foot".into(), title: "meliko@materiux:~".into(),
                                  workspace: 2, focused: true, visible: true });
        assert_eq!(w[1].workspace, 0);
        assert!(parse_clients("not json").is_none());
        assert!(parse_clients(r#"{"success":true}"#).is_none());
    }

    #[test]
    fn tags_give_workspaces_and_the_desktop() {
        let tags = |active: u32| {
            let t: Vec<String> = (1..=9)
                .map(|i| format!(r#"{{"index":{i},"is_active":{},"client_count":{}}}"#, i == active, if i == 2 { 3 } else { 0 }))
                .collect();
            format!(r#"{{"all_tags":[{{"monitor":"DSI-1","tags":[{}]}}]}}"#, t.join(","))
        };
        let w = parse_tags(&tags(2), PLAN, 0).unwrap();
        assert_eq!(w.list.len(), 4);
        assert_eq!(w.active, 2);
        assert!(!w.desktop_shown);
        assert_eq!(w.list[1], Workspace { index: 2, windows: 3, active: true });

        let d = parse_tags(&tags(9), PLAN, 3).unwrap();
        assert!(d.desktop_shown);
        assert_eq!(d.active, 3, "the desktop keeps the workspace the user came from");
        assert_eq!(parse_tags(&tags(9), PLAN, 0).unwrap().active, 1);
        assert!(parse_tags(r#"{"all_tags":[]}"#, PLAN, 0).is_none());
    }
}
