//! A reader that closes the pipe early ends the output silently (#616).

use std::path::PathBuf;
use std::process::{Command, Stdio};

fn fixture() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../examples/hello.vlt.md")
}

#[test]
fn commands_that_print_end_quietly_when_the_reader_is_gone() {
  for command in ["sig", "hash", "ts"] {
    let (reader, writer) = std::io::pipe().expect("should open a pipe");
    drop(reader);
    let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
      .arg(command)
      .arg(fixture())
      .stdout(Stdio::from(writer))
      .stderr(Stdio::piped())
      .output()
      .expect("should run voltaic");
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(
      stderr.is_empty(),
      "`voltaic {command}` should say nothing on a broken pipe, got:\n{stderr}"
    );
    assert!(
      !out.status.success(),
      "`voltaic {command}` cannot have succeeded with no reader"
    );
  }
}
