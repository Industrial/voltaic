# Kani harness arguments for non-scalars

`voltaic build --kani` writes a harness argument for a parameter that is not a scalar. A
plain `data` gains `#[cfg_attr(kani, derive(kani::Arbitrary))]`; a slice is a
non-deterministic slice of an arbitrary array of the bound's length, and a `Vec` is
`kani::vec::any_vec` of at most that length; a `&mut` parameter is named in
`kani::modifies`. The bound is 4 unless `--kani-bound` says otherwise.

```voltaic
@derive Debug Clone
pub data Account
  pub balance u64
  pub open    bool

pub first : &[i64] -> usize -> i64
first xs (i where i < xs.len) = xs[i]

pub total : &Account -> u64 -> u64
total a (n where n < 10) =
  | a.balance < 100 = a.balance + n
  | _               = n

pub bump : &mut u64 -> u64 -> ()
bump slot (n where n < 10) =
  *slot := n
  ()

pub zero : &mut [u8] -> usize -> ()
zero xs (i where i < xs.len) =
  xs[i] := 0
  ()

pub count : &Vec u8 -> usize -> usize
count xs (n where n <= xs.len) = xs.len () - n

pub pair : (u64, bool) -> u64 -> u64
pair p (n where n < 5) = n + p.0 % 2

pub fixed : [u8; 4] -> usize -> u8
fixed xs (i where i < 4) = xs[i]

main : ()
main =
  a = Account {
    balance = 50,
    open = true,
  }
  mut s          = 0
  mut four       = [1, 2, 3, 4]
  bytes : Vec u8 = vec! \-> 1 \-> 2
  bump (&mut s) 3
  zero (&mut four) 1
  println! \-> "{(first (&[1, 2]) 1)} {(total (&a) 1)} {s} {(count (&bytes) 0)} {(pair (1, true) 2)} {(fixed four 1)}"
  ()
```
