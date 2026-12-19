pub fn header(ihl: u8, total: u16, fragment: u16) -> [u8; 8] {
  let mut out = [0u8; 8];
  out[0] = 0x40 | (ihl & 0x0F);
  out[2..4].copy_from_slice(&total.to_be_bytes());
  out[4..6].copy_from_slice(&0x1C46u16.to_be_bytes());
  let mut last = 0x4000u16;
  last |= fragment & 0x1FFF;
  out[6..8].copy_from_slice(&last.to_be_bytes());
  out
}
