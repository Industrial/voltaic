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
hash vh1:bb8e8ced2d2ad4452ca33bf2499a2b7add0c1a05f55ef2cd7ce01c5f1fc57bca simplify_command
hash vh1:0ea4206ac18da54d64fb182d645ebe164f537d6772f5303f53cc788b27df67f6 simplified
hash vh1:e6a81b03e3d37677aaa2b3dc441475af95cba561042ace5f29398a71500840f3 signature_at
hash vh1:a6223e5650111512277dc62e1ea5b54f65a27712278693ec69ca1596bc96512c signature_parts
hash vh1:3bd33c02ef4020cb6e25c48949617444b455bb66877244f5d8ca50c53bfd7205 without_signature
