# The build cache

`compile_dir` skips a file whose output it has already produced. This module is the
cache behind that: the key a file is stored under, the store on disk, and the encoding of
the warnings kept with an entry. [doc 15, Incremental Cache](<../../../docs/15 - 10 - Incremental Cache.md>) is the design, and [doc 109, The Query Layer](<../../../docs/109 - 111 - The Query Layer.md>) covers what
else the key has to include.

`cache_key` hashes the source text, then each upstream file's path and content, then the
compiler's fingerprint. Lengths are hashed with the bytes, so two inputs cannot run
together into the same key.

```voltaic
@!voltaic::propagate

import std::path::PathBuf

pub(crate) cache_key : &str -> &[PathBuf] -> &Fingerprint -> blake3::Hash
cache_key source upstream fingerprint =
  mut hasher = blake3::Hasher::new ()
  length     = .unwrap_or u64::MAX $ u64::try_from $ source.len ()
  hasher.update (&length.to_le_bytes ())
  hasher.update (source.as_bytes ())
  hasher.update (&(.unwrap_or u64::MAX $ u64::try_from $ upstream.len ()).to_le_bytes ())
  mut it = upstream.iter ()
  loop
    Some path = it.next () else break
    shown = path.display ().to_string ()
    hasher.update (&(.unwrap_or u64::MAX $ u64::try_from $ shown.len ()).to_le_bytes ())
    hasher.update (shown.as_bytes ())
    content = (std::fs::read path).map_or_else (\_ -> blake3::hash b"") (\bytes -> blake3::hash $ &bytes)
    hasher.update (content.as_bytes ())
  hasher.update (fingerprint.as_bytes ())
  hasher.finalize ()

@cfg test
fp : Fingerprint
fp = Fingerprint::r#of b"compiler"

test "the same source and compiler give the same key"
  assert_eq! \-> cache_key "main : ()\nmain =\n" (&[]) $ &fp () \-> cache_key "main : ()\nmain =\n" (&[]) $ &fp ()

test "one changed byte changes the key"
  assert_ne! \-> cache_key "print 1\n" (&[]) $ &fp () \-> cache_key "print 2\n" (&[]) $ &fp ()

test "a different compiler changes the key"
  a = cache_key "main : ()\nmain =\n" (&[]) $ &Fingerprint::r#of b"old"
  b = cache_key "main : ()\nmain =\n" (&[]) $ &Fingerprint::r#of b"new"
  assert_ne! \-> a \-> b

test "the boundary between fields is unambiguous"
  assert_ne! \-> cache_key "ab" (&[]) $ &Fingerprint::r#of b"c" \-> cache_key "a" (&[]) $ &Fingerprint::r#of b"bc"

test "a missing upstream sidecar is part of the key"
  missing = vec! \-> PathBuf::from "/nonexistent/voltaic/a.vlt.sig"
  assert_ne! \-> cache_key "x" (&[]) $ &fp () \-> cache_key "x" (missing.as_slice ()) $ &fp ()

test "renders as hex"
  hex = (cache_key "x" (&[]) $ &fp ()).to_string ()
  assert_eq! \-> hex.len () \-> 64
  assert! \-> hex.chars ().all (\c -> c.is_ascii_hexdigit ())

@derive Debug Clone Copy PartialEq Eq
pub newtype Fingerprint = Fingerprint blake3::Hash

  pub(crate) as_bytes : &[u8; 32]
  as_bytes = it.0.as_bytes ()

pub Fingerprint::current : Self
Fingerprint::current =
  | (std::env::current_exe ()).and_then std::fs::read is Ok bytes = Fingerprint::r#of $ &bytes
  | (std::env::current_exe ()).and_then std::fs::read is Err _    = Fingerprint::r#of $ &(Fingerprint::now ()).to_le_bytes ()

Fingerprint::now : u128
Fingerprint::now = ((std::time::SystemTime::now ()).duration_since std::time::UNIX_EPOCH).map_or 0 (\d -> d.as_nanos ())

pub Fingerprint::r#of : &[u8] -> Self
Fingerprint::r#of bytes = Fingerprint $ blake3::hash bytes

test "differs for different bytes"
  assert_ne! \-> Fingerprint::r#of b"compiler-a" \-> Fingerprint::r#of b"compiler-b"

test "is stable for the same bytes"
  assert_eq! \-> Fingerprint::r#of b"same" \-> Fingerprint::r#of b"same"

test "the current compiler has a stable fingerprint"
  assert_eq! \-> Fingerprint::current () \-> Fingerprint::current ()
```

