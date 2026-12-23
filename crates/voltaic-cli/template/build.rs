//! Compile the Voltaic sources under `src/` into `OUT_DIR`; `src/main.rs` brings each in with `include!`.

fn main() {
  let out = std::env::var("OUT_DIR").expect("cargo sets OUT_DIR for a build script");

  match voltaic_driver::compile_dir("src".as_ref(), out.as_ref()) {
    Ok(compiled) => {
      // Rebuild when a `.vlt` changes ...
      for directive in compiled.rerun_directives() {
        println!("{directive}");
      }
      // ... and when one is added or removed.
      println!("cargo::rerun-if-changed=src");
    }
    Err(diagnostics) => {
      // Fail here, with the Voltaic error, not later at a missing `include!`.
      eprint!("{}", voltaic_diag::render(&diagnostics, true));
      std::process::exit(1);
    }
  }
}
