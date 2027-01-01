# voltaic interface 1.0 — generated, do not edit
edition 4.0
check : &Path -> &str -> Result<CheckOutcome, String> ! fail String + io + mut failed + mut keyed + diverge @ path shared, source shared
check_skipping : &Path -> &str -> Skip -> Result<(CheckOutcome, bool), String> ! fail String + io + mut failed + mut keyed + diverge @ path shared, source shared, skip shared
provisional : &Path -> &str -> Provisional ! io @ path owned, source owned
retired_admitted : &Path -> &str -> Option<CheckOutcome> ! none + io + mut failed @ path shared, source shared
parse_for : &Path -> &str -> bool -> Result<voltaic_ast::Program, voltaic_parser::ParseFailure> ! fail voltaic_parser::ParseFailure @ path shared, source shared, retired shared
provisional_with : &Path -> &str -> bool -> Provisional ! io @ path owned, source owned, retired shared
is_provisional : &Diagnostic -> bool @ diagnostic shared
confirmed : &[Diagnostic] -> &CheckOutcome -> Vec<Diagnostic> ! io + mut failed @ lattice shared, verdict shared
standing : &[Diagnostic] -> &CheckOutcome -> Vec<Diagnostic> @ lattice shared, verdict shared
is_final : Provisional -> bool @ it shared
skip_key : Provisional -> bool -> Option<String> ! none + io + diverge @ it shared, warm shared
is_cargo : RustcPass -> bool @ it shared
label : RustcPass -> &str @ it shared
poll : RustcPass -> Option<Result<CheckOutcome, String>> ! none + io + mut failed @ it unique
wait : RustcPass -> Result<CheckOutcome, String> ! fail String + io + mut failed @ it unique
cancel : RustcPass -> () ! io + mut failed @ it unique
with_key : RustcPass -> Option<String> -> RustcPass ! mut keyed @ it owned, wanted shared
verdict : RustcPass -> bool -> Result<CheckOutcome, String> ! fail String + io + mut failed @ it shared, succeeded shared
verdict_of : RustcPass -> bool -> Result<CheckOutcome, String> ! fail String + io + mut failed @ it shared, succeeded shared
start : Provisional -> Result<RustcPass, String> ! fail String @ pass shared
start_warm : Provisional -> Result<RustcPass, String> ! fail String + io @ pass shared
start_rustc : Ready -> Result<RustcPass, String> ! fail String + io @ ready owned
start_cargo : Ready -> PathBuf -> Result<RustcPass, String> ! fail String + io @ ready owned, root owned
cargo_project : &Path -> Option<PathBuf> ! none + io @ source shared
cargo_path : PathBuf ! io
cargo_verdict : &Ready -> &Path -> &[RustcMessage] -> &str -> bool -> Result<CheckOutcome, String> ! fail String + io + mut failed @ ready shared, root shared, messages shared, stderr shared, succeeded shared
path : ScratchDir -> &Path @ it shared
new : &str -> Result<ScratchDir, String> ! fail String + io @ tag shared
drop : ScratchDir -> () ! io @ it unique
diagnose : &Path -> &str -> &ParseFailure -> Vec<Diagnostic> @ path shared, source shared, failure shared
io_diagnostic : &str -> String -> Diagnostic @ path shared, message owned
rustc_path : Option<PathBuf> ! none + io
is_real_rustc : &Path -> bool ! io @ candidate shared
CARGO_CHECK_VARIABLE : &str
Provisional.diagnostics field
Provisional.failed field
Provisional.ready field
Provisional.is_final method
Provisional.skip_key method
Ready.program field
Ready.r#rust field
Ready.map field
Ready.path field
Ready.source field
RustcPass.child field
RustcPass.dir field
RustcPass.vrs field
RustcPass.ready field
RustcPass.project field
RustcPass.key field
RustcPass.is_cargo method
RustcPass.label method
RustcPass.poll method
RustcPass.wait method
RustcPass.cancel method
RustcPass.with_key method
RustcPass.verdict method
RustcPass.verdict_of method
RustcPass.start method
RustcPass.start_warm method
RustcPass.start_rustc method
RustcPass.start_cargo method
CheckOutcome.diagnostics field
CheckOutcome.failed field
ScratchDir.0 field
ScratchDir.path method
ScratchDir.new method
ScratchDir.drop method
instance Drop ScratchDir
hash vh1:438d054e802a4d72d4e8b99f3985d1180244f60ca08e6f15c077a6e948f3b414 check
hash vh1:27161937091ec678d975bada127deb988d899da6ac933ccae94ef87a410aa326 check_skipping
hash vh1:781df0db029af30ecd4a6523e1f0674d2cf1fd40dae5b5b358c6bfceff46aeb6 provisional
hash vh1:682b65739146e280798d94b45b767ee26fa2992f0432b53ecb6d2b14ea4b48f1 retired_admitted
hash vh1:f9bec55e897abf9d0745eeccd2ad123d16a71e28f36aa6b8449e33b217bc91a9 is_provisional
hash vh1:b2c70df8f71bf63fc22eafd6fa23150af8892bc18d448bf8ff920336b69744fd confirmed
hash vh1:40cdf145c21a988e30f8176b5abd934ee8db6cb70c8192618296fe324a920c60 standing
hash vh1:afbd8c1bc2daec55c879a317a0cfe32bc8bb65dd248c37787cfe10ef03b5c4e9 Provisional
hash vh1:5edca40fa5e43808c3848da5df0dc3421f7af7e0a05387cfa47f370beb250fc3 Provisional::is_final
hash vh1:4c4be6fecba38c205bb95b7aa17659dfa5dedee3fd2f908526ed8d087bf8c18c Provisional::skip_key
hash vh1:046f1749cec6e16b5eee3b20220cbbea8422ee863733317ead4ca42458a1fa3a RustcPass
hash vh1:ea5f00bd2cae25a09c9801a63382aab251164f7132bbfa283755bb7dbf4c654f RustcPass::is_cargo
hash vh1:66fb3e8994689280d3d9f60dfb72e93421505cc1995f0962d30a07bbd09505d6 RustcPass::label
hash vh1:3a186609e282ff8799d36e4c73328d3bfcab01d2dc94b5f79ab167dcbf86566e RustcPass::poll
hash vh1:bb8ec3ebe8c430deac30490cd0b3b8cb59a9afb19f8730c3b517087873525a16 RustcPass::wait
hash vh1:637f8f67474f29b242321dd537a7a26f8b51397a40da01abec56f40138dec51e RustcPass::cancel
hash vh1:c8917cc0fdad780785b02073db6d8f48b84197d3ac69c4ca52ba72edb0283700 RustcPass::with_key
hash vh1:c76a5711958148309489369907fcef9ca923896ecdf9d92bb62c32f1bab2497e RustcPass::start
hash vh1:dee0bd70d18e30441cbe491a3dfe55d181d72b435d78bf79ca14cb33fba2e1ec RustcPass::start_warm
hash vh1:58afc759b97c345ba8025d9c9e5f13ad88dec4b07eb8268b2a48a92e3334941e CARGO_CHECK_VARIABLE
hash vh1:a5a6f1cb4d995ce7f8fb02dacece0de1d5807754ba4cc7f56d2f1fd8c15b1d8d cargo_project
hash vh1:8040c244463c253880a26ac5d2949ddf6decbb662fa5cc3175db9422eb982cd0 CheckOutcome
hash vh1:abcb7b513954e1a26c666225d5c08b26e8e0424eeeb4e9523235f31a520e21f6 ScratchDir
hash vh1:597ff51e40c241a68550412a2fb8dd7aeb8a5acad56c14a88141d73cf8ca70ab ScratchDir::path
hash vh1:6dd81f24238a9caf7f7baaa6e2a7b18aad93fd8c8c767e0c9b14526bbe263b83 ScratchDir::new
hash vh1:0e063644805d613c9cee639b251fbbc7d3f2ba4d0c1f28ab6c0f8b8dfbe3ce14 diagnose
hash vh1:c74b78110be33bda99e13ff0de2812532747495a4ec1916e492d4e70334a2d0e io_diagnostic
hash vh1:f1ec46f8bcca63549002ebaa33487cb16ed88dd21688a58d548fe6ff710a8cd4 rustc_path
hash vh1:961c4552eb92074c26d7a0229022097ba4df8c7ae6687375eb87eb54ecb21030 is_real_rustc
