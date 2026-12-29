# voltaic interface 1.0 — generated, do not edit
edition 4.0
scaled : u8 -> u32 @ n shared
boost : Percent -> u32 @ p shared
parsed : u8 -> u32 @ raw shared
main : () ! io
Percent.0 field
Percent refines it.0 >= 0 and it.0 <= 100 by Percent::new
scaled requires n <= 100
