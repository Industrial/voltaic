# voltaic 2 signature sidecar — generated, do not edit
modelled : Model -> usize @ it shared
skipped : Model -> usize @ it shared
model : &Program -> &str -> Model ! mut held + mut pending + mut progressed + diverge @ program shared, namespace shared
assembled : &str -> &[String] -> &[Outcome] -> String @ namespace shared, emitted shared, outcomes shared
candidates : &Program -> Vec<Candidate> @ program shared
candidate : &str -> &str -> usize -> Option<usize> -> Candidate @ name shared, kind owned, item owned, member owned
member_name : &InstanceDecl -> &ClassMember -> String @ decl shared, member shared
every_method : &Program -> Vec<(String, String)> @ program shared
attempt : &Program -> &Candidate -> &Scope -> Result<Definition, String> ! fail String @ program shared, candidate shared, scope shared
plain : Result<String, String> -> Result<Definition, String> ! fail String @ text shared
member_attempt : &InstanceDecl -> &Candidate -> &Scope -> Result<Definition, String> ! fail String @ decl shared, candidate shared, scope shared
register : &mut Scope -> &Program -> &Candidate -> bool -> () @ scope shared, program shared, candidate shared, fallible shared
register_function : &mut Scope -> String -> bool -> () @ scope shared, key shared, fallible shared
register_data : &mut Scope -> &DataDecl -> () @ scope shared, decl shared
PRELUDE : &str
Outcome.name field
Outcome.kind field
Outcome.reason field
Model.text field
Model.outcomes field
Model.modelled method
Model.skipped method
Candidate.name field
Candidate.kind field
Candidate.item field
Candidate.member field
Candidate.reason field
