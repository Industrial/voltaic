# Io imports

A program for `rows.rs`, which solves it with Lattice and checks the case its name gives: io imports. The test concerns the effect rows Lattice infers from a program ([doc 93](<../../../../docs/93 - 95 - Effect Rows.md>)).

```voltaic
import std::collections::HashMap
import std::env::{args as arguments, current_dir}
import std::fs::read_to_string
import std::process::Command
import std::{io, time}

import tokio::fs as tfs

reads : String
reads = (read_to_string "/etc/hostname").unwrap_or_default ()

shells : bool
shells = (Command::new "true").status ().is_ok ()

asks : io::Stdin
asks = io::stdin ()

counted : usize
counted = (arguments ()).count ()

here : bool
here = (current_dir ()).is_ok ()

stamps : time::SystemTime
stamps = time::SystemTime::now ()

opens : bool
opens = (tfs::File::open "x").is_some ()

unrelated : io::Result ()
unrelated = Ok ()

counts : HashMap u8 u8
counts = HashMap::new ()

lengths : usize
lengths = usize::from $ (time::Duration::from_secs 1).as_secs ().count_ones ()
```
