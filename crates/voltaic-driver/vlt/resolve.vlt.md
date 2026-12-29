# What other files declare

A file is analysed alone, but it calls functions and uses types from its siblings and
from other crates of the workspace. Their signature sidecars are how it learns about
them. This module finds those sidecars and reads out of them the declarations Lattice
needs. [doc 98, The Signature Sidecar](<../../../docs/98 - 100 - The Signature Sidecar.md>) describes the sidecar and [doc 92, The Lattice Crate](<../../../docs/92 - 94 - The Lattice Crate.md>) how Lattice uses declarations.

`crate_of` gives the crate a path starts in, or `None` for the standard library and
for `crate`, `super` and `self`. `workspace_above` climbs from a file to the directory
that has both a `Cargo.toml` and a `crates` directory.

```voltaic
import std.path.Path

pub FOREIGN : &[&str] = &["std", "core", "alloc", "crate", "super", "self"]

pub crate_of : &str -> Option String
crate_of path =
  pair = (path.split_once "::").unwrap_or (path, "")
  head = pair.0
  | head.is_empty! or FOREIGN.contains (&head) = None
  | _                                          = Some $ head.replace "_" "-"

pub workspace_above : &Path -> Option PathBuf
workspace_above from = 'done
  here    = from.canonicalize!.unwrap_or_else (_ -> from.to_path_buf!)
  climbed = 0
  loop
    | not (climbed < 8) =
      break

    | (here.join "crates").is_dir! and (here.join "Cargo.toml").is_file! =
      break 'done Some here
    here = here.parent!? .to_path_buf!
    climbed += 1
  None
```

`sidecars_of` lists the sidecars under a workspace crate's `vlt/`, and `gather`
collects every sidecar under a directory.

```voltaic
pub sidecars_of : &Path -> &str -> Vec PathBuf
sidecars_of root named =
  found = Vec.new!
  dir   = ((root.join "crates").join named).join "vlt"
  gather (&dir) $ &mut found
  found.sort!
  found

pub publishes_sidecars : &Path -> &str -> bool
publishes_sidecars root named = not (sidecars_of root named).is_empty!

pub(crate) gather : &Path -> &mut Vec PathBuf -> ()
gather dir into =
  | std.fs.read_dir dir is Ok entries =
    it = entries.flatten!
    loop
      Some found = it.next! else break
      path = found.path!
      | path.is_dir!                      =
        gather (&path) into
        ()
      | crate.literate.is_sidecar $ &path = into.push path
    ()
  | _                                 = ()
```

A sibling may not have a sidecar yet, or may hold a function its sidecar leaves out.
`unpublished_fns` and `unpublished_members` read the sibling sources directly for the
names, arities and result shapes of what they declare. `unpublished_fns_in` reads only the
files of one module, so an import that names its module is not answered by a same-named
function of another sibling; `module_stem` is a file's module name.

