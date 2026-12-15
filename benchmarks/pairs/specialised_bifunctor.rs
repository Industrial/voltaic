fn __vlt_bimap_result<A, B, C, D>(
  f: impl Fn(A) -> B,
  g: impl Fn(C) -> D,
  r: Result<A, C>,
) -> Result<B, D> {
  match r {
    Ok(a) => Ok(f(a)),
    Err(e) => Err(g(e)),
  }
}

pub fn widened(r: Result<u32, String>) -> Result<u64, usize> {
  __vlt_bimap_result(|a| u64::from(a) + 1, |e| e.len(), r)
}
