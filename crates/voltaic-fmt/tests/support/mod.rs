//! What "the same program" means once `voltaic fmt` rewrites the tree.
//!
//! Industrial/voltaic#122's F5 and E4 print `g (h x)` as `g $ h x` and
//! `.len xs` as `xs.len ()`. Each re-parses to a different tree that lowers to
//! the same Rust: F5 drops the argument's `Paren` and sets `is_dollar`, and E4
//! turns an `Expr::Call` of a method reference into an `Expr::Dot` whose
//! receiver was the call's last argument. `voltaic-cli`'s `fmt_rewrites.rs` proves
//! the Rust is the same on a fixture per position; this module lets the tests that
//! compare trees see through exactly those two differences and nothing else.
//!
//! Industrial/voltaic#121's D5 rewrites the item list too: a run of imports is
//! merged into one brace group per module path and sorted, so the same imports
//! arrive as different items in a different order. A run is therefore compared
//! as the sorted multiset of what it imports (visibility, path, alias) and of
//! the comments and attributes attached to it, which is what reaches Rust.
//!
//! It works on the tree's debug form with spans already blanked, the form every
//! one of those tests compares, so it needs no second copy of the AST: it
//! parses the debug text into a generic tree, rewrites `Call` and `Dot` nodes
//! into one spelling, and prints it back.

fn closing(text: &str, open: usize) -> usize {
  let bytes = text.as_bytes();
  let mut depth = 0usize;
  let mut quoted = false;
  let mut at = open;
  while at < bytes.len() {
    match bytes[at] {
      b'\\' if quoted => at += 1,
      b'"' => quoted = !quoted,
      b'{' | b'[' | b'(' if !quoted => depth += 1,
      b'}' | b']' | b')' if !quoted => {
        depth -= 1;
        if depth == 0 {
          return at;
        }
      }
      _ => {}
    }
    at += 1;
  }
  bytes.len() - 1
}

/// A data declaration's derive list in one spelling: `deriving (A, B)` fills the
/// declaration's `derives`, `@derive A B` is a leading attribute, and both mean
/// the same `#[derive(A, B)]`. The names move from either place into `derives`,
/// so a lost or changed derive still shows as a difference.
#[allow(dead_code)]
pub fn same_derives(debug: &str) -> String {
  const MARK: &str = "DataDecl {";
  const ATTR: &str = "Trivia { kind: Attribute, text: \"derive(";
  let mut out = String::new();
  let mut rest = debug;
  while let Some(at) = rest.find(MARK) {
    let open = at + MARK.len() - 1;
    let end = closing(rest, open);
    out.push_str(&rest[..at]);
    let mut body = rest[at..=end].to_string();
    let mut names: Vec<String> = Vec::new();
    if let Some(d) = body.find("derives: [") {
      let o = d + "derives: ".len();
      let c = closing(&body, o);
      for piece in body[o..=c].split("text: \"").skip(1) {
        if let Some(q) = piece.find('"') {
          names.push(piece[..q].to_string());
        }
      }
      body.replace_range(d..=c, "derives: []");
    }
    while let Some(a) = body.find(ATTR) {
      let o = a + "Trivia ".len();
      let c = closing(&body, o);
      let list = &body[a + ATTR.len()..];
      let list = &list[..list.find(')').unwrap_or(0)];
      names.extend(list.split(", ").map(str::to_string));
      let mut from = a;
      let mut to = c + 1;
      if body[to..].starts_with(", ") {
        to += 2;
      } else if body[..from].ends_with(", ") {
        from -= 2;
      }
      body.replace_range(from..to, "");
    }
    if !names.is_empty() {
      body = body.replacen("derives: []", &format!("derives: {names:?}"), 1);
    }
    out.push_str(&body);
    rest = &rest[end + 1..];
  }
  out.push_str(rest);
  out
}

