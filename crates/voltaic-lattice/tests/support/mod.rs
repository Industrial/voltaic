//! The part of the driver's name resolution that Lattice's fixtures need (#796).
//!
//! The driver reads a 4.0 program before Lattice does: a dotted chain whose head
//! is a module or a type becomes the path `a::b::c` builds
//! (`voltaic-driver/vlt/dotted.vlt.md`), and a call of a standard macro by its
//! name, `format "n is {m}"`, becomes the macro call `format! \-> …` builds, and
//! `name!` that names no standard macro becomes the call `name ()` builds
//! (`voltaic-driver/vlt/macro_names.vlt.md`). A test that solves a parsed
//! fixture with no driver in between would read the 4.0 spelling as a field
//! access and a plain call, so these harnesses run this first.
//!
//! It is the resolution order cut to what a fixture needs, not a copy of it:
//! a head is a module when it is `std`, `core`, `alloc`, `crate` or a lowercase
//! name an `import` brings in, and a type when it is capitalised and not a
//! prelude constructor. Every other head is a value and its chain is left alone.
//! A 3.x program has no dotted heads and spells its macros with `!`, so it
//! passes through unchanged.

#![allow(dead_code)]

use voltaic_ast::{
  Block, ClassMember, ClauseBody, Condition, ConditionOperand, Expr, FnDecl, Ident, Item, Program,
  Qualifier, Section, StrInterpPart,
};

const MODULES: &[&str] = &["std", "core", "alloc", "crate", "super", "self"];
const PRELUDE_VALUES: &[&str] = &["Some", "None", "Ok", "Err"];

#[derive(Clone, Copy, PartialEq, Eq)]
enum Reach {
  Modules,
  Member,
  Closed,
}

struct Scope {
  modules: Vec<String>,
  functions: Vec<String>,
  built: Vec<((usize, usize), Reach)>,
}

/// The program with its dotted paths and macro calls read as the driver reads them.
pub fn resolved(mut program: Program) -> Program {
  let mut scope = Scope {
    modules: imported_modules(&program.items),
    functions: functions(&program.items),
    built: Vec::new(),
  };
  for item in &mut program.items {
    scope.item(item);
  }
  program
}

fn imported_modules(items: &[Item]) -> Vec<String> {
  let mut found = Vec::new();
  for item in items {
    if let Item::Import(import) = item {
      if let Some(alias) = &import.alias {
        found.push(alias.text.clone());
        continue;
      }
      let path = import.path.as_str();
      let names: Vec<String> = match (path.find('{'), path.rfind('}')) {
        (Some(open), Some(close)) => path[open + 1..close]
          .split(',')
          .map(|n| {
            n.trim()
              .rsplit(" as ")
              .next()
              .unwrap_or("")
              .trim()
              .to_string()
          })
          .collect(),
        _ => vec![path.rsplit("::").next().unwrap_or(path).to_string()],
      };
      found.extend(
        names
          .into_iter()
          .filter(|n| n.chars().next().is_some_and(char::is_lowercase)),
      );
    }
  }
  found
}

fn functions(items: &[Item]) -> Vec<String> {
  items
    .iter()
    .filter_map(|item| match item {
      Item::Fn(f) => Some(f.name.text.clone()),
      _ => None,
    })
    .collect()
}

impl Scope {
  fn item(&mut self, item: &mut Item) {
    match item {
      Item::Fn(f) => self.function(f),
      Item::Instance(block) => self.members(&mut block.members),
      Item::Class(block) => self.members(&mut block.members),
      Item::Test(t) => self.block(&mut t.body),
      Item::Const(c) => self.expr(&mut c.value),
      Item::Module(m) => {
        if let Some(items) = &mut m.items {
          for inner in items {
            self.item(inner);
          }
        }
      }
      _ => {}
    }
  }

  fn members(&mut self, members: &mut [ClassMember]) {
    for member in members {
      match member {
        ClassMember::Method(f) => self.function(f),
        ClassMember::AssocConst { value: Some(v), .. } => self.expr(v),
        _ => {}
      }
    }
  }

