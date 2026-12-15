pub fn widened(r: Result<u32, String>) -> Result<u64, usize> {
  r.map(|a| u64::from(a) + 1).map_err(|e| e.len())
}
