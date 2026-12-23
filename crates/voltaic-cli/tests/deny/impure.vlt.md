# impure

Declarations that read the filesystem: `hostname` reads `/etc/hostname` and so carries `io`, and `greeting` carries it through `hostname`. `twice` is pure. The deny test checks which definitions the gate names, with file, line and row.

```voltaic
hostname : String
hostname = (std::fs::read_to_string "/etc/hostname").unwrap_or_default ()

greeting : String
greeting = hostname

twice : u64 -> u64
twice n = n + n
```