```voltaic
pub unpublished_fns : &Path -> Vec (String, usize, u8)
unpublished_fns from = unpublished_fns_in from ""

pub unpublished_fns_in : &Path -> &str -> Vec (String, usize, u8)
unpublished_fns_in from unit =
  found : Vec (String, usize, u8) = Vec.new!
  | vlt_above from is Some dir =
    own = from.canonicalize!.unwrap_or_else (_ -> from.to_path_buf!)
    sources : Vec PathBuf = Vec.new!
    gather_sources (&dir) $ sources
    sources.sort!
    it = sources.into_iter!
    loop
      Some path = it.next! else break
      | path.canonicalize!.unwrap_or_else (_ -> path.clone!) == own or not unit.is_empty! and module_stem (&path) != unit = ()
      | (std.fs.read_to_string $ &path) is Ok raw                                                                         =
        text = crate.literate.voltaic_text (&path) raw
        | (voltaic_parser.parse_source $ &text) is Ok program =
          it1 = program.items.iter!
          loop
            Some item = it1.next! else break
            | item is Item.Fn f =
              | f.visibility == Visibility.Private or f.sig.params.iter!.any (p -> p.ty.is_none!) = ()
              | _                                                                                 =
                shape =
                  | f.sig.ret.as_ref!.is_some_and (r -> written_shape (&r.text) == 1) = 1
                  | f.sig.ret.as_ref!.is_some_and (r -> written_shape (&r.text) == 2) = 2
                  | _                                                                 = 0
                found.push (f.name.text.clone!, f.sig.params.len!, shape)
    found
  | _                          = found

pub(crate) module_stem : &Path -> String
module_stem path =
  name = (path.file_name!.and_then (n -> n.to_str!)).unwrap_or ""
  ((name.split '.').next!.unwrap_or "").to_string!

pub unpublished_members : &Path -> Vec (String, u8)
unpublished_members from =
  found : Vec (String, u8) = Vec.new!
  | vlt_above from is Some dir =
    own = from.canonicalize!.unwrap_or_else (_ -> from.to_path_buf!)
    sources : Vec PathBuf = Vec.new!
    gather_sources (&dir) $ sources
    sources.sort!
    it = sources.into_iter!
    loop
      Some path = it.next! else break
      | path.canonicalize!.unwrap_or_else (_ -> path.clone!) == own                                       = ()
      | (std.fs.read_to_string $ &path) is Ok text and (voltaic_parser.parse_source $ &text) is Ok parsed =
        mut placed = parsed
        _          = crate.attach.attach (&mut placed) (&[])
        declared   = voltaic_lattice.collect $ &placed
        it1 = declared.members.iter!
        loop
          Some m = it1.next! else break
          | m.kind != voltaic_lattice.MemberKind.Method = ()
          | _                                           =
            shape =
              | &m.ty is voltaic_lattice.Ty.Con { name, .. } and name == "Result" = 1
              | &m.ty is voltaic_lattice.Ty.Con { name, .. } and name == "Option" = 2
              | _                                                                 = 0
            found.push (format "{m.owner}::{m.name}", shape)
    found
  | _                          = found
```

