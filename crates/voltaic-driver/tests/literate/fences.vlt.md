Only `voltaic` and `vlt` fences count; tildes count too.

~~~vlt
one : u32
one = 1
~~~

An unlabelled fence is an illustration, marked `text` so it is never a doctest:

```
one = 1
```

A `rust` fence and an `ignore`d one stay prose as they are:

```rust
fn one() -> u32 { 1 }
```

```voltaic ignore
one = 2
```

````markdown
```voltaic
inside a longer fence, so prose
```
````

    ```voltaic
    indented four spaces: an indented code block, not a fence
    ```

```vlt,ignore
also ignored
```

```voltaic title=two
two : u32
two = 2
```

An unclosed block runs to the end of the file.

```voltaic
three : u32
three = 3