A `CacheReporter` is told, per file, whether the cache answered. `Silent` is the reporter
that ignores it.

```voltaic
pub class CacheReporter
  report : &Self -> &str -> bool -> ()

@cfg test
data Collect (std::cell::RefCell (Vec String))

@cfg test
instance CacheReporter Collect
  report it label hit =
    outcome =
      | hit = "HIT"
      | _   = "MISS"
    it.0.borrow_mut ().push (format! \-> "{label} {outcome}")
    ()

test "a reporter sees both outcomes"
  collect = Collect $ std::cell::RefCell::new $ Vec::new ()
  collect.report "a.vlt" false
  collect.report "a.vlt" true
  assert_eq! \-> collect.0.borrow ().as_slice () \-> ["a.vlt MISS", "a.vlt HIT"]

pub data Silent = Silent

report (it Silent) _label _hit = ()

test "accepts everything and says nothing"
  Silent.report "a.vlt" true
  Silent.report "a.vlt" false
```

`Store` is a directory. An entry is four files named for the key: the Rust, its source
map, the warnings and an optional artifact. `get` returns an entry only when the map
parses and the warnings carry the current header, so a damaged or outdated entry is a
miss. `put` writes the four files.

```voltaic
pub(crate) data Store
  dir PathBuf

  paths : &blake3::Hash -> (PathBuf, PathBuf, PathBuf, PathBuf)
  paths key =
    rust_path     = dir.join (format! \-> "{key}.rs")
    map_path      = dir.join (format! \-> "{key}.rs.map")
    warnings_path = dir.join (format! \-> "{key}.warnings")
    artifact_path = dir.join (format! \-> "{key}.artifact")
    (rust_path, map_path, warnings_path, artifact_path)

  pub(crate) get : &blake3::Hash -> Option Cached
  get key =
    found    = it.paths key
    text     = (std::fs::read_to_string found.0).ok ()
    map      = (std::fs::read_to_string found.1).ok ()
    warnings = (std::fs::read_to_string found.2).ok ()
    (voltaic_diag::parse_map $ &map).ok ()?
    | !warnings.starts_with WARNINGS_HEADER =
      return None
    Some (Cached {
      r#rust = text,
      map,
      warnings,
      artifact = (std::fs::read_to_string found.3).unwrap_or_default (),
    })

  pub(crate) put : &blake3::Hash -> &Cached -> ()
  put key cached =
    | (std::fs::create_dir_all $ &dir).is_err () =
      return ()
    found = it.paths key
    | (std::fs::write (&found.1) (&cached.map)).is_err () =
      return ()

    | (std::fs::write (&found.2) (&cached.warnings)).is_err () =
      _dropped = (std::fs::remove_file $ &found.1).ok ()
      return ()

    | !cached.artifact.is_empty () && (std::fs::write (&found.3) (&cached.artifact)).is_err () =
      _dropped = (std::fs::remove_file $ &found.1).ok ()
      return ()

    | (std::fs::write (&found.0) (&cached.r#rust)).is_err () =
      _dropped = (std::fs::remove_file $ &found.1).ok ()
    ()

pub(crate) Store::new : &Path -> Self
Store::new out = Store {
  dir = out.join ".voltaic-cache",
}

pub(crate) Store::at : &Path -> Self
Store::at dir = Store {
  dir = dir.to_path_buf (),
}

@cfg test
static NEXT : std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new 0

@cfg test
data Dir std::path::PathBuf

@cfg test
instance Dir
  new : &str -> Self
  new tag =
    n   = NEXT.fetch_add 1 std::sync::atomic::Ordering::Relaxed
    pid = std::process::id ()
    dir = (std::env::temp_dir ()).join (format! \-> "voltaic-store-{tag}-{pid}-{n}")
    .expect "should create" $ std::fs::create_dir_all $ &dir
    Dir dir

@cfg test
instance Drop Dir
  drop : &mut Self -> ()
  drop it =
    _dropped = (std::fs::remove_dir_all $ &it.0).ok ()
    ()

@cfg test
entry : Cached
entry = Cached {
  r#rust = "fn main() {{}}\n".to_string (),
  map = "voltaic-map 1 a.vlt\n1 1 1 1\n".to_string (),
  warnings = encode_warnings $ &[],
  artifact = String::new (),
}

test "a stored entry comes back"
  dir   = Dir::new "roundtrip"
  store = Store::new $ &dir.0
  key   = blake3::hash b"k"
  assert_eq! \-> store.get (&key) \-> None \-> "nothing is cached yet"
  store.put (&key) (&entry ())
  assert_eq! \-> store.get (&key) \-> Some $ entry ()

test "an unknown key is a miss"
  dir   = Dir::new "unknown"
  store = Store::new $ &dir.0
  store.put (&blake3::hash b"a") (&entry ())
  assert_eq! \-> store.get (&blake3::hash b"b") \-> None

test "a corrupt map is a miss"
  dir   = Dir::new "corrupt"
  store = Store::new $ &dir.0
  key   = blake3::hash b"k"
  store.put (&key) (&entry ())

  found = store.paths (&key)
  .expect "should overwrite" $ std::fs::write (&found.1) "not a voltaic map at all\n"
  assert_eq! \-> store.get (&key) \-> None

test "a half written entry is a miss"
  dir   = Dir::new "half"
  store = Store::new $ &dir.0
  key   = blake3::hash b"k"
  store.put (&key) (&entry ())

  found = store.paths (&key)
  .expect "should remove" $ std::fs::remove_file $ &found.0
  assert_eq! \-> store.get (&key) \-> None

test "an entry without its warnings is a miss"
  dir   = Dir::new "warnings"
  store = Store::new $ &dir.0
  key   = blake3::hash b"k"
  store.put (&key) (&entry ())

  found = store.paths (&key)
  .expect "should remove" $ std::fs::remove_file $ &found.2
  assert_eq! \-> store.get (&key) \-> None

test "an unwritable store is simply always a miss"
  store = Store::new $ std::path::Path::new "/proc/nonexistent-voltaic"
  key   = blake3::hash b"k"
  store.put (&key) (&entry ())
  assert_eq! \-> store.get (&key) \-> None
```

