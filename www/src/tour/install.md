# Install

Two supported routes. Both give you the `voltaic` binary, which is the whole
toolchain. `voltaic --help` lists its commands; the ones a first day needs are
`build`, `check`, `fmt`, `new`, `eval` and `watch`.

## From crates.io

```bash
cargo install voltaic-cli
voltaic --version
```

The crate is `voltaic-cli` and the binary is `voltaic`. The names differ
because the workspace's libraries are `voltaic-ast`, `voltaic-lexer`,
`voltaic-parser` and so on — the CLI is one crate among them rather than the
root of the set.

## With Nix

```bash
nix profile install github:Industrial/voltaic
```

Voltaic is **not** in nixpkgs, so there is no `nixpkgs#voltaic` to install — this
repository's own flake is the Nix route. Or as a flake input:

```nix
{
  inputs.voltaic.url = "github:Industrial/voltaic";

  outputs = { nixpkgs, voltaic, ... }: {
    devShells.default = nixpkgs.legacyPackages.x86_64-linux.mkShell {
      packages = [ voltaic.packages.x86_64-linux.default ];
    };
  };
}
```

The flake builds from the seed, so a clean checkout needs no previously
installed Voltaic in order to bootstrap one.

## Editor support

Five integrations live under `editors/`: VS Code (and Cursor), Zed, Neovim,
Helix and Vim. All five highlight. Every one but Vim also starts `voltaic-lsp`,
which gives diagnostics, completion, references, rename, formatting and inlay
hints that show each inferred type beside the code:
see [The language server](../reference/language-server.md). VS Code, Cursor and
Zed can also debug a program on its `.vlt` lines:
see [Debugging](../reference/debugging.md).

## What else you need

Rust, because Voltaic emits Rust and then asks `rustc` about it. Nothing more.
There is no runtime to install, and nothing is linked into your program that
you did not write.
