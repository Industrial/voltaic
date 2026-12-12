struct Door {
  opened: u32,
}

impl Door {
  fn open(self) -> Door {
    Door {
      opened: self.opened + 1,
    }
  }
}

fn shut(opened: u32) -> Door {
  Door { opened }
}

pub fn times_opened(n: u32) -> u32 {
  shut(n).open().opened
}
