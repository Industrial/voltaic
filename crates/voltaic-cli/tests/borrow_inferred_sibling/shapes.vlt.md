# shapes

The sibling whose signatures `top.vlt.md` borrows from (#514, doc 141 §6.6): its sidecar
publishes `head : &[i64] -> i64` and `grow : &mut Vec i64 -> ()`, which is all the caller
reads.

```voltaic
pub head : &[i64] -> i64
head ys = ys[0]

pub grow : &mut Vec i64 -> ()
grow ys = ys.push 1
```
