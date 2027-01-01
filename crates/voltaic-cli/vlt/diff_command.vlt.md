# `voltaic diff --semantic`

`voltaic diff --semantic <base>` tells a reviewer which part of a change provably alters
nothing. For each definition in the Voltaic files that differ between the git revision
`<base>` and the work tree, both sides are hashed with this compiler, and the definition is
`unchanged` (its text changed and its hash did not), `renamed`, `changed`, `added`,
`removed`, or `api` when a published fact moved, with the bump the
[rule table](semver_rules.vlt.md) gives it
([doc 143 §4.3](<../../../docs/143 - The Workspace and the Freeze.md#43-voltaic-diff---semantic-base>)).

```voltaic
import serde_json.{Map, Value}
import voltaic_driver.DefinitionHash

import crate.base_tree.{checkout_base, git, repository_root}
import crate.diagnostics_json.{answer, put, show}
import crate.interface.{Interface, read_interface}
import crate.run.usage
import crate.semver_rules.{Bump, Finding, bump_word, compare_interfaces}
```

`PROVES` is the header the output opens with: what equal hashes do and do not say.

```voltaic
pub(crate) PROVES : &str = "equal hashes mean the same normalised tree reaching the same definitions of the crate, so the program does the same thing under the same compiler and dependencies; they do not mean rustc gives the same verdict (a renamed local can trip a lint), and say nothing about a `rust` block beyond its bytes"
```

A `Row` is one definition's classification: the file, the name, the row, the hash on each
side, the name it had before when it was renamed, and the bump of an `api` row.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Row
  pub(crate) file   String
  pub(crate) name   String
  pub(crate) row    &'static str
  pub(crate) before String
  pub(crate) after  String
  pub(crate) from   (Option String)
  pub(crate) bump   (Option (Bump, &'static str))
```

`diff_command` reads `--semantic`, the base revision, any paths that narrow the files, and
`--json`. The base's copy of every directory holding a changed file is written beside the
work tree, so a definition is hashed with the siblings it reaches on both sides.

```voltaic
pub(crate) diff_command : &[String] -> Result () String
diff_command args =
  semantic = args.iter!.any (a -> a == "--semantic")
  json = args.iter!.any (a -> a == "--json")
  words : Vec String = (args.iter!.filter (a -> not a.starts_with '-')).cloned!.collect!
  | args.iter!.find (a -> a.starts_with '-' and a.as_str! != "--semantic" and a.as_str! != "--json") is Some arg =
    help = usage!
    Err $ format "error: unknown flag `{arg}`\n\n{help}"
  | not semantic                                                                                                 = Err $ "error: `voltaic diff` compares by meaning only: pass `--semantic <base>`; a textual diff is git's".to_string!
  | words.is_empty!                                                                                              = Err $ "error: `diff --semantic` needs the base revision to compare with".to_string!
  | _                                                                                                            =
    base = words.remove 0
    here = std.env.current_dir!.map_err (e -> format "error: cannot read the current directory: {e}")
    root = repository_root $ &here
    wanted = narrowing (&root) (&here) $ words.as_slice!
    files = changed_files (&root) (&base) $ wanted.as_slice!
    dirs : Vec String = Vec.new!
    each = files.iter!
    loop
      Some file = each.next! else break
      dir = (Path.new file).parent!.map_or String.new! (p -> p.display!.to_string!)
      | not dirs.contains (&dir) = dirs.push dir
    scratch        = checkout_base (&root) "diff" (&base) $ dirs.as_slice!
    rows : Vec Row = Vec.new!
    it1 = files.iter!
    loop
      Some file = it1.next! else break
      found = classified file (&scratch.join file) $ &root.join file
      rows.extend found
    | json =
      show $ &document rows.as_slice!
      Ok ()
    | _    =
      printed $ rows.as_slice!
      Ok ()
```

`narrowing` turns the paths given, relative to the current directory, into paths relative
to the repository, and `changed_files` lists the Voltaic sources under them that differ from
the base or are new and untracked, sorted.

```voltaic
narrowing : &Path -> &Path -> &[String] -> Result (Vec String) String
narrowing root here named = (named.iter!.map (one -> inside_repository root here one)).collect!

inside_repository : &Path -> &Path -> &String -> Result String String
inside_repository root here one =
  full = (here.join one).canonicalize!.unwrap_or_else (_ -> here.join one)
  | full.strip_prefix root is Ok inside = Ok $ inside.display!.to_string!
  | _                                   = Err $ format "error: {one} is outside the repository"

changed_files : &Path -> &str -> &[String] -> Result (Vec String) String
changed_files root base wanted =
  differ           = git root $ &["diff", "--name-only", base, "--"]
  fresh            = git root $ &["ls-files", "--others", "--exclude-standard"]
  out : Vec String = Vec.new!
  it = differ.lines!.chain fresh.lines!
  loop
    Some line = it.next! else break
    wanted_here = wanted.is_empty! or wanted.iter!.any (w -> w.is_empty! or line == w.as_str! or line.starts_with (&format "{w}/"))
    | voltaic_driver.is_voltaic (Path.new line) and wanted_here and not out.iter!.any (o -> o == line) = out.push line.to_string!
  out.sort!
  Ok out
```

`classified` compares one file's two sides. `side` reads what a side holds: each
definition's hash, its text as written, its normalised text and the file's interface, all
empty for a side the file is missing from.

```voltaic
data Side
  hashes     (Vec DefinitionHash)
  texts      (Vec (String, String))
  normalised (Vec (String, String))
  interface  Interface

side : &Path -> Result Side String
side path =
  | not path.exists! = Ok (Side hashes: Vec.new! texts: Vec.new! normalised: Vec.new! interface: Interface.default!)
  | _                =
    shown      = path.display!.to_string!
    raw        = (std.fs.read_to_string path).map_err (e -> format "error: cannot read {shown}: {e}")
    text       = voltaic_driver.voltaic_text path raw
    hashes     = (voltaic_driver.hash_file path).map_err (e -> format "error: {e}")
    spans      = (voltaic_driver.definition_spans $ &text).map_err (e -> format "error: {shown} does not parse: {e}")
    texts      = (spans.iter!.map (s -> (s.0.clone!, slice_of (&text) s.1))).collect!
    forms      = (voltaic_driver.normalise_at path $ &text).map_err (e -> format "error: {shown} does not parse: {e}")
    normalised = (forms.into_iter!.map (n -> (n.name, n.text))).collect!
    sidecar    = crate.sig_command.built $ &path.to_path_buf!
    interface  = read_interface $ &voltaic_driver.sidecar_text (voltaic_lattice.render_sidecar $ &sidecar) path
    Ok (Side hashes: hashes texts: texts normalised: normalised interface: interface)

classified : &str -> &Path -> &Path -> Result (Vec Row) String
classified file old_path new_path =
  was = side old_path
  now = side new_path
  findings = compare_interfaces file (&was.interface) $ &now.interface
  rows = Vec.new!
  removed : Vec (&DefinitionHash) = Vec.new!
  it = was.hashes.iter!
  loop
    Some one = it.next! else break
    | now.hashes.iter!.find (h -> h.name == one.name) is Some held =
      | held.hash != one.hash                                                = rows.push (row file (&one.name) "changed" (&one.hash) $ &held.hash)
      | text_of (&was.texts) (&one.name) != text_of (&now.texts) (&one.name) = rows.push (row file (&one.name) "unchanged" (&one.hash) $ &held.hash)
    | _                                                            = removed.push one
  added : Vec (&DefinitionHash) = (now.hashes.iter!.filter (h -> not was.hashes.iter!.any (w -> w.name == h.name))).collect!
  gone = removed.into_iter!
  loop
    Some old = gone.next! else break
    partner = added.iter!.position (new -> same_under (&was.normalised) (&now.normalised) (&old.name) $ &new.name)
    | partner is Some at =
      new         = added.remove at
      mut renamed = row file (&new.name) "renamed" (&old.hash) $ &new.hash
      renamed.from = Some $ old.name.clone!
      rows.push renamed
    | _                  = rows.push (row file (&old.name) "removed" (&old.hash) "")
  fresh = added.into_iter!
  loop
    Some new = fresh.next! else break
    rows.push (row file (&new.name) "added" "" $ &new.hash)
  Ok $ with_api file rows $ findings.as_slice!

row : &str -> &str -> &'static str -> &str -> &str -> Row
row file name kind before after = Row
  file: file.to_string!
  name: name.to_string!
  row: kind
  before: before.to_string!
  after: after.to_string!
  from: None
  bump: None

slice_of : &str -> voltaic_ast.Span -> String
slice_of text span =
  piece = (text.get (span.0..span.1)).unwrap_or ""
  piece.to_string!

text_of : &[(String, String)] -> &str -> String
text_of texts name = (texts.iter!.find (t -> t.0 == name)).map_or String.new! (t -> t.1.clone!)
```

`same_under` is true when two definitions' normalised trees are equal once the new name is
written as the old, which is what makes a removed and an added definition one renamed one.

```voltaic
same_under : &[(String, String)] -> &[(String, String)] -> &str -> &str -> bool
same_under was now old new =
  | was.iter!.find (n -> n.0 == old) is Some before =
    | now.iter!.find (n -> n.0 == new) is Some after = after.1.replace (&format "\"{new}\"") (&format "\"{old}\"") == before.1
    | _                                              = false
  | _                                               = false
```

`with_api` turns a row into an `api` row when a finding of the rule table names its
definition with a bump, and adds a row for each finding about a fact that is not a
definition of its own, such as a member. A moved hash is not an `api` finding here: the
interface file carries the hashes ([`docs/INTERFACE.md`](<../../../docs/INTERFACE.md>)),
and the rows above already sort a definition by its hash into `unchanged`, `changed` or
`renamed`.

```voltaic
with_api : &str -> Vec Row -> &[Finding] -> Vec Row
with_api file rows findings =
  out = rows
  it = findings.iter!
  loop
    Some found = it.next! else break
    | found.bump == Bump.Nothing or found.rule == "hash moved"                                          = ()
    | out.iter!.position (r -> r.name == found.name or r.from.as_ref! == Some (&found.name)) is Some at =
      | out[at].bump.is_none_or (b -> b.0 < found.bump) =
        out[at].bump = Some (found.bump, found.rule)
        | out[at].from.is_none! =
          out[at].row = "api"
      ()
    | _                                                                                                 =
      mut extra = row file (&found.name) "api" (&found.was) $ &found.now
      extra.bump = Some (found.bump, found.rule)
      out.push extra
      ()
  out
```

`printed` writes the header, then one line per row; `document` is the shared JSON document
with `proves` and `definitions`.

```voltaic
printed : &[Row] -> ()
printed rows =
  print "voltaic diff --semantic: {PROVES}"
  | rows.is_empty! = print "no definition differs"
  it = rows.iter!
  loop
    Some one = it.next! else break
    | &one.from is Some old and one.bump.is_none! = print "{one.row | <9}  {one.file}: {old} -> {one.name}"
    | &one.from is Some old and one.bump.is_some! = print "{one.row | <9}  {one.file}: {old} -> {one.name} ({(bump_word (one.bump.map_or (Bump.Nothing) (p -> p.0)))})"
    | &one.bump is Some pair                      = print "{one.row | <9}  {one.file}: {one.name} ({(bump_word pair.0)}: {pair.1})"
    | _                                           = print "{one.row | <9}  {one.file}: {one.name}"

document : &[Row] -> Value
document rows =
  every : Vec Value = (rows.iter!.map row_json).collect!
  answer Vec.new! $ vec ("proves", Value.String $ PROVES.to_string!) ("definitions", Value.Array every)

row_json : &Row -> Value
row_json one =
  entry = Map.new!
  put (&mut entry) "file" $ Value.String $ one.file.clone!
  put (&mut entry) "name" $ Value.String $ one.name.clone!
  put (&mut entry) "row" $ Value.String $ one.row.to_string!
  put (&mut entry) "before" $ Value.String $ one.before.clone!
  put (&mut entry) "after" $ Value.String $ one.after.clone!
  | &one.from is Some old = put (&mut entry) "from" $ Value.String $ old.clone!

  | &one.bump is Some pair =
    put (&mut entry) "bump" $ Value.String $ (bump_word pair.0).to_string!
    put (&mut entry) "rule" $ Value.String $ pair.1.to_string!
  | _                      = put (&mut entry) "bump" Value.Null
  Value.Object entry
```
