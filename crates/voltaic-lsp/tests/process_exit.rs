//! Industrial/voltaic#644: the shipped binary ends after `shutdown` and `exit`.
//!
//! `session.rs` drives the server in process, which cannot see a thread or a
//! held sender keeping the process alive. This spawns the binary and talks to
//! it over stdio, as an editor does.

use std::io::{BufRead, BufReader, Read, Write};
use std::process::{Child, Command, Stdio};
use std::time::{Duration, Instant};

fn spawn() -> Child {
  Command::new(env!("CARGO_BIN_EXE_voltaic-lsp"))
    .stdin(Stdio::piped())
    .stdout(Stdio::piped())
    .stderr(Stdio::null())
    .spawn()
    .expect("should spawn voltaic-lsp")
}

fn send(child: &mut Child, message: &serde_json::Value) {
  let body = message.to_string();
  let stdin = child.stdin.as_mut().expect("stdin");
  write!(stdin, "Content-Length: {}\r\n\r\n{body}", body.len()).expect("write");
  stdin.flush().expect("flush");
}

fn receive(reader: &mut BufReader<std::process::ChildStdout>) -> serde_json::Value {
  let mut length = 0usize;
  loop {
    let mut line = String::new();
    reader.read_line(&mut line).expect("header");
    let line = line.trim();
    if line.is_empty() {
      break;
    }
    if let Some(value) = line.to_ascii_lowercase().strip_prefix("content-length:") {
      length = value.trim().parse().expect("length");
    }
  }
  let mut body = vec![0u8; length];
  reader.read_exact(&mut body).expect("body");
  serde_json::from_slice(&body).expect("json")
}

fn initialise(child: &mut Child, reader: &mut BufReader<std::process::ChildStdout>) {
  send(
    child,
    &serde_json::json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"capabilities":{},"processId":null,"rootUri":null}}),
  );
  let response = receive(reader);
  assert_eq!(response["id"], 1);
  send(
    child,
    &serde_json::json!({"jsonrpc":"2.0","method":"initialized","params":{}}),
  );
}

fn exit_code_within(child: &mut Child, limit: Duration) -> Option<i32> {
  let start = Instant::now();
  while start.elapsed() < limit {
    if let Some(status) = child.try_wait().expect("wait") {
      return Some(status.code().unwrap_or(-1));
    }
    std::thread::sleep(Duration::from_millis(50));
  }
  let _ = child.kill();
  None
}

#[test]
fn exit_after_shutdown_ends_the_process_with_zero() {
  let mut child = spawn();
  let mut reader = BufReader::new(child.stdout.take().expect("stdout"));
  initialise(&mut child, &mut reader);
  send(
    &mut child,
    &serde_json::json!({"jsonrpc":"2.0","id":2,"method":"shutdown"}),
  );
  assert_eq!(receive(&mut reader)["id"], 2);
  send(
    &mut child,
    &serde_json::json!({"jsonrpc":"2.0","method":"exit"}),
  );
  assert_eq!(
    exit_code_within(&mut child, Duration::from_secs(5)),
    Some(0),
    "the server should exit 0 within five seconds of `exit`"
  );
}

#[test]
fn exit_without_shutdown_ends_the_process_with_one() {
  let mut child = spawn();
  let mut reader = BufReader::new(child.stdout.take().expect("stdout"));
  initialise(&mut child, &mut reader);
  send(
    &mut child,
    &serde_json::json!({"jsonrpc":"2.0","method":"exit"}),
  );
  assert_eq!(
    exit_code_within(&mut child, Duration::from_secs(5)),
    Some(1),
    "`exit` with no `shutdown` is exit code 1"
  );
}
