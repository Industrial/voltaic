# voltaic interface 1.0 — generated, do not edit
edition 4.0
simplify_command : &[PathBuf] -> bool -> Result<(), String> ! fail String + io + mut current + mut deleted + mut end + mut exported + mut from + mut rest + mut written + diverge @ files shared, dry_run shared
simplified : &Path -> &str -> Result<Simplified, String> ! fail String + mut current + mut deleted + mut end + mut exported + mut from + mut rest + mut written + diverge @ path shared, source shared
keeps_the_rust : &Path -> &str -> &str -> bool @ path shared, before shared, candidate shared
signature_at : &str -> usize -> Option<usize> ! none @ text shared, from shared
is_signature : &[&str] -> usize -> bool ! mut end + mut exported + mut rest @ lines shared, index shared
signature_parts : &str -> Option<Head> ! none + mut end + mut exported + mut rest @ line shared
in_instance : &[&str] -> usize -> bool @ lines shared, index shared
without_signature : &str -> usize -> String ! mut end + mut exported + mut rest @ text shared, at shared
Simplified.text field
Simplified.written field
Simplified.deleted field
Head.pad field
Head.exported field
Head.name field
hash vh1:505a658073f6488b87ab186a7f3219dd36299ed8956a44b02f6bf4f50c98cfff Simplified
hash vh1:7c92c6942937308c9d0ac4778e8ba6436bb120025e16fa5eeee08905e272c6d5 Head
hash vh1:e9eb85c2b4c95c3602a993372501bbcd239ee6aac04d544bad48ba0b23b13112 simplify_command
hash vh1:83eab0ba1ef43a25c9f6b19587339e91e095bdc8eeb15247257328ba5a08592c simplified
hash vh1:835ffc3ea024aef43d79fe9b2687ba0c4b19c1a39ad47872ba9728bd4c9386f9 signature_at
hash vh1:f32b7cffdaaf87d452172d601a0909e8da974228a44d335caca561c48c778217 signature_parts
hash vh1:f09f46b5b8a2842230df3dd06335c752ccad5b321aaf80dad129b0d81c1b19e8 without_signature
