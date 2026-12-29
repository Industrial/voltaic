# voltaic interface 1.0 — generated, do not edit
edition 4.0
removes : Discharge -> &Effect -> bool @ it shared, effect shared
applied : Discharge -> &Row -> Row ! mut found @ it shared, subject shared
lowering : Discharge -> &Row -> &Row -> Option<Lowering> ! none @ it shared, subject shared, fallback shared
Discharge.removes method
Discharge.applied method
Discharge.lowering method
Discharge.Fallback variant 0
Discharge.Handler variant 0
Discharge.Must variant 0
Discharge.Reify variant 0
Lowering.UnwrapOr variant 0
Lowering.UnwrapOrElse variant 0
Lowering.Match variant 0
Lowering.Unwrap variant 0
Lowering.Reified variant 0
hash vh1:7b1a4d79eedb1ca459f86bddc3d4416d18acfcc4dd33e0680c8eeefd6e142dce Discharge
hash vh1:5789ba929094e533e200a818007db4d6b3192833e176a522b51f60081ad2b08e Discharge::removes
hash vh1:ebda2c00ee7cf7762742ce3f6476f23d8c9407ff51194e703a05c853c4439873 Discharge::applied
hash vh1:c4e7008cde10cd9de6be869d6b0ed92ae0a8b1e512646bb2141cc4ccd961fdfc Discharge::lowering
hash vh1:dd7867f759a4a390b20ff065ac15e8f17df6b4db92448f2afbcb6d87c5794f73 Lowering
