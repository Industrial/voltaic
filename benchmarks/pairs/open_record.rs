struct Segment {
  start: u32,
  end: u32,
}

struct Window {
  start: u32,
  end: u32,
  #[allow(dead_code)]
  title: u32,
}

fn segment_span(r: &Segment) -> u32 {
  r.end - r.start
}

fn window_span(r: &Window) -> u32 {
  r.end - r.start
}

pub fn total(n: u32) -> u32 {
  segment_span(&Segment {
    start: n,
    end: n + 4,
  }) + window_span(&Window {
    start: n,
    end: n + 9,
    title: 0,
  })
}
