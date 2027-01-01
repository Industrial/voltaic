# voltaic interface 1.0 — generated, do not edit
edition 4.0
closure_args : &[String] -> Result<(Closure, Vec<String>), String> ! fail String + mut cache + mut manifest + mut pending + mut vouch @ args shared
closure_gate : Result<(), String> -> &[String] -> &Closure -> Result<(), String> ! fail String + io + mut offending + diverge @ own owned, denied shared, closure shared
closure_refusal : usize -> &str -> String @ count shared, shown shared
offences : &PathBuf -> &Closure -> &[String] -> Result<usize, String> ! fail String + io + mut offending + diverge @ manifest shared, closure shared, denied shared
cargo_metadata : &PathBuf -> Result<Value, String> ! fail String + io @ manifest shared
closure_of : &Value -> Result<Vec<Package>, String> ! fail String + diverge @ metadata shared
runs_in_the_crate : &Value -> bool @ dep shared
package_of : &[Value] -> &str -> &Value -> Option<Package> ! none @ listed shared, id shared, node shared
has_kind : &Value -> &str -> bool @ target shared, kind shared
certified : &Package -> &Path -> Result<Certificate, String> ! fail String + io + diverge @ package shared, store shared
save : &Path -> &Path -> &str -> Result<(), String> ! fail String + io @ dir shared, path shared, text shared
sources_of : &Package -> &[PathBuf] -> Result<Vec<(String, String)>, String> ! fail String @ package shared, files shared
certified_file : &Path -> &str -> &str -> Vec<Certified> ! io @ dir shared, relative owned, source shared
source_of : &Package -> &PathBuf -> Result<(String, String), String> ! fail String + io @ package shared, file shared
rust_files : &Path -> Vec<PathBuf> ! io + diverge @ dir shared
covers : Vouch -> &Package -> &Certified -> bool ! fail String + io + diverge @ it shared, held shared, certified shared
vouches_of : &Option<PathBuf> -> Result<Vec<Vouch>, String> ! fail String + io @ chosen shared
read_vouches : &str -> &str -> Result<Vec<Vouch>, String> ! fail String @ shown shared, text shared
vouch_line : &str -> usize -> &str -> Result<Vouch, String> ! fail String @ shown shared, line owned, text shared
Closure.manifest field
Closure.vouch field
Closure.cache field
Package.name field
Package.version field
Package.features field
Package.dir field
Package.src field
Vouch.package field
Vouch.version field
Vouch.item field
Vouch.reason field
Vouch.source field
Vouch.line field
Vouch.covers method
hash vh1:029127de6bd1e96bb56756d1275ceb518135ebb72becd34a36732a7de176f70d Closure
hash vh1:ca8fd425976020e6d82c149884fdf477594117f22d8f37f6f07f64e7b2e78279 closure_args
hash vh1:ae4901f2fb7716fa60cd9818543358cb1a2efdf98181f32879fcf0d43355e721 closure_gate
hash vh1:ef26a609f1eca26e3802ee50f90e392b295e3a35752b3fda894f418921eeca0b Package
hash vh1:fbfccd4e1fa531fd270214ffe3d2d22449b4cfa0b6be8e3dda4435a955a3c1a1 closure_of
hash vh1:5a0015644ba6ee0c5b5b5d108f3aaf66241b53dbadcd99066f66f0d854aaece1 Vouch
hash vh1:85fb0cd6865bdbeaf8b5dc1e7c01eb99c9f4b17bef147f5a53b1207063a4b3fa Vouch::covers
hash vh1:c4f487eeb938e56e7b697eaa535b1f7f24a7e909f27fd0286ff23d6c6e507c28 read_vouches
