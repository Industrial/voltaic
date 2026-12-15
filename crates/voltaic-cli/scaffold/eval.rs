struct __VltShow<'a, T>(&'a T);

trait __VltDebug {
  fn __vlt_debug(&self) -> Option<String>;
}

impl<T: std::fmt::Debug> __VltDebug for &__VltShow<'_, T> {
  fn __vlt_debug(&self) -> Option<String> {
    Some(format!("{:?}", self.0))
  }
}

trait __VltOpaque {
  fn __vlt_debug(&self) -> Option<String>;
}

impl<T> __VltOpaque for __VltShow<'_, T> {
  fn __vlt_debug(&self) -> Option<String> {
    None
  }
}

fn __vlt_type_name<T>(_: &T) -> String {
  let full = std::any::type_name::<T>();
  let mut out = String::new();
  let mut word = 0;
  let mut chars = full.chars().peekable();
  while let Some(c) = chars.next() {
    if c == ':' && chars.peek() == Some(&':') {
      chars.next();
      out.truncate(word);
      continue;
    }
    if !(c.is_alphanumeric() || c == '_') {
      word = out.len() + c.len_utf8();
    }
    out.push(c);
  }
  out
}

fn __vlt_report(ty: String, shown: Option<String>) {
  let Some(path) = std::env::var_os("VOLTAIC_EVAL_REPORT") else {
    return;
  };
  let text = match shown {
    Some(debug) => format!("{ty}\ndebug\n{debug}"),
    None => format!("{ty}\nopaque\n"),
  };
  let _ = std::fs::write(path, text);
}
