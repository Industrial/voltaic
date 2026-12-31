//! A dependency small enough to read whole, for `voltaic sig --deny --closure`.

pub fn double(n: u32) -> u32 {
  n.wrapping_mul(2)
}

pub fn larger(a: u32, b: u32) -> u32 {
  if a > b { a } else { b }
}

pub unsafe fn read_raw(p: *const u32) -> u32 {
  unsafe { *p }
}
