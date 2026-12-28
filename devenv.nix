{
  inputs,
  pkgs,
  ...
}: {
  imports = [./nix/devenv-modules];

  name = "project-template";

  # Shared modules from `nix/devenv-modules` — defaults are off; enable what this repo needs.
  # blaze is the default Rust build/check/run/test command (moon.yml drives it).
  # It ships its own toolchain, so languages-rust and packages-rust-dev stay on:
  # rust-analyzer, clippy, rustfmt and the cargo-* helpers are still cargo's.
  local.features.program-blaze.enable = true;
  local.features.program-moon.enable = true;
  local.features.dotenv.enable = true;
  local.features.packages-base.enable = true;
  local.features.packages-rust-dev.enable = true;
  local.features.packages-formatters.enable = true;
  local.features.env-python-ld.enable = true;
  local.features.languages-javascript.enable = true;

  # Agent harness — the `.cursor` toolchain that `.claude` agents/skills and
  # `.mcp.json` expect on PATH (mirrors idclear/monorepo). Paperclip stays
  # monorepo-only: it needs its own Postgres and process supervision.
  local.features.program-assay.enable = true;

  local.features.languages-rust = {
    enable = true;
    channel = "stable";
  };

  # Plan 72 (`docs/66 - 72 - The Seed Compiler.md`) leaf 2 — the bootstrap
  # seed's target. `crates/voltaic-seed` is compiled to `wasm32-wasip1` and
  # checked in as `voltaic-g1.wasm`, so a crate written in Voltaic need not also
  # commit the Rust it generates.
  #
  # Set **here** and not in `nix/devenv-modules/features/languages-rust.nix`, which
  # assigns `targets = []`. That is not a conflict: `targets` is a list
  # option, the module system merges list definitions, and the harness file is
  # shared with every other project that imports `nix/devenv-modules` — so a
  # project-only target belongs in the project's own file. This is the same
  # split `devenv.yaml` already states: shared input defaults there, project
  # pins here.
  #
  # `wasip1` rather than `wasip2` or `unknown-unknown`: the seed needs real
  # files and nothing else, preview1 is what `wasmtime` runs with no component
  # tooling, and a browser build (`unknown-unknown`) is the playground's
  # target and a different row (plan 72 §6).
  languages.rust.targets = ["wasm32-wasip1"];

  local.features.git-hooks-moon = {
    enable = true;
    # Preserve this repo's Moon gate composition (not the shared ci-* defaults).
    # :check / :build / :test are cargo's. blaze's verdict is its own front
    # end's, so moon and the gate run cargo and blaze stays the by-hand inner
    # loop — see .moon/tasks/tag-crate.yml for the measurements behind that.
    # :check and :test are therefore already rustc's last word, and the
    # :cargo-check / :cargo-test duplicates they used to need are gone.
    # `:vlt-format-check` is plan 73's: `voltaic fmt` is the project's own
    # formatter and was in no gate at all, so 245 `.vlt` files went unchecked
    # and a formatter bug that deleted a member's visibility survived. It is
    # the *check* rather than the write, beside `:lint`, because a gate that
    # rewrites the source it is grading cannot fail.
    preCommitTargets = ":format :vlt-format-check :check :lint :test";
    # `:ts-check` is Industrial/voltaic#56's: `tsc --strict` over the golden
    # `voltaic ts` outputs, and node over the decode checks. `pkgs.typescript`
    # below pins tsc, and it fails rather than skips when tsc is missing.
    prePushTargets = ":format :vlt-format-check :check :lint :build :test :audit :ts-check";
  };
  local.features.git-hooks-prek.enable = true;

  # Project-only env (shared soft defaults cover CARGO_TERM_COLOR / Moon / nextest).
  env = {
    RUST_BACKTRACE = "1";
    RUSTC_WRAPPER = "sccache";
    # Industrial/voltaic#45 (`docs/112 - 114 - Dependency Signatures.md` §4).
    # `voltaic sig --import` runs rustdoc's unstable JSON output, which needs a
    # nightly, and reads it with `rustdoc-types` pinned to that nightly's
    # `format_version` (61). A second toolchain, used by the import step alone
    # and never put on PATH: the build stays on the stable channel above. The
    # date must be one the locked rust-overlay knows, and moves together with
    # `rustdoc-types` in crates/voltaic-cli/Cargo.toml and RUSTDOC_FORMAT in
    # crates/voltaic-driver/vlt/dependency.vlt.md.
    #
    # 45f adds the `rust-docs-json` component: `voltaic sig --import --std`
    # reads share/doc/rust/json/{core,alloc,std}.json from it (doc 112 §9).
    VOLTAIC_RUSTDOC_TOOLCHAIN = "${
      (pkgs.extend inputs.rust-overlay.overlays.default)
      .rust-bin.nightly."2026-08-08".minimal.override
      {extensions = ["rust-docs-json"];}
    }";
  };

  # Project-only packages (beads removed upstream in favor of Maestro).
  packages = [
    # Plan 41 (`docs/36 - 41 - Tree-sitter Grammar.md`) leaf 1. A generated
    # parser is an artefact of its generator, so an unpinned `tree-sitter`
    # means the committed parser cannot be regenerated identically on another
    # machine. The system PATH happened to carry the same 0.26.11 when the
    # plan was written, which is exactly the kind of coincidence a pin exists
    # to stop relying on.
    pkgs.tree-sitter
    # Plan 72 leaf 2. `wasmtime` runs the seed on a clean clone; `binaryen`
    # is `wasm-opt`, which leaf 1's size criterion needs to be comparable at
    # all — Zig's 2.4 MiB `zig1.wasm` is the figure *after* `wasm-opt -Oz`,
    # so a number measured without it would be measuring something else.
    pkgs.wasmtime
    pkgs.binaryen
    # Plan 97 leaf 2 (`docs/95 - 97 - Refinements.md`). The refinement solver:
    # Z3, run as a separate process speaking SMT-LIB2, MIT-licensed. CI pins
    # the same release by sha (`Z3_VERSION` in `.github/workflows/ci.yml`);
    # `docs/COMPILER.md` §6 has the pin, the license and the startup measured.
    pkgs.z3
    # Industrial/voltaic#43 (`docs/127 - 129 - Source Debugging.md`). `voltaic
    # dap` is a proxy in front of a Debug Adapter Protocol server, `lldb-dap` by
    # default, and `crates/voltaic-cli/tests/dap.rs` drives a real session
    # through it. nixpkgs' `lldb` ships `lldb-dap` beside `lldb`.
    pkgs.lldb
    # Identity and documentation site
    # (`.maestro/missions/voltaic-identity-and-site.plan.md`) wave 1.
    #
    # `mdbook` builds `www/`; `mdbook-linkcheck2` is the gate that makes a dead
    # cross-reference fail the build rather than ship.
    pkgs.mdbook
    pkgs.mdbook-linkcheck2
    # The icon package is generated from two SVG masters rather than committed
    # as a tree of binaries, so the rasteriser is a build input and has to be
    # pinned for the output to be reproducible — the same argument the
    # `tree-sitter` pin above makes about a generated parser.
    #
    # Purpose-built tools rather than ImageMagick: `resvg` is a renderer and
    # nothing else, so it has no delegate configuration to vary between
    # machines, and `icotool`/`png2icns` assemble exactly one container format
    # each. ImageMagick would pull a far larger closure to do all three less
    # predictably.
    pkgs.resvg
    pkgs.oxipng
    pkgs.icoutils
    pkgs.libicns
    # Industrial/voltaic#56. `moon run :ts-check` needs `tsc`, and `node` for
    # the decode checks (node comes from `languages-javascript` above).
    # That feature already brings this same typescript store path; naming it
    # here ties it to the gate that needs it, so the check does not hang on
    # another feature's package list. CI's `ts` job builds typescript and
    # nodejs-slim from the nixpkgs revision in devenv.lock.
    pkgs.typescript
    # The social preview and the README header are the two most-seen brand
    # surfaces — every link preview of this repository renders one — and both
    # set the wordmark. resvg draws text with whatever fontconfig can see,
    # which in this shell was 702 families with Archivo among none of them, so
    # the wordmark would have come out in DejaVu Sans.
    #
    # Subset rather than the whole `google-fonts` closure: one family, because
    # one family is what the identity sets. Spectral and IBM Plex Mono are the
    # book's faces and are loaded by the browser from Google Fonts, so they are
    # not needed here.
    (pkgs.google-fonts.override {fonts = ["Archivo"];})
  ];

  # Project-only shell wiring (shared features handle moon-sync, prek install).
  enterShell = ''
    # Keep build temporaries off tmpfs, which is RAM.
    #
    # TMPDIR arrives unset in this shell, so blaze, cargo and rustc wrote
    # their scratch objects to /tmp — a 2.0 GB tmpfs found 90% full with
    # 216 MB free, 1.25 GB of it Claude Code session scratchpads under
    # /tmp/claude-1000. blaze then failed mid-build with
    #
    #   the daemon's worker ended (exit status: 1: Error: backend: writing
    #   the object: No space left on device (os error 28))
    #
    # which reads like a code defect and is not one. Worse, because tmpfs is
    # RAM, every object written there also counted against the memory that was
    # OOM-killing blaze-engine.
    #
    # This is exported here rather than set in `env` above because devenv
    # clears TMPDIR after applying `env` — setting it there leaves it empty,
    # and the mkdir below then fails on an empty directory name.
    #
    # It must stay OUTSIDE the repository. `crates/voltaic-cli/tests/support.rs`
    # formats generated Rust in `std::env::temp_dir()` precisely because
    # nothing there inherits this repo's `rustfmt.toml` (tab_spaces = 2) —
    # Voltaic's output uses rustfmt's default four. Pointing TMPDIR at
    # `$DEVENV_STATE/tmp` put it back inside the tree and
    # `generated_rust_is_rustfmt_clean` failed on every example, which is the
    # same false finding plan 04's probe recorded. ~/.cache is on /home, which
    # has 630 GB free, and is nobody's Cargo workspace.
    export TMPDIR="$HOME/.cache/voltaic/tmp"
    mkdir -p "$TMPDIR"

    # Import std's signatures once, as CI does before it tests (#684).
    #
    # Since batch 2 of 4.0 (PR #682, owner ruling R6) ci.yml runs
    # `voltaic sig --import --std`, and every committed sidecar and
    # tests/snapshots/generated_rust.txt is produced with that file in
    # target/voltaic/sigs. A shell without it sees sidecar and snapshot
    # differences CI does not. The import takes seconds, so it runs only when
    # no std sidecar is there yet and a compiler has been built; a clean clone
    # gets it on the first shell after `./bootstrap.sh && cargo build`.
    if [ -x "$DEVENV_ROOT/target/debug/voltaic" ] && ! compgen -G "$DEVENV_ROOT/target/voltaic/sigs/std-*.vlt.sig" >/dev/null; then
      if (cd "$DEVENV_ROOT" && target/debug/voltaic sig --import --std >/dev/null 2>&1); then
        echo "voltaic: imported std's signatures into target/voltaic/sigs (#684)"
      else
        echo "voltaic: could not import std's signatures; run \`target/debug/voltaic sig --import --std\` to see why (needs the pinned nightly's rust-docs-json)"
      fi
    fi

    # Hermes: project-local home + seed templates (never overwrite secrets).
    export HERMES_HOME="$PWD/.hermes"
    mkdir -p "$HERMES_HOME"
    for _f in config.yaml SOUL.md; do
      if [ ! -f "$HERMES_HOME/$_f" ] && [ -f "nix/devenv-modules/features/hermes-agent/templates/$_f" ]; then
        cp "nix/devenv-modules/features/hermes-agent/templates/$_f" "$HERMES_HOME/$_f"
      fi
    done
    if [ ! -f "$HERMES_HOME/.env" ] && [ -f nix/devenv-modules/features/hermes-agent/templates/.env.example ]; then
      cp nix/devenv-modules/features/hermes-agent/templates/.env.example "$HERMES_HOME/.env"
    fi
  '';
}