`declared_elsewhere` adds to `known` the types an outcome's conflicts mention that are
declared as `data` in another directory of the crate, and the aliases declared there with
`type`, and answers whether it added any. An alias is taken only under its own name, so
an import that renames it adds nothing ([#624](https://github.com/Industrial/voltaic/issues/624)).

```voltaic
pub declared_elsewhere : &Program -> &Path -> &voltaic_lattice.Outcome -> &mut Declarations -> bool
declared_elsewhere program from outcome known =
  wanted : Vec String = Vec.new!
  found : Vec String  = Vec.new!
  | not outcome.failures.iter!.any (f -> f.mismatch.is_ground_conflict!) = false
  | _                                                                    =
    imports = crate.dependency.imported_paths program
    it0 = outcome.failures.iter!
    loop
      Some failure = it0.next! else break
      | failure.mismatch.is_ground_conflict! =
        written_path (&failure.mismatch.left) $ &mut imports
        written_path (&failure.mismatch.right) $ &mut imports
    it = outcome.failures.iter!
    loop
      Some failure = it.next! else break
      | not failure.mismatch.is_ground_conflict!                                                                                                        = ()
      | &failure.mismatch.left is voltaic_lattice.Ty.Con { name = left, .. } and &failure.mismatch.right is voltaic_lattice.Ty.Con { name = right, .. } =
        | not (known.types.contains left or imports.iter!.any (p -> &p.1 == left)) or not (known.types.contains right or imports.iter!.any (p -> &p.1 == right)) = ()
        | _                                                                                                                                                      =
          | not known.types.contains left and not wanted.contains left = wanted.push left.clone!

          | not known.types.contains right and not wanted.contains right = wanted.push right.clone!
    added = false
    it2 = imports.into_iter!
    loop
      Some pair = it2.next! else break
      | not wanted.contains (&pair.1) or found.contains (&pair.1) = ()
      | declaring_dir (&pair.0) from is Some dir                  =
        last = (pair.0.rsplit "::").next!.unwrap_or (&pair.0)
        found.push pair.1.clone!
        | declared_in (&dir) last is Some aliases =
          | aliases.is_empty!      =
            known.types.push pair.1.clone!
            added = true
          | last == pair.1.as_str! =
            known.aliases.extend aliases
            added = true
    added

written_path : &voltaic_lattice.Ty -> &mut Vec (String, String) -> ()
written_path side into =
  | side is voltaic_lattice.Ty.Con { name, .. } and name.contains "::" and not into.iter!.any (p -> &p.1 == name) =
    head = (name.split "::").next!.unwrap_or ""
    | head == "crate" or not FOREIGN.contains (&head) = into.push (name.clone!, name.clone!)

pub(crate) declaring_dir : &str -> &Path -> Option PathBuf
declaring_dir path from =
  head = (path.split "::").next!.unwrap_or ""
  | head == "crate" or head == "super" or head == "self" = ~vlt_above from
  | _                                                    =
    root = workspace_above from
    dir  = ((root.join "crates").join (head.replace "_" "-")).join "vlt"
    | dir.is_dir! = Some dir
    | _           = None
```

`declared_in` answers how the sources in a directory declare a name: no aliases for a
`data` type, the aliases of that name when one declares it with `type`, and nothing when
none declares it. An alias wins over a `data` of the same name, since reading it as one
type is what keeps a valid program from a false conflict.

```voltaic
declared_in : &Path -> &str -> Option (Vec voltaic_lattice.Alias)
declared_in dir name = 'done
  mut sources : Vec PathBuf = Vec.new!
  gather_all dir $ sources
  declared    = false
  mut aliases = Vec.new!
  it = sources.into_iter!
  loop
    Some path = it.next! else break
    | (std.fs.read_to_string $ &path) is Ok raw =
      | not raw.contains name = ()
      | _                     =
        text = crate.literate.voltaic_text (&path) raw
        Ok program = voltaic_parser.parse_source $ &text else break 'done None
        it1 = program.items.iter!
        loop
          Some item = it1.next! else break
          | item is Item.Type a and a.name.text == name = aliases.extend ((voltaic_lattice.collect $ &program).aliases.into_iter!.filter (held -> held.name == name))

          | item is Item.Data d and d.name.text == name =
            declared = true
  | not aliases.is_empty! = Some aliases
  | declared              = Some Vec.new!
  | _                     = None
```

Directory walks, and `written_shape`, which reads the shape off a written return type.

```voltaic
gather_all : &Path -> &mut Vec PathBuf -> ()
gather_all dir into =
  | std.fs.read_dir dir is Ok entries =
    it = entries.flatten!
    loop
      Some found = it.next! else break
      path = found.path!
      | path.is_dir!                      =
        gather_all (&path) into
        ()
      | crate.literate.is_voltaic $ &path = into.push path
    ()
  | _                                 = ()

written_shape : &str -> u8
written_shape text =
  first = (text.trim!.split ' ').next!.unwrap_or ""
  head  = (first.split '<').next!.unwrap_or ""
  | head == "Result" = 1
  | head == "Option" = 2
  | _                = 0

gather_sources : &Path -> &mut Vec PathBuf -> ()
gather_sources dir into =
  | std.fs.read_dir dir is Ok entries =
    it = entries.flatten!
    loop
      Some found = it.next! else break
      path = found.path!
      | path.is_dir! =
        gather_sources (&path) into
        ()
      | _            =
        shown   = path.to_string_lossy!.to_string!
        sidecar = PathBuf.from $ format "{shown}.sig"
        | crate.literate.is_voltaic (&path) and not sidecar.is_file! = into.push path
    ()
  | _                                 = ()
```

`upstream_sidecars` lists every sidecar a file's analysis reads, which makes them
inputs to its cache key: the siblings', every workspace crate's, and those of every
locked package that ships interface files ([`packages`](packages.vlt.md)).

```voltaic
pub upstream_sidecars : &Path -> Vec PathBuf
upstream_sidecars from =
  found = Vec.new!
  | vlt_above from is Some dir = gather (&dir) $ &mut found
  own = own_sidecar from
  | workspace_above from is Some root and (std.fs.read_dir $ root.join "crates") is Ok entries =
    it = entries.flatten!
    loop
      Some dirent = it.next! else break
      found.extend (sidecars_of (&root) $ dirent.file_name!.to_string_lossy!.as_ref!)
  it1 = (crate.packages.package_dirs from).into_iter!
  loop
    Some row = it1.next! else break
    gather (&row.2.join "vlt") $ &mut found
  canonical : Vec PathBuf = ((found.into_iter!.map (p -> p.canonicalize!.unwrap_or p)).filter (p -> p != &own)).collect!
  canonical.sort!
  canonical.dedup!
  canonical
```

`upstream` builds the declarations. For each crate the program imports from, and for
its own crate, it reads the interface files, a workspace crate's or a dependency's from
its package directory ([`packages`](packages.vlt.md)), and records the members with their owners, the
types, and which published names are fallible and in which shape. The file's own
sidecar is skipped. From another crate, a function's bare name is taken only when the file
imports that name from it, or imports the crate's names whole with `*`: a sidecar lists the
crate's private functions too, and a private helper's name must not decide whether a
same-named function in this crate is fallible
([#685](https://github.com/Industrial/voltaic/issues/685)). `reached_names` gives the names
a file imports from a crate, `None` when it takes them all.

```voltaic
pub upstream : &Program -> &Path -> Declarations
upstream program from =
  mut known = Declarations.empty!
  | workspace_above from is None and crate.dependency.lock_root from is None = known
  | _                                                                        =
    crates : Vec String = Vec.new!
    it = program.items.iter!
    loop
      Some item = it.next! else break
      | item is Item.Import decl and (import_crate $ decl.path.as_str!) is Some named and not crates.contains (&named) = crates.push named
    | not crates.contains (&"crate".to_string!) = crates.push $ "crate".to_string!
    it0 = crates.into_iter!
    loop
      Some named = it0.next! else break
      mut paths : Vec PathBuf = Vec.new!
      | named == "crate" =
        | vlt_above from is Some dir = gather (&dir) $ &mut paths
        own = own_sidecar from
        paths.retain (p -> p != &own)
        paths.sort!
      | _                =
        paths = crate.packages.crate_interfaces from $ named.as_str!
      it1 = paths.into_iter!
      loop
        Some path = it1.next! else break
        | (std.fs.read_to_string $ &path) is Ok text =
          mut published = voltaic_lattice.read_sidecar $ &text
          shapes        = shapes_by_name $ &published
          | named == "crate" =
            it4 = published.members.iter!
            loop
              Some m = it4.next! else break
              | m.is_field = ()
              | _          =
                shape = (shape_named shapes.as_slice! $ m.name.as_str!).unwrap_or 0
                known.fallible.push (format "{m.owner}::{m.name}", shape)
            published.members.clear!
          it2 = published.members.iter!
          loop
            Some m = it2.next! else break
            kind =
              | m.is_field = MemberKind.Field
              | _          = MemberKind.Method
            ty =
              | m.is_field                                            = voltaic_lattice.Ty.Nil
              | shape_named shapes.as_slice! m.name.as_str! == Some 1 = voltaic_lattice.Ty.named "Result"
              | shape_named shapes.as_slice! m.name.as_str! == Some 2 = voltaic_lattice.Ty.named "Option"
              | _                                                     = voltaic_lattice.Ty.Nil
            known.members.push (voltaic_lattice.Member owner: m.owner.clone! name: m.name.clone! ty: ty kind: kind)
            | not known.types.as_slice!.contains (&m.owner.clone!) = known.types.push m.owner.clone!
          reached = reached_names program named.as_str!
          it3 = published.published.iter!
          loop
            Some p = it3.next! else break
            | not reaches (&reached) p.name.as_str!                = ()
            | (fallible_shape $ p.judgement.as_str!) is Some shape = known.fallible.push (p.name.clone!, shape)
    known.fallible.extend (qualified_in from)
    it5 = (unpublished_fns from).into_iter!
    loop
      Some entry = it5.next! else break
      | entry.2 != 0 = known.fallible.push (entry.0, entry.2)
    known.fallible.extend (unpublished_members from)
    mut own : Vec String = Vec.new!
    defined_fns (&program.items) $ own
    known.fallible.retain (k -> k.0.contains "::" or not own.contains (&k.0))
    known
```

Reading shapes out of a sidecar's judgements.

```voltaic
defined_fns : &[Item] -> &mut Vec String -> ()
defined_fns items into =
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn decl     = into.push decl.name.text.clone!
    | item is Item.Module decl =
      | &decl.items is Some inner = defined_fns inner into
    | _                        = ()

shapes_by_name : &voltaic_lattice.Sidecar -> Vec (String, u8)
shapes_by_name published =
  found : Vec (String, u8) = Vec.new!
  it = published.published.iter!
  loop
    Some p = it.next! else break
    shape = (returned_shape $ p.judgement.as_str!).unwrap_or 0
    | found.iter!.position (f -> f.0 == p.name) is Some at =
      | found[at].1 != shape =
        found[at].1 = 3
    | _                                                    = found.push (p.name.clone!, shape)
  found

returned_shape : &str -> Option u8
returned_shape judgement =
  judged = voltaic_lattice.Judgement.read judgement
  text   = ((judged.ty.rsplit " -> ").next!.unwrap_or "").trim!
  | text.starts_with "Result<" = Some 1
  | text.starts_with "Option<" = Some 2
  | _                          = None

shape_named : &[(String, u8)] -> &str -> Option u8
shape_named shapes name =
  | shapes.iter!.find (f -> f.0 == name) is Some held and (held.1 == 1 or held.1 == 2) = Some held.1
  | _                                                                                  = None
```

`qualified_in` lists the fallible functions of the crate under their qualified names.
`fallible_shape` reads a published judgement with `Judgement::read`, which splits off the
row at the top level, so the `Result` or `! e` of a callback parameter is not taken for the
function's own: a function that takes a fallible callback and handles its error is not
fallible ([#680](https://github.com/Industrial/voltaic/issues/680)).

```voltaic
pub qualified_in : &Path -> Vec (String, u8)
qualified_in from =
  found : Vec (String, u8) = Vec.new!
  | workspace_above from is Some root =
    own = own_sidecar from
    | vlt_above from is Some dir =
      paths : Vec PathBuf = Vec.new!
      gather (&dir) $ &mut paths
      paths.retain (p -> p != &own)
      paths.sort!
      it = paths.into_iter!
      loop
        Some path = it.next! else break
        qualify found (&path) "crate"

    | (std.fs.read_dir $ root.join "crates") is Ok entries =
      it1 = entries.flatten!
      loop
        Some dirent = it1.next! else break
        named = dirent.file_name!.to_string_lossy!.to_string!
        head  = named.replace "-" "_"
        it2 = (sidecars_of (&root) $ named.as_str!).into_iter!
        loop
          Some path = it2.next! else break
          qualify found (&path) $ head.as_str!
        sources = ((root.join "crates").join named.as_str!).join "vlt"
        found.extend (crate.unpublished.fallible_in (&sources) $ head.as_str!)
      found
    | _                                                    = found
  | _                                 = found

qualify : &mut Vec (String, u8) -> &Path -> &str -> ()
qualify found path head =
  | std.fs.read_to_string path is Ok text =
    published = voltaic_lattice.read_sidecar $ &text
    stem      = crate.literate.sidecar_stem $ path.file_name!.map_or "" (n -> n.to_str!.unwrap_or "")
    it = published.published.iter!
    loop
      Some p = it.next! else break
      | (fallible_shape $ p.judgement.as_str!) is Some shape =
        | p.name.contains "::" = ()
        | _                    =
          found.push (format "@{head}::{p.name}", shape)
          | head == "crate" = found.push (format "@crate::{stem}::{p.name}", shape)
    ()
  | _                                     = ()

fallible_shape : &str -> Option u8
fallible_shape judgement =
  judged = voltaic_lattice.Judgement.read judgement
  text   = ((judged.ty.rsplit " -> ").next!.unwrap_or "").trim!
  | text.starts_with "Result<"                                           = Some 1
  | text.starts_with "Option<"                                           = Some 2
  | judged.row.iter!.any (e -> e.split_whitespace!.next! == Some "fail") = Some 1
  | judged.row.iter!.any (e -> e.split_whitespace!.next! == Some "none") = Some 2
  | _                                                                    = None
```

`upstream_requirements` reads the class requirements published by the files a program
imports from, and `upstream_ensures` the `ensures` clauses.

```voltaic
pub upstream_requirements : &Program -> &Path -> Vec Requirement
upstream_requirements program from =
  found = Vec.new!
  it = (requirement_sidecars program from).into_iter!
  loop
    Some path = it.next! else break
    | (std.fs.read_to_string $ &path) is Ok text =
      published = voltaic_lattice.read_sidecar $ &text
      it1 = published.requirements.iter!
      loop
        Some r = it1.next! else break
        head = r.signature.as_deref!.and_then (written -> head_of (&r.class_name) (&r.name) written)
        found.push (Requirement class_name: r.class_name.clone! name: r.name.clone! head: head defaulted: true)
  found

pub upstream_ensures : &Program -> &Path -> Vec voltaic_lattice.Ensured
upstream_ensures program from =
  found : Vec voltaic_lattice.Ensured = Vec.new!
  twice : Vec String = Vec.new!
  it = (requirement_sidecars program from).into_iter!
  loop
    Some path = it.next! else break
    | (std.fs.read_to_string $ &path) is Ok text =
      it1 = (voltaic_lattice.ensured_published $ &voltaic_lattice.read_sidecar (&text)).into_iter!
      loop
        Some one = it1.next! else break
        | found.iter!.any (e -> e.function == one.function) =
          twice.push one.function.clone!
          ()
        | _                                                 = found.push one
  imported = imported_names program
  found.retain (e -> not twice.contains (&e.function) and imported.contains (&e.function))
  found

imported_names : &Program -> Vec String
imported_names program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Import decl =
      | decl.alias.is_some! = ()
      | _                   =
        tail   = (decl.path.rsplit_once "::").map_or decl.path.as_str! (pair -> pair.1)
        listed = (tail.trim_start_matches '{').trim_end_matches '}'
        it1 = listed.split ','
        loop
          Some name = it1.next! else break
          found.push (name.trim!.to_string!)
  found

head_of : &str -> &str -> &str -> Option voltaic_ast.SignatureHead
head_of class_name name written = 'done
  source = format "class {class_name}\n  {name} : {written}\n"
  | (voltaic_parser.parse_source_accepting_self $ &source) is Ok program =
    it = program.items.iter!
    loop
      Some item = it.next! else break
      | item is Item.Class c =
        it1 = (Requirement.of_class c).into_iter!
        loop
          Some r = it1.next! else break
          | r.name == name =
            break 'done r.head
    None
  | _                                                                    = None

requirement_sidecars : &Program -> &Path -> Vec PathBuf
requirement_sidecars program from =
  found = Vec.new!
  seen : Vec String = Vec.new!
  own = own_sidecar from
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Import decl =
      head = (decl.path.split_once "::").map_or decl.path.as_str! (pair -> pair.0)
      | head == "crate"                              =
        | seen.as_slice!.contains (&head.to_string!) = ()
        | _                                          =
          seen.push head.to_string!
          | vlt_above from is Some dir = gather (&dir) $ &mut found
      | (crate_of $ decl.path.as_str!) is Some named =
        | seen.as_slice!.contains (&named) = ()
        | _                                =
          seen.push named.clone!
          found.extend (crate.packages.crate_interfaces from $ named.as_str!)
  found.retain (p -> p != &own)
  found.sort!
  found
```

Where things are: a file's own sidecar, the sidecar of the module an import path names
(`home_sidecar`, a sibling's for `crate::`, a workspace crate's or a dependency's
otherwise), the `vlt/` directory above a file, and the crate an import path names.

```voltaic
pub(crate) own_sidecar : &Path -> PathBuf
own_sidecar from =
  mut shown = (from.canonicalize!.unwrap_or_else (_ -> from.to_path_buf!)).into_os_string!
  shown.push ".sig"
  PathBuf.from shown

pub(crate) home_sidecar : &Path -> &str -> Option PathBuf
home_sidecar from named =
  split = (named.split_once "::")?
  mut file =
    | split.0 == "crate" = vlt_above from
    | _                  = crate.packages.crate_vlt_dir from (&(crate_of named)?)
  it = split.1.split "::"
  loop
    Some segment = it.next! else break
    file = file.join segment
  plain = file.with_extension "vlt.sig"
  | plain.is_file! = Some plain
  | _              = Some $ file.with_extension "vlt.md.sig"

pub(crate) vlt_above : &Path -> Option PathBuf
vlt_above from = 'done
  here    = from.canonicalize!.unwrap_or_else (_ -> from.to_path_buf!)
  climbed = 0
  loop
    | not (climbed < 8) =
      break
    here = here.parent!? .to_path_buf!
    | here.file_name!.is_some_and (n -> n == "vlt") or cargo_src (&here) =
      break 'done Some here
    climbed += 1
  None

cargo_src : &Path -> bool
cargo_src dir = dir.file_name!.is_some_and (n -> n == "src") and dir.parent!.is_some_and (above -> (above.join "Cargo.toml").is_file!)

test "an import names a candidate crate unless its head is one of Rust's own roots"
  assert_eq (crate_of "voltaic_ast::TypeExpr") (Some $ "voltaic-ast".to_string!)
  assert_eq (crate_of "voltaic_lattice::Ty") (Some $ "voltaic-lattice".to_string!)
  assert_eq (crate_of "anything_else::Thing") (Some $ "anything-else".to_string!)
  it = FOREIGN.into_iter!
  loop
    Some root = it.next! else break
    assert_eq (crate_of $ &format "{root}::Thing") None

test "the workspace is found by climbing to the directory holding crates/"
  here = std.env.current_dir!.expect "a test runs somewhere"
  assert $ (workspace_above $ &here).is_some!

test "a relative path that does not exist cannot climb, and says so"
  assert_eq (workspace_above $ Path.new "no/such/place") None

test "a path outside any workspace finds none rather than climbing forever"
  assert_eq (workspace_above $ Path.new "/") None

test "a program with no crate-qualified import resolves nothing"
  source  = "import std::path::Path\n\nf : u64 -> u64\nf n = n\n"
  program = (voltaic_parser.parse_source source).expect "should parse"
  known   = upstream (&program) $ Path.new "crates/voltaic-driver/vlt/resolve.vlt"
  assert $ known.is_empty!

test "a fallible callback parameter does not make its caller fallible"
  judged = "&Path -> (fn(&Path, &str) -> Result<String, String> ! e) -> Outcome ! mut a + e @ path shared"
  assert_eq (fallible_shape judged) None
  assert_eq (returned_shape judged) None
  assert_eq (fallible_shape "&str -> Result<u8, String> ! fail String") (Some 1)
  assert_eq (fallible_shape "&str -> u8 ! fail String + io") (Some 1)
  assert_eq (fallible_shape "&[u8] -> Option<u8>") (Some 2)

pub(crate) import_crate : &str -> Option String
import_crate path =
  head = (path.split_once "::").map_or path (pair -> pair.0)
  | head == "crate" = Some $ "crate".to_string!
  | _               = ~crate_of path

reached_names : &Program -> &str -> Option (Vec String)
reached_names program named = 'done
  | named == "crate" = None
  | _                =
    names : Vec String = Vec.new!
    it = program.items.iter!
    loop
      Some item = it.next! else break
      | item is Item.Import decl and import_crate decl.path.as_str! == Some named.to_string! and decl.path.trim!.ends_with '*' =
        break 'done None
    it1 = (crate.dependency.imported_paths program).into_iter!
    loop
      Some pair = it1.next! else break
      | import_crate pair.0.as_str! == Some named.to_string! = names.push ((pair.0.rsplit "::").next!.unwrap_or "").to_string!
    Some names

reaches : &Option (Vec String) -> &str -> bool
reaches (Some names) name = names.iter!.any (n -> n == name)
reaches _ _ = true
```
