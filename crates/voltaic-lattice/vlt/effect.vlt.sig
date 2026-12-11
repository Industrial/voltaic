# voltaic 2 signature sidecar — generated, do not edit
label : Effect -> &str @ it shared
is_fallible : Effect -> bool @ it shared
error_type : Effect -> Option<&Ty> ! none @ it shared
region : Effect -> Option<&str> ! none @ it shared
fmt : Effect -> &mut Formatter<'_> -> Result @ it shared, f shared
ALPHABET : usize
Effect.0 field
Effect.label method
Effect.is_fallible method
Effect.error_type method
Effect.region method
Effect.fmt method
