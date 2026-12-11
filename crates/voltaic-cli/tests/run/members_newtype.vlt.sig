# voltaic 2 signature sidecar — generated, do not edit
doubled : Meters -> f64 @ self shared
plus : Meters -> f64 -> f64 @ self shared, n shared
read : Word -> u32 @ self shared
low : Word -> u16 @ self shared
main : () ! io
Meters.0 field
Meters.doubled method
Meters.plus method
Word.whole field
Word.halves field
Word.read method
Word.low method
