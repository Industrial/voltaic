pub struct Parser<A> {
  pub value: Option<A>,
}

impl<A> Parser<A> {
  fn and_then<B>(self, f: impl FnOnce(A) -> Parser<B>) -> Parser<B> {
    match self.value {
      Some(v) => f(v),
      None => Parser { value: None },
    }
  }
}

pub fn pair_parsers(x: Parser<u32>, y: Parser<u32>) -> Parser<(u32, u32)> {
  x.and_then(move |a| {
    y.and_then(move |b| Parser {
      value: Some((a, b)),
    })
  })
}
