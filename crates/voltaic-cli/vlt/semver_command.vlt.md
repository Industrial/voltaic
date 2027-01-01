# `voltaic semver`

`voltaic semver` compares two versions of a crate's published facts and names the
smallest version bump allowed, by the [rule table](semver_rules.vlt.md) of
[doc 143 §2](<../../../docs/143 - The Workspace and the Freeze.md#2-531--enforced-semantic-versioning>).
It takes two directories of interface files, or `--base <revision>` and a directory of
sources, whose two sides it regenerates with this compiler. `--check <bump>` fails when
the declared bump is smaller than the verdict, and `--json` answers the shared document.

```voltaic
import serde_json.{Map, Value}

import crate.base_tree.{checkout_base, repository_root, sources_under}
import crate.diagnostics_json.{answer, put, show}
import crate.interface.{Interface, read_interface}
import crate.run.usage
import crate.semver_rules.{Bump, Finding, bump_of, bump_word, compare_interfaces, compare_sets, verdict}
```

`SemverArgs` is the parsed command line: the two directories, or the revision and the one
directory, the declared bump and `--json`. `semver_flag` reads one argument, answering the
flag still waiting for its value.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data SemverArgs
  pub(crate) inputs   (Vec PathBuf)
  pub(crate) base     (Option String)
  pub(crate) declared (Option Bump)
  pub(crate) json     bool

pub(crate) parse_semver_args : &[String] -> Result SemverArgs String
parse_semver_args args =
  parsed = SemverArgs inputs: Vec.new! base: None declared: None json: false
  read   = ~(args.iter!.try_fold None (wants arg -> semver_flag (&mut parsed) wants arg))
  | read is Err message = Err message
  | read is Ok pending  =
    wanted =
      | parsed.base.is_some! = 1
      | _                    = 2
    | pending.as_deref! == Some "--base"                    = Err $ "error: `--base` needs a git revision".to_string!
    | pending.as_deref! == Some "--check"                   = Err $ "error: `--check` needs the declared bump: major, minor, patch or none".to_string!
    | parsed.inputs.len! != wanted and parsed.base.is_some! = Err $ "error: `semver --base <revision>` takes one directory of sources".to_string!
    | parsed.inputs.len! != wanted                          = Err $ "error: semver compares two directories of interface files, the old then the new".to_string!
    | _                                                     = Ok parsed

semver_flag : &mut SemverArgs -> Option String -> &str -> Result (Option String) String
semver_flag parsed wants arg =
  waiting = wants.as_deref!
  | waiting == Some "--base"            =
    parsed.base = Some $ arg.to_string!
    Ok None
  | waiting == Some "--check"           =
    | bump_of arg is Some bump =
      parsed.declared = Some bump
      Ok None
    | _                        = Err $ format "error: `{arg}` is not a bump; declare major, minor, patch or none"
  | arg == "--json"                     =
    parsed.json = true
    Ok None
  | arg == "--base" or arg == "--check" = Ok $ Some $ arg.to_string!
  | arg.starts_with '-'                 =
    help = usage!
    Err $ format "error: unknown flag `{arg}`\n\n{help}"
  | _                                   =
    parsed.inputs.push (PathBuf.from arg)
    Ok None

test "semver takes two directories"
  args   = vec "old".to_string! "new".to_string! "--check".to_string! "minor".to_string!
  parsed = (parse_semver_args $ args.as_slice!).expect "should parse"
  assert_eq parsed.inputs.len! 2
  assert_eq parsed.declared (Some Bump.Minor)

test "a base takes one directory"
  args   = vec "--base".to_string! "v1".to_string! "crate".to_string!
  parsed = (parse_semver_args $ args.as_slice!).expect "should parse"
  assert_eq parsed.base (Some $ "v1".to_string!)
  assert $ (parse_semver_args $ &["one".to_string!]).is_err!

test "an unknown bump is refused"
  args = vec "a".to_string! "b".to_string! "--check".to_string! "huge".to_string!
  assert (parse_semver_args $ args.as_slice!).is_err!
```

`semver_command` reads both sides, applies the table and reports. Without `--check` the
verdict is the answer and the command succeeds; with it, a declared bump smaller than the
verdict fails, and one at least as large passes, since a bigger bump than needed is never
refused.

```voltaic
pub(crate) semver_command : &[String] -> Result () String
semver_command args =
  parsed = parse_semver_args args
  sides =
    | &parsed.base is Some revision = (~regenerated_sides revision $ &parsed.inputs[0])?
    | _                             = (crate.interface.interface_set $ &parsed.inputs[0], crate.interface.interface_set $ &parsed.inputs[1])
  found     = compare_sets sides.0.as_slice! $ sides.1.as_slice!
  answer_of = verdict $ found.as_slice!
  short     = parsed.declared.is_some_and (d -> d < answer_of)
  | parsed.json = show $ &document found.as_slice! answer_of parsed.declared
  | _           = printed found.as_slice! answer_of parsed.declared
  | short =
    declared = bump_word $ parsed.declared.unwrap_or Bump.Nothing
    needed   = bump_word answer_of
    | parsed.json = Err $ String.new!
    | _           = Err $ format "error: this change needs a {needed} release, and {declared} was declared"
  | _     = Ok ()
```

`printed` writes one line per finding with the fact's text before and after, then the
verdict; `document` is the same as the shared JSON document with `bump`, `declared` and
`changes`.

```voltaic
printed : &[Finding] -> Bump -> Option Bump -> ()
printed found answer_of declared =
  it = found.iter!
  loop
    Some one = it.next! else break
    word = bump_word one.bump
    print "{word | <5}  {one.rule}: {one.file}: {one.name}"
    | not one.was.is_empty! = print "  was {one.was}"

    | not one.now.is_empty! = print "  now {one.now}"
  word = bump_word answer_of
  | answer_of == Bump.Nothing = print "verdict: none, no release needed"
  | _                         = print "verdict: {word}"
  | declared is Some bump and bump >= answer_of = print "declared {(bump_word bump)}: enough"

document : &[Finding] -> Bump -> Option Bump -> Value
document found answer_of declared =
  changes : Vec Value = (found.iter!.map change_json).collect!
  extra = vec ("bump", Value.String $ (bump_word answer_of).to_string!) ("changes", Value.Array changes)
  | declared is Some bump = extra.push ("declared", Value.String $ (bump_word bump).to_string!)
  answer Vec.new! extra

change_json : &Finding -> Value
change_json one =
  entry = Map.new!
  put (&mut entry) "bump" $ Value.String $ (bump_word one.bump).to_string!
  put (&mut entry) "rule" $ Value.String $ one.rule.to_string!
  put (&mut entry) "file" $ Value.String $ one.file.clone!
  put (&mut entry) "name" $ Value.String $ one.name.clone!
  put (&mut entry) "was" $ Value.String $ one.was.clone!
  put (&mut entry) "now" $ Value.String $ one.now.clone!
  Value.Object entry
```

`regenerated_sides` is `--base`: the revision's copy of the directory is written beside the
work tree, and both sides' interfaces are built from their sources by this compiler.

```voltaic
type Sides = (Vec (String, Interface), Vec (String, Interface))

regenerated_sides : &str -> &Path -> Result Sides String
regenerated_sides revision dir =
  root     = repository_root dir
  here     = dir.canonicalize!.map_err (e -> format "error: cannot read {(dir.display!)}: {e}")
  inside   = (here.strip_prefix (&root)).map_err (_ -> format "error: {(dir.display!)} is outside the repository")
  relative = inside.display!.to_string!
  scratch  = checkout_base (&root) "semver" revision $ std.slice.from_ref $ &relative
  old_dir  = scratch.join (&relative)
  old      = regenerated $ &old_dir
  new      = regenerated $ &here
  Ok (old, new)
```

`regenerated` builds the interface of every source under a directory: the sidecar
`voltaic fmt` would write, and the hashes of the published definitions, keyed by the path
relative to the directory as `interface_set` keys them.

```voltaic
pub(crate) regenerated : &Path -> Result (Vec (String, Interface)) String
regenerated dir =
  files  = sources_under dir
  hashed = voltaic_driver.hash_files $ files.as_slice!
  found  = Vec.new!
  it = files.iter!
  loop
    Some file = it.next! else break
    sidecar = crate.sig_command.built file
    text = voltaic_driver.sidecar_text (voltaic_lattice.render_sidecar $ &sidecar) file
    mut read = read_interface $ &text
    published : Vec String = (read.sidecar.published.iter!.map (p -> p.name.clone!)).collect!
    | hashed.iter!.find (h -> &h.0 == file) is Some pair =
      read.hashes = ((pair.1.iter!.filter (h -> published.contains (&h.name))).map (h -> (h.name.clone!, h.hash.clone!))).collect!
    relative = (file.strip_prefix dir).unwrap_or file
    found.push (relative.display!.to_string!, read)
  Ok found
```

`one_file` is `voltaic sig <source> --semver <recorded>`, the one-file form that doc 143 §2.2
keeps until 5.0: the source's interface, built as `voltaic fmt` would write it, against one
recorded interface file, by the same rule table and with the same report. It fails on a change
that needs a major release, as `sig --semver` always failed on a breaking change
([doc 143 §2.2](<../../../docs/143 - The Workspace and the Freeze.md#22-the-command-and-what-happens-to-sig---semver>)).

```voltaic
pub(crate) one_file : &PathBuf -> &PathBuf -> Result () String
one_file input older =
  recorded  = (std.fs.read_to_string older).map_err (e -> format "error: cannot read {(older.display!)}: {e}")
  before    = read_interface $ &recorded
  sidecar   = crate.sig_command.built input
  text      = voltaic_driver.sidecar_text (voltaic_lattice.render_sidecar $ &sidecar) input
  after     = read_interface $ &text
  shown     = input.file_name!.map_or (input.display!.to_string!) (n -> n.to_string_lossy!.to_string!)
  found     = compare_interfaces (&shown) (&before) $ &after
  answer_of = verdict $ found.as_slice!
  printed found.as_slice! answer_of None
  | answer_of == Bump.Major = Err $ "error: this change needs a major release".to_string!
  | _                       = Ok ()
```
