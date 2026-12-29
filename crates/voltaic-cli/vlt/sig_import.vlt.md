# `voltaic sig --import`

`sig --import` writes signature files for a project's dependencies, so Lattice can type a
call into a crate that is not written in Voltaic. Each file is converted from the crate's
rustdoc JSON into the same rows a `.vlt.sig` holds and cached under `target/`. With no
arguments it imports every direct dependency in `Cargo.lock` that has no cached file; it
also converts JSON files it is given, or with `--std` the standard library. The design is
[doc 112](<../../../docs/112 - 114 - Dependency Signatures.md>), and the import is its
[§4](<../../../docs/112 - 114 - Dependency Signatures.md#4-the-import>).

```voltaic
@!voltaic::propagate

import std::process::Command

import rustdoc_types::{AssocItemConstraintKind, Crate, Function, GenericArg, GenericArgs, GenericBound, GenericParamDefKind, Generics, Id, Item, ItemEnum, StructKind, Term, Type, Visibility}
import serde_json::Value

import crate::sig_bounds::{FAMILY, arrow_text, assoc_of, bounds_of, bounds_on, closure_of, convert_family, converted_from, function_text, is_for, is_from, is_primitive_for, map_type, respelled, std_traits, trait_reachable, trait_text, variables_of}
```

`PRELUDE` lists the standard types written bare, and `LETTERS` supplies the names of
type variables. A `Converted` crate is its name, its version and the text of its
signature file. `CLOSURES` are the traits a closure argument is read from, and `Own` is
what `Self` and its associated types stand for while a member is converted; `schemed`
is set while a member scheme is written, which lets an iterator's `I::Item` be written
as a projection
([doc 112 §14](<../../../docs/112 - 114 - Dependency Signatures.md#14-member-schemes-deref-and-the-default-std-import-623-2026-12-23>)).

```voltaic
pub(crate) const PRELUDE : &[&str] = &["core::option::Option", "core::result::Result", "alloc::string::String", "alloc::vec::Vec", "alloc::boxed::Box", "std::option::Option", "std::result::Result", "std::string::String", "std::vec::Vec", "std::boxed::Box"]
pub(crate) const LETTERS : &str = "abcdefghijklmnopqrstuvwxyz"

@derive Debug Clone PartialEq Eq
pub(crate) data Converted
  pub(crate) name    String
  pub(crate) version String
  pub(crate) text    String

pub(crate) const CLOSURES : &[&str] = &["Fn", "FnMut", "FnOnce"]

@derive Debug Clone Default PartialEq Eq
pub(crate) data Own
  pub(crate) text    (Option String)
  pub(crate) assoc   (Vec (String, String))
  pub(crate) schemed bool
  pub(crate) equated (Vec (String, String))

pub(crate) Own::of : String -> bool -> Self
Own::of text schemed = Own {
  text = Some text,
  assoc = Vec::new (),
  schemed,
  equated = Vec::new (),
}
```

`sig_import` reads `--out`, `--std` (with an optional directory), `--no-std` and `--plain`, and picks
the cache directory: the one `--out` names, or the one under the `target/` beside
`Cargo.lock`. It then runs one of the three imports. Importing a project's dependencies imports
the standard library too, unless `--no-std` says not to (`default_std`).

```voltaic
pub(crate) sig_import : &[String] -> Result () String
sig_import args =
  mut files : Vec PathBuf = Vec::new ()
  mut out : Option PathBuf = None
  mut std_dir : Option PathBuf = None
  mut std_only = false
  mut plain = false
  mut with_std = true
  mut index = 0
  loop
    | !(index < args.len ()) =
      break
    arg = &args[index]
    | arg == "--out"      =
      | index + 1 >= args.len () =
        return Err $ "error: `--out` needs the directory to write the signature files to".to_string ()
      out := Some $ PathBuf::from $ &args[index + 1]
      index += 2
    | arg == "--std"      =
      std_only := true
      | index + 1 < args.len () && !args[index + 1].starts_with '-' =
        std_dir := Some $ PathBuf::from $ &args[index + 1]
        index += 1
      index += 1
    | arg == "--no-std"   =
      with_std := false
      index += 1
    | arg == "--plain"    =
      plain := true
      index += 1
    | arg.starts_with '-' =
      return Err $ format! \-> "error: unknown flag `{arg}` for `sig --import`"
    | _                   =
      files.push (PathBuf::from arg)
      index += 1
  here = (std::env::current_dir ()).map_err (\e -> format! \-> "error: cannot read the current directory: {e}")
  root = voltaic_driver::lock_root $ &here
  target =
    | &out is Some chosen = chosen.clone ()
    | &root is Some at    = voltaic_driver::sigs_dir at
    | _                   =
      return Err $ "error: no Cargo.lock above the current directory, so there is no target/ to cache signatures in; pass `--out <dir>`".to_string ()
  ((std::fs::create_dir_all $ &target).map_err (\e -> format! \-> "error: cannot create {(.display target)}: {e}"))?
  | std_only =
    chosen =
      | std_dir.is_some () = std_dir
      | _                  = std_json_dir ()
    Some dir = chosen else return Err $ "error: `sig --import --std` reads the `rust-docs-json` component of the nightly the devenv shell pins (VOLTAIC_RUSTDOC_TOOLCHAIN), or the directory you name: `--std <dir>` holding core.json, alloc.json and std.json. The import is optional: without it a call into the standard library stays unresolved.".to_string ()
    written = import_std (&dir) (&target) plain
    println! \-> "{written}"
    return Ok ()

  | !files.is_empty () =
    return ~convert_files (files.as_slice ()) (&target) plain
  Some at = root else return Err $ "error: no Cargo.lock above the current directory, so there are no dependencies to import".to_string ()
  | with_std = default_std (&target) plain
  ~import_locked (&at) (&target) plain
```

`convert_files` converts the files named, and reports how many were refused.

```voltaic
convert_files : &[PathBuf] -> &Path -> bool -> Result () String
convert_files files target plain =
  mut refused = 0
  mut it = files.iter ()
  loop
    Some json = it.next () else break
    | convert_one json target plain is Ok written  = println! \-> "{written}"
    | convert_one json target plain is Err message =
      eprintln! \-> "{message}"
      refused += 1
  | refused == 0 = Ok ()
  | _            = Err $ format! \-> "error: {refused} rustdoc JSON file(s) were refused"
```

`import_locked` reads `Cargo.lock`, skips what is not a direct dependency, a workspace
member that publishes its own sidecars, and what is already cached, and runs
`cargo rustdoc` with JSON output for each remaining crate, from the nightly named by
`VOLTAIC_RUSTDOC_TOOLCHAIN`. A crate whose documentation fails to build is reported, and
calls into it stay unresolved.

```voltaic
import_locked : &Path -> &Path -> bool -> Result () String
import_locked root target plain =
  lock = (std::fs::read_to_string $ root.join "Cargo.lock").map_err (\e -> format! \-> "error: cannot read Cargo.lock: {e}")
  packages = voltaic_driver::locked_packages $ &lock
  mut cached = 0
  mut missing : Vec voltaic_driver::Locked = Vec::new ()
  mut it = packages.into_iter ()
  loop
    Some package = it.next () else break
    | !package.direct || package.local && voltaic_driver::publishes_sidecars root (&package.name) =
      continue

    | (target.join (voltaic_driver::sig_file (&package.name) (&package.version))).is_file () =
      cached += 1
      continue
    missing.push package
  | missing.is_empty () =
    println! \-> "{cached} cached, 0 imported"
    return Ok ()
  Ok toolchain = std::env::var "VOLTAIC_RUSTDOC_TOOLCHAIN" else return Err $ format! \-> "error: {(.len missing)} dependency signature file(s) are missing, and importing them needs the nightly the devenv shell pins, named by VOLTAIC_RUSTDOC_TOOLCHAIN. The import is optional: without it a call into a dependency stays unresolved."
  bin          = (PathBuf::from toolchain).join "bin"
  docs         = ((voltaic_driver::target_dir root).join "voltaic").join "rustdoc"
  mut imported = 0
  mut failed   = 0
  mut it = missing.iter ()
  loop
    Some package = it.next () else break
    spec        = format! \-> "{package.name}@{package.version}"
    mut command = Command::new $ bin.join "cargo"
    command.args (["rustdoc", "--lib", "--quiet", "-p"])
    command.arg (&spec)
    command.arg "--target-dir"
    command.arg (&docs)
    command.args (["--", "-Z", "unstable-options", "--output-format", "json"])
    command.env "RUSTC" (bin.join "rustc")
    command.env "RUSTDOC" (bin.join "rustdoc")
    command.env_remove "RUSTC_WRAPPER"
    command.env "RUST_BACKTRACE" "0"
    command.current_dir root
    ran = command.status ()
    | !ran.as_ref ().is_ok_and (\s -> s.success ()) =
      eprintln! \-> "warning: rustdoc failed for {spec}, so a call into it stays unresolved"
      failed += 1
      continue
    stem = package.name.replace "-" "_"
    json = (docs.join "doc").join (format! \-> "{stem}.json")
    | convert_one (&json) target plain is Ok _        = imported += 1
    | convert_one (&json) target plain is Err message =
      eprintln! \-> "{message}"
      failed += 1
  println! \-> "{cached} cached, {imported} imported, {failed} failed"
  Ok ()
```

`convert_one` converts one JSON file and writes its signature file. `read_crate` refuses a
file whose rustdoc format is not the one this compiler reads, with `refusal`'s
diagnostic.

```voltaic
pub(crate) convert_one : &Path -> &Path -> bool -> Result String String
convert_one json target plain =
  krate     = read_crate json plain
  converted = convert (&krate) $ (std_traits target).as_slice ()
  path      = target.join (voltaic_driver::sig_file (&converted.name) (&converted.version))
  ((std::fs::write (&path) (&converted.text)).map_err (\e -> format! \-> "error: cannot write {(.display path)}: {e}"))?
  Ok $ path.display ().to_string ()

read_crate : &Path -> bool -> Result Crate String
read_crate json plain =
  shown = json.display ().to_string ()
  text  = (std::fs::read_to_string json).map_err (\e -> format! \-> "error: cannot read {shown}: {e}")
  value = (serde_json::from_str $ &text : Result Value serde_json::Error).map_err (\e -> format! \-> "error: {shown} is not JSON: {e}")
  found = ((value.get "format_version").and_then (\v -> v.as_u64 ())).unwrap_or 0
  | found != u64::from voltaic_driver::RUSTDOC_FORMAT =
    return Err $ refusal (&shown) found plain
  ~(serde_json::from_value value : Result Crate serde_json::Error).map_err (\e -> format! \-> "error: {shown} says rustdoc format {found} but does not read as it: {e}")
```

`std_json_dir` is the nightly's `rust-docs-json` directory, and `import_std` converts
`core`, `alloc` and `std` together into one file, replacing any older one
([doc 112 §9](<../../../docs/112 - 114 - Dependency Signatures.md#9-the-standard-library-45f-2026-12-20>)).

```voltaic
pub(crate) std_json_dir : Option PathBuf
std_json_dir =
  toolchain = (std::env::var_os "VOLTAIC_RUSTDOC_TOOLCHAIN")?
  dir       = (PathBuf::from toolchain).join "share/doc/rust/json"
  | (dir.join "std.json").is_file () = Some dir
  | _                                = None

pub(crate) import_std : &Path -> &Path -> bool -> Result String String
import_std dir target plain =
  mut krates = Vec::new ()
  mut it = FAMILY.iter ()
  loop
    Some name = it.next () else break
    krates.push (read_crate (&dir.join (format! \-> "{name}.json")) plain)?
  converted = convert_family $ krates.as_slice ()
  stale     = voltaic_driver::std_sig_files target
  mut it = stale.iter ()
  loop
    Some old = it.next () else break
    _gone = (std::fs::remove_file old).ok ()
  path = target.join (voltaic_driver::sig_file (&converted.name) (&converted.version))
  ((std::fs::write (&path) (&converted.text)).map_err (\e -> format! \-> "error: cannot write {(.display path)}: {e}"))?
  Ok $ path.display ().to_string ()
```

`default_std` is the standard library's half of a plain `sig --import`
([doc 112 §14](<../../../docs/112 - 114 - Dependency Signatures.md#14-member-schemes-deref-and-the-default-std-import-623-2026-12-23>)).
The JSON it reads is the pinned nightly's and no other, so the file it writes is named by
that nightly's version (`pinned_std_file`, from its `rustc --version`): when that file is in
the cache nothing is done, and a file of any other version is replaced. Without the
component it says so and goes on, since the import is optional.

```voltaic
default_std : &Path -> bool -> ()
default_std target plain =
  Some dir = std_json_dir () else
    eprintln! \-> "note: the standard library is not imported: VOLTAIC_RUSTDOC_TOOLCHAIN names no `rust-docs-json` component (the devenv shell pins one), so a call into it stays unresolved"
    return ()
  | (pinned_std_file ()).is_some_and (\name -> (target.join name).is_file ()) =
    return ()
  outcome = import_std (&dir) target plain
  | &outcome is Ok written  = println! \-> "{written}"
  | &outcome is Err message = eprintln! \-> "{message}"
  ()

pub(crate) pinned_std_file : Option String
pinned_std_file =
  toolchain   = (std::env::var_os "VOLTAIC_RUSTDOC_TOOLCHAIN")?
  mut command = Command::new $ (PathBuf::from toolchain).join "bin/rustc"
  command.arg "--version"
  Ok output = command.output () else return None
  banner  = (String::from_utf8_lossy $ &output.stdout).to_string ()
  version = (banner.trim ().strip_prefix "rustc ")?
  Some $ voltaic_driver::sig_file "std" $ &crate::sig_bounds::std_version version

refusal : &str -> u64 -> bool -> String
refusal shown found plain =
  wanted = voltaic_driver::RUSTDOC_FORMAT
  diagnostic = voltaic_diag::Diagnostic {
    code = voltaic_diag::DiagnosticCode::from voltaic_diag::Code::RustdocFormat,
    severity = voltaic_diag::Severity::Error,
    message = format! \-> "{shown} is rustdoc JSON format {found}, and this voltaic reads format {wanted} only",
    span = (0, 0),
    related = Vec::new (),
    notes = Vec::new (),
    help = Some $ "regenerate it with the nightly the devenv shell pins (VOLTAIC_RUSTDOC_TOOLCHAIN). The import is optional: without it a call into this crate stays unresolved".to_string (),
    path = shown.to_string (),
    source = String::new (),
  }
  voltaic_diag::render (&[diagnostic]) plain
```

`convert` walks a crate from its root, collects the rows of everything public it reaches,
and writes them, sorted, under a header naming the crate, its version and the format.

```voltaic
pub(crate) convert : &Crate -> &[(String, Provided)] -> Converted
convert krate std =
  name = ((krate.index.get (&krate.root)).and_then (\i -> i.name.clone ())).unwrap_or_default ()
  version = krate.crate_version.clone ().unwrap_or_else (\-> "0.0.0".to_string ())
  mut reached : Vec (Id, String) = Vec::new ()
  visit krate krate.root "" "" 0 $ &mut reached
  mut provided = provided_in krate (reached.as_slice ()) (&name) $ &[]
  provided.extend (std.iter ().map (\s -> s.1.clone ()))
  mut rows : Vec String = Vec::new ()
  mut it = reached.iter ()
  loop
    Some pair = it.next () else break
    Some item = krate.index.get (&pair.0) else continue
    rows.extend (rows_of krate item (&pair.1) (reached.as_slice ()) (&name) (&[], provided.as_slice ()))
  rows := derefed $ rows.as_slice ()
  rows := (rows.iter ().map (\row -> respelled row std)).collect ()
  rows.sort ()
  rows.dedup ()
  mut text = voltaic_lattice::render_sidecar $ &voltaic_lattice::Sidecar::new ()
  text.push_str (&format! \-> "# imported from rustdoc JSON: {name} {version}, format {voltaic_driver::RUSTDOC_FORMAT}\n")
  mut it = rows.iter ()
  loop
    Some row = it.next () else break
    text.push_str row
    text.push '\n'
  Converted {
    name,
    version,
    text,
  }
```

`visit` records the public path of each item, following public modules and re-exports,
glob or named, and keeping the shortest path an item is reached by. `joined` appends a
segment to a path.

```voltaic
pub(crate) visit : &Crate -> Id -> &str -> &str -> u32 -> &mut Vec (Id, String) -> ()
visit krate id prefix named depth reached =
  | depth > 16 =
    return ()
  Some item = krate.index.get (&id) else return ()
  | id == krate.root && &item.inner is ItemEnum::Module m =
    mut it = m.items.iter ()
    loop
      Some child = it.next () else break
      visit krate (*child) "" "" (depth + 1) reached
    return ()

  | item.visibility != Visibility::Public =
    return ()
  own =
    | named.is_empty () = item.name.clone ().unwrap_or_default ()
    | _                 = named.to_string ()
  path = joined prefix $ &own
  | &item.inner is ItemEnum::Module m =
    mut it = m.items.iter ()
    loop
      Some child = it.next () else break
      visit krate (*child) (&path) "" (depth + 1) reached
    return ()

  | &item.inner is ItemEnum::Use u =
    Some target = u.id else return ()
    | !u.is_glob =
      visit krate target prefix (&u.name) (depth + 1) reached
      return ()
    Some found = krate.index.get (&target) else return ()
    | &found.inner is ItemEnum::Module m =
      mut it = m.items.iter ()
      loop
        Some child = it.next () else break
        visit krate (*child) prefix "" (depth + 1) reached
    return ()
  previous = reached.iter ().position (\r -> r.0 == id)
  | previous is Some at && reached[at].1.len () <= path.len () =
    return ()

  | previous is Some at =
    _gone = reached.remove at
  reached.push (id, path)
  ()

joined : &str -> &str -> String
joined prefix name =
  | prefix.is_empty () = name.to_string ()
  | _                  = format! \-> "{prefix}::{name}"
```

`rows_of` writes an item's rows: a function's signature, a plain struct's public fields,
and the rows of the impls on a struct, enum or primitive. `impl_rows` reads those impls:
a `From` impl as a conversion row, a reachable trait as an implemented-trait row, a
`Deref` impl as a mark `derefed` reads, each public method with the type it returns when
it can be written and its member scheme when the type names a variable of its own, an
inherent associated function as a signature, and the provided methods of a trait the impl
does not override
([doc 112 §7.1](<../../../docs/112 - 114 - Dependency Signatures.md#71-methods-on-dependency-types-45d-2026-12-18>)).

```voltaic
pub(crate) rows_of : &Crate -> &Item -> &str -> &[(Id, String)] -> &str -> (&[(String, String)], &[Provided]) -> Vec String
rows_of krate item path reached crate_name tables =
  family   = tables.0
  mut rows = Vec::new ()
  nobody   = Own::default ()
  | &item.inner is ItemEnum::Function f  =
    | function_text krate f (&[]) (&nobody) reached crate_name family is Some typed = rows.push (format! \-> "{path} : {typed}")
  | &item.inner is ItemEnum::Struct s    =
    | &s.kind is StructKind::Plain { fields, .. } && variables_of (&s.generics) is Some own =
      mut it = fields.iter ()
      loop
        Some field_id = it.next () else break
        Some field = krate.index.get field_id else continue
        | field.visibility != Visibility::Public =
          continue
        ItemEnum::StructField ty = &field.inner else continue
        field_name = field.name.clone ().unwrap_or_default ()
        | map_type krate ty (own.as_slice ()) (&nobody) reached crate_name family is Some typed =
          rows.push (format! \-> "{path}.{field_name} : {typed}")
          rows.push (format! \-> "{path}.{field_name} field")
    rows.extend (impl_rows krate item.id (s.impls.as_slice ()) path reached crate_name tables)
  | &item.inner is ItemEnum::Enum e      = rows.extend (impl_rows krate item.id (e.impls.as_slice ()) path reached crate_name tables)
  | &item.inner is ItemEnum::Primitive p = rows.extend (impl_rows krate item.id (p.impls.as_slice ()) path reached crate_name tables)
  | _                                    = ()
  rows

pub(crate) impl_rows : &Crate -> Id -> &[Id] -> &str -> &[(Id, String)] -> &str -> (&[(String, String)], &[Provided]) -> Vec String
impl_rows krate owner impls path reached crate_name tables =
  family = tables.0
  provided = tables.1
  mut rows = Vec::new ()
  mut methods : Vec Method = Vec::new ()
  mut it = impls.iter ()
  loop
    Some impl_id = it.next () else break
    Some item = krate.index.get impl_id else continue
    ItemEnum::Impl block = &item.inner else continue
    | block.is_synthetic || block.is_negative || block.blanket_impl.is_some () || !(is_for owner (&block.for_) || is_primitive_for krate owner (&block.for_)) =
      continue

    | block.trait_.as_ref () is Some named && is_from krate named =
      rows.push (format! \-> "{path} from {(converted_from krate named reached crate_name family)}")
      continue

    | block.trait_.as_ref () is Some named && !trait_reachable krate named reached =
      continue

    | block.trait_.as_ref () is Some named && trait_text krate named reached crate_name family is Some shown = rows.push (format! \-> "{path} implements {shown}")
    inherent = block.trait_.is_none ()
    Some outer = variables_of $ &block.generics else continue
    nobody = Own::default ()
    placed = positions_of $ &block.for_
    Some self_text = map_type krate (&block.for_) (outer.as_slice ()) (&nobody) reached crate_name family else continue
    Some placed_text = map_type krate (&block.for_) (placed.as_slice ()) (&nobody) reached crate_name family else continue
    scheme_own  = assoc_of krate block (outer.as_slice ()) (Own::of (self_text.clone ()) false) reached crate_name family
    member_own  = assoc_of krate block (placed.as_slice ()) (Own::of placed_text false) reached crate_name family
    schemed_own = schemed krate block (outer.as_slice ()) self_text reached crate_name family
    | block.trait_.as_ref () is Some named && is_deref krate named && deref_row krate block (placed.as_slice ()) (&member_own) reached crate_name family is Some target = rows.push (format! \-> "{path}{DEREF_MARK}{target}")
    mut it1 = block.items.iter ()
    loop
      Some member_id = it1.next () else break
      Some member = krate.index.get member_id else continue
      ItemEnum::Function f = &member.inner else continue
      | inherent && member.visibility != Visibility::Public =
        continue
      member_name = member.name.clone ().unwrap_or_default ()
      | f.sig.inputs.first ().is_some_and (\input -> input.0 == "self") =
        positional =
          | (function_text krate f (outer.as_slice ()) (&scheme_own) reached crate_name family).is_none () = None
          | &f.sig.output is Some ty                                                                       = map_type krate ty (placed.as_slice ()) (&member_own) reached crate_name family
          | _                                                                                              = Some $ "()".to_string ()
        returned =
          | positional.is_some () = positional
          | _                     = scheme_text krate f (outer.as_slice ()) (&schemed_own) reached crate_name family
        methods.push (member_name, returned, inherent, false)
        continue

      | inherent && function_text krate f (outer.as_slice ()) (&scheme_own) reached crate_name family is Some typed = rows.push (format! \-> "{path}::{member_name} : {typed}")
    Some named = block.trait_.as_ref () else continue
    Some summary = krate.paths.get (&named.id) else continue
    key = summary.path.join "::"
    mut it2 = block.provided_trait_methods.iter ()
    loop
      Some wanted = it2.next () else break
      | block.items.iter ().any (\id -> (krate.index.get id).is_some_and (\m -> m.name.as_deref () == Some (wanted.as_str ()))) =
        continue
      Some template = provided.iter ().find (\p -> p.0 == key && &p.1 == wanted) else continue
      typed =
        | template.2.is_some () = template.2.as_ref ().and_then (\t -> filled t $ &member_own)
        | _                     = (template.3.as_ref ().and_then (\t -> shifted t (outer.len ()))).and_then (\t -> filled (&t) $ &schemed_own)
      methods.push (wanted.clone (), typed, false, true)
  rows.extend (method_rows path $ methods.as_slice ())
  rows
```

A `Method` is a method's name, its return type if known, whether it is inherent, and
whether it is provided by a trait. A `Provided` method is a trait's path, the method's
name, its return type and, when the return type names a variable of the method's own, its
member scheme instead, with `SELF_MARK` standing for the implementing type in both.

```voltaic
pub(crate) type Method = (String, Option String, bool, bool)
pub(crate) type Provided = (String, String, Option String, Option String)

pub(crate) const SELF_MARK : &str = "@Self@"
```

`provided_in` collects the provided methods of each trait the crate reaches, with
`Self` and its associated types left as marks, and `filled` replaces the marks for one
implementing type.

```voltaic
pub(crate) provided_in : &Crate -> &[(Id, String)] -> &str -> &[(String, String)] -> Vec Provided
provided_in krate reached crate_name family =
  mut found : Vec Provided = Vec::new ()
  mut it = reached.iter ()
  loop
    Some pair = it.next () else break
    Some item = krate.index.get (&pair.0) else continue
    ItemEnum::Trait t = &item.inner else continue
    Some summary = krate.paths.get (&pair.0) else continue
    key = summary.path.join "::"
    | found.iter ().any (\p -> p.0 == key) =
      continue
    mut own = Own {
      text = Some $ SELF_MARK.to_string (),
      assoc = Vec::new (),
      schemed = false,
      equated = Vec::new (),
    }
    mut it1 = t.items.iter ()
    loop
      Some member_id = it1.next () else break
      Some member = krate.index.get member_id else continue
      ItemEnum::AssocType { .. } = &member.inner else continue
      Some name = member.name.clone () else continue
      own.assoc.push (name.clone (), format! \-> "@Self::{name}@")
    mut it2 = t.items.iter ()
    loop
      Some member_id = it2.next () else break
      Some member = krate.index.get member_id else continue
      ItemEnum::Function f = &member.inner else continue
      | !f.has_body || !f.sig.inputs.first ().is_some_and (\input -> input.0 == "self") =
        continue
      returned =
        | (function_text krate f (&[]) (&own) reached crate_name family).is_none () = None
        | &f.sig.output is Some ty                                                  = map_type krate ty (&[]) (&own) reached crate_name family
        | _                                                                         = Some $ "()".to_string ()
      schemed_self = Own {
        text = own.text.clone (),
        assoc = own.assoc.clone (),
        schemed = true,
        equated = Vec::new (),
      }
      scheme =
        | returned.is_some () = None
        | _                   = scheme_text krate f (&[]) (&schemed_self) reached crate_name family
      found.push (key.clone (), member.name.clone ().unwrap_or_default (), returned, scheme)
  found

pub(crate) filled : &str -> &Own -> Option String
filled template own =
  target   = own.text.as_ref ()?
  mut text = template.replace SELF_MARK target
  loop
    Some at = text.find "@Self::" else break
    span = (text[at + 7..text.len ()].find '@')?
    name = text[at + 7..at + 7 + span].to_string ()
    held = (own.assoc.iter ().find (\a -> a.0 == name))?
    head = text[0..at].to_string ()
    tail = text[at + 8 + span..text.len ()].to_string ()
    text := format! \-> "{head}{held.1}{tail}"
  Some text
```

`method_rows` writes a type's method rows: every method is named, and its type is
written only when one method of that name, inherent or not, answers for it.
`positions_of` lists the type variables an impl's target names, in order; a slice `[T]`
names its element.

```voltaic
method_rows : &str -> &[Method] -> Vec String
method_rows path methods =
  mut rows = Vec::new ()
  mut it = methods.iter ()
  loop
    Some one = it.next () else break
    inherent = methods.iter ().any (\m -> m.0 == one.0 && m.2)
    rivals   = (methods.iter ().filter (\m -> m.0 == one.0 && m.2 == inherent)).count ()
    typed    = one.2 == inherent && rivals == 1 && one.1.is_some ()
    | one.3 && !typed =
      continue
    rows.push (format! \-> "{path}.{one.0} method")
    | typed && &one.1 is Some shown = rows.push (format! \-> "{path}.{one.0} : {shown}")
  rows

positions_of : &Type -> Vec String
positions_of for_ =
  mut found = Vec::new ()
  | for_ is Type::Slice inner && inner.as_ref () is Type::Generic n =
    found.push (n.clone ())
    return found
  Type::ResolvedPath p = for_ else return found
  Some written = &p.args else return found
  GenericArgs::AngleBracketed {
    args,
    ..
  } = written.as_ref () else return found
  mut it = args.iter ()
  loop
    Some arg = it.next () else break
    | arg is GenericArg::Lifetime _ =
      continue

    | arg is GenericArg::Type inner && inner is Type::Generic n =
      found.push (n.clone ())
      continue
    found.push (String::new ())
  found
```

A **member scheme** is the row of a method whose return type names a variable of its own,
`.map` and `.collect` among them, or a variable of the impl that is not an argument of the
type it is for, as `Map<I, F>`'s `B` is. It is written as the method's whole type with
the receiver first, every variable a letter of its own and none of them positional:
`std::str::Chars.map : std::str::Chars -> (char -> a) -> std::iter::Map<std::str::Chars, (char -> a)>`.
A variable bound by a closure trait stands for its arrow wherever it is named, which is what
ties `B` in a closure's result to the iterator `map` returns, and `I::Item` is the
projection `__vlt_Item<…>` Lattice resolves through the iterator's `next`
([doc 112 §14](<../../../docs/112 - 114 - Dependency Signatures.md#14-member-schemes-deref-and-the-default-std-import-623-2026-12-23>)).

`schemed` is what `Self` and the impl's associated types stand for in a scheme, with each
closure-bound variable of the impl replaced by its arrow, and each variable an iterator bound
equates with that iterator's `Item` replaced by the projection (`equated_of`): `T` under
`I: Iterator<Item = &'a T>` is `__vlt_Pointee<__vlt_Item<a>>`, which is how `Copied` and
`Cloned` give an element type ([#681](https://github.com/Industrial/voltaic/issues/681)
item 3); `scheme_text` writes one method's
scheme, and `closures_of` lists the arrow each closure-bound variable stands for.

```voltaic
schemed : &Crate -> &rustdoc_types::Impl -> &[String] -> String -> &[(Id, String)] -> &str -> &[(String, String)] -> Own
schemed krate block outer self_text reached crate_name family =
  base         = assoc_of krate block outer (Own::of self_text true) reached crate_name family
  equated      = equated_of (&block.generics) outer $ (positions_of $ &block.for_).as_slice ()
  mut closures = closures_of krate (&block.generics) outer (&base) reached crate_name family
  closures.extend (equated.iter ().cloned ())
  Own {
    text = base.text.as_ref ().map (\t -> lettered t $ closures.as_slice ()),
    assoc = (base.assoc.iter ().map (\a -> (a.0.clone (), lettered (&a.1) $ closures.as_slice ()))).collect (),
    schemed = true,
    equated,
  }

pub(crate) scheme_text : &Crate -> &Function -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option String
scheme_text krate f outer own reached crate_name family =
  | f.header.is_async || f.sig.is_c_variadic =
    return None
  receiver      = own.text.clone ()?
  mine          = (variables_of $ &f.generics)?
  mut variables = outer.to_vec ()
  variables.extend mine
  | variables.len () > LETTERS.len () =
    return None
  mut parts : Vec String = Vec::new ()
  parts.push receiver
  mut it = f.sig.inputs.iter ().skip 1
  loop
    Some input = it.next () else break
    held = bounds_of (&f.generics) $ &input.1
    | closure_of (held.as_slice ()) is Some called && arrow_text krate called (variables.as_slice ()) own reached crate_name family is Some shown =
      parts.push shown
      continue
    parts.push (map_type krate (&input.1) (variables.as_slice ()) own reached crate_name family)?
  returned =
    | &f.sig.output is Some ty = (map_type krate ty (variables.as_slice ()) own reached crate_name family)?
    | _                        = "()".to_string ()
  parts.push returned
  mut closures = closures_of krate (&f.generics) (variables.as_slice ()) own reached crate_name family
  closures.extend (own.equated.iter ().cloned ())
  Some $ lettered (&parts.join " -> ") $ closures.as_slice ()

equated_of : &Generics -> &[String] -> &[String] -> Vec (String, String)
equated_of generics variables placed =
  mut found = Vec::new ()
  mut it = variables.iter ()
  loop
    Some name = it.next () else break
    Some from = variables.iter ().position (\v -> v == name) else continue
    head = voltaic_lattice::PROJECTION
    item = format! \-> "{head}<{(&LETTERS[from..from + 1])}>"
    mut it1 = (bounds_on generics name).into_iter ()
    loop
      Some bound = it1.next () else break
      Some ty = item_equation $ &bound else continue
      Some (target, behind) = equated_variable ty else continue
      | placed.contains (&target) =
        continue
      Some at = variables.iter ().position (\v -> *v == target) else continue
      pointee = voltaic_lattice::POINTEE
      shown =
        | behind = format! \-> "{pointee}<{item}>"
        | _      = item.clone ()
      found.push (LETTERS[at..at + 1].to_string (), shown)
  found

item_equation : &GenericBound -> Option (&Type)
item_equation bound =
  GenericBound::TraitBound {
    trait_,
    ..
  } = bound else return None
  | !(trait_.path.rsplit "::").next ().is_some_and (\last -> last.ends_with "Iterator") =
    return None
  GenericArgs::AngleBracketed {
    constraints,
    ..
  } = trait_.args.as_deref ()? else return None
  held = (constraints.iter ().find (\c -> c.name == "Item"))?
  AssocItemConstraintKind::Equality (Term::Type ty) = &held.binding else return None
  Some ty

equated_variable : &Type -> Option (String, bool)
equated_variable ty =
  | ty is Type::Generic n                                                       = Some (n.clone (), false)
  | ty is Type::BorrowedRef { type_, .. } && type_.as_ref () is Type::Generic n = Some (n.clone (), true)
  | _                                                                           = None

closures_of : &Crate -> &Generics -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Vec (String, String)
closures_of krate generics variables own reached crate_name family =
  mut found = Vec::new ()
  mut it = generics.params.iter ()
  loop
    Some param = it.next () else break
    GenericParamDefKind::Type { .. } = &param.kind else continue
    Some at = variables.iter ().position (\v -> *v == param.name) else continue
    held = bounds_on generics $ &param.name
    Some called = closure_of $ held.as_slice () else continue
    Some shown = arrow_text krate called variables own reached crate_name family else continue
    found.push (LETTERS[at..at + 1].to_string (), shown)
  found
```

`lettered` replaces each one-letter word of a type by the text a table gives it, and
`shifted` moves every letter of a provided method's scheme past the implementing impl's
own variables, so the two sets do not meet. `is_scheme` tells a scheme from a return type
by the arrow outside any brackets.

```voltaic
pub(crate) lettered : &str -> &[(String, String)] -> String
lettered text table =
  mut out  = String::new ()
  mut word = String::new ()
  mut it   = text.chars ()
  loop
    next = it.next ()
    | next.is_some_and is_word =
      word.extend next
      continue
    out.push_str (&swapped (&word) table)
    word.clear ()
    Some c = next else break
    out.push c
  out

swapped : &str -> &[(String, String)] -> String
swapped word table =
  | table.iter ().find (\pair -> pair.0 == word) is Some pair = pair.1.clone ()
  | _                                                         = word.to_string ()

is_word : char -> bool
is_word c = c.is_alphanumeric () || c == '_'

pub(crate) shifted : &str -> usize -> Option String
shifted text by =
  present : Vec &str = (text.split (\c -> !is_word c)).collect ()
  mut table          = Vec::new ()
  mut at             = 0
  loop
    | !(at < LETTERS.len ()) =
      break
    letter = &LETTERS[at..at + 1]
    | at + by < LETTERS.len ()   = table.push (letter.to_string (), LETTERS[at + by..at + by + 1].to_string ())
    | present.contains (&letter) =
      return None
    at += 1
  Some $ lettered text $ table.as_slice ()

pub(crate) is_scheme : &str -> bool
is_scheme text =
  mut depth : i32 = 0
  mut previous    = ' '
  mut it = text.chars ()
  loop
    Some c = it.next () else break
    | c == '>' && previous == '-' && depth == 0 =
      return true
    | c == '>' && previous == '-'               = ()
    | c == '(' || c == '<' || c == '['          = depth += 1
    | c == ')' || c == ']' || c == '>'          = depth -= 1
    | _                                         = ()
    previous := c
  false
```

A type that dereferences to another gets that type's methods, as `Vec<T>` gets those of
`[T]` and `String` those of `str`: `impl_rows` writes the impl's `Target`, which `deref_row` reads, beside the owner
with `DEREF_MARK`, and `derefed` replaces each such mark by the target's method rows under
the owner's name, for every method the owner does not have itself. The target is a slice,
whose element letter is re-lettered to the owner's, or a type with no arguments. A target's
member scheme is not copied: its receiver is the target, which the owner's is not.

```voltaic
pub(crate) const DEREF_MARK : &str = " @deref@ "
pub(crate) const DEREF : &str = "core::ops::deref::Deref"

is_deref : &Crate -> &rustdoc_types::Path -> bool
is_deref krate named = (krate.paths.get (&named.id)).is_some_and (\s -> s.path.join "::" == DEREF)

deref_row : &Crate -> &rustdoc_types::Impl -> &[String] -> &Own -> &[(Id, String)] -> &str -> &[(String, String)] -> Option String
deref_row krate block placed own reached crate_name family =
  mut it = block.items.iter ()
  loop
    Some member_id = it.next () else break
    Some member = krate.index.get member_id else continue
    ItemEnum::AssocType {
      type_,
      ..
    } = &member.inner else continue
    | member.name.as_deref () != Some "Target" =
      continue
    Some ty = type_ else continue
    shown = (map_type krate ty placed own reached crate_name family)?
    return Some shown
  None

pub(crate) derefed : &[String] -> Vec String
derefed rows =
  mut index : std::collections::BTreeMap String (Vec String) = std::collections::BTreeMap::new ()
  mut it = rows.iter ()
  loop
    Some row = it.next () else break
    | row.contains DEREF_MARK =
      continue
    Some owner = owner_of_row row else continue
    (index.entry owner).or_default ().push (row.clone ())
  mut kept : Vec String = (rows.iter ().filter (\r -> !r.contains DEREF_MARK)).cloned ().collect ()
  empty : Vec String    = Vec::new ()
  mut it = rows.iter ()
  loop
    Some row = it.next () else break
    Some halves = row.split_once DEREF_MARK else continue
    Some source = deref_source halves.1 else continue
    Some lines = index.get (&source.0) else continue
    own = (index.get halves.0).unwrap_or (&empty)
    kept.extend (inherited halves.0 (lines.as_slice ()) (own.as_slice ()) (&source.0) $ &source.1)
  kept

owner_of_row : &str -> Option String
owner_of_row row =
  dot   = (row.find '.')?
  space = (row.find ' ')?
  | dot < space = Some $ row[0..dot].to_string ()
  | _           = None

deref_source : &str -> Option (String, String)
deref_source target =
  | target.len () == 3 && target.starts_with '[' && target.ends_with ']' && target[1..2].chars ().all (\c -> c.is_ascii_lowercase ()) = Some ("slice".to_string (), target[1..2].to_string ())
  | target.len () > 1 && target.chars ().all (\c -> is_word c || c == ':')                                                            = Some (target.to_string (), "a".to_string ())
  | _                                                                                                                                 = None

inherited : &str -> &[String] -> &[String] -> &str -> &str -> Vec String
inherited owner lines own source letter =
  mut found = Vec::new ()
  table     = vec! \-> ("a".to_string (), letter.to_string ())
  prefix    = format! \-> "{source}."
  mut it = lines.iter ()
  loop
    Some line = it.next () else break
    Some name = (line.strip_prefix (prefix.as_str ())).and_then (\rest -> rest.strip_suffix " method") else continue
    mine = format! \-> "{owner}.{name} "
    | name.contains ' ' || own.iter ().any (\o -> o.starts_with (mine.as_str ())) =
      continue
    found.push (format! \-> "{owner}.{name} method")
    typed = format! \-> "{prefix}{name} : "
    Some row = lines.iter ().find (\l -> l.starts_with (typed.as_str ())) else continue
    shown = &row[typed.len ()..row.len ()]
    | !is_scheme shown = found.push (format! \-> "{owner}.{name} : {(lettered shown $ table.as_slice ())}")
  found

test "a one-letter word is re-lettered and a longer one is not"
  table = vec! \-> ("a".to_string (), "b".to_string ())
  assert_eq! \-> lettered "Option<&a>" (table.as_slice ()) \-> "Option<&b>".to_string ()
  assert_eq! \-> lettered "std::slice::Iter<a>" (table.as_slice ()) \-> "std::slice::Iter<b>".to_string ()
  assert_eq! \-> lettered "[a]" (table.as_slice ()) \-> "[b]".to_string ()

test "a provided method's letters move past the impl's"
  assert_eq! \-> shifted "@Self@ -> (a -> b) -> b" 2 \-> Some $ "@Self@ -> (c -> d) -> d".to_string ()
  assert_eq! \-> shifted "z" 1 \-> None

test "a scheme has an arrow outside every bracket"
  assert! \-> is_scheme "std::str::Chars -> (char -> a) -> std::iter::Map<std::str::Chars, (char -> a)>"
  assert! \-> !is_scheme "Option<(a -> b)>"
  assert! \-> !is_scheme "usize"

test "a deref target's methods become the owner's unless the owner has them"
  rows = vec! \-> "slice.first : Option<&a>".to_string () \-> "slice.first method".to_string () \-> "slice.len : usize".to_string () \-> "slice.len method".to_string () \-> "Vec.len : usize".to_string () \-> "Vec.len method".to_string () \-> "Vec @deref@ [a]".to_string ()
  made = derefed $ rows.as_slice ()
  assert! \-> made.contains (&"Vec.first : Option<&a>".to_string ())
  assert! \-> made.contains (&"Vec.first method".to_string ())
  assert! \-> !made.iter ().any (\r -> r.contains DEREF_MARK)
  assert_eq! \-> (made.iter ().filter (\r -> r.starts_with "Vec.len ")).count () \-> 2
```
