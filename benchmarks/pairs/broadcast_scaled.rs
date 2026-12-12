pub fn broadcast_scaled(prices: &[f64], rate: f64) -> f64 {
  prices.iter().map(move |x| x * rate).sum()
}
