# voltaic interface 1.0 — generated, do not edit
edition 4.0
is_cycle : Mismatch -> bool @ it shared
is_ground_conflict : Mismatch -> bool @ it shared
is_scalar_conflict : Mismatch -> bool ! diverge @ it shared
between : &Ty -> &Ty -> Mismatch @ left shared, right shared
cycle : Variable -> &Ty -> Mismatch @ v owned, right shared
scalar_under : &Ty -> Option<&str> ! none + diverge @ t shared
unify : &Ty -> &Ty -> &mut Substitution -> Result<(), Mismatch> ! fail Mismatch + diverge @ left shared, right shared, subst shared
may_alias : &Ty -> &Ty -> bool ! diverge @ seen shared, named shared
rename : &Ty -> &Ty -> &mut Substitution -> Result<(), Mismatch> ! fail Mismatch + diverge @ side shared, named shared, subst shared
root : &Ty -> &Substitution -> Option<Variable> ! none + diverge @ t shared, subst shared
bind : Variable -> &Ty -> &mut Substitution -> Result<(), Mismatch> ! fail Mismatch @ v owned, t owned, subst shared
unify_applied : Variable -> &[Ty] -> &Ty -> &mut Substitution -> Result<(), Mismatch> ! fail Mismatch + diverge @ head shared, args shared, other owned, subst shared
unify_constructors : &Ty -> &Ty -> &mut Substitution -> Result<(), Mismatch> ! fail Mismatch + diverge @ l owned, r owned, subst shared
unify_all : &[Ty] -> &[Ty] -> &mut Substitution -> Result<(), Mismatch> ! fail Mismatch + diverge @ left shared, right shared, subst shared
Mismatch.left field
Mismatch.right field
Mismatch.occurs field
Mismatch.is_cycle method
Mismatch.is_ground_conflict method
Mismatch.is_scalar_conflict method
Mismatch.between method
Mismatch.cycle method
hash vh1:8a7cf2fb777801221f8e62af1e5dc440eddc793cfdbb3ce86c0edbdd6a3ab673 Mismatch
hash vh1:70051a6b5eb81d7d8e886f959785f460a14bd5746438341a260942d828b7bc7c Mismatch::is_cycle
hash vh1:7f4d00450363bb974433aa37d93605749acbdcd7757910a48575a9c94d5e0b49 Mismatch::is_ground_conflict
hash vh1:27697f0f71db0f6c742c19c9f025f839dd1f53a9620f2235d412609cb0625346 Mismatch::is_scalar_conflict
hash vh1:c65b73832f4480d608efa9b8832e0c1833bd32c127fe809841eaadcdcfee697c Mismatch::between
hash vh1:0f6d6f77808b3707f83850c7756bb063ca269c841d8373e0d4191e7bfbbb482d Mismatch::cycle
hash vh1:d43b964cf65280ba5bbef10c12f701500d849da5ba40a09aab291ec19b2b13d0 unify
hash vh1:ad20659b2a1004aa5014ddb9d165272757953245fa83f8ba27037d79303bf66a unify_all
