//! One-button page that starts nixos-update.service and shows how it went.
//! Standard library only: a tiny HTTP/1.1 server, one thread per connection.

use std::collections::HashMap;
use std::env;
use std::io::{self, BufRead, BufReader, Read, Write};
use std::net::{TcpListener, TcpStream};
use std::process::Command;
use std::sync::Arc;
use std::thread;
use std::time::Duration;

struct Config {
    unit: String,
    flake: String,
}

struct Status {
    state: &'static str,
    started: String,
    finished: String,
    revision: String,
    invocation: String,
}

/// Runs a command and returns its stdout, or "" if it could not run.
fn run(cmd: &str, args: &[&str]) -> String {
    Command::new(cmd)
        .args(args)
        .output()
        .map(|o| String::from_utf8_lossy(&o.stdout).into_owned())
        .unwrap_or_default()
}

fn status(unit: &str) -> Status {
    let out = run(
        "systemctl",
        &[
            "show",
            unit,
            "-p",
            "ActiveState,Result,InvocationID,ExecMainStartTimestamp,ExecMainExitTimestamp,ExecMainStatus",
        ],
    );
    let props: HashMap<&str, &str> = out.lines().filter_map(|l| l.split_once('=')).collect();
    let get = |key: &str| props.get(key).copied().unwrap_or("");

    let state = match get("ActiveState") {
        "activating" | "active" | "reloading" => "running",
        _ if get("ExecMainStartTimestamp").is_empty() => "never run",
        _ if get("Result") == "success" && matches!(get("ExecMainStatus"), "" | "0") => "succeeded",
        _ => "failed",
    };

    let revision = run("nixos-version", &["--configuration-revision"]);
    let revision = match revision.trim() {
        "" => "unknown".to_string(),
        rev => rev.chars().take(12).collect(),
    };

    let or_dash = |s: &str| {
        if s.is_empty() {
            "-".to_string()
        } else {
            s.to_string()
        }
    };
    Status {
        state,
        started: or_dash(get("ExecMainStartTimestamp")),
        finished: or_dash(get("ExecMainExitTimestamp")),
        revision,
        invocation: get("InvocationID").to_string(),
    }
}

/// The journal of one run of the unit.
fn logs(invocation: &str) -> String {
    if invocation.is_empty() {
        return String::new();
    }
    let filter = format!("_SYSTEMD_INVOCATION_ID={invocation}");
    run(
        "journalctl",
        &[&filter, "-n", "200", "--no-pager", "-o", "cat"],
    )
}

fn escape_html(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for c in s.chars() {
        match c {
            '&' => out.push_str("&amp;"),
            '<' => out.push_str("&lt;"),
            '>' => out.push_str("&gt;"),
            '"' => out.push_str("&quot;"),
            '\'' => out.push_str("&#x27;"),
            c => out.push(c),
        }
    }
    out
}

fn escape_json(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            c if (c as u32) < 0x20 => out.push_str(&format!("\\u{:04x}", c as u32)),
            c => out.push(c),
        }
    }
    out
}

fn status_json(s: &Status) -> String {
    format!(
        r#"{{"state":"{}","started":"{}","finished":"{}","revision":"{}"}}"#,
        escape_json(s.state),
        escape_json(&s.started),
        escape_json(&s.finished),
        escape_json(&s.revision),
    )
}

