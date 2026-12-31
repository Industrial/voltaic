// Struct constructions for `voltaic lift` to write with labels (#515).

#[derive(Debug, Clone, Copy, PartialEq)]
struct Point {
  x: i64,
  y: i64,
}

#[derive(Debug, Clone, Copy, PartialEq)]
struct Line {
  from: Point,
  to: Point,
  weight: i64,
}

fn origin() -> Point {
  Point { x: 0, y: 0 }
}

fn at(x: i64, y: i64) -> Point {
  Point { x, y }
}

fn moved(p: Point, x: i64) -> Point {
  Point { x: x + 1, ..p }
}

fn line(p: Point, weight: i64) -> Line {
  Line {
    from: Point {
      x: p.x * 2,
      y: p.y * 2,
    },
    to: moved(p, weight),
    weight: weight.wrapping_mul(weight).wrapping_add(1),
  }
}

fn main() {
  let a = at(3, 4);
  let l = line(a, 2);
  assert_eq!(l.to.x, 3);
  assert_eq!(origin().y, 0);
}
