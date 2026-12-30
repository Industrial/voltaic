# The interface file

Every source has one interface file, `<file>.sig`, holding everything another file or
crate needs from it: the judgements, members, requirements, refinements and contracts
Lattice publishes, and the facts read here off the syntax tree, the edition, the variants,
the instances, the macros and the hashes of the published definitions.
[Doc 143 §1](<../../../docs/143 - The Workspace and the Freeze.md#1-529--one-interface-file-per-source-file>)
is the design and [`docs/INTERFACE.md`](../../../docs/INTERFACE.md) the format's reference;
the text itself is rendered and read by `voltaic-lattice`'s
[`sidecar`](../../voltaic-lattice/vlt/sidecar.vlt.md).

`interface_text` is the whole file: the body, the published templates from
[`publish`](publish.vlt.md), then the hash section, which is last.

```voltaic
import voltaic_ast.ConstructorFields

pub interface_text : &voltaic_lattice.Sidecar -> &Path -> String
interface_text sidecar input =
  body = crate.publish.sidecar_text (voltaic_lattice.render_body sidecar) input
  format "{body}{(voltaic_lattice.render_hashes sidecar)}"
```

`complete_interface` adds those facts to the sidecar Lattice built for a program: each
variant of a published enum with its arity, each instance a file declares as class and
type, each macro it exports, and the hash of each published definition, which
[`hash`](hash.vlt.md) computes over the file's whole unit from the file as written, since
the analysis has moved a program's members by the time it is complete. A program with no path has no
unit and publishes no hashes.

```voltaic
pub complete_interface : &mut voltaic_lattice.Sidecar -> &Program -> &Path -> ()
complete_interface sidecar program at =
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Data d and d.visibility != Visibility.Private and enumerated d =
      it1 = d.constructors.iter!
      loop
        Some c = it1.next! else break
        sidecar.variants.push (voltaic_lattice.VariantRow
          owner: d.name.text.clone!
          name: c.name.text.clone!
          arity: arity_of $ &c.fields)
    | item is Item.Errors e and e.visibility != Visibility.Private                =
      it1 = e.variants.iter!
      loop
        Some v = it1.next! else break
        sidecar.variants.push (voltaic_lattice.VariantRow
          owner: e.name.text.clone!
          name: v.name.text.clone!
          arity: v.fields.len!)
    | item is Item.Instance i and &i.r#class is Some head                         =
      pair = (head.rust_text!, i.target.rust_text!)
      | not sidecar.instances.contains (&pair) = sidecar.instances.push pair
    | item is Item.InlineRust r                                                   = sidecar.macros.extend (exported_macros $ &r.code)
    | _                                                                           = ()
  | not at.as_os_str!.is_empty! =
    sidecar.hashes = interface_hashes at
    ()

enumerated : &voltaic_ast.DataDecl -> bool
enumerated d = d.constructors.len! > 1 or d.constructors.iter!.any (c -> c.name.text != d.name.text)

arity_of : &ConstructorFields -> usize
arity_of (ConstructorFields.Unit)         = 0
arity_of (ConstructorFields.Tuple every)  = every.len!
arity_of (ConstructorFields.Record every) = every.len!

pub interface_hashes : &Path -> Vec (String, String)
interface_hashes at =
  | std.fs.read_to_string at is Ok raw =
    | voltaic_parser.parse_source (&crate.literate.voltaic_text at raw) is Ok parsed =
      names = crate.hash.published_names $ &parsed
      | crate.hash.hash_file at is Ok every = ((every.into_iter!.filter (one -> names.contains (&one.name))).map (one -> (one.hash, one.name))).collect!
      | _                                   = Vec.new!
    | _                                                                              = Vec.new!
  | _                                  = Vec.new!
```

`exported_macros` lists the `macro_rules!` of a block of Rust that a `#[macro_export]`
publishes: the attribute stands between the macro and the one before it.

```voltaic
pub(crate) exported_macros : &str -> Vec String
exported_macros code =
  found : Vec String = Vec.new!
  pieces : Vec (&str) = (code.split "macro_rules!").collect!
  index = 1
  loop
    | not (index < pieces.len!)                 =
      break
    | pieces[index - 1].contains "macro_export" =
      named = crate.macro_names.macro_rules_names $ &format "macro_rules!{(pieces[index])}"
      found.extend (named.into_iter!.take 1)
    index += 1
  found
```

A reader refuses an interface file of a newer major and reads one of a newer minor as far
as it can ([doc 143 §1.3](<../../../docs/143 - The Workspace and the Freeze.md#13-the-format-and-its-version>)).
`interface_paths` lists the interface files a program's analysis reads: its siblings' and
those of every crate it imports. `interface_refusals` is the `VLT0908` for each file of a
newer major, which stops the build, and `interface_warnings` the `VLT0909` for each file of
a newer minor, naming the kinds of line that were skipped, and for each voltaic 3 sidecar.
`shown_path` names a file from the working directory when it is under it.

```voltaic
pub interface_paths : &Program -> &Path -> Vec PathBuf
interface_paths program from =
  found : Vec PathBuf = Vec.new!
  | crate.resolve.vlt_above from is Some dir = crate.resolve.gather (&dir) $ &mut found
  own = crate.resolve.own_sidecar from
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Import decl and crate.resolve.import_crate (&decl.path) is Some named and named != "crate" = found.extend (crate.packages.crate_interfaces from $ &named)
  canonical : Vec PathBuf = ((found.into_iter!.map (p -> p.canonicalize!.unwrap_or p)).filter (p -> p != &own)).collect!
  canonical.sort!
  canonical.dedup!
  canonical

pub interface_refusals : &Program -> &Path -> Vec crate.annotate.Unresolved
interface_refusals program from =
  found = Vec.new!
  it = (interface_paths program from).into_iter!
  loop
    Some path = it.next! else break
    | std.fs.read_to_string (&path) is Ok text and voltaic_lattice.assess (&text) is voltaic_lattice.Assessment.NewerMajor version =
      shown = shown_path $ &path
      found.push (crate.annotate.Unresolved
        name: shown.clone!
        shown: format "`{shown}` is interface {version.shown!}, and this voltaic reads {voltaic_lattice.INTERFACE_MAJOR}.x"
        span: (0, 0)
        code: Code.InterfaceNewerMajor
        related: Vec.new!)
      ()
  found

pub interface_warnings : &Path -> &str -> Option (&Program) -> Vec Diagnostic
interface_warnings path source program =
  found = Vec.new!
  | program is Some tree =
    it = (interface_paths tree path).into_iter!
    loop
      Some read = it.next! else break
      | std.fs.read_to_string (&read) is Ok text =
        shown = shown_path $ &read
        message =
          | voltaic_lattice.assess (&text) is voltaic_lattice.Assessment.NewerMinor version kinds = Some $ format "`{shown}` was written by a newer voltaic (interface {version.shown!}, this reads {voltaic_lattice.INTERFACE_MAJOR}.{voltaic_lattice.INTERFACE_MINOR}); lines of kinds {(shown_kinds kinds.as_slice!)} were skipped"
          | voltaic_lattice.assess (&text) is voltaic_lattice.Assessment.Legacy                   = Some $ format "`{shown}` is a voltaic 3 sidecar"
          | _                                                                                     = None
        | message is Some said = found.push (Diagnostic
          code: DiagnosticCode.from Code.InterfaceNewerMinor
          severity: Severity.Warning
          message: said
          span: (0, 0)
          related: Vec.new!
          notes: Vec.new!
          help: Some "run `voltaic fmt` on its source to regenerate it, or build with the voltaic that wrote it".to_string!
          path: path.display!.to_string!
          source: source.to_string!)
    found
  | _                    = found

shown_path : &Path -> String
shown_path path =
  | std.env.current_dir! is Ok here =
    base = here.canonicalize!.unwrap_or here
    | path.strip_prefix (&base) is Ok short = short.display!.to_string!
    | _                                     = path.display!.to_string!
  | _                               = path.display!.to_string!

shown_kinds : &[String] -> String
shown_kinds kinds =
  | kinds.is_empty! = "none".to_string!
  | _               = ((kinds.iter!.map (k -> format "`{k}`")).collect! : Vec String).join ", "

test "only a macro a macro_export publishes is exported"
  code = "#[macro_export]\nmacro_rules! loud {{ () => {{}} }}\nmacro_rules! quiet {{ () => {{}} }}\n#[macro_export]\nmacro_rules! shout {{ () => {{}} }}\n"
  assert_eq (exported_macros code) (vec "loud".to_string! "shout".to_string!)
```