const STYLE: &str = r#"
  body { font-family: system-ui, sans-serif; max-width: 60rem; margin: 2rem auto; padding: 0 1rem;
         background: #111827; color: #e5e7eb; }
  button { font-size: 1.1rem; padding: .7rem 1.6rem; border: 0; border-radius: .5rem;
           background: #2563eb; color: white; cursor: pointer; }
  button:disabled { background: #4b5563; cursor: default; }
  dl { display: grid; grid-template-columns: max-content 1fr; gap: .3rem 1rem; }
  dt { color: #9ca3af; }
  .running { color: #fbbf24; } .succeeded { color: #34d399; } .failed { color: #f87171; }
  pre { background: #030712; padding: 1rem; border-radius: .5rem; overflow-x: auto;
        font-size: .8rem; white-space: pre-wrap; }
"#;

fn page(cfg: &Config, s: &Status) -> String {
    let running = s.state == "running";
    let logs = match logs(&s.invocation) {
        l if l.is_empty() => "No runs yet.".to_string(),
        l => escape_html(&l),
    };
    format!(
        r#"<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
{refresh}
<title>Update server</title>
<style>{STYLE}</style>
</head>
<body>
<h1>Update server</h1>
<p>Builds <code>{flake}</code> (latest commit on the default branch) and switches to it.</p>
<form method="post" action="/update">
  <button {disabled}>{label}</button>
</form>
<dl>
  <dt>State</dt><dd class="{state}">{state}</dd>
  <dt>Running commit</dt><dd><code>{revision}</code></dd>
  <dt>Last started</dt><dd>{started}</dd>
  <dt>Last finished</dt><dd>{finished}</dd>
</dl>
<h2>Log of the last run</h2>
<pre>{logs}</pre>
<script>window.scrollTo(0, document.body.scrollHeight);</script>
</body>
</html>
"#,
        refresh = if running {
            r#"<meta http-equiv="refresh" content="3">"#
        } else {
            ""
        },
        flake = escape_html(&cfg.flake),
        disabled = if running { "disabled" } else { "" },
        label = if running { "Updating…" } else { "Update now" },
        state = escape_html(s.state),
        revision = escape_html(&s.revision),
        started = escape_html(&s.started),
        finished = escape_html(&s.finished),
    )
}

fn respond(
    stream: &mut TcpStream,
    code: &str,
    content_type: &str,
    body: &str,
    extra: &str,
) -> io::Result<()> {
    write!(
        stream,
        "HTTP/1.1 {code}\r\nContent-Type: {content_type}\r\nContent-Length: {}\r\nCache-Control: no-store\r\nConnection: close\r\n{extra}\r\n{body}",
        body.len(),
    )
}

/// "http://homeserver:3003" -> "homeserver:3003"
fn origin_authority(origin: &str) -> &str {
    let rest = origin.split_once("://").map_or(origin, |(_, r)| r);
    rest.split('/').next().unwrap_or("")
}

fn handle(mut stream: TcpStream, cfg: &Config) -> io::Result<()> {
    stream.set_read_timeout(Some(Duration::from_secs(10)))?;
    let mut reader = BufReader::new(stream.try_clone()?);

    let mut request_line = String::new();
    reader.read_line(&mut request_line)?;
    let mut parts = request_line.split_whitespace();
    let (method, path) = (parts.next().unwrap_or(""), parts.next().unwrap_or(""));

    let mut headers = HashMap::new();
    loop {
        let mut line = String::new();
        if reader.read_line(&mut line)? == 0 || line.trim().is_empty() {
            break;
        }
        if let Some((k, v)) = line.split_once(':') {
            headers.insert(k.trim().to_ascii_lowercase(), v.trim().to_string());
        }
    }
    // Drain any body so closing the socket doesn't reset the connection.
    let len: u64 = headers
        .get("content-length")
        .and_then(|v| v.parse().ok())
        .unwrap_or(0);
    io::copy(
        &mut reader.by_ref().take(len.min(64 * 1024)),
        &mut io::sink(),
    )?;

    match (method, path) {
        ("GET", "/") => {
            let body = page(cfg, &status(&cfg.unit));
            respond(&mut stream, "200 OK", "text/html; charset=utf-8", &body, "")
        }
        ("GET", "/status.json") => {
            let body = status_json(&status(&cfg.unit));
            respond(&mut stream, "200 OK", "application/json", &body, "")
        }
        ("POST", "/update") => {
            // Refuse form posts made by other websites open in the same browser.
            if let Some(origin) = headers.get("origin")
                && Some(origin_authority(origin)) != headers.get("host").map(String::as_str)
            {
                return respond(
                    &mut stream,
                    "403 Forbidden",
                    "text/plain",
                    "cross-origin request refused",
                    "",
                );
            }
            let _ = Command::new("systemctl")
                .args(["start", "--no-block", &cfg.unit])
                .status();
            respond(
                &mut stream,
                "303 See Other",
                "text/plain",
                "",
                "Location: /\r\n",
            )
        }
        _ => respond(&mut stream, "404 Not Found", "text/plain", "not found", ""),
    }
}

fn main() {
    let var = |name: &str| env::var(name).unwrap_or_else(|_| panic!("{name} is not set"));
    let port: u16 = var("UPDATE_PORT")
        .parse()
        .expect("UPDATE_PORT is not a port number");
    let cfg = Arc::new(Config {
        unit: var("UPDATE_UNIT"),
        flake: var("UPDATE_FLAKE"),
    });

    let listener = TcpListener::bind(("0.0.0.0", port)).expect("cannot listen");
    for stream in listener.incoming().flatten() {
        let cfg = Arc::clone(&cfg);
        thread::spawn(move || {
            let _ = handle(stream, &cfg);
        });
    }
}
