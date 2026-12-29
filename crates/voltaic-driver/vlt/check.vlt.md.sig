# voltaic interface 1.0 — generated, do not edit
edition 4.0
check : &Path -> &str -> Result<CheckOutcome, String> ! fail String + io + mut failed + mut keyed + diverge @ path shared, source shared
check_skipping : &Path -> &str -> Skip -> Result<(CheckOutcome, bool), String> ! fail String + io + mut failed + mut keyed + diverge @ path shared, source shared, skip shared
provisional : &Path -> &str -> Provisional ! io @ path owned, source owned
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
hash vh1:a010693a6f2f7d21570b880ddc63e00481be97c84432a4780ed208ddf4452c21 check
hash vh1:e9b4ac18d31927884cce9b0d4ef072e208eadf1f8f2e754fb996cf93cb0e443c check_skipping
hash vh1:e9515c27a34d8ee507cf02eb4b96305317fd4beb93dd9b73e4bfdf17d60ead3d provisional
hash vh1:f9bec55e897abf9d0745eeccd2ad123d16a71e28f36aa6b8449e33b217bc91a9 is_provisional
hash vh1:b2c70df8f71bf63fc22eafd6fa23150af8892bc18d448bf8ff920336b69744fd confirmed
hash vh1:40cdf145c21a988e30f8176b5abd934ee8db6cb70c8192618296fe324a920c60 standing
hash vh1:afbd8c1bc2daec55c879a317a0cfe32bc8bb65dd248c37787cfe10ef03b5c4e9 Provisional
hash vh1:5edca40fa5e43808c3848da5df0dc3421f7af7e0a05387cfa47f370beb250fc3 Provisional::is_final
hash vh1:9560698cfe2463942407882c57f1dc16a74d0182ae8f9d200f062c68ee17b8ec Provisional::skip_key
hash vh1:046f1749cec6e16b5eee3b20220cbbea8422ee863733317ead4ca42458a1fa3a RustcPass
hash vh1:ea5f00bd2cae25a09c9801a63382aab251164f7132bbfa283755bb7dbf4c654f RustcPass::is_cargo
hash vh1:66fb3e8994689280d3d9f60dfb72e93421505cc1995f0962d30a07bbd09505d6 RustcPass::label
hash vh1:a37e89f2803a8fb100ee649bc9310bf0c94c6b3bc38a3b3d9387ce3dd1f0e084 RustcPass::poll
hash vh1:4892296e23dea453d6cb6caac1d02e543bac59a1eb3d7af8e4f98480220e79b6 RustcPass::wait
hash vh1:66b7e91d95538d5edf83282b9913085f338cd44aeae25510eb959d8bb6388710 RustcPass::cancel
hash vh1:4691c114ade9dbb19ba2fb2b7ed636d303d57aa86773231eb682a991606d2d56 RustcPass::with_key
hash vh1:290f90ecf973bfedaeaa7457f114a7207893b1f50af1ac1eb3651497b93d99d1 RustcPass::start
hash vh1:7cd2a01a764363e692bbf19abcd511f1801ff6c36091d267ce4f9ea8fde90eb3 RustcPass::start_warm
hash vh1:58afc759b97c345ba8025d9c9e5f13ad88dec4b07eb8268b2a48a92e3334941e CARGO_CHECK_VARIABLE
hash vh1:d833eb8480a69bf13511b8ad4af9d2ac8c18df0058358b8813b03fac9e7aab34 cargo_project
hash vh1:8040c244463c253880a26ac5d2949ddf6decbb662fa5cc3175db9422eb982cd0 CheckOutcome
hash vh1:abcb7b513954e1a26c666225d5c08b26e8e0424eeeb4e9523235f31a520e21f6 ScratchDir
hash vh1:597ff51e40c241a68550412a2fb8dd7aeb8a5acad56c14a88141d73cf8ca70ab ScratchDir::path
hash vh1:6dd81f24238a9caf7f7baaa6e2a7b18aad93fd8c8c767e0c9b14526bbe263b83 ScratchDir::new
hash vh1:0e063644805d613c9cee639b251fbbc7d3f2ba4d0c1f28ab6c0f8b8dfbe3ce14 diagnose
hash vh1:c74b78110be33bda99e13ff0de2812532747495a4ec1916e492d4e70334a2d0e io_diagnostic
hash vh1:6997281eb4c2d2294d5877b5a1a944f6f4a96ca4aed77403382720e8f1ffadec rustc_path
hash vh1:2daaee7e4308b21bc6242d406c46cfc6b1ce232cba2f2d41d550e0856a0d9a53 is_real_rustc
