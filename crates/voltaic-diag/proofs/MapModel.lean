/-
  A Lean model of `render_map` and `parse_map` from
  crates/voltaic-diag/vlt/source.vlt, written by hand for Industrial/voltaic#67
  and brought to format version 2 for Industrial/voltaic#73.

  Strings are lists of characters. Three standard-library functions are
  modelled here and nothing checks those models against Rust:
  `str::lines`, `str::split(' ')` and `str::parse::<uN>`.
-/
namespace Voltaic.Diag.Map

abbrev Str := List Char

def usizeMax : Nat := 2 ^ 64 - 1
def u32Max : Nat := 2 ^ 32 - 1

/-- `export const VERSION : u32 = 2` -/
def VERSION : Nat := 2

structure Origin where
  span : Nat × Nat
  src_line : Nat
  src_col : Nat
  gen_col : Nat
  deriving DecidableEq, Repr

structure SourceMap where
  source_path : Str
  origins : List (Option Origin)
  deriving DecidableEq, Repr

/-! ## Decimal numbers: `{n}` in a format string, and `str::parse` -/

def digitChar (d : Nat) : Char := Char.ofNat (48 + d)

def showAux : Nat → Nat → Str
  | 0, n => [digitChar (n % 10)]
  | fuel + 1, n => if n < 10 then [digitChar n] else showAux fuel (n / 10) ++ [digitChar (n % 10)]

/-- What `format!("{n}")` writes for an unsigned integer. -/
def showNat (n : Nat) : Str := showAux n n

def digitValue (c : Char) : Option Nat := if c.isDigit then some (c.toNat - 48) else none

def parseStep (acc : Option Nat) (c : Char) : Option Nat :=
  match acc, digitValue c with
  | some a, some d => some (a * 10 + d)
  | _, _ => none

def parseDigits (s : Str) : Option Nat := if s = [] then none else s.foldl parseStep (some 0)

def stripPlus (s : Str) : Str := if s.head? = some '+' then s.tail else s

/-- `s.parse::<uN>()` as an `Option`: an optional `+`, at least one digit, and
    a value that fits the type. -/
def parseBounded (max : Nat) (s : Str) : Option Nat :=
  match parseDigits (stripPlus s) with
  | some n => if n ≤ max then some n else none
  | none => none

/-! ## `str::split(' ')` and `str::lines` -/

/-- `s.split(sep)`: never empty, and `""` splits to `[""]`. -/
def splitOn (sep : Char) : Str → List Str
  | [] => [[]]
  | c :: cs =>
    if c = sep then [] :: splitOn sep cs
    else match splitOn sep cs with
      | [] => [[c]]
      | first :: rest => (c :: first) :: rest

/-- `parts.join(" ")`. -/
def joinWith (sep : Char) : List Str → Str
  | [] => []
  | [only] => only
  | first :: second :: rest => first ++ sep :: joinWith sep (second :: rest)

def stripCr (s : Str) : Str := if s.getLast? = some '\r' then s.dropLast else s

/-- `s.lines()`: split at `\n`, drop one empty piece at the end, and strip one
    trailing `\r` from each line. -/
def linesOf (s : Str) : List Str :=
  let pieces := splitOn '\n' s
  let kept := if pieces.getLast? = some [] then pieces.dropLast else pieces
  kept.map stripCr

/-! ## `escape_path` and `unescape_path` -/

/-- One arm of `escape_path`'s `case ch of`. -/
def escapeChar (c : Char) : Str :=
  if c = '\\' then ['\\', '\\']
  else if c = '\n' then ['\\', 'n']
  else if c = '\r' then ['\\', 'r']
  else [c]

