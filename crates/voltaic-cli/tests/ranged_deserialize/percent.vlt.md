# percent

#600: a ranged data deriving Deserialize decodes through its checked constructor.

```voltaic
@derive Debug Clone Serialize Deserialize
data Percent = 0..=100

@derive Debug Clone
data Level = 0..=7

main : ()
main = ()
```
