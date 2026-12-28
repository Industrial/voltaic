# Comparable IR and assembly

Two Rust sources that mean the same thing compile to code that still differs in
names the compiler made up: SSA value names, labels, constant names. This module
compiles a source with rustc at full optimisation, cuts out one function, and renames
those names by order of first appearance, so that two texts are equal exactly when
the code is.

```voltaic
@!voltaic::propagate

import voltaic_driver.rustc_path
```

The three entry points each take a Rust source, the name of a function in it, and a
scratch directory, and answer `None` when rustc refuses the source.

- `function_ir` answers the LLVM IR of the one function, with its values renamed.
- `module_ir` answers every function body of the module, with values and the
  `@alloc_` constants renamed. It is for a source whose function calls helpers that
  are part of what is compared.
- `function_asm` answers the function's assembly with its local labels renamed.

```voltaic
pub function_ir : &str -> &str -> &Path -> Option String
function_ir source name scratch =
  text = compiled source name scratch "llvm-ir" "ll"
  Some $ alpha_renamed $ &~body_of (&text) name

pub module_ir : &str -> &str -> &Path -> Option String
module_ir source name scratch =
  text   = compiled source name scratch "llvm-ir" "ll"
  locals = alpha_renamed $ &bodies_of (&text)
  Some $ renamed_after locals "@alloc_"

pub function_asm : &str -> &str -> &Path -> Option String
function_asm source name scratch =
  text = compiled source name scratch "asm" "s"
  Some $ labels_renamed $ &listing_of (&text) name
```

`compiled` writes the source to the scratch directory, with the target function
marked by `mark_target`, and runs rustc on it with `-O`, one codegen unit and the
requested `--emit` kind. It answers the emitted file's text. The rustc it runs is the
one `voltaic_driver::rustc_path` verified.

```voltaic
pub(crate) compiled : &str -> &str -> &Path -> &str -> &str -> Option String
compiled source name scratch emit extension =
  rustc = rustc_path!
  (std.fs.create_dir_all scratch).ok!?
  input  = scratch.join (format "{name}_{extension}_probe.rs")
  output = scratch.join (format "{name}_{extension}_probe.{extension}")
  (std.fs.write (&input) (mark_target source name)).ok!?

  result = (((((((((((std.process.Command.new $ &rustc).arg "-O").arg "--edition=2021").arg "-Ccodegen-units=1").arg (format "--emit={emit}")).arg "--crate-type=lib").arg "--crate-name").arg "probe").arg "-o").arg (&output)).arg (&input)).output!.ok!
  | not result.status.success! =
    return None

  ~(std.fs.read_to_string $ &output).ok!
```

`listing_of` cuts one function out of an assembly listing: the lines from its label
to `.cfi_endproc`, without comments, blank lines and the directives that carry
positions or alignment. `strip_asm_comment` drops a line's `#` comment.

```voltaic
pub(crate) listing_of : &str -> &str -> String
listing_of text name =
  label  = format "{name}:"
  out    = String.new!
  inside = false
  mut it = text.lines!
  loop
    Some line = it.next () else break
    | not inside =
      | line == label =
        inside = true
      ()
    | _          =
      trimmed = (strip_asm_comment line).trim!
      | trimmed == ".cfi_endproc" =
        break

      | trimmed.is_empty! or trimmed.starts_with ".cfi_" or trimmed.starts_with ".p2align" or trimmed.starts_with ".loc" or trimmed.starts_with ".file" = ()
      | _                                                                                                                                               =
        out.push_str trimmed
        out.push '\n'
  out

pub(crate) strip_asm_comment : &str -> &str
strip_asm_comment line =
  | line.find '#' is Some at = (line.get (0..at)).unwrap_or line
  | line.find '#' is None    = line
```

`renamed_after` rewrites every name that follows a prefix to the index of its first
appearance, so `.LBB0_3` and `.LBB7_3` both become `.L0` where each is the first
label of its listing. `labels_renamed` is that for the assembler's `.L` labels.

