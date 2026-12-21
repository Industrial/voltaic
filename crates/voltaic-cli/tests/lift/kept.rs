// A struct that derives nothing is kept in a rust block, VLT0197.
pub struct Plain {
  pub n: u32,
}

fn get(p: &Plain) -> u32 {
  p.n
}