/// The debug form of a span-blanked tree, with both rewrites folded into one
/// spelling: `is_dollar` cleared, the arguments and receiver of a call or a
/// method call without their brackets, a call of a method reference as the method
/// call it lowers to, a lone `()` argument as none, and a `$` after a call of a
/// bare name as one call with the argument appended (see [`named`]).
pub fn without_rewrites(debug: &str) -> String {
  let debug = &same_derives(debug);
  let mut parser = Parser {
    bytes: debug.as_bytes(),
    at: 0,
  };
  let mut out = String::new();
  while parser.at < parser.bytes.len() {
    let node = normalise(parser.value());
    print(&node, &mut out);
    parser.skip_space();
    if parser.at < parser.bytes.len() {
      out.push(parser.bytes[parser.at] as char);
      parser.at += 1;
    }
  }
  out
}

enum Node {
  Atom(String),
  Struct(String, Vec<(String, Node)>),
  Tuple(String, Vec<Node>),
  List(Vec<Node>),
}

struct Parser<'a> {
  bytes: &'a [u8],
  at: usize,
}

impl Parser<'_> {
  fn skip_space(&mut self) {
    while self.at < self.bytes.len() && self.bytes[self.at] == b' ' {
      self.at += 1;
    }
  }

  fn peek(&self) -> Option<u8> {
    self.bytes.get(self.at).copied()
  }

  fn quoted(&mut self, quote: u8) -> String {
    let start = self.at;
    self.at += 1;
    while let Some(b) = self.peek() {
      self.at += 1;
      if b == b'\\' {
        self.at += 1;
      } else if b == quote {
        break;
      }
    }
    String::from_utf8_lossy(&self.bytes[start..self.at.min(self.bytes.len())]).into_owned()
  }

  fn word(&mut self) -> String {
    let start = self.at;
    while let Some(b) = self.peek() {
      if b" ,:{}()[]\"".contains(&b) {
        break;
      }
      self.at += 1;
    }
    if self.at == start && self.at < self.bytes.len() {
      self.at += 1;
    }
    String::from_utf8_lossy(&self.bytes[start..self.at]).into_owned()
  }

  fn items(&mut self, close: u8) -> Vec<Node> {
    let mut found = Vec::new();
    loop {
      self.skip_space();
      match self.peek() {
        Some(b) if b == close => {
          self.at += 1;
          return found;
        }
        Some(b',') => self.at += 1,
        None => return found,
        _ => found.push(self.value()),
      }
    }
  }

  fn fields(&mut self) -> Vec<(String, Node)> {
    let mut found = Vec::new();
    loop {
      self.skip_space();
      match self.peek() {
        Some(b'}') => {
          self.at += 1;
          return found;
        }
        Some(b',') => self.at += 1,
        None => return found,
        _ => {
          let name = self.word();
          self.skip_space();
          if self.peek() == Some(b':') {
            self.at += 1;
          }
          found.push((name, self.value()));
        }
      }
    }
  }

  fn value(&mut self) -> Node {
    self.skip_space();
    match self.peek() {
      Some(b'"') => Node::Atom(self.quoted(b'"')),
      Some(b'\'') => Node::Atom(self.quoted(b'\'')),
      Some(b'[') => {
        self.at += 1;
        Node::List(self.items(b']'))
      }
      Some(b'(') => {
        self.at += 1;
        Node::Tuple(String::new(), self.items(b')'))
      }
      _ => {
        let name = self.word();
        self.skip_space();
        match self.peek() {
          Some(b'{') => {
            self.at += 1;
            Node::Struct(name, self.fields())
          }
          Some(b'(') => {
            self.at += 1;
            Node::Tuple(name, self.items(b')'))
          }
          _ => Node::Atom(name),
        }
      }
    }
  }
}

fn unparen(node: Node) -> Node {
  match node {
    Node::Struct(name, mut fields) if name == "Paren" => match take(&mut fields, "inner") {
      Some(inner) => unparen(inner),
      None => Node::Struct(name, fields),
    },
    other => other,
  }
}

fn take(fields: &mut Vec<(String, Node)>, name: &str) -> Option<Node> {
  let at = fields.iter().position(|(field, _)| field == name)?;
  Some(fields.remove(at).1)
}

