pub fn pair(x: Result<u32, String>, y: Result<u32, String>) -> Result<(u32, u32), String> {
  let a = x?;
  let b = y?;
  Ok((a, b))
}
