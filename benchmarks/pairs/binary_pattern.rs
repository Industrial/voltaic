pub fn header(bytes: &[u8]) -> u64 {
  match bytes {
    [first @ 0x40..=0x4F, _, t0, t1, _, _, f0, f1, ttl, ..] => {
      let ihl = first & 0x0F;
      let total = u16::from_be_bytes([*t0, *t1]);
      let flags = (u16::from_be_bytes([*f0, *f1]) >> 13) as u8;
      let fragment = u16::from_be_bytes([*f0, *f1]) & 0x1FFF;
      let ttl = *ttl;
      ihl as u64 + total as u64 + flags as u64 + fragment as u64 + ttl as u64
    }
    _ => 0,
  }
}
