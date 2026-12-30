# Help for a method called in the wrong state

A type indexed by a state has its methods declared per state, so calling one on a
value in another state is rustc's E0599, "no method named …", with nothing about
states in it. `state_help` adds the missing sentence. It reads the method and the type
out of rustc's message with `between`, finds the states under which the program
declares that method with `states_with`, and attaches help that lists them. A
diagnostic that already has help, or is not E0599, is returned unchanged.

```voltaic
import voltaic_ast.{ClassMember, Item, Program, TypeApp}
import voltaic_diag.Diagnostic

pub state_help : &Program -> Diagnostic -> Diagnostic
state_help program found =
  | found.help.is_some! or found.code.text! != "E0599" = found
  | _                                                  =
    | between (&found.message) "no method named `" "`" is Some named =
      | between (&found.message) "found for struct `" "`" is Some held =
        head   = (held.split '<').next!.unwrap_or ""
        states = states_with program.items.as_slice! head $ &named
        | states.is_empty! = found
        | _                =
          listed : Vec String = (states.iter!.map (s -> format "`{s}`")).collect!
          shown = found
          shown.help = Some $ format "`{named}` is written under {(.join " and " listed)}, and this value is a `{held}`: call it on a value in that state"
          shown
      | _                                                              = found
    | _                                                              = found

states_with : &[Item] -> &str -> &str -> Vec String
states_with items head named =
  found : Vec String = Vec.new!
  walk = items.iter!
  loop
    Some item = walk.next! else break
    | item is Item.Instance block and block.r#class.is_none! and block.target.head.text == head and concrete (&block.target) and declares block.members.as_slice! named =
      args : Vec String = (block.target.args.iter!.map (a -> a.text.clone!)).collect!
      found.push $ format "{head} {(.join " " args)}"
  found

concrete : &TypeApp -> bool
concrete target = not target.args.is_empty! and target.vars!.is_empty!

declares : &[ClassMember] -> &str -> bool
declares members named = members.iter!.any (m -> method_named m named)

method_named : &ClassMember -> &str -> bool
method_named (ClassMember.Method f) named = f.name.text == named
method_named _ _ = false

between : &str -> &str -> &str -> Option String
between text open close =
  after  = (text.split_once open).1
  inside = (after.split_once close).0
  Some $ inside.to_string!
```

## Across files

A record literal of a state-indexed type fills in its marker fields, and a file that
imports the type cannot see them in its own declarations. `marker_lines` publishes them
in the sidecar, one `|: markers Door __vlt_s` line per public state-indexed type, and
`mark_markers` reads the sidecars an import reaches, as `crate.lazy.mark_imports` does,
and hands each imported type's markers to the emitter as a `voltaic::markers` attribute
on the first import (#530).

```voltaic
pub marker_lines : &Program -> String
marker_lines program =
  out = String.new!
  walk = program.items.iter!
  loop
    Some item = walk.next! else break
    | item is Item.Data d and d.visibility != voltaic_ast.Visibility.Private and not d.phantoms!.is_empty! =
      fields : Vec String = (d.phantoms!.iter!.map (p -> format "__vlt_{(.to_lowercase p)}")).collect!
      out.push_str (&format "|: markers {d.name.text} {(.join " " fields)}\n")
  out

pub(crate) mark_markers : &mut Program -> &std.path.Path -> ()
mark_markers program from =
  imports = crate.dependency.imported_paths program
  | imports.is_empty! = ()
  | _                 =
    root = crate.resolve.workspace_above from
    marks : Vec String = Vec.new!
    it = imports.iter!
    loop
      Some pair = it.next! else break
      head = (pair.0.split "::").next!.unwrap_or ""
      last = (pair.0.rsplit "::").next!.unwrap_or ""
      mut paths : Vec std.path.PathBuf = Vec.new!
      | head == "crate"                                                             =
        | crate.resolve.vlt_above from is Some dir = crate.resolve.gather (&dir) $ &mut paths
      | root.as_ref! is Some top and crate.resolve.crate_of (&pair.0) is Some named =
        paths = crate.resolve.sidecars_of top $ named.as_str!
      each = paths.iter!
      loop
        Some path = each.next! else break
        | (std.fs.read_to_string path).ok!.and_then (text -> markers_in (&text) last) is Some fields =
          marks.push $ format "voltaic::markers {pair.1} {fields}"
          break
    | marks.is_empty! = ()
    | _               =
      walk = program.items.iter_mut!
      loop
        Some item = walk.next! else break
        | item is Item.Import _ =
          leading = crate.lowering.leading_mut item
          each = marks.iter!
          loop
            Some text = each.next! else break
            leading.push (voltaic_lexer.Trivia
              kind: voltaic_lexer.TriviaKind.Attribute
              text: text.clone!
              span: (0, 0))
          break
      ()
    ()

markers_in : &str -> &str -> Option String
markers_in text named = 'done
  lines = text.lines!
  loop
    Some line = lines.next! else break
    | (line.strip_prefix "|: markers ").and_then (rest -> rest.split_once ' ') is Some split and split.0 == named =
      break 'done Some $ split.1.trim!.to_string!
  None
```