fn normalise(node: Node) -> Node {
  match node {
    Node::Struct(name, fields) => {
      let fields: Vec<(String, Node)> = fields
        .into_iter()
        .map(|(field, value)| (field, normalise(value)))
        .collect();
      match name.as_str() {
        "Call" => call(fields),
        "Dot" => dot(fields),
        "TypeExpr" => Node::Struct(name, fields.into_iter().map(type_spacing).collect()),
        _ => Node::Struct(name, fields),
      }
    }
    Node::Tuple(name, items) => Node::Tuple(name, items.into_iter().map(normalise).collect()),
    Node::List(items) => Node::List(fold_imports(
      items
        .into_iter()
        .filter(|item| !is_blank_trivia(item))
        .map(normalise)
        .collect(),
    )),
    atom => atom,
  }
}

/// A type's text with the spaces around `->`, `=>` and `,` removed.
///
/// Industrial/voltaic#119's F1 prints every type with ` -> `, ` => ` and `, `,
/// and a type's text is kept as written, so `fn(u32)->u32` re-parses as
/// `fn(u32) -> u32`. Rust reads both as one type; only that spacing is folded.
fn type_spacing((field, value): (String, Node)) -> (String, Node) {
  let Node::Atom(text) = value else {
    return (field, value);
  };
  if field != "text" {
    return (field, Node::Atom(text));
  }
  let mut folded = text;
  loop {
    let mut next = folded.clone();
    for punct in ["->", "=>", ","] {
      next = next
        .replace(&format!(" {punct}"), punct)
        .replace(&format!("{punct} "), punct);
    }
    if next == folded {
      return (field, Node::Atom(folded));
    }
    folded = next;
  }
}

/// Each run of consecutive `Item::Import`s as one atom: the sorted leaves it
/// imports and the non-blank trivia attached to it.
fn fold_imports(items: Vec<Node>) -> Vec<Node> {
  let mut out = Vec::new();
  let mut run: Option<Vec<String>> = None;
  for item in items {
    match import_keys(&item) {
      Some(keys) => run.get_or_insert_with(Vec::new).extend(keys),
      None => {
        out.extend(run.take().map(imports_atom));
        out.push(item);
      }
    }
  }
  out.extend(run.map(imports_atom));
  out
}

fn imports_atom(mut keys: Vec<String>) -> Node {
  keys.sort();
  keys.dedup();
  Node::Atom(format!("Imports[{}]", keys.join("; ")))
}

fn import_keys(node: &Node) -> Option<Vec<String>> {
  let Node::Tuple(name, inner) = node else {
    return None;
  };
  let [Node::Struct(head, fields)] = inner.as_slice() else {
    return None;
  };
  if name != "Import" || head != "ImportDecl" {
    return None;
  }
  let text = |wanted: &str| {
    let mut out = String::new();
    if let Some((_, value)) = fields.iter().find(|(field, _)| field == wanted) {
      print(value, &mut out);
    }
    out
  };
  let path = text("path");
  let path = path.trim_matches('"');
  let alias = text("alias");
  let visibility = text("visibility");
  let leaves: Vec<String> = match path.strip_suffix('}').and_then(|p| p.split_once("::{")) {
    Some((prefix, inner)) if alias == "None" && !inner.contains('{') => inner
      .split(',')
      .map(str::trim)
      .filter(|leaf| !leaf.is_empty())
      .map(|leaf| match leaf {
        "self" => prefix.to_string(),
        _ => format!("{prefix}::{leaf}"),
      })
      .collect(),
    _ => vec![path.to_string()],
  };
  let mut keys: Vec<String> = leaves
    .into_iter()
    .map(|leaf| format!("import {visibility} {leaf} {alias}"))
    .collect();
  if let Some((_, Node::List(trivia))) = fields.iter().find(|(field, _)| field == "leading") {
    for trivium in trivia {
      let mut printed = String::new();
      print(trivium, &mut printed);
      if !printed.contains("BlankLines") {
        keys.push(format!("trivia {printed}"));
      }
    }
  }
  Some(keys)
}

