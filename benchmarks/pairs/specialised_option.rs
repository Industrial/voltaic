fn __vlt_both_option<A, B>(ma: Option<A>, mb: Option<B>) -> Option<(A, B)> {
  let a = ma?;
  let b = mb?;
  Some((a, b))
}

pub fn pair_options(x: Option<u32>, y: Option<u32>) -> Option<(u32, u32)> {
  __vlt_both_option(x, y)
}
