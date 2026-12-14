pub fn retry_flaky(attempts: u32) -> Result<u64, String> {
  retry(attempts, flaky)
}

pub fn retry(attempts: u32, op: impl Fn(u32) -> Result<u64, String>) -> Result<u64, String> {
  let mut tried = 0;
  loop {
    let got = op(tried);
    if got.is_ok() || tried + 1 >= attempts {
      break got;
    }
    tried += 1;
  }
}

pub fn flaky(n: u32) -> Result<u64, String> {
  if n < 2 {
    Err("busy".to_string())
  } else {
    Ok(u64::from(n))
  }
}
