# voltaic interface 1.0 — generated, do not edit
edition 4.0
factor : ?0 -> u32 @ it shared
factor : Double -> u32 @ it shared
scaled : u32 -> u32 needs Scale @ n shared
doubled : u32 -> u32 @ n owned
Double.factor method
instance Scale Double
Scale.factor requires &self -> u32
hash vh1:2f4b9c04ef3af58b25330a549b5f0db6bbdc8140f2125e9a00510df18d5080a6 doubled
