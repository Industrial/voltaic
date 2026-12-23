# An undeclared operator

VLT0123: an operator used that this file never declared. The lexer scans every operator
spelling whether or not it is declared, so the parser reports the use, naming the
operator.

```voltaic
combined : u32 -> u32 -> u32
combined a b = a <+> b
```
