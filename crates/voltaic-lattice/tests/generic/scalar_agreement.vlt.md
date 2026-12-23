# scalar_agreement

Issue #620's other half: nothing here is a conflict. A reference to a
number meets the number, a `String` meets a `&str` by deref, and a literal
takes the type its use asks for.

```voltaic
double : u64 -> u64
double n = n * 2

through : &u64 -> u64
through n = double $ *n

literal : u64
literal = double 21

shown : &String -> usize
shown text = measured text

measured : &str -> usize
measured text = text.len ()
```
