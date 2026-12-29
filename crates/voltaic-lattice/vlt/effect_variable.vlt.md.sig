# voltaic interface 1.0 — generated, do not edit
edition 4.0
of_parameter : &str -> usize -> usize -> EffectVariable @ owner shared, index owned, rank owned
spelled : usize -> String @ rank shared
fmt : EffectVariable -> &mut Formatter<'_> -> Result @ it shared, f shared
EffectVariable.owner field
EffectVariable.index field
EffectVariable.name field
EffectVariable.of_parameter method
EffectVariable.fmt method
instance Display EffectVariable
hash vh1:038655ef6aa9e0b58e4d95b3c65f2c59a4ef366636de76569727540507b794ec EffectVariable
hash vh1:a1e29264cc160bc884a132fc2a09756d48fc4cc299065f0422bb73eff3b75ee6 EffectVariable::of_parameter
hash vh1:877ce494fdaa007130df1844f2eec944908e3b6837ce60eee3e3041c51d02d4f spelled
