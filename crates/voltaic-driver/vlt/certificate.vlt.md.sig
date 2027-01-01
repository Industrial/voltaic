# voltaic interface 1.0 — generated, do not edit
edition 4.0
certify : &str -> &Path -> &str -> Vec<Certified> ! mut unknown @ file shared, at shared, lifted shared
whole_file : &str -> &str -> Certified @ file shared, why shared
declared : &[Item] -> Vec<(Option<String>, String, FnDecl)> @ items shared
opaque_site : &Expr -> &RefCell<Vec<Expr>> -> () @ e shared, found shared
opaque_of : &FnDecl -> (Vec<String>, Option<String>) ! mut unknown @ f shared
macro_name : &Expr -> Option<String> ! none @ e shared
through_trait_object : &FnDecl -> bool @ f shared
names_dyn : &str -> bool @ text shared
runs_code : &str -> bool @ code owned
code_free : &str -> bool @ line shared
foreign_derive : &str -> bool @ code shared
derives_foreign : &str -> bool @ line shared
header : &str -> Option<String> ! none @ code shared
unpublished : &str -> String @ line shared
rust_label : &str -> String @ code shared
certificate_key : &str -> &str -> &[String] -> &[(String, String)] -> String @ package shared, version shared, features shared, files shared
field : &mut blake3::Hasher -> &str -> () @ hasher shared, text shared
certificate_text : &Certificate -> String @ c shared
plain : &str -> String @ text shared
listed : &str -> Vec<String> @ text shared
number : &str -> Option<usize> ! none @ text shared
read_certificate : &str -> Option<Certificate> ! none @ text shared
certified_line : &str -> Option<Certified> ! none @ line shared
CERTIFICATE_FORMAT : &str
Certified.file field
Certified.line field
Certified.name field
Certified.row field
Certified.unknown field
Certificate.package field
Certificate.version field
Certificate.features field
Certificate.items field
hash vh1:ffecc2ebfd32dd1c2c60846c9eb3b29a96cfa645f15da85774d000e3e55de83e Certified
hash vh1:4d3d867865d5c1b0fc9734376a6b71daa7ccdf70793ce7ce7aa0162221d7e7a4 Certificate
hash vh1:936a437c2c5612a0ed4e49730d1a6ea6a06c336eb325dde739440b88cae5dcbf CERTIFICATE_FORMAT
hash vh1:0a7d2f526b4bf5ad88c935f4a464e48d4a2b526bf74dc2c4aeff5adb851b5ed1 certify
hash vh1:930e6cba1dd46417138ef68396cbf8bc2a37602ea987ceb7b2d13c7957f6435f whole_file
hash vh1:423c2a9e8bb337b7c40843d3cf713f74e3b767e25527cda83553d228f3e054ac opaque_site
hash vh1:17e0b5d55ac25dee99f1ac55c39c099d2452232732a984f0cd5ee6c75e135cd7 runs_code
hash vh1:896211b17275b32c6c283dda2ac6168411750556757cbd4f44fcf5c961488c0e rust_label
hash vh1:7d1060af6280b143a47e1a57b0fdd39f75dede67fa2856f23a9ce17beaf8091c certificate_key
hash vh1:9723ae2141def3fced12dc2875b03782b977e9baad6f61fd867fbf30425f70e2 certificate_text
hash vh1:23a7949107a8bae205bee7af73a4b1f362b0669b1a9f4fd30818474d0bdfaf9e read_certificate
