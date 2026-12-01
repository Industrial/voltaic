fn __vlt_both_result<A, B, E>(ma: Result<A, E>, mb: Result<B, E>) -> Result<(A, B), E> {
  let a = ma?;
  let b = mb?;
  Ok((a, b))
}

pub fn pair(x: Result<u32, String>, y: Result<u32, String>) -> Result<(u32, u32), String> {
  __vlt_both_result(x, y)
}
