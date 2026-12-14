pub fn mix(p: u8) -> u32 {
  let half: u8 = 50;
  u32::from(p) + u32::from(half)
}