/-- `escape_path`: `\`, a line break and a carriage return become `\\`, `\n`
    and `\r`; every other character is written as it is. -/
def escape : Str → Str
  | [] => []
  | c :: cs => escapeChar c ++ escape cs

/-- The character after a `\` in `unescape_path`, or `none` for `_ -> return None`. -/
def unescapeCode (e : Char) : Option Char :=
  if e = '\\' then some '\\'
  else if e = 'n' then some '\n'
  else if e = 'r' then some '\r'
  else none

/-- `unescape_path`'s `while` loop. The flag is `true` just after a `\`, where
    the next `.next chars` is the escape code; the input ending there is
    `None` too. -/
def unescapeAux : Bool → Str → Option Str
  | false, [] => some []
  | true, [] => none
  | false, c :: rest =>
    if c = '\\' then unescapeAux true rest else (unescapeAux false rest).map (c :: ·)
  | true, e :: rest => (unescapeCode e).bind fun d => (unescapeAux false rest).map (d :: ·)

def unescape (s : Str) : Option Str := unescapeAux false s

/-! ## `render_map` -/

/-- One record without its line break. -/
def rowBody (n : Nat) : Option Origin → Str
  | some o =>
    showNat n ++ ' ' :: (showNat o.src_line ++ ' ' :: (showNat o.src_col ++ ' ' :: showNat o.gen_col))
  | none => showNat n ++ ' ' :: ['-']

/-- `rows` in the source is `(1 ..= len).map (\n -> case .origin n map of ...)`.
    `origin n` is `origins[n - 1]` (proved in #59), so this is the same walk
    with a counter. -/
def renderRows : Nat → List (Option Origin) → Str
  | _, [] => []
  | n, slot :: rest => rowBody n slot ++ '\n' :: renderRows (n + 1) rest

def magic : Str := "voltaic-map".toList

def headerLine (m : SourceMap) : Str :=
  magic ++ ' ' :: (showNat VERSION ++ ' ' :: escape m.source_path)

/-- `format! "voltaic-map #{VERSION} #{(escape_path (&map.source_path))}\n#{rows.concat()}"` -/
def render_map (m : SourceMap) : Str := headerLine m ++ '\n' :: renderRows 1 m.origins

/-! ## `parse_map` -/

inductive ParseError where
  | empty
  | notMap
  | noVersion
  | versionNotNumber
  | wrongVersion (found : Nat)
  | noSource
  | noLineNumber (record : Nat)
  | outOfOrder (record found : Nat)
  | badSrcLine (record : Nat)
  | badSrcCol (record : Nat)
  | badGenCol (record : Nat)
  | zero (record : Nat)
  | fieldCount (record count : Nat)
  | badEscape
  deriving DecidableEq, Repr

/-- The body of the `for` loop for one non-empty line. -/
def parseRecord (expected : Nat) (line : Str) : Except ParseError (Option Origin) :=
  let fields := splitOn ' ' line
  match fields.head?.bind (parseBounded usizeMax) with
  | none => .error (.noLineNumber expected)
  | some gen_line =>
    if gen_line ≠ expected then .error (.outOfOrder expected gen_line)
    else match fields with
      | [_, ['-']] => .ok none
      | [_, a, b, c] =>
        match parseBounded usizeMax a with
        | none => .error (.badSrcLine expected)
        | some src_line =>
          match parseBounded usizeMax b with
          | none => .error (.badSrcCol expected)
          | some src_col =>
            match parseBounded usizeMax c with
            | none => .error (.badGenCol expected)
            | some gen_col =>
              if src_line = 0 ∨ src_col = 0 ∨ gen_col = 0 then .error (.zero expected)
              else .ok (some ⟨(0, 0), src_line, src_col, gen_col⟩)
      | _ => .error (.fieldCount expected fields.length)

/-- The `for line in lines` loop: `acc` is `origins` and `i` is `.len origins`,
    so a blank line is skipped without being counted. -/
def parseRecords : Nat → List Str → List (Option Origin) → Except ParseError (List (Option Origin))
  | _, [], acc => .ok acc
  | i, line :: rest, acc =>
    if line = [] then parseRecords i rest acc
    else match parseRecord (i + 1) line with
      | .error e => .error e
      | .ok slot => parseRecords (i + 1) rest (acc ++ [slot])

/-- `if version == 1 then written else unescape_path written`: a version 1 map
    wrote its path unescaped. -/
def readPath (version : Nat) (written : Str) : Option Str :=
  if version = 1 then some written else unescape written

def parse_map (text : Str) : Except ParseError SourceMap :=
  match linesOf text with
  | [] => .error .empty
  | head :: rest =>
    match splitOn ' ' head with
    | [] => .error .notMap
    | first :: more =>
      if first ≠ magic then .error .notMap
      else match more with
        | [] => .error .noVersion
        | raw :: pathParts =>
          match parseBounded u32Max raw with
          | none => .error .versionNotNumber
          | some version =>
            if version ≠ 1 ∧ version ≠ VERSION then .error (.wrongVersion version)
            else
              let written := joinWith ' ' pathParts
              if written = [] then .error .noSource
              else match readPath version written with
                | none => .error .badEscape
                | some path =>
                  match parseRecords 0 rest [] with
                  | .error e => .error e
                  | .ok origins => .ok ⟨path, origins⟩

deriving instance DecidableEq for Except

/-! ## The file's own tests, replayed -/

def sample : SourceMap :=
  ⟨"examples/phase1.vlt".toList,
    [some ⟨(0, 0), 1, 1, 4⟩, none, some ⟨(0, 0), 2, 3, 5⟩]⟩

example : render_map sample =
    "voltaic-map 2 examples/phase1.vlt\n1 1 1 4\n2 -\n3 2 3 5\n".toList := by decide

/-- test "round trips" -/
example : parse_map (render_map sample) = .ok sample := by decide

/-- test "rejects a foreign file" -/
example : parse_map "{\"version\":3}\n".toList = .error .notMap := by decide

/-- test "rejects a future version" -/
example : parse_map "voltaic-map 99 a.vlt\n".toList = .error (.wrongVersion 99) := by decide

/-- test "rejects a header with no source" -/
example : parse_map "voltaic-map 1\n".toList = .error .noSource := by decide

/-- test "rejects records out of order" -/
example : parse_map "voltaic-map 1 a.vlt\n1 1 1 1\n3 2 1 1\n".toList =
    .error (.outOfOrder 2 3) := by decide

/-- test "rejects a malformed record" -/
example : parse_map "voltaic-map 1 a.vlt\n1 2 3\n".toList = .error (.fieldCount 1 3) := by decide

/-- test "rejects a zero column" -/
example : parse_map "voltaic-map 1 a.vlt\n1 1 0 1\n".toList = .error (.zero 1) := by decide

/-- test "parses a map with no records" -/
example : parse_map "voltaic-map 1 a.vlt\n".toList = .ok ⟨"a.vlt".toList, []⟩ := by decide

/-! ## The fixtures of crates/voltaic-diag/tests/source_map.rs, replayed -/

def twoRecords (path : String) : SourceMap := ⟨path.toList, [some ⟨(0, 0), 1, 1, 1⟩, none]⟩

/-- `line_break.map` -/
example : render_map (twoRecords "a\nb.vlt") = "voltaic-map 2 a\\nb.vlt\n1 1 1 1\n2 -\n".toList := by
  decide

/-- `every_escape.map` -/
example : parse_map (render_map (twoRecords " a\\n \r\n.vlt\\"))
    = .ok (twoRecords " a\\n \r\n.vlt\\") := by decide

/-- `version_1_backslash.map` -/
example : parse_map "voltaic-map 1 C:\\a.vlt\n1 1 1 1\n2 -\n".toList
    = .ok (twoRecords "C:\\a.vlt") := by decide

/-- `malformed_escape.map` and `trailing_backslash.map` -/
example : parse_map "voltaic-map 2 a\\q.vlt\n".toList = .error .badEscape := by decide
example : parse_map "voltaic-map 2 a.vlt\\\n".toList = .error .badEscape := by decide

/-- `blank_lines.map` -/
example : parse_map "voltaic-map 2 a.vlt\n\n1 1 1 1\n\n2 -\n\n\n3 2 3 5\n".toList
    = .ok ⟨"a.vlt".toList, [some ⟨(0, 0), 1, 1, 1⟩, none, some ⟨(0, 0), 2, 3, 5⟩]⟩ := by decide

end Voltaic.Diag.Map
