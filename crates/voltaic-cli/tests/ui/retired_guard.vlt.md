# The retired `guard`

`guard` is deleted. Its replacement is a binding's `else` tail: `guard e is Some v else …`
is `Some v = e else …`, which lowers to the same Rust let-else. [Doc 87
§5.6](<../../../../docs/87 - Voltaic 2 Surface Design.md>) is the design.

```voltaic
first_or_zero : &[u64] -> u64
first_or_zero xs = 'done
  guard = xs.is_empty ()
  guard xs.first () is Some head else
    break 'done 0
  *head
```