`Cached` is one entry, each part as text.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Cached
  pub(crate) r#rust   String
  pub(crate) map      String
  pub(crate) warnings String
  pub(crate) artifact String

const WARNINGS_HEADER : &str = "voltaic-warnings 1\n"
```

Warnings are stored one per line under a version header, with tabs and newlines in a
field escaped. `decode_warnings` reads them back against the path and source of the
current build, and returns `None` when the text is not in this format.

```voltaic
pub(crate) encode_warnings : &[Diagnostic] -> String
encode_warnings warnings =
  mut out = WARNINGS_HEADER.to_string ()
  mut it = warnings.iter ()
  loop
    Some d = it.next () else break
    severity =
      | d.severity == Severity::Error = "E"
      | _                             = "W"
    out.push_str (&format! \-> "d {severity} {(d.span.0)} {(d.span.1)} {(d.code.text ())}\n")
    out.push_str (&format! \-> "m {(escape_field $ &d.message)}\n")
    | d.help.as_deref () is Some help = out.push_str (&format! \-> "h {(escape_field help)}\n")
    mut notes = d.notes.iter ()
    loop
      Some note = notes.next () else break
      out.push_str (&format! \-> "n {(escape_field note)}\n")
    mut related = d.related.iter ()
    loop
      Some pair = related.next () else break
      out.push_str (&format! \-> "r {(pair.0.0)} {(pair.0.1)} {(escape_field $ &pair.1)}\n")
  out