  fn function(&mut self, f: &mut FnDecl) {
    for clause in &mut f.clauses {
      match &mut clause.body {
        ClauseBody::Plain(block) => self.block(block),
        ClauseBody::Guarded(rows) => {
          for row in rows {
            if let Some(condition) = &mut row.condition {
              self.condition(condition);
            }
            self.block(&mut row.body);
          }
        }
      }
      for stmt in &mut clause.wheres {
        self.expr(&mut stmt.expr);
      }
    }
  }

  fn block(&mut self, block: &mut Block) {
    for stmt in &mut block.stmts {
      self.expr(&mut stmt.expr);
    }
  }

  fn condition(&mut self, condition: &mut Condition) {
    for operand in &mut condition.operands {
      match operand {
        ConditionOperand::Expr(e) => self.expr(e),
        ConditionOperand::Pattern { source, .. } => self.expr(source),
      }
    }
  }

  fn all(&mut self, items: &mut [Expr]) {
    for item in items {
      self.expr(item);
    }
  }

  fn expr(&mut self, e: &mut Expr) {
    self.children(e);
    if let Some(read) = self.reading(e) {
      *e = read;
    }
  }

  fn children(&mut self, e: &mut Expr) {
    match e {
      Expr::Call { callee, args, .. } => {
        self.expr(callee);
        self.all(args);
      }
      Expr::Dot { recv, args, .. } => {
        self.expr(recv);
        self.all(args);
      }
      Expr::Field { recv, .. } => self.expr(recv),
      Expr::Index { recv, index, .. } => {
        self.expr(recv);
        self.expr(index);
      }
      Expr::Binary { lhs, rhs, .. } | Expr::UserBinary { lhs, rhs, .. } => {
        self.expr(lhs);
        self.expr(rhs);
      }
      Expr::Over {
        function, place, ..
      } => {
        self.expr(function);
        self.expr(place);
      }
      Expr::Unary { operand: inner, .. }
      | Expr::Paren { inner, .. }
      | Expr::Ascribe { inner, .. }
      | Expr::Cast { inner, .. }
      | Expr::ModeAscribe { inner, .. }
      | Expr::Is { inner, .. }
      | Expr::Try { inner, .. } => self.expr(inner),
      Expr::Lambda { body, .. } => self.expr(body),
      Expr::AsyncBlock { body, .. }
      | Expr::UnsafeBlock { body, .. }
      | Expr::TryBlock { body, .. }
      | Expr::BindBlock { body, .. }
      | Expr::Do { body, .. }
      | Expr::Block { body, .. }
      | Expr::Loop { body, .. } => self.block(body),
      Expr::StrInterp { parts, .. } => {
        for part in parts {
          if let StrInterpPart::Interp { expr, .. } = part {
            self.expr(expr);
          }
        }
      }
      Expr::Tuple { items, .. } | Expr::List { items, .. } => self.all(items),
      Expr::MacroCall { args, .. } => self.all(args),
      Expr::ArrayRepeat { value, count, .. } => {
        self.expr(value);
        self.expr(count);
      }
      Expr::Record {
        head, fields, base, ..
      } => {
        self.expr(head);
        for field in fields {
          if let Some(value) = &mut field.value {
            self.expr(value);
          }
        }
        if let Some(base) = base {
          self.expr(base);
        }
      }
      Expr::Comprehension {
        element,
        qualifiers,
        ..
      } => {
        self.expr(element);
        for qualifier in qualifiers {
          match qualifier {
            Qualifier::Draw { source, .. } => self.expr(source),
            Qualifier::Guard(g) => self.expr(g),
          }
        }
      }
      Expr::If {
        condition,
        then_block,
        r#otherwise,
        ..
      } => {
        self.condition(condition);
        self.block(then_block);
        if let Some(other) = r#otherwise {
          self.block(other);
        }
      }
      Expr::Section { section, .. } => match section {
        Section::Right { operand, .. } | Section::Left { operand, .. } => self.expr(operand),
        Section::Field(_) => {}
      },
      Expr::Case {
        scrutinee, arms, ..
      } => {
        self.expr(scrutinee);
        for arm in arms {
          if let Some(condition) = &mut arm.r#guard {
            self.condition(condition);
          }
          self.expr(&mut arm.body);
        }
      }
      Expr::Ladder { rows, .. } => {
        for row in rows {
          if let Some(condition) = &mut row.condition {
            self.condition(condition);
          }
          self.block(&mut row.body);
        }
      }
      Expr::Quantity { value, .. } => self.expr(value),
      Expr::Binding(b) => {
        self.expr(&mut b.value);
        if let Some(other) = &mut b.r#otherwise {
          self.block(other);
        }
      }
      Expr::Item { item, .. } => self.item(item),
      Expr::Return { value, .. } | Expr::Break { value, .. } => {
        if let Some(value) = value {
          self.expr(value);
        }
      }
      Expr::Draw { value, .. } | Expr::Await { value, .. } => self.expr(value),
      Expr::Assign { target, value, .. } => {
        self.expr(target);
        self.expr(value);
      }
      Expr::For { source, body, .. } => {
        self.expr(source);
        self.block(body);
      }
      _ => {}
    }
  }

  fn reading(&mut self, e: &Expr) -> Option<Expr> {
    match e {
      Expr::Field { recv, name, .. } => {
        let grown = self.grow(recv, name)?;
        self.built.push((grown.1, grown.2));
        Some(Expr::Path {
          text: grown.0,
          span: grown.1,
        })
      }
      Expr::Dot {
        recv,
        name,
        args,
        span,
      } => {
        let grown = self.grow(recv, name)?;
        Some(Expr::Call {
          callee: Box::new(Expr::Path {
            text: grown.0,
            span: grown.1,
          }),
          args: args.clone(),
          is_dollar: false,
          span: *span,
        })
      }
      Expr::Call {
        callee, args, span, ..
      } => {
        let Expr::Ident(id) = callee.as_ref() else {
          return None;
        };
        let named = id.text.as_str();
        if self.functions.iter().any(|f| f == named) || voltaic_ast::std_macro(named).is_none() {
          return None;
        }
        let kept = match args.as_slice() {
          [Expr::Unit { .. }] => Vec::new(),
          _ => args.clone(),
        };
        Some(Expr::MacroCall {
          name: named.to_string(),
          args: kept,
          span: *span,
        })
      }
      Expr::MacroCall { name, args, span }
        if args.is_empty() && voltaic_ast::std_macro(name).is_none() =>
      {
        let at = (span.0, span.1 - 1);
        let callee = if name.contains("::") {
          Expr::Path {
            text: name.clone(),
            span: at,
          }
        } else {
          Expr::Ident(Ident {
            text: name.clone(),
            span: at,
          })
        };
        Some(Expr::Call {
          callee: Box::new(callee),
          args: vec![Expr::Unit {
            span: (span.1 - 1, span.1),
          }],
          is_dollar: false,
          span: *span,
        })
      }
      _ => None,
    }
  }

  fn grow(&self, recv: &Expr, name: &Ident) -> Option<(String, (usize, usize), Reach)> {
    if name.text.starts_with(|c: char| c.is_ascii_digit()) {
      return None;
    }
    match recv {
      Expr::Ident(id) => {
        let head = id.text.as_str();
        let text = format!("{head}::{}", name.text);
        let span = (id.span.0, name.span.1);
        if MODULES.contains(&head) || self.modules.iter().any(|m| m == head) {
          Some((text, span, after_module(&name.text)))
        } else if head.starts_with(char::is_uppercase) && !PRELUDE_VALUES.contains(&head) {
          Some((text, span, Reach::Closed))
        } else {
          None
        }
      }
      Expr::Path { text, span } => {
        let reach = self
          .built
          .iter()
          .find(|b| b.0 == *span)
          .map_or(Reach::Closed, |b| b.1);
        let grown = format!("{text}::{}", name.text);
        let joined = (span.0, name.span.1);
        match reach {
          Reach::Modules => Some((grown, joined, after_module(&name.text))),
          Reach::Member => Some((grown, joined, Reach::Closed)),
          Reach::Closed => None,
        }
      }
      _ => None,
    }
  }
}

fn after_module(segment: &str) -> Reach {
  if segment.len() > 1
    && segment
      .chars()
      .all(|c| c.is_ascii_uppercase() || c == '_' || c.is_ascii_digit())
  {
    Reach::Closed
  } else if segment.starts_with(char::is_uppercase) {
    Reach::Member
  } else {
    Reach::Modules
  }
}

/// `voltaic_parser::parse_source`, then [`resolved`].
pub fn parse_source(source: &str) -> Result<Program, voltaic_parser::ParseFailure> {
  voltaic_parser::parse_source(source).map(resolved)
}
