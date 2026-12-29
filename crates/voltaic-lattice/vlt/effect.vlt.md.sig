# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
Effect.Fails variant 1
Effect.Absent variant 0
Effect.Suspends variant 0
Effect.Performs variant 0
Effect.Mutates variant 1
Effect.Panics variant 0
Effect.Diverges variant 0
instance Display Effect
hash vh1:27ccd59005d276aee07fee6f6208f29a4f633d3da8251a8257b55acc2c70b8c5 ALPHABET
hash vh1:9f074225e3ae26b84df540e6ed35ac9ec29b9e528fa4931685ce66af45fa40d8 Effect
hash vh1:4e755949ac6b585fd5ca33382b7109bac94288fc7382105e55724aeb9c45efed Effect::label
hash vh1:5c5bb8e055e39e12f19582fb6ccf4c6de3c538087b4591daeba11432d8138e7d Effect::is_fallible
hash vh1:66cc802e47f7fa75d76c957157d045c5fe9eac8f1983b4a23169b4ae1f390304 Effect::error_type
hash vh1:e2efb5722293d762ca4f8ead3edba9f7b21fe6201efc2d943afe7472b5235ae5 Effect::region
