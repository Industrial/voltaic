// One statement whose lifted form does not build is kept on its own, and the
// rest of the function is still lifted.
fn main() {
  let mut packet: Vec<u8> = Vec::new();
  let _kind = match packet.len() {
    0 => 1,
    n if n > 2 => 3,
    _ => 2,
  };
  packet.push(1);
  if packet.len() > 2 {
    packet.push(3);
    packet.push(2);
  }
  println!("{}", packet.len());
}
