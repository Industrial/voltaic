# The retired value update

`p { x = 99 }` updates a value whose type the source does not name, and Voltaic 4
retires it (#515): write the type and spread the value, `Point x: 99 ...p`, or bind a
copy and assign its field. It is `VLT0118`, and `voltaic migrate` leaves it for a hand
edit with both spellings in the note.

```voltaic
data Point
  x i32
  y i32

moved : Point -> Point
moved p = p {
  x = 99,
}
```