fn call(mut fields: Vec<(String, Node)>) -> Node {
  let callee = take(&mut fields, "callee").unwrap_or(Node::Atom(String::new()));
  let mut args: Vec<Node> = match take(&mut fields, "args") {
    Some(Node::List(items)) => items.into_iter().map(unparen).collect(),
    _ => Vec::new(),
  };
  let span = take(&mut fields, "span").unwrap_or(Node::Atom("_".into()));
  let dollar = matches!(take(&mut fields, "is_dollar"), Some(Node::Atom(bit)) if bit == "true");
  let (callee, args) = match callee {
    Node::Struct(head, mut inner) if dollar && head == "Call" && named(&inner) => {
      let callee = take(&mut inner, "callee").unwrap_or(Node::Atom(String::new()));
      let mut joined = match take(&mut inner, "args") {
        Some(Node::List(items)) => items,
        _ => Vec::new(),
      };
      joined.append(&mut args);
      (callee, joined)
    }
    other => (other, args),
  };
  let mut args = args;
  match (callee, args.pop()) {
    (Node::Struct(head, mut method), Some(recv)) if head == "MethodRef" => {
      let name = take(&mut method, "name").unwrap_or(Node::Atom(String::new()));
      dot(vec![
        ("recv".into(), recv),
        ("name".into(), name),
        ("args".into(), Node::List(args)),
        ("span".into(), span),
      ])
    }
    (callee, last) => {
      args.extend(last);
      Node::Struct(
        "Call".into(),
        vec![
          ("callee".into(), callee),
          ("args".into(), Node::List(args)),
          ("is_dollar".into(), Node::Atom("false".into())),
          ("span".into(), span),
        ],
      )
    }
  }
}

/// Whether a call's callee is a bare name. F5 prints `f a (g x)` as
/// `f a $ g x` only for a function the file declares, which is always a bare
/// name, and the `$` spelling parses as a call of the call `f a`. Folding that
/// back into one call is how this module sees the two as the same program;
/// a path such as `i32::max` is never folded, so a `$` the formatter wrongly
/// put after one still shows as a difference.
fn named(call: &[(String, Node)]) -> bool {
  call.iter().any(|(field, value)| {
    field == "callee" && matches!(value, Node::Tuple(head, _) if head == "Ident")
  })
}

fn dot(mut fields: Vec<(String, Node)>) -> Node {
  let recv = take(&mut fields, "recv").map_or(Node::Atom(String::new()), unparen);
  let args = match take(&mut fields, "args") {
    Some(Node::List(items)) => {
      let items: Vec<Node> = items.into_iter().map(unparen).collect();
      let lone_unit = matches!(items.as_slice(), [Node::Struct(head, _)] if head == "Unit");
      if lone_unit { Vec::new() } else { items }
    }
    _ => Vec::new(),
  };
  let mut rebuilt = vec![("recv".to_string(), recv)];
  if let Some(name) = take(&mut fields, "name") {
    rebuilt.push(("name".into(), name));
  }
  rebuilt.push(("args".into(), Node::List(args)));
  rebuilt.extend(fields);
  Node::Struct("Dot".into(), rebuilt)
}

fn print(node: &Node, out: &mut String) {
  match node {
    Node::Atom(text) => out.push_str(text),
    Node::Struct(name, fields) => {
      out.push_str(name);
      out.push_str(" { ");
      for (i, (field, value)) in fields.iter().enumerate() {
        if i > 0 {
          out.push_str(", ");
        }
        out.push_str(field);
        out.push_str(": ");
        print(value, out);
      }
      out.push_str(" }");
    }
    Node::Tuple(name, items) => {
      out.push_str(name);
      out.push('(');
      print_list(items, out);
      out.push(')');
    }
    Node::List(items) => {
      out.push('[');
      print_list(items, out);
      out.push(']');
    }
  }
}

fn print_list(items: &[Node], out: &mut String) {
  for (i, item) in items.iter().enumerate() {
    if i > 0 {
      out.push_str(", ");
    }
    print(item, out);
  }
}

/// A `BlankLines` trivium. Blank lines between items are the formatter's
/// decision now (#130), so a program and its formatting differ in them.
fn is_blank_trivia(node: &Node) -> bool {
  let Node::Struct(name, fields) = node else {
    return false;
  };
  name == "Trivia"
    && fields.iter().any(|(field, value)| {
      field == "kind" && matches!(value, Node::Atom(kind) if kind == "BlankLines")
    })
}
