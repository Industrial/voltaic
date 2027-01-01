# voltaic interface 1.0 — generated, do not edit
edition 4.0
drawn : Ty -> Option<Ty> ! none + diverge @ it shared
is_arrow : Ty -> bool @ it shared
is_resolved : Ty -> bool ! diverge @ it shared
spelled : Ty -> String ! diverge @ it shared
argument : Ty -> String ! diverge @ it shared
holes : Ty -> Vec<Variable> ! diverge @ it shared
collect_holes : Ty -> &mut Vec<Variable> -> () ! diverge @ it shared, out shared
hole : Variable -> Ty @ v owned
named : &str -> Ty @ name shared
applied : &str -> Vec<Ty> -> Ty @ name shared, args owned
apply : Variable -> Vec<Ty> -> Ty @ head owned, args owned
arrow : Ty -> Ty -> Ty @ from shared, to shared
tuple : Vec<Ty> -> Ty @ items owned
unit : Ty
congruent : &Ty -> &Ty -> bool ! diverge @ left shared, right shared
same_name : &str -> &str -> bool @ left shared, right shared
fmt : Ty -> &mut Formatter<'_> -> Result @ it shared, f shared
ARROW : &str
TUPLE : &str
DRAWN : &[&str]
Ty.0 field
Ty.name field
Ty.args field
Ty.head field
Ty.drawn method
Ty.is_arrow method
Ty.is_resolved method
Ty.spelled method
Ty.argument method
Ty.holes method
Ty.collect_holes method
Ty.hole method
Ty.named method
Ty.applied method
Ty.apply method
Ty.arrow method
Ty.tuple method
Ty.unit method
Ty.fmt method
Ty.Hole variant 1
Ty.Con variant 2
Ty.Nil variant 0
Ty.Apply variant 2
instance Display Ty
hash vh1:8a5ea7b93d711d4214f7f5f5b0dc8ab3fe4fe759259cfdc0a4bab45b693de6d3 ARROW
hash vh1:68fd61061e85ada7db8c71d2788584f01e2f6148a4d26a855e553b10a469ba4f TUPLE
hash vh1:1a178786ff7c7d6649168a492c4254ff6dff307edec7a89a1962d36fda809a9c Ty
hash vh1:2d34050ba1b104ef76637d4d1ec10f3913a9c08b4172bcc1fd80d7f5bb2e3adf Ty::drawn
hash vh1:39f00e35c608563da78a4c1d08bc08c223d06dc74a54850414ee943ee4a6de26 Ty::is_arrow
hash vh1:ecf506c2b078fd5642a933ad537b2d30732a8a60a33bf23772778d4370f0c8f7 Ty::is_resolved
hash vh1:59c3020b1f71453f3c53c806c794def920a39e5b527b0ecfa67d5771958933a1 Ty::spelled
hash vh1:8dfe7573c579958ae85702ca5442166b5eb48085da31b36285fb70b3e6daea83 Ty::holes
hash vh1:fdff7e015035a207d5d40de76be9d42338678774ac81dd3c6e3dde9f498b2553 Ty::hole
hash vh1:bf6370be16450eac9b8d2c1dfaaa24da63e79d1807e70345684f6c9cca4ab7f2 Ty::named
hash vh1:2b91e801c4689795a4a7d19a54809e230bc6e55e35c075661956febd3970eeaa Ty::applied
hash vh1:a48b784aab4dc2fabb0c1dc2ef7c39c9acd17432e32b4c77698fc3861a94a6a9 Ty::apply
hash vh1:ebf696903686a567df3f6617b21237e01d47254b6dd378815a84f1b178e76f3d Ty::arrow
hash vh1:9e79a45597a7309ceb4c973a7761080170a63e42999175e461d3e8bddca4d312 Ty::tuple
hash vh1:d500d8d408beb66418e24093d749be11c1039692e75793182393e2fd32db98f9 Ty::unit
hash vh1:a1127368c57704c1e0eb49d7c13478869b0085259030a4d23e197b4e2d3ec2b3 congruent
hash vh1:44bcfda54db28c4521e4909609283fd6bbdaba289f9bb56b08f37b149005560f DRAWN
