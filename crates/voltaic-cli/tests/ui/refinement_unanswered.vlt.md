# A refinement the solver cannot answer in time

VLT0802: a refinement the solver cannot answer in time is a diagnostic, never a pass. The
predicate is linear integer arithmetic and nothing else (doc 95 §5 criterion 3): a
four-row market split over thirty 0/1 unknowns, which Z3 cannot decide in 3 s.

```voltaic
split : i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64
split x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13 x14 x15 x16 x17 x18 x19 x20 x21 x22 x23 x24 x25 x26 x27 x28 (x29 where 68 * x0 + 88 * x1 + 17 * x2 + 98 * x3 + 27 * x4 + 45 * x5 + 41 * x6 + 22 * x7 + 10 * x8 + 61 * x9 + 52 * x10 + 59 * x11 + 58 * x12 + 87 * x13 + 75 * x14 + 68 * x15 + 33 * x16 + 12 * x17 + 61 * x18 + 96 * x19 + 91 * x20 + 65 * x21 + 71 * x22 + 96 * x23 + 81 * x24 + 96 * x25 + 12 * x26 + 44 * x27 + 61 * x28 + 14 * x29 != 854 or 43 * x0 + 50 * x1 + 76 * x2 + 51 * x3 + 34 * x4 + 82 * x5 + 23 * x6 + 83 * x7 + 66 * x8 + 79 * x9 + 92 * x10 + 33 * x11 + 45 * x12 + 82 * x13 + 97 * x14 + 12 * x15 + 15 * x16 + 92 * x17 + 33 * x18 + 21 * x19 + 4 * x20 + 73 * x21 + 65 * x22 + 29 * x23 + 87 * x24 + 90 * x25 + 58 * x26 + 30 * x27 + 10 * x28 + 35 * x29 != 795 or 64 * x0 + 9 * x1 + 53 * x2 + 37 * x3 + 95 * x4 + 20 * x5 + 28 * x6 + 74 * x7 + 57 * x8 + 8 * x9 + 56 * x10 + 19 * x11 + 78 * x12 + 50 * x13 + 30 * x14 + 27 * x15 + 91 * x16 + 66 * x17 + 29 * x18 + 36 * x19 + 32 * x20 + 97 * x21 + 65 * x22 + 98 * x23 + 89 * x24 + 11 * x25 + 80 * x26 + 98 * x27 + 55 * x28 + 88 * x29 != 820 or 72 * x0 + 84 * x1 + 11 * x2 + 46 * x3 + 74 * x4 + 89 * x5 + 80 * x6 + 56 * x7 + 29 * x8 + 54 * x9 + 88 * x10 + 21 * x11 + 2 * x12 + 6 * x13 + 56 * x14 + 47 * x15 + 39 * x16 + 74 * x17 + 92 * x18 + 94 * x19 + 34 * x20 + 69 * x21 + 29 * x22 + 59 * x23 + 51 * x24 + 31 * x25 + 73 * x26 + 82 * x27 + 62 * x28 + 38 * x29 != 821) = 0

probe : i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64
probe x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13 x14 x15 x16 x17 x18 x19 x20 x21 x22 x23 x24 x25 x26 x27 x28 x29 =
  | x0 >= 0 and x0 <= 1 and x1 >= 0 and x1 <= 1 and x2 >= 0 and x2 <= 1 and x3 >= 0 and x3 <= 1 and x4 >= 0 and x4 <= 1 and x5 >= 0 and x5 <= 1 and x6 >= 0 and x6 <= 1 and x7 >= 0 and x7 <= 1 and x8 >= 0 and x8 <= 1 and x9 >= 0 and x9 <= 1 and x10 >= 0 and x10 <= 1 and x11 >= 0 and x11 <= 1 and x12 >= 0 and x12 <= 1 and x13 >= 0 and x13 <= 1 and x14 >= 0 and x14 <= 1 and x15 >= 0 and x15 <= 1 and x16 >= 0 and x16 <= 1 and x17 >= 0 and x17 <= 1 and x18 >= 0 and x18 <= 1 and x19 >= 0 and x19 <= 1 and x20 >= 0 and x20 <= 1 and x21 >= 0 and x21 <= 1 and x22 >= 0 and x22 <= 1 and x23 >= 0 and x23 <= 1 and x24 >= 0 and x24 <= 1 and x25 >= 0 and x25 <= 1 and x26 >= 0 and x26 <= 1 and x27 >= 0 and x27 <= 1 and x28 >= 0 and x28 <= 1 and x29 >= 0 and x29 <= 1 =
    split x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13 x14 x15 x16 x17 x18 x19 x20 x21 x22 x23 x24 x25 x26 x27 x28 x29
  | _ =
    0

main : ()
main = ()
```
