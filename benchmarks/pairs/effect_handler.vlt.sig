# voltaic 2 signature sidecar — generated, do not edit
factor : ?0 -> u32 @ it shared
factor : Double -> u32 @ it shared
scaled : u32 -> u32 needs Scale @ n shared
doubled : u32 -> u32 @ n owned
Double.factor method
Scale.factor requires &self -> u32
