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
hash vh1:b1ec147e336b300a04704034b649cd7b3b2b2c4eb01bf730f4930a18317d8226 EffectVariable::of_parameter
hash vh1:74cef30bf5ffb6d23ae8753752b767e8e3726f51b22a87c53d33300c8c8fb33b spelled
