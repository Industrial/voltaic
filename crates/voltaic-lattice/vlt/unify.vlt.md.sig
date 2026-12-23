# voltaic 2 signature sidecar — generated, do not edit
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
