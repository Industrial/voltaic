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
hash vh1:31f20d47bfdd1db8615cf7d08df6091cb82d2de2a1e97802eb596d9627e59f8b simplify_command
hash vh1:74d413f5c752fd6d8542a4f25028f591e42066e9920b8f8432f361061ddae39b simplified
hash vh1:9455cf9292674ee294a30315cccdfbf7c0dbff257ed0ab7bbf9cbadd469891f2 signature_at
hash vh1:1d7d99ade4effdeb0201ee87a257cca75507f1c045277ba4a2036279bb426099 signature_parts
hash vh1:0119114d5cf943701dc4604a65ea81e9705ce6d380bec153c8dd116f1cdf0220 without_signature
