//! The program is `src/app.vlt`; this file only includes what `build.rs` generated from it.

mod app {
  include!(concat!(env!("OUT_DIR"), "/app.rs"));
}

fn main() {
  println!("{}", app::respond("/hello/world"));
}