```voltaic
pub(crate) labels_renamed : &str -> String
labels_renamed listing = renamed_after listing ".L"

pub(crate) renamed_after : &str -> &str -> String
renamed_after listing prefix =
  names : Vec String = Vec.new!
  out = String.with_capacity $ listing.len!
  rest = listing
  loop
    at =
      | rest.find prefix is Some a = a
      | rest.find prefix is None   =
        break
    out.push_str ((rest.get (0..at)).unwrap_or "")
    rest  = (rest.get (at + prefix.len!..rest.len!)).unwrap_or ""
    found = (rest.char_indices!.find (p -> not (p.1.is_alphanumeric! or p.1 == '_'))).map (p -> p.0)
    end   = found.unwrap_or rest.len!
    name  = (rest.get (0..end)).unwrap_or ""
    index =
      | names.iter!.position (== name) is Some i = i
      | names.iter!.position (== name) is None   =
        names.push name.to_string!
        names.len! - 1
    out.push_str (&format "{prefix}{index}")
    rest = (rest.get (end..rest.len!)).unwrap_or ""
  out.push_str rest
  out
```

`alpha_renamed` does the same for LLVM's `%` values, as `%v0`, `%v1` and so on. A
name made only of digits is left as it is, since LLVM numbers unnamed values by
position already.

```voltaic
pub(crate) alpha_renamed : &str -> String
alpha_renamed body =
  names : Vec String = Vec.new!
  out = String.with_capacity $ body.len!
  rest = body
  loop
    at =
      | rest.find '%' is Some a = a
      | rest.find '%' is None   =
        break
    out.push_str ((rest.get (0..at)).unwrap_or "")
    rest  = (rest.get (at + 1..rest.len!)).unwrap_or ""
    found = (rest.char_indices!.find (p -> not (p.1.is_alphanumeric! or p.1 == '_' or p.1 == '.' or p.1 == '-'))).map (p -> p.0)
    end   = found.unwrap_or rest.len!
    name  = (rest.get (0..end)).unwrap_or ""
    | name.chars!.all (c -> c.is_ascii_digit!) =
      out.push '%'
      out.push_str name
    | _                                        =
      index =
        | names.iter!.position (== name) is Some i = i
        | names.iter!.position (== name) is None   =
          names.push name.to_string!
          names.len! - 1
      out.push_str (&format "%v{index}")
    rest = (rest.get (end..rest.len!)).unwrap_or ""
  out.push_str rest
  out
```

`body_of` cuts one function out of LLVM IR: from the `define` line that names it to
the closing brace. The `define` line is replaced by a fixed one, because the symbol
and its attributes are not part of the comparison, and metadata lines and `!dbg`
suffixes are dropped. `bodies_of` keeps every function of the module the same way,
`define` lines included.

```voltaic
pub(crate) body_of : &str -> &str -> String
body_of text name =
  out    = String.new!
  inside = false
  mut it = text.lines!
  loop
    Some line = it.next () else break
    | line.starts_with "define" and line.contains name =
      inside = true
      out.push_str "define <symbol>\n"
      ()
    | inside                                           =
      | line == "}}" =
        break
      trimmed = line.trim!
      | trimmed.starts_with '!' =
        continue
      out.push_str (strip_debug trimmed)
      out.push '\n'
  out

pub(crate) bodies_of : &str -> String
bodies_of text =
  out    = String.new!
  inside = false
  mut it = text.lines!
  loop
    Some line = it.next () else break
    | line.starts_with "define" =
      inside = true

    | not inside = ()
    | _          =
      trimmed = line.trim!
      | trimmed.starts_with '!' = ()
      | _                       =
        out.push_str (strip_debug trimmed)
        out.push '\n'
        | line == "}}" =
          inside = false
  out
```

`mark_target` rewrites the source so the target survives optimisation under its own
name: the line that declares the function gains `#[no_mangle]` and
`#[inline(never)]`, and `pub` when it had none. `strip_debug` cuts a `, !dbg`
reference off the end of an IR line.

```voltaic
pub(crate) mark_target : &str -> &str -> String
mark_target source name =
  signature          = format "fn {name}("
  pub_signature      = format "pub {signature}"
  parts : Vec String = Vec.new!
  mut it = source.lines!
  loop
    Some line = it.next () else break
    trimmed = line.trim_start!
    | trimmed.starts_with (&signature) or trimmed.starts_with (&pub_signature) =
      body =
        | trimmed.starts_with "pub " = line.to_string!
        | _                          = format "pub {line}"
      parts.push (format "#[no_mangle]\n#[inline(never)]\n{body}")
    | _                                                                        = parts.push line.to_string!
  parts.join "\n"

pub(crate) strip_debug : &str -> &str
strip_debug line =
  | line.find ", !dbg" is Some at = (line.get (0..at)).unwrap_or line
  | line.find ", !dbg" is None    = line
```
