# Voltaic reference: diagnostic codes

Section `diagnostic-codes` of the Voltaic language reference: every code Voltaic reports, and what it means. Generated from `docs/GRAMMAR.md` §1, `examples/` and the diagnostic code table by `crates/voltaic-mcp/tests/reference.rs`; do not edit it by hand. Regenerate with `VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference`.

| Code | Meaning |
|---|---|
| `VLT0001` | tab indent |
| `VLT0002` | inconsistent dedent |
| `VLT0003` | unterminated string |
| `VLT0004` | unterminated raw string |
| `VLT0005` | unterminated interpolation |
| `VLT0006` | unterminated fence |
| `VLT0007` | unterminated attribute |
| `VLT0008` | unterminated byte literal |
| `VLT0009` | unknown escape |
| `VLT0010` | malformed number |
| `VLT0011` | unexpected character |
| `VLT0012` | unbalanced delimiter |
| `VLT0013` | bad quote |
| `VLT0101` | expected token |
| `VLT0102` | expected expression |
| `VLT0103` | expected name |
| `VLT0104` | expected type |
| `VLT0105` | empty body |
| `VLT0106` | module scope binding |
| `VLT0108` | ellipsis rest pattern |
| `VLT0109` | nesting too deep |
| `VLT0110` | spaced path separator |
| `VLT0111` | newtype shape |
| `VLT0112` | local test |
| `VLT0114` | reserved word |
| `VLT0115` | method call syntax |
| `VLT0116` | pipeline section |
| `VLT0117` | optional chaining |
| `VLT0118` | retired spelling |
| `VLT0119` | where group shape |
| `VLT0120` | bound clause shape |
| `VLT0121` | pattern synonym shape |
| `VLT0123` | undeclared operator |
| `VLT0124` | operator precedence |
| `VLT0125` | non associative operator |
| `VLT0126` | operator shape |
| `VLT0127` | over shape |
| `VLT0128` | signature not inferred |
| `VLT0129` | kind shape |
| `VLT0130` | instance unresolved |
| `VLT0131` | lowering shape |
| `VLT0132` | specialisation diverges |
| `VLT0133` | parameter position |
| `VLT0136` | arrow position |
| `VLT0134` | continuation capture |
| `VLT0135` | template escape |
| `VLT1001` | unwrap used |
| `VLT1002` | comment allow pragma |
| `VLT1003` | shadowed binding |
| `VLT1004` | lattice conflict |
| `VLT1005` | prefix after callee |
| `VLT1006` | legacy interpolation |
| `VLT1007` | parallel eligible |
| `VLT0044` | return in callback tail |
| `VLT0301` | reserved identifier |
| `VLT0901` | stale sidecar |
| `VLT0902` | rustdoc format |
| `VLT0908` | interface newer major |
| `VLT0909` | interface newer minor |
| `VLT0601` | mode conflict |
| `VLT0801` | refinement outside fragment |
| `VLT0802` | refinement unanswered |
| `VLT0803` | refinement unproved |
| `VLT0804` | refinement check shape |
| `VLT0811` | kani parameter |
| `VLT0812` | kani shape |
| `VLT0180` | provide shape |
| `VLT0181` | provide path |
| `VLT0182` | schema syntax |
| `VLT0183` | schema type |
| `VLT0184` | schema name |
| `VLT0805` | range literal |
| `VLT0156` | range shape |
| `VLT0501` | ambiguous name |
| `VLT0310` | missing member |
| `VLT0701` | nothing to discharge |
| `VLT0702` | two layers |
| `VLT0703` | handler without error |
| `VLT0704` | value unknown |
| `VLT0705` | effect not admitted |
| `VLT0137` | argument label |
| `VLT0138` | binary pattern shape |
| `VLT0140` | pattern test binds |
| `VLT0139` | broadcast shape |
| `VLT0141` | unit shape |
| `VLT0142` | state shape |
| `VLT0143` | record shape |
| `VLT0311` | missing field |
| `VLT0602` | linear value |
| `VLT0151` | via shape |
| `VLT0706` | async recursion |
| `VLT0707` | unawaited copy |
| `VLT0708` | copy name collision |
| `VLT0709` | unhandled effect |
| `VLT0710` | handler shape |
| `VLT0711` | fromless join |
| `VLT0713` | rename name |
| `VLT0714` | rename generated |
| `VLT0715` | rename collision |
| `VLT0716` | rename unreachable |
| `VLT0712` | refactor certificate |
| `VLT0191` | debug map missing |
| `VLT0192` | debug line unmapped |
| `VLT0193` | debug adapter missing |
| `VLT0154` | parallel shape |
| `VLT0145` | const ineligible |
| `VLT0163` | binary construction shape |
| `VLT0164` | bit value too wide |
| `VLT0165` | binary construction pattern |
| `VLT0166` | data name clash |
| `VLT0167` | wrapper unresolved |
| `VLT0160` | lazy placement |
| `VLT0161` | lazy shape |
| `VLT0903` | export type |
| `VLT0904` | export shape |
| `VLT0905` | export site |
| `VLT0906` | export class |
| `VLT0907` | export error |
| `VLT0168` | hole unsolved |
| `VLT0186` | resumable shape |
| `VLT0187` | resumable loop |
| `VLT0188` | resumable unsolved |
| `VLT0189` | double resume |
| `VLT0726` | hole unfilled |
| `VLT0197` | lift kept |
| `VLT0198` | lift unverified |
| `VLT0199` | lift input |
| `VLT0302` | field shadow |
| `VLT0172` | apply after call |
| `VLT0174` | macro ambiguous |
| `VLT0173` | glued not equal |
| `VLT0170` | or after is |
| `VLT0171` | lambda shape |
| `VLT0146` | construction shape |
| `VLT0502` | dotted head ambiguous |
| `VLT0503` | unknown dotted head |
| `VLT0717` | propagation ambiguous |
| `VLT0150` | module value not const |
| `VLT0303` | mixed pattern assignment |
| `VLT1008` | typo binding |
| `VLT0147` | from shape |
| `VLT0148` | own type class block |
| `VLT0152` | edition unknown |
