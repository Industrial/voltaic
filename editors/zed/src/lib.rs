//! Voltaic for Zed: how Zed starts `voltaic-lsp` and the `voltaic dap` debug
//! adapter (Industrial/voltaic#43, `docs/127 - 129 - Source Debugging.md` §9).
//!
//! Zed compiles this crate to WebAssembly when the extension is installed. It
//! holds no translation of its own: `voltaic dap` is the adapter, and this
//! only finds the binary and hands Zed the launch configuration unchanged.

use zed_extension_api::serde_json::{self, Value};
use zed_extension_api::{
  self as zed, DebugAdapterBinary, DebugConfig, DebugRequest, DebugScenario, DebugTaskDefinition,
  LanguageServerId, StartDebuggingRequestArguments, StartDebuggingRequestArgumentsRequest,
  Worktree,
};

/// The adapter's name: the `adapter` key of a `.zed/debug.json` entry, and the
/// `[debug_adapters.voltaic]` table of `extension.toml`.
const ADAPTER: &str = "voltaic";

/// The launch key naming the adapter `voltaic dap` runs behind it.
const BACKEND: &str = "backend";

struct Voltaic;

/// `Launch` for a configuration whose `request` is `launch`; anything else is
/// refused, because `voltaic dap` is only tested launching.
fn request_kind(config: &Value) -> Result<StartDebuggingRequestArgumentsRequest, String> {
  match config.get("request").and_then(Value::as_str) {
    Some("launch") => Ok(StartDebuggingRequestArgumentsRequest::Launch),
    Some(other) => Err(format!(
      "the voltaic debug adapter supports `\"request\": \"launch\"`, not `{other}`"
    )),
    None => Err("a voltaic debug configuration needs `\"request\": \"launch\"`".to_string()),
  }
}

/// `voltaic dap`'s arguments: `dap`, and `--adapter <backend>` when the
/// configuration names one.
fn dap_arguments(config: &Value) -> Vec<String> {
  let mut arguments = vec!["dap".to_string()];
  if let Some(backend) = config.get(BACKEND).and_then(Value::as_str) {
    arguments.push("--adapter".to_string());
    arguments.push(backend.to_string());
  }
  arguments
}

impl zed::Extension for Voltaic {
  fn new() -> Self {
    Voltaic
  }

  fn language_server_command(
    &mut self,
    _language_server_id: &LanguageServerId,
    worktree: &Worktree,
  ) -> zed::Result<zed::Command> {
    let command = worktree.which("voltaic-lsp").ok_or_else(|| {
      "`voltaic-lsp` is not on PATH; install it with `cargo install voltaic-lsp`".to_string()
    })?;
    Ok(zed::Command {
      command,
      args: Vec::new(),
      env: worktree.shell_env(),
    })
  }

  fn get_dap_binary(
    &mut self,
    adapter_name: String,
    config: DebugTaskDefinition,
    user_provided_debug_adapter_path: Option<String>,
    worktree: &Worktree,
  ) -> Result<DebugAdapterBinary, String> {
    if adapter_name != ADAPTER {
      return Err(format!("`{adapter_name}` is not the voltaic debug adapter"));
    }
    let parsed: Value = serde_json::from_str(&config.config)
      .map_err(|e| format!("the debug configuration is not JSON: {e}"))?;
    let request = request_kind(&parsed)?;
    let command = user_provided_debug_adapter_path
      .or_else(|| worktree.which("voltaic"))
      .ok_or_else(|| {
        "`voltaic` is not on PATH; install it with `cargo install voltaic-cli`".to_string()
      })?;
    Ok(DebugAdapterBinary {
      command: Some(command),
      arguments: dap_arguments(&parsed),
      envs: worktree.shell_env(),
      cwd: Some(worktree.root_path()),
      connection: None,
      request_args: StartDebuggingRequestArguments {
        configuration: config.config,
        request,
      },
    })
  }

  fn dap_request_kind(
    &mut self,
    _adapter_name: String,
    config: Value,
  ) -> Result<StartDebuggingRequestArgumentsRequest, String> {
    request_kind(&config)
  }

  fn dap_config_to_scenario(&mut self, config: DebugConfig) -> Result<DebugScenario, String> {
    let DebugRequest::Launch(launch) = config.request else {
      return Err("the voltaic debug adapter launches a program; it does not attach".to_string());
    };
    let env: serde_json::Map<String, Value> = launch
      .envs
      .into_iter()
      .map(|(name, value)| (name, Value::String(value)))
      .collect();
    let mut scenario = serde_json::json!({
      "request": "launch",
      "program": launch.program,
      "args": launch.args,
      "env": env,
      "stopOnEntry": config.stop_on_entry.unwrap_or(false),
    });
    if let Some(cwd) = launch.cwd {
      scenario["cwd"] = Value::String(cwd);
    }
    Ok(DebugScenario {
      label: config.label,
      adapter: config.adapter,
      build: None,
      config: scenario.to_string(),
      tcp_connection: None,
    })
  }
}

zed::register_extension!(Voltaic);
