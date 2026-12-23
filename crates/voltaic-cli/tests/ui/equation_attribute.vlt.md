# An attribute on a single equation

An attribute above an equation goes on that equation's `match` arm, so on a function with
a single equation that binds plain names there is no arm to put it on: `VLT0103`.

```voltaic
@inline
double : u32 -> u32
@cfg unix
double n = n * 2
```
