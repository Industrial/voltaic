pub trait Scale {
  fn factor(&self) -> u32;
}

pub struct Double;

impl Scale for Double {
  fn factor(&self) -> u32 {
    2
  }
}

fn scaled(n: u32, scale: &impl Scale) -> u32 {
  n * scale.factor()
}

pub fn doubled(n: u32) -> u32 {
  scaled(n, &Double)
}