pub(crate) decode_warnings : &str -> &str -> &str -> Option (Vec Diagnostic)
decode_warnings text path source =
  body = text.strip_prefix WARNINGS_HEADER
  mut found : Vec Diagnostic = Vec::new ()
  mut lines = body.lines ()
  loop
    Some line = lines.next () else break
    pair = line.split_once ' '
    | pair.0 == "d" =
      opened = opening pair.1 path source
      found.push opened
      continue
    last = found.last_mut ()?
    | pair.0 == "m" =
      last.message := unescape_field pair.1
    | pair.0 == "h" =
      last.help := Some $ unescape_field pair.1
    | pair.0 == "n" = last.notes.push (unescape_field pair.1)
    | pair.0 == "r" =
      fields : Vec (&str) = (pair.1.splitn 3 ' ').collect ()
      | fields.len () != 3 =
        return None
      start : usize = fields[0].parse ().ok ()
      end : usize   = fields[1].parse ().ok ()
      last.related.push ((start, end), unescape_field fields[2])
    | _             =
      return None
  Some found

opening : &str -> &str -> &str -> Option Diagnostic
opening header path source =
  fields : Vec (&str) = (header.split ' ').collect ()
  | fields.len () != 4 =
    return None
  severity =
    | fields[0] == "E" = Severity::Error
    | _                = Severity::Warning
  start : usize = fields[1].parse ().ok ()
  end : usize   = fields[2].parse ().ok ()
  written       = fields[3]
  code          = ((Code::all ()).iter ().find (\c -> c.text () == written)).map_or_else (\-> DiagnosticCode::Foreign $ written.to_string ()) (\c -> DiagnosticCode::Voltaic $ *c)
  Some (Diagnostic {
    code,
    severity,
    message = String::new (),
    span = (start, end),
    related = Vec::new (),
    notes = Vec::new (),
    help = None,
    path = path.to_string (),
    source = source.to_string (),
  })

escape_field : &str -> String
escape_field text = ((text.replace "\\" "\\\\").replace "\n" "\\n").replace "\r" "\\r"

unescape_field : &str -> String
unescape_field text =
  mut out   = String::new ()
  mut chars = text.chars ()
  loop
    Some c = chars.next () else break
    | c != '\\' =
      out.push c
      continue
    escaped = chars.next ()
    | escaped == Some 'n'   = out.push '\n'
    | escaped == Some 'r'   = out.push '\r'
    | escaped is Some other = out.push other
  out

@cfg test
warned : Diagnostic
warned = Diagnostic {
  code = DiagnosticCode::Voltaic Code::UnwrapUsed,
  severity = Severity::Warning,
  message = "a message\nover two lines with a \\ in it".to_string (),
  span = (3, 9),
  related = vec! \-> ((1, 2), "first".to_string ()),
  notes = vec! \-> "a note".to_string (),
  help = Some $ "some help".to_string (),
  path = "a.vlt".to_string (),
  source = "x = y.unwrap ()\n".to_string (),
}

test "stored warnings come back as they were"
  written = encode_warnings $ &[warned (), warned ()]
  back    = (decode_warnings (&written) "a.vlt" "x = y.unwrap ()\n").expect "should decode"
  assert_eq! \-> back.len () \-> 2
  assert_eq! \-> back[1].message \-> (warned ()).message
  assert_eq! \-> back[1].code \-> (warned ()).code
  assert_eq! \-> back[1].span \-> (warned ()).span
  assert_eq! \-> back[1].related \-> (warned ()).related
  assert_eq! \-> back[1].notes \-> (warned ()).notes
  assert_eq! \-> back[1].help \-> (warned ()).help
  assert_eq! \-> back[1].severity \-> Severity::Warning

test "a foreign code survives the trip"
  mut foreign = warned ()
  foreign.code := DiagnosticCode::Foreign $ "E0308".to_string ()
  written = encode_warnings $ &[foreign]
  back    = (decode_warnings (&written) "a.vlt" "").expect "should decode"
  assert_eq! \-> back[0].code \-> DiagnosticCode::Foreign $ "E0308".to_string ()

test "no warnings is an empty list, and garbage is refused"
  none = encode_warnings $ &[]
  assert_eq! \-> (decode_warnings (&none) "a.vlt" "").map (\w -> w.len ()) \-> Some 0
  assert! \-> (decode_warnings "not warnings\n" "a.vlt" "").is_none ()
  assert! \-> (decode_warnings "voltaic-warnings 1\nm orphan\n" "a.vlt" "").is_none ()
```
