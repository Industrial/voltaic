# `voltaic migrate`

`voltaic migrate` rewrites source in an earlier generation's spelling as Voltaic 3. Each
file is classified first, as auto, review or manual, and the default pass then rewrites
every file that is not manual. A rewrite is written only when the migrated file builds to
the same Rust as the original, the identity gate, so a refused file is left untouched.
The flags select one of the optional passes instead, each in a module of its own. Why the
gate is the generated Rust is
[doc 101 §1.2](<../../../docs/101 - 103 - The Generation Migrator.md#12-why-that-gate-is-strong>),
and the user's guide is [`docs/MIGRATION.md`](<../../../docs/MIGRATION.md>).

A file the 3.0 pass leaves unchanged is already 3.x, and the default pass then runs the
4.0 rewrites over it; a file the 3.0 pass rewrote gets them in the same run, over the text it
wrote, so an older file arrives at 4.0 in one `voltaic migrate` and is never left as 3.x
text that 4.0, where every file propagates its errors (#513), reads differently. They run
in the registry's order, writing the prefix that passed and naming
the first rewrite that refused
([doc 142 §2.4](<../../../docs/142 - 142 - The Turn to Voltaic 4.md#24-one-run>)). A
literate `.vlt.md` page is only ever 3.x, so it goes to the 4.0 rewrites directly, which
change its code blocks and leave its prose byte-identical. `--only` and `--until` run a
slice of the registry. `--crates a,b` reads the crates it names as dependencies of every
file, for a test crate whose manifest is stored under another name and copied into place by
its harness (#799).

```voltaic
import std.path.Path
import std.process.Command

import serde_json.{Map, Value}
import voltaic_driver.{Tally, Verdict, classify_code, gate, gate_recorded_with, gate_with}

import crate.migrate_compare.{compounded, compounded_alike, recorded_alike, regrouped, uncommented}
import crate.run.usage
import crate.sig_command.built_from
```

`REMOVED_IN` is the release that stopped reading `.sdx`. `MigrateArgs` is the parsed
command line.

```voltaic
pub(crate) REMOVED_IN : &str = "3.0.0"

@derive Debug Clone PartialEq Eq
pub(crate) data MigrateArgs
  pub(crate) inputs        (Vec PathBuf)
  pub(crate) dry_run       bool
  pub(crate) simplify      bool
  pub(crate) review        (Option PathBuf)
  pub(crate) headers       bool
  pub(crate) imports       bool
  pub(crate) propagate     bool
  pub(crate) interpolation bool
  pub(crate) members       bool
  pub(crate) respell_it    bool
  pub(crate) receivers     bool
  pub(crate) strict        bool
  pub(crate) original      (Option PathBuf)
  pub(crate) json          bool
  pub(crate) only          (Option String)
  pub(crate) upto          (Option String)
  pub(crate) crates        (Vec String)
```

`migrate_command` gathers the sources and hands an optional pass's flag to its module.
Otherwise it classifies each file, reports its findings, and migrates it unless
`--dry-run`. The default pass leaves out a file found under a directory when its crate
has crossed, its `seed/GENERATION` line reading `g4` (`uncrossed`): a crossed crate's source
is already 4.0 and dry-runs to nothing
([doc 142 §4.3](<../../../docs/142 - 142 - The Turn to Voltaic 4.md#43-over-the-whole-corpus-always>), #699).
A file named on the command line is migrated all the same, so `--only` still reaches one,
and its ledger still keeps the rewrites in order. It prints the tally of classes and the count of sites a 4.0 rewrite left for a hand edit, each printed as `manual:` with its line (#710), writes the review checklist `--review`
names, and with `--json` writes one entry per file.

```voltaic
pub(crate) migrate_command : &[String] -> Result () String
migrate_command args =
  parsed = parse_migrate_args args
  files  = sources $ &parsed.inputs
  | files.is_empty!                                                                                                                                                              = Err $ String.from "error: migrate found no .vlt, .vlt.md or .sdx under the paths it was given"
  | parsed.json and (parsed.simplify or parsed.imports or parsed.interpolation or parsed.propagate or parsed.respell_it or parsed.receivers or parsed.members or parsed.headers) = Err $ String.from "error: --json reports the classification and the default pass; it cannot be combined with a rewrite flag"
  | parsed.simplify                                                                                                                                                              = crate.simplify_command.simplify_command (&files) parsed.dry_run
  | parsed.imports                                                                                                                                                               = crate.imports_command.imports_command (&files) parsed.dry_run
  | parsed.interpolation                                                                                                                                                         = ~interpolation_files files.as_slice! parsed.dry_run parsed.strict $ &parsed.original
  | parsed.propagate                                                                                                                                                             = crate.propagate_command.propagate_command (&files) parsed.dry_run
  | parsed.respell_it                                                                                                                                                            = ~crate.it_command.it_command files.as_slice! parsed.dry_run
  | parsed.receivers                                                                                                                                                             = ~crate.receivers_command.receivers_command files.as_slice! parsed.dry_run
  | parsed.members                                                                                                                                                               = ~crate.members_command.members_command files.as_slice! parsed.dry_run
  | parsed.headers                                                                                                                                                               = ~unheader_files files.as_slice! parsed.dry_run
  | _                                                                                                                                                                            =
    kept = uncrossed parsed.inputs.as_slice! files
    _named = voltaic_driver.NamedCrates.enter parsed.crates.clone!
    only = parsed.only.as_deref!
    upto = parsed.upto.as_deref!
    rewrites = voltaic_driver.selected only upto
    mut tally = Tally.new!
    written = 0
    refused : Vec String = Vec.new!
    mut checklist = String.new!
    entries : Vec Value = Vec.new!
    it = kept.iter!
    loop
      Some path = it.next! else break
      shown  = path.display!.to_string!
      source = (std.fs.read_to_string path).map_err (e -> format "error: cannot read {shown}: {e}")
      | voltaic_driver.is_literate path =
        mut entry = Map.new!
        crate.diagnostics_json.put (&mut entry) "path" $ Value.String $ shown.clone!
        | not parsed.json = print "{shown}: page"
        turned = ~fourth path (&source) rewrites.as_slice! (&parsed) $ &mut entry
        | &turned is Err reason                     = refused.push $ refusal_noted (&shown) reason parsed.json $ &mut entry
        | &turned is Ok true and not parsed.dry_run = written += 1
        | _                                         = ()
        entries.push $ Value.Object entry
      | _                               =
        verdict = classify_code $ &source
        tally.record verdict.kind
        | not parsed.json = ~report path (&verdict)
        checklist.push_str (&checked path (&verdict))
        mut entry = file_json (&shown) $ &verdict
        | parsed.dry_run =
          | verdict.kind != Class.Manual and (~rewritten path (&source)).is_ok_and (text -> text == source) =
            turned = ~fourth path (&source) rewrites.as_slice! (&parsed) $ &mut entry
            | &turned is Err reason = refused.push $ refusal_noted (&shown) reason parsed.json $ &mut entry
          entries.push $ Value.Object entry
        | _              =
          | migrate_one path (&source) (&verdict) parsed.strict (&parsed.original) is Ok done    =
            | &done.1 is Some note =
              crate.diagnostics_json.put (&mut entry) "review" $ Value.String $ note.clone!
              | not parsed.json = print "  review: {note}"
            crate.diagnostics_json.put (&mut entry) "written" $ Value.Bool done.0
            | done.0     =
              written += 1
              renamed = ~inner_shadows_renamed path rewrites.as_slice! (&parsed) $ &mut entry
              | &renamed is Err reason = refused.push $ refusal_noted (&shown) reason parsed.json $ &mut entry
            | not done.0 =
              turned = ~fourth path (&source) rewrites.as_slice! (&parsed) $ &mut entry
              | &turned is Err reason = refused.push $ refusal_noted (&shown) reason parsed.json $ &mut entry
              | &turned is Ok true    = written += 1
              | _                     = ()
          | migrate_one path (&source) (&verdict) parsed.strict (&parsed.original) is Err reason =
            | not parsed.json = print "  refused: {reason}"
            crate.diagnostics_json.put (&mut entry) "refused" $ Value.String reason
            refused.push shown
          entries.push $ Value.Object entry

    auto = tally.count Class.Auto
    review = tally.count Class.Review
    manual = tally.count Class.Manual
    total  = tally.files
    | not parsed.json = print "{total} files: {auto} auto, {review} review, {manual} manual"
    left = sites_left $ entries.as_slice!
    | not parsed.json and left > 0 = print "{left} sites left for a hand edit, each listed above as `manual:`"

    | parsed.review is Some listed =
      named = listed.display!.to_string!
      ((std.fs.write listed (&checklist)).map_err (e -> format "error: cannot write {named}: {e}"))?
      | not parsed.json = print "review checklist: {named}"

    | parsed.json    =
      crate.diagnostics_json.show $ &crate.diagnostics_json.answer Vec.new! (vec ("files", Value.Array entries) ("auto", Value.from auto) ("review", Value.from review) ("manual", Value.from manual) ("written", Value.from written) ("refused", Value.from $ refused.len!) ("manual_sites", Value.from left) ("dry_run", Value.Bool parsed.dry_run))
      | refused.is_empty! = Ok ()
      | _                 = Err $ String.new!
    | parsed.dry_run =
      print "dry run: nothing was written"
      Ok ()
    | _              =
      turned_away = refused.len!
      counted     = written_and_partly $ entries.as_slice!
      untouched   = turned_away - counted.1
      | counted.1 == 0 = print "{counted.0} written, {untouched} refused and left untouched"
      | _              = print "{counted.0} written, {untouched} refused and left untouched, {counted.1} partly migrated (written up to the rewrite that refused)"
      | refused.is_empty! = Ok ()
      | _                 = Err $ format "error: not migrated: {turned_away}"
```

`written_and_partly` counts the files from their entries: one written with nothing refused,
and one partly migrated, written and then refused, which is a file whose 4.0 rewrites before
the one that refused were kept, or whose 3.0 rewrite was written before a later rewrite
refused. Neither is left untouched, so the summary does not count it among those.

```voltaic
written_and_partly : &[Value] -> (usize, usize)
written_and_partly entries =
  whole  = 0
  partly = 0
  it = entries.iter!
  loop
    Some entry = it.next! else break
    wrote = entry.get "written" == Some (&Value.Bool true)
    | wrote and (entry.get "refused").is_some! = partly += 1
    | wrote                                    = whole += 1
  (whole, partly)
```

`checked` writes a file's review and manual findings as checklist lines, `file_json` as a
JSON entry, and `report` prints them.

```voltaic
pub(crate) checked : &Path -> &Verdict -> String
checked path verdict =
  shown = path.display!.to_string!
  out   = String.new!
  it = verdict.findings.iter!
  loop
    Some finding = it.next! else break
    | finding.kind == Class.Auto = ()
    | _                          =
      line      = finding.line
      found     = finding.kind
      construct = finding.construct.as_str!
      entry     = format "- [ ] {shown}:{line}: {found}: {construct}\n"
      out.push_str (&entry)
  out

file_json : &str -> &Verdict -> Map String Value
file_json shown verdict =
  entry = Map.new!
  crate.diagnostics_json.put (&mut entry) "path" $ Value.String $ shown.to_string!
  crate.diagnostics_json.put (&mut entry) "class" $ Value.String $ verdict.kind.to_string!
  findings : Vec Value = Vec.new!
  it = verdict.findings.iter!
  loop
    Some finding = it.next! else break
    | finding.kind == Class.Auto = ()
    | _                          =
      mut one = Map.new!
      crate.diagnostics_json.put (&mut one) "line" $ Value.from finding.line
      crate.diagnostics_json.put (&mut one) "class" $ Value.String $ finding.kind.to_string!
      crate.diagnostics_json.put (&mut one) "construct" $ Value.String $ finding.construct.clone!
      findings.push $ Value.Object one
  crate.diagnostics_json.put (&mut entry) "findings" $ Value.Array findings
  entry

report : &Path -> &Verdict -> ()
report path verdict =
  shown = path.display!.to_string!
  kind  = verdict.kind
  print "{shown}: {kind}"
  it = verdict.findings.iter!
  loop
    Some finding = it.next! else break
    | finding.kind == Class.Auto = ()
    | _                          =
      line      = finding.line
      found     = finding.kind
      construct = finding.construct.as_str!
      print "  {shown}:{line}: {found}: {construct}"
```

`migrate_one` refuses a manual file, and otherwise migrates it as written; when that is
refused, it tries again with the file's strings read by the old interpolation rules.
A refusal names the constructs that 3.0 lowers differently, when the file holds any.
The file and the Rust it is gated against are older than #511, so both are read with
every inner-scope `=` binding, under `ShadowReading`
([doc 140 §5.3](<../../../docs/140 - 141 - What Is Implicit.md#53-both-spellings-phase>)),
and with propagation only under `@!voltaic::propagate`, under `PropagationReading`
([doc 140 §7.4](<../../../docs/140 - 141 - What Is Implicit.md#74-the-migrator>)).

```voltaic
migrate_one : &Path -> &str -> &Verdict -> bool -> &Option PathBuf -> Result (bool, Option String) String
migrate_one path source verdict strict original =
  | verdict.kind == Class.Manual = Err $ String.from "a manual construct has no mechanical answer (docs/MIGRATION.md §6)"
  | _                            =
    _reading     = voltaic_driver.ShadowReading.enter!
    _propagation = voltaic_lattice.PropagationReading.enter!
    plain        = ~migrated_from path source source strict original
    moved        = voltaic_driver.legacy_interpolation source
    | plain.is_ok! or moved == source = plain.map_err (reason -> relowered_note source reason)
    | _                               =
      again = ~migrated_from path source (&moved) strict original
      | again.is_ok! = again
      | _            = plain.map_err (reason -> relowered_note source $ both_readings reason $ again.err!)

pub(crate) RELOWERED : &str = "3.0 lowers it differently from 2.0, so the migrated file cannot generate the Rust the original did: make the change under 2.0 first, then migrate (docs/MIGRATION.md §6.7)"

relowered_note : &str -> String -> String
relowered_note source reason =
  held = voltaic_driver.relowered source
  | held.is_empty! = reason
  | _              =
    named = held.join ", "
    format "manual: the file holds {named}: {RELOWERED}\n  {reason}"

both_readings : String -> Option String -> String
both_readings reason (Some second) = format "{reason}\n  with its strings read by the 2.0 rules (`#{{x}}` holes, literal braces), it is refused as well: {second}"
both_readings reason _             = reason
```

A file an older pass has just written is 3.x, and #511 changed what an inner-scope `=`
means in 3.x, so `inner_shadows_renamed` runs the inner-shadow half of `shadow_rename`
over it at once, under its `.vlt` name when the pass renamed a `.sdx`: the file then
means what it meant when it was written
([doc 140 §5.3](<../../../docs/140 - 141 - What Is Implicit.md#53-both-spellings-phase>)),
and the selected 4.0 rewrites follow it in the same `fourth`.
`fourth` runs the 4.0 rewrites over a 3.x file and writes what passed, with its sidecar,
unless `--dry-run`, and the file's ledger, `<file>.migrate4`, the record that keeps a later
invocation from running a rewrite after one that follows it in the order
([`page`](<../../voltaic-driver/vlt/migrate4/page.vlt.md>)). A voltaic 3 `<file>.hash`
sidecar beside the file is deleted in the same run, which writes the interface file whose
hash section replaces it
([doc 143 §1.7](<../../../docs/143 - The Workspace and the Freeze.md#17-migration-from-3x-sidecars>)). It answers whether the file changed, or the refusal of the rewrite that
stopped the run, the rewrites before it kept. `sidecar_rendered` is the sidecar the gate
compares, built as `voltaic sig` builds it. `refusal_noted` reports a refusal and answers
the file's name for the list of refused files.

```voltaic
fourth : &Path -> &str -> &[voltaic_driver.Rewrite] -> &MigrateArgs -> &mut Map String Value -> Result bool String
fourth path source rewrites parsed entry =
  history           = voltaic_driver.ledger_of path
  outcome           = voltaic_driver.migrate_after path source rewrites sidecar_rendered $ history.as_slice!
  names : Vec Value = (outcome.applied.iter!.map (name -> Value.String $ name.to_string!)).collect!
  crate.diagnostics_json.put entry "rewrites" $ Value.Array names
  left : Vec Value = (outcome.manual.iter!.map (site -> Value.String $ site_left site)).collect!
  | not parsed.json = left.iter!.for_each (site -> print "  manual: {(site.as_str!.unwrap_or_default!)}")

  | not left.is_empty! = crate.diagnostics_json.put entry "manual" $ Value.Array left
  changed = outcome.text != source
  | not parsed.json and not outcome.applied.is_empty! =
    listed = outcome.applied.join ", "
    print "  4.0 rewrites: {listed}"

  | changed and not parsed.dry_run =
    (replace path $ &outcome.text)?
    crate.diagnostics_json.put entry "written" $ Value.Bool true
    | (crate.sig_command.sidecar_path path).exists! = crate.sig_command.write_sidecar $ &path.to_path_buf!

  hashes = voltaic_driver.hash_sidecar_path path
  | hashes.is_file! and not parsed.dry_run =
    (crate.sig_command.write_sidecar $ &path.to_path_buf!)?
    ((std.fs.remove_file $ &hashes).map_err (e -> format "error: cannot remove {(.display hashes)}: {e}"))?
    crate.diagnostics_json.put entry "hash_sidecar_removed" $ Value.Bool true
    | not parsed.json = print "  removed {(.display hashes)}: its hashes are the interface file's hash section now"
  | hashes.is_file! and not parsed.json    = print "  {(.display hashes)} would be removed: its hashes are the interface file's hash section now"

  | not parsed.dry_run and (changed or not history.is_empty!) and outcome.ran != history = voltaic_driver.write_ledger path outcome.ran.as_slice!

  | outcome.stopped is Some stopped =
    at = (stopped.refusal.line.map (line -> format " at line {line}")).unwrap_or_default!
    Err $ format "the 4.0 rewrite `{stopped.rewrite}` refused{at}: {stopped.refusal.reason}; the rewrites before it were kept"
  | _                               = Ok changed

site_left : &(&str, voltaic_driver.Refusal) -> String
site_left site =
  at     = (site.1.line.map (line -> format "line {line}, ")).unwrap_or_default!
  reason = (site.1.reason.strip_prefix "manual: ").unwrap_or (&site.1.reason)
  format "{at}`{site.0}`: {reason}"

sites_left : &[Value] -> usize
sites_left entries = (entries.iter!.map (entry -> ((entry.get "manual").and_then Value.as_array).map_or 0 Vec.len)).sum!

inner_shadows_renamed : &Path -> &[voltaic_driver.Rewrite] -> &MigrateArgs -> &mut Map String Value -> Result bool String
inner_shadows_renamed path selected parsed entry =
  target       = path.with_extension "vlt"
  shown        = target.display!.to_string!
  written      = (std.fs.read_to_string $ &target).map_err (e -> format "error: cannot read {shown}: {e}")
  mut rewrites = voltaic_driver.selected (Some "inner_shadow_rename") None
  rewrites.extend (selected.iter!.filter (rewrite -> rewrite.name != "inner_shadow_rename"))
  ~fourth (&target) (&written) rewrites.as_slice! parsed entry

sidecar_rendered : &Path -> &str -> Result String String
sidecar_rendered path text =
  shown = path.display!.to_string!
  built = ~built_from (&shown) text
  Ok $ voltaic_lattice.render_sidecar $ &(built?)

refusal_noted : &str -> &String -> bool -> &mut Map String Value -> String
refusal_noted shown reason json entry =
  | not json = print "  refused: {reason}"
  crate.diagnostics_json.put entry "refused" $ Value.String $ reason.clone!
  shown.to_string!
```

`migrated_from` rewrites a file, renaming a `.sdx` to `.vlt`, judges the result against
the original, and writes it with its sidecar. `rewritten` is the respelling and the
formatting of pass 1.

```voltaic
migrated_from : &Path -> &str -> &str -> bool -> &Option PathBuf -> Result (bool, Option String) String
migrated_from path source spelled strict original =
  shown    = path.display!.to_string!
  migrated = rewritten path spelled
  target   = path.with_extension "vlt"
  renaming = target.as_path! != path
  | migrated == source and not renaming = Ok (false, None)
  | renaming and target.exists!         =
    taken = target.display!.to_string!
    Err $ format "{taken} already exists"
  | _                                   =
    noted = (judged path source migrated strict original).map_err (reason -> unformatted path source reason)
    (replace (&target) $ migrated)?
    | (crate.sig_command.sidecar_path path).exists! = crate.sig_command.write_sidecar $ &target

    | renaming = (std.fs.remove_file path).map_err (e -> format "cannot remove {shown}: {e}")
    Ok (true, noted)

pub(crate) rewritten : &Path -> &str -> Result String String
rewritten path source =
  respelled = voltaic_driver.respell source
  program   = (voltaic_parser.parse_source_legacy $ &respelled).map_err (failure -> unreadable path (&respelled) $ &failure)
  Ok $ voltaic_fmt.format_keeping_ladders (&program) (&respelled)
```

`interpolation_gate` and `interpolation_files` are the `--interpolation` pass, which
moves strings to the new interpolation rules. The original cannot be read by this
compiler, so the gate compares against the Rust recorded beside the file or built by the
`--original` binary.

```voltaic
interpolation_gate : &Path -> &str -> bool -> &Option PathBuf -> Result (Option String) String
interpolation_gate path moved strict original =
  | original.is_none! and (recorded_beside path).is_none! = Err $ String.from "no .xrs or .vrs beside it records the Rust it generated, and this compiler reads its strings by the 3.0 rules, so it cannot say what they meant; pass `--original <the voltaic binary of the release it was written for>` (0.x for a Voltaic 1 tree, 2.0.0 for a 2.0 tree) to build it"
  | _                                                     = ~recorded_gate path moved strict original

interpolation_files : &[PathBuf] -> bool -> bool -> &Option PathBuf -> Result () String
interpolation_files files dry_run strict original =
  written = 0
  left = 0
  refused : Vec String = Vec.new!
  it = files.into_iter!
  loop
    Some path = it.next! else break
    shown  = path.display!.to_string!
    source = (std.fs.read_to_string path).map_err (e -> format "error: cannot read {shown}: {e}")
    moved  = voltaic_driver.legacy_interpolation $ &source
    | moved == source                                                                      = ()
    | (voltaic_parser.parse_source $ &moved).is_err! and (~rewritten path (&moved)).is_ok! =
      print "{shown}: left for the default pass: it holds another retired spelling, and `voltaic migrate` respells its strings with the rest"
      left += 1
    | (voltaic_parser.parse_source $ &moved).is_err!                                       =
      print "{shown}: refused: the rewritten source does not parse"
      refused.push shown
    | _                                                                                    =
      judged = ~interpolation_gate path (&moved) strict original
      | &judged is Err reason =
        print "{shown}: refused: {reason}"
        refused.push shown
      | _                     =
        | &judged is Ok (Some note) = print "{shown}: review: {note}"

        | dry_run                             =
          print "{shown}: would rewrite"
          written += 1
        | replace path (&moved) is Err reason =
          print "{shown}: refused: {reason}"
          refused.push shown
        | _                                   =
          written += 1
  turned_away = refused.len!
  print "{written} rewritten, {left} left for the default pass, {turned_away} refused and left untouched"
  | refused.is_empty! = Ok ()
  | _                 = Err $ format "error: not rewritten: {turned_away}"
```

`unheader_files` and `unheader_one` are the `--headers` pass: they remove the `instance`
header from blocks that no longer need one, report each header kept with its reason, and
refuse a rewrite that is not canonical or loses a comment. `spliced`, `block_end`,
`comment_lines` and `members_text` write the block without its header.

```voltaic
unheader_files : &[PathBuf] -> bool -> Result () String
unheader_files files dry_run =
  written = 0
  refused : Vec String = Vec.new!
  it = files.into_iter!
  loop
    Some path = it.next! else break
    shown = path.display!.to_string!
    | unheader_one path dry_run is Ok changed =
      | changed =
        written += 1
    | unheader_one path dry_run is Err reason =
      print "{shown}: refused: {reason}"
      refused.push shown
  turned_away = refused.len!
  | dry_run =
    print "dry run: {written} would be rewritten, {turned_away} refused"
    Ok ()
  | _       =
    print "{written} rewritten, {turned_away} refused and left untouched"
    | refused.is_empty! = Ok ()
    | _                 = Err $ format "error: not rewritten: {turned_away}"

pub(crate) unheader_one : &PathBuf -> bool -> Result bool String
unheader_one path dry_run =
  shown    = path.display!.to_string!
  source   = (std.fs.read_to_string path).map_err (e -> format "cannot read {shown}: {e}")
  program  = (voltaic_parser.parse_source_accepting_self $ &source).map_err (failure -> unreadable path (&source) $ &failure)
  upstream = voltaic_driver.upstream_requirements (&program) path
  found    = voltaic_driver.unheader (&program) (&upstream)
  it = found.1.iter!
  loop
    Some held = it.next! else break
    line = 1 + (source[0..held.span.0].matches '\n').count!
    print "{shown}:{line}: kept the `{held.target}` header: {held.reason}"
  | found.0.is_empty! = Ok false
  | _                 =
    migrated = spliced (&source) $ found.0.as_slice!
    | settled (&source) and not settled migrated        = Err $ String.from "the rewritten source is not a formatter fixpoint"
    | comment_lines (&source) != comment_lines migrated = Err $ String.from "a comment inside an `instance` block did not survive the rewrite"
    | _                                                 =
      noted = compared path (&source) $ migrated
      | noted is Some note = print "{shown}: review: {note}"

      | dry_run =
        print "{shown}: would rewrite"
        Ok true
      | _       =
        (replace path $ migrated)?
        | (crate.sig_command.sidecar_path path).exists! = crate.sig_command.write_sidecar path
        print "{shown}: rewritten"
        Ok true

pub(crate) spliced : &str -> &[voltaic_driver.Spread] -> String
spliced source spreads =
  out  = String.new!
  from = 0
  it = spreads.into_iter!
  loop
    Some spread = it.next! else break
    start  = spread.span.0
    column = start - (source[0..start].rfind '\n').map_or 0 (at -> at + 1)
    end    = block_end source start spread.span.1 column
    out.push_str (&source[from..start])
    out.push_str (&members_text spread source column)
    from = end
  out.push_str (&source[from..source.len!])
  out

block_end : &str -> usize -> usize -> usize -> usize
block_end source start end column =
  last = (source[start..end].find '\n').map_or end (at -> start + at)
  at   = last
  loop
    | at >= end =
      break
    from = at + 1
    upto = (source[from..end].find '\n').map_or end (cut -> from + cut)
    line = &source[from..upto]
    at   = upto
    | line.trim!.is_empty! = ()
    | _                    =
      | line.len! - line.trim_start!.len! <= column =
        break
      last = upto
  last

comment_lines : &str -> usize
comment_lines text = (text.lines!.filter (line -> line.trim_start!.starts_with "--")).count!

members_text : &voltaic_driver.Spread -> &str -> usize -> String
members_text spread source column =
  printed = voltaic_fmt.format_items (&spread.items) source
  pad     = " ".repeat column
  lines : Vec String = ((printed.trim_end_matches '\n').lines!.enumerate!.map (pair ->
    | pair.0 == 0 or pair.1.is_empty! = pair.1.to_string!
    | _                               = format "{pad}{pair.1}")).collect!
  lines.join "\n"
```

`compared` is the gate the optional passes share. Equal Rust passes; Rust that differs
only in where a comment sits, in two `impl` blocks merged into one, or in `x = x op v`
written `x op= v`, passes with a note; anything else is refused with the first
difference. The three readings it compares under are in
[`migrate_compare`](migrate_compare.vlt.md).

```voltaic
pub(crate) compared : &Path -> &str -> &str -> Result (Option String) String
compared path original migrated =
  | voltaic_driver.transpile path original is Ok before =
    after = (voltaic_driver.transpile path migrated).map_err (problems -> format "the rewritten source does not compile: {(.len problems)} diagnostics")
    | before == after                               = Ok None
    | uncommented (&before) == uncommented (&after) = Ok $ Some $ String.from "the generated Rust differs only in where a comment sits"
    | regrouped (&before) == regrouped (&after)     = Ok $ Some $ String.from "two `instance` blocks for one target became one `impl`, so the generated Rust holds the same lines in another grouping"
    | compounded (&before) == compounded (&after)   = Ok $ Some $ String.from "the generated Rust differs only in `x = x op v` becoming `x op= v`"
    | _                                             = Err $ (voltaic_driver.compare (&before) (&after)).explain!
  | _                                                   = Ok $ Some $ String.from "the original does not compile, so no generated Rust was compared"
```

`unformatted` and `unreadable` explain a refusal: a file not in canonical form whose
formatting alone changes its Rust, and a file the compiler cannot parse.

```voltaic
unformatted : &Path -> &str -> String -> String
unformatted path source reason =
  | voltaic_parser.parse_source_accepting_self source is Ok program =
    canonical = voltaic_fmt.format_keeping_ladders (&program) source
    | canonical == source = reason
    | _                   =
      verdict = gate path source (&canonical)
      | verdict.passed! or compounded_alike path source (&canonical) = reason
      | _                                                            =
        explained = verdict.explain!
        format "the file is not in `voltaic fmt`'s canonical form, and formatting alone changes its generated Rust — {explained}\n  run `voltaic fmt` on it, review and commit that, then migrate"
  | _                                                               = reason

unreadable : &Path -> &str -> &voltaic_parser.ParseFailure -> String
unreadable path source failure =
  rendered = voltaic_diag.render (&voltaic_driver.diagnose path source failure) true
  format "the compiler cannot read it, so pass 1 cannot translate it:\n{rendered}"
```

`judged` is the default pass's gate: the migrated file must be canonical and build to the
same Rust as the original, or the same up to compound assignment. When the compiler
cannot read the original, the gate uses the recorded Rust instead. A change to the
inferred signature, with identical Rust, passes with a note, as does a spelling the
strict gate would refuse. `settled` and `settled_keeping_ladders` test for the
formatter's fixpoint.

```voltaic
pub(crate) judged : &Path -> &str -> &str -> bool -> &Option PathBuf -> Result (Option String) String
judged path original migrated strict binary =
  | not settled_keeping_ladders migrated = Err $ String.from "the migrated source is not a formatter fixpoint"
  | _                                    =
    verdict = gate_with strict path original migrated
    | verdict.original_unreadable!                                        = ~recorded_gate path migrated strict binary
    | not verdict.passed! and not compounded_alike path original migrated = Err $ verdict.explain!
    | _                                                                   =
      | (sidecar_change path original migrated)? is Some note = Ok $ Some note
      | _                                                     = Ok $ spelling_note path original migrated strict

spelling_note : &Path -> &str -> &str -> bool -> Option String
spelling_note path original migrated strict =
  | strict or (gate path original migrated).passed! = None
  | _                                               = Some $ String.from "the generated Rust differs from the original in spelling only (whitespace, parentheses, braces, commas, import order); `--strict` demands byte identity"

pub(crate) settled : &str -> bool
settled text =
  | voltaic_parser.parse_source_accepting_self text is Ok program = voltaic_fmt.format (&program) text == text
  | voltaic_parser.parse_source_accepting_self text is Err _      = false

settled_keeping_ladders : &str -> bool
settled_keeping_ladders text =
  | voltaic_parser.parse_source_accepting_self text is Ok program = voltaic_fmt.format_keeping_ladders (&program) text == text
  | voltaic_parser.parse_source_accepting_self text is Err _      = false
```

`sidecar_change` and `sidecar_difference` compare the sidecar of the original with that
of the migrated file, treating the receiver's rename from `self` to `it` as no change.
`rendered_part`, `recorded_sidecar` and `staged_sidecar` read the sidecar an older
release wrote, and `recorded_note` compares against it.

```voltaic
sidecar_change : &Path -> &str -> &str -> Result (Option String) String
sidecar_change path original migrated =
  shown  = path.display!.to_string!
  before = built_from (&shown) original
  was    = voltaic_lattice.render_sidecar $ &before
  ~sidecar_difference path (&was) migrated

sidecar_difference : &Path -> &str -> &str -> Result (Option String) String
sidecar_difference path was migrated =
  shown   = path.display!.to_string!
  after   = built_from (&shown) migrated
  now     = voltaic_lattice.render_sidecar $ &after
  renamed = (was.replace "@ self " "@ it ").replace ", self " ", it "
  | voltaic_driver.first_difference (&renamed) (&now) is Some found =
    line    = found.0
    earlier = found.1
    later   = found.2
    Ok $ Some $ format "the Rust is identical, but the inferred signature changes at line {line} of the sidecar; one spelling's inference is wrong, so read it:\n    was: {earlier}\n    now: {later}"
  | _                                                               = Ok None

rendered_part : &str -> String
rendered_part text =
  out = String.new!
  it = text.lines!
  loop
    Some line = it.next! else break
    | line.starts_with '|' =
      break
    out.push_str line
    out.push '\n'
  out

recorded_sidecar : &Path -> Option String
recorded_sidecar path = ~(std.fs.read_to_string $ crate.sig_command.sidecar_path path).ok!

staged_sidecar : &Path -> &Path -> &Path -> Option String
staged_sidecar binary path staged =
  ran = ((((Command.new binary).arg "sig").arg "--emit").arg staged).output!
  | ran is Ok output =
    read = std.fs.read_to_string $ crate.sig_command.sidecar_path staged
    | not output.status.success! = ~recorded_sidecar path
    | read is Ok text            = Some text
    | _                          = ~recorded_sidecar path
  | _                = ~recorded_sidecar path

recorded_note : &Path -> &str -> Option String -> Result (Option String) String
recorded_note path migrated (Some text) = ~sidecar_difference path (&rendered_part (&text)) migrated
recorded_note _ _ _ = Ok None
```

`original_record` and `built_in` build the original with the binary `--original` names,
in a scratch directory, and read back its Rust and its sidecar. `recorded_gate` compares
the migrated file against that Rust, or against the `.xrs` or `.vrs` that
`recorded_beside` finds next to the file.

```voltaic
original_record binary path =
  shown = binary.display!.to_string!
  | not binary.is_file! = Err $ format "--original {shown} is not a file; pass the voltaic binary of the release the source was written for (0.x for a Voltaic 1 tree, 2.0.0 for a 2.0 tree)"
  | _                   =
    scratch = std.env.temp_dir!.join (format "voltaic-migrate-original-{std.process.id!}")
    built   = built_in binary path $ &scratch
    (std.fs.remove_dir_all $ &scratch).ok!
    built

built_in : &Path -> &Path -> &Path -> Result (String, Option String) String
built_in binary path scratch =
  shown = binary.display!.to_string!
  | path.file_name! is Some name =
    ((std.fs.create_dir_all scratch).map_err (e -> format "cannot make a scratch directory for {shown}: {e}"))?
    staged = scratch.join name
    ((std.fs.copy path (&staged)).map_err (e -> format "cannot copy the original for {shown}: {e}"))?
    ran    = (((Command.new binary).arg "build").arg (&staged)).output!
    output = ran.map_err (e -> format "cannot run {shown}: {e}")
    | not output.status.success! =
      detail = String.from_utf8_lossy $ &output.stderr
      Err $ format "{shown} build failed on the original:\n{detail}"
    | _                          =
      recorded = ~(std.fs.read_to_string $ staged.with_extension "vrs").map_err (e -> format "{shown} build wrote no .vrs: {e}")
      Ok (recorded?, staged_sidecar binary path $ &staged)
  | _                            = Err $ String.from "cannot name the file to build"

recorded_gate : &Path -> &str -> bool -> &Option PathBuf -> Result (Option String) String
recorded_gate path migrated strict original =
  | original is Some binary =
    built   = (original_record binary path)?
    named   = binary.display!.to_string!
    verdict = gate_recorded_with strict path (&built.0) migrated
    | verdict.passed! or recorded_alike path (&built.0) migrated = ~recorded_note path migrated built.1
    | _                                                          =
      explained = verdict.explain!
      Err $ format "against the Rust {named} builds: {explained}"
  | _                       =
    | recorded_beside path is Some record =
      shown   = record.display!.to_string!
      before  = (std.fs.read_to_string $ &record).map_err (e -> format "cannot read {shown}: {e}")
      verdict = gate_recorded_with strict path (&before) migrated
      | verdict.passed! or recorded_alike path (&before) migrated = ~recorded_note path migrated (recorded_sidecar path)
      | _                                                         =
        explained = verdict.explain!
        Err $ format "against {shown}: {explained}"
    | _                                   = Err $ String.from "the compiler cannot read the original, and no .xrs or .vrs beside it records the Rust it generated; pass `--original <the voltaic binary of the release it was written for>` (0.x for a Voltaic 1 tree, 2.0.0 for a 2.0 tree) to build it"

pub(crate) recorded_beside : &Path -> Option PathBuf
recorded_beside path = (["xrs", "vrs"].into_iter!.map (extension -> path.with_extension extension)).find (candidate -> candidate.is_file!)
```

`replace` writes a file through a temporary beside it and a rename, so a failed write
never leaves half a file. `sources`, `walk_into` and `is_source` gather the `.vlt` and
`.sdx` files under the inputs, skipping hidden entries; `crossed` finds a file's crate in
the `seed/GENERATION` above it and asks whether its line reads `g4`; and `sdx_note` is the error a
command other than `migrate` gives for a `.sdx`.

```voltaic
pub(crate) replace : &Path -> &str -> Result () String
replace target text =
  mut staged = target.as_os_str!.to_os_string!
  staged.push ".migrating"
  temporary = PathBuf.from staged
  shown     = target.display!.to_string!
  ((std.fs.write (&temporary) text).map_err (e -> format "cannot write {shown}: {e}"))?
  ((std.fs.rename (&temporary) target).map_err (e -> format "cannot move the migration into {shown}: {e}"))?
  Ok ()

pub(crate) sources : &[PathBuf] -> Result (Vec PathBuf) String
sources inputs =
  found = Vec.new!
  it = inputs.into_iter!
  loop
    Some input = it.next! else break
    | input.is_dir! = walk_into input $ found
    | _             = found.push input.clone!
  found.sort!
  found.dedup!
  Ok found

walk_into : &Path -> &mut Vec PathBuf -> Result () String
walk_into dir found =
  shown   = dir.display!.to_string!
  entries = (std.fs.read_dir dir).map_err (e -> format "error: cannot read {shown}: {e}")
  it = entries.filter_map Result.ok
  loop
    Some entry = it.next! else break
    path   = entry.path!
    hidden = path.file_name!.is_some_and (n -> n.to_string_lossy!.starts_with '.')
    | hidden            = ()
    | path.is_dir!      = walk_into (&path) found
    | is_source $ &path = found.push path
  Ok ()

uncrossed : &[PathBuf] -> Vec PathBuf -> Vec PathBuf
uncrossed inputs files = (files.into_iter!.filter (f -> inputs.contains f or not crossed f)).collect!

pub(crate) crossed : &Path -> bool
crossed path =
  full = path.canonicalize!.unwrap_or_else (_ -> path.to_path_buf!)
  | full.ancestors!.find_map (dir -> (std.fs.read_to_string $ dir.join "seed/GENERATION").ok!.map (listed -> (dir, listed))) is Some found =
    | full.strip_prefix found.0 is Ok rest =
      parts : Vec String = (rest.components!.map (c -> c.as_os_str!.to_string_lossy!.to_string!)).collect!
      parts.len! >= 3 and parts[0] == "crates" and found.1.lines!.any (line -> crossed_row line $ &parts[1])
    | _                                    = false
  | _                                                                                                                                      = false

crossed_row : &str -> &str -> bool
crossed_row line name =
  words : Vec (&str) = line.split_whitespace!.collect!
  not line.starts_with '#' and words.len! >= 3 and words[0] == name and words[2] == "g4"

pub(crate) is_source : &Path -> bool
is_source path = voltaic_driver.is_literate path or path.extension!.is_some_and (x -> x == "vlt" or x == "sdx")

pub(crate) sdx_note : &Path -> Option String
sdx_note path =
  | not path.extension!.is_some_and (e -> e == "sdx") = None
  | _                                                 =
    shown = path.display!.to_string!
    Some $ format "error: Voltaic {REMOVED_IN} no longer reads `.sdx`; `voltaic migrate {shown}` renames it to `.vlt` and migrates it"
```

`parse_migrate_args` reads the inputs and the flags, one argument at a time through
`migrate_flag`, which answers the flag still waiting for its value.

```voltaic
pub(crate) parse_migrate_args : &[String] -> Result MigrateArgs String
parse_migrate_args args =
  parsed = MigrateArgs
    inputs: Vec.new!
    dry_run: false
    simplify: false
    review: None
    headers: false
    imports: false
    propagate: false
    interpolation: false
    members: false
    respell_it: false
    receivers: false
    strict: false
    original: None
    json: false
    only: None
    upto: None
    crates: Vec.new!
  read = ~(args.iter!.try_fold None (wants arg -> migrate_flag (&mut parsed) wants arg))
  | read is Err message = Err message
  | read is Ok pending  =
    wants = pending.as_deref!
    | wants == Some "--review"                          = Err $ String.from "error: --review needs a path for the checklist"
    | wants == Some "--original"                        = Err $ String.from "error: --original needs the path of the voltaic binary the source was written for (0.x for a Voltaic 1 tree, 2.0.0 for a 2.0 tree)"
    | wants == Some "--only" or wants == Some "--until" = Err $ String.from "error: --only and --until need the name of a 4.0 rewrite"
    | wants == Some "--crates"                          = Err $ String.from "error: --crates needs the crates to read as dependencies, separated by commas"
    | parsed.inputs.is_empty!                           =
      help = usage!
      Err $ format "error: migrate needs a .vlt, a .vlt.md, a .sdx or a directory\n\n{help}"
    | _                                                 = Ok parsed

migrate_flag : &mut MigrateArgs -> Option String -> &String -> Result (Option String) String
migrate_flag parsed wants arg =
  waiting = wants.as_deref!
  | waiting == Some "--review"                   =
    parsed.review = Some $ PathBuf.from arg
    Ok None
  | waiting == Some "--original"                 =
    parsed.original = Some $ PathBuf.from arg
    Ok None
  | waiting == Some "--only"                     =
    parsed.only = Some $ arg.clone!
    Ok None
  | waiting == Some "--until"                    =
    parsed.upto = Some $ arg.clone!
    Ok None
  | waiting == Some "--crates"                   =
    parsed.crates.extend ((arg.split ',').filter_map crate_name)
    Ok None
  | arg.as_str! is "--dry-run"                   =
    parsed.dry_run = true
    Ok None
  | arg.as_str! is "--strict"                    =
    parsed.strict = true
    Ok None
  | arg.as_str! is "--json"                      =
    parsed.json = true
    Ok None
  | arg.as_str! is "--headers"                   =
    parsed.headers = true
    Ok None
  | arg.as_str! is "--simplify"                  =
    parsed.simplify = true
    Ok None
  | arg.as_str! is "--imports"                   =
    parsed.imports = true
    Ok None
  | arg.as_str! is "--it"                        =
    parsed.respell_it = true
    Ok None
  | arg.as_str! is "--receivers"                 =
    parsed.receivers = true
    Ok None
  | arg.as_str! is "--members"                   =
    parsed.members = true
    Ok None
  | arg.as_str! is "--interpolation"             =
    parsed.interpolation = true
    Ok None
  | arg.as_str! is "--propagate"                 =
    parsed.propagate = true
    Ok None
  | arg.as_str! is "--original"                  = Ok $ Some $ arg.clone!
  | arg.as_str! is "--review"                    = Ok $ Some $ arg.clone!
  | arg.as_str! is "--only"                      = Ok $ Some $ arg.clone!
  | arg.as_str! is "--until"                     = Ok $ Some $ arg.clone!
  | arg.as_str! is "--crates"                    = Ok $ Some $ arg.clone!
  | arg.as_str! is flag and flag.starts_with '-' =
    help = usage!
    Err $ format "error: unknown flag `{flag}`\n\n{help}"
  | _                                            =
    parsed.inputs.push (PathBuf.from arg)
    Ok None

crate_name : &str -> Option String
crate_name name =
  trimmed = name.trim!
  | trimmed.is_empty! = None
  | _                 = Some $ trimmed.replace "-" "_"

test "--crates takes a list of crates, spelled as Rust spells them"
  args   = ["--crates".to_string!, "up,probe-two".to_string!, "src".to_string!]
  parsed = (parse_migrate_args $ &args).expect "should parse"
  assert_eq parsed.crates (vec (String.from "up") (String.from "probe_two"))
  dangling = ["src".to_string!, "--crates".to_string!]
  err      = (parse_migrate_args $ &dangling).expect_err "should fail"
  assert (err.contains "--crates") "{err}"

test "migrate needs an input"
  empty : Vec String = Vec.new!
  err = (parse_migrate_args $ &empty).expect_err "should fail"
  assert (err.contains "needs a .vlt") "{err}"

test "the dry run and the simplify flags are read"
  args   = ["--dry-run".to_string!, "src".to_string!, "--simplify".to_string!]
  parsed = (parse_migrate_args $ &args).expect "should parse"
  assert $ parsed.dry_run and parsed.simplify
  assert_eq parsed.inputs (vec $ PathBuf.from "src")

test "--strict is off unless asked for"
  plain  = ["src".to_string!]
  strict = ["--strict".to_string!, "src".to_string!]
  assert $ not ((parse_migrate_args $ &plain).expect "should parse").strict
  assert ((parse_migrate_args $ &strict).expect "should parse").strict

test "the review flag takes the checklist's path"
  args   = ["--review".to_string!, "REVIEW.md".to_string!, "src".to_string!]
  parsed = (parse_migrate_args $ &args).expect "should parse"
  assert_eq parsed.review (Some $ PathBuf.from "REVIEW.md")
  dangling = ["src".to_string!, "--review".to_string!]
  err      = (parse_migrate_args $ &dangling).expect_err "should fail"
  assert (err.contains "needs a path") "{err}"

test "an unknown flag is refused"
  args = ["--force".to_string!]
  err  = (parse_migrate_args $ &args).expect_err "should fail"
  assert (err.contains "unknown flag") "{err}"

test "only a .sdx is refused, and the refusal names the release that removed it"
  assert $ (sdx_note $ Path.new "main.vlt").is_none!
  note = (sdx_note $ Path.new "main.sdx").expect "a .sdx is refused"
  assert (note.contains REMOVED_IN) "{note}"
  assert (note.contains "voltaic migrate main.sdx") "{note}"

test "both generations' extensions are sources"
  assert $ is_source $ Path.new "a/b.vlt"
  assert $ is_source $ Path.new "a/b.sdx"
  assert $ not (is_source $ Path.new "a/b.vrs")

test "a literate page is a source and its sidecar is not"
  assert $ is_source $ Path.new "a/b.vlt.md"
  assert $ not (is_source $ Path.new "a/b.vlt.md.sig")
  assert $ not (is_source $ Path.new "a/README.md")

test "--only and --until take a rewrite's name"
  args   = ["--only".to_string!, "probe_rename".to_string!, "src".to_string!]
  parsed = (parse_migrate_args $ &args).expect "should parse"
  assert_eq parsed.only (Some $ String.from "probe_rename")
  assert_eq parsed.inputs (vec $ PathBuf.from "src")
  dangling = ["src".to_string!, "--until".to_string!]
  err      = (parse_migrate_args $ &dangling).expect_err "should fail"
  assert (err.contains "4.0 rewrite") "{err}"

test "a crate has crossed when its generation line reads g4"
  assert $ crossed_row "voltaic-diag 73 g4" "voltaic-diag"
  assert $ not (crossed_row "voltaic-lexer 74 g2" "voltaic-lexer")
  assert $ not (crossed_row "voltaic-diag 73 g4" "voltaic-diagnostics")
  assert $ not (crossed_row "# voltaic-diag 73 g4" "voltaic-diag")
```
