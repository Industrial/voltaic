pub fn broadcast_arrays(a: [i32; 4], b: [i32; 4]) -> [i32; 4] {
  let (l, r) = (&a, &b);
  std::array::from_fn(|i| l[i] + r[i])
}
