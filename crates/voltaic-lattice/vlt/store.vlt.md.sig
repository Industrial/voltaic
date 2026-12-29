# voltaic interface 1.0 — generated, do not edit
edition 4.0
push : Store -> Obligation -> Provenance -> usize ! none @ it unique, obligation shared, provenance shared
require : Store -> Obligation -> Span -> Reason -> usize ! none @ it unique, obligation owned, span owned, reason owned
require_from : Store -> usize -> Obligation -> Span -> Reason -> usize ! none @ it unique, parent owned, obligation owned, span owned, reason owned
at : Store -> usize -> Option<&Constraint> ! none @ it shared, index shared
site : Store -> Span -> Ty -> () ! none @ it unique, span shared, constructor shared
bind : Store -> &str -> Span -> Ty -> crate::query::Site -> Span -> () ! none @ it unique, name shared, span owned, held owned, site owned, visible owned
let_bound : Store -> &Binding -> () ! mut found @ it unique, binding shared
chain : Store -> usize -> Vec<Provenance> ! none + mut cursor + diverge @ it shared, index shared
chain_indices : Store -> usize -> Vec<usize> ! none + mut cursor + diverge @ it shared, index shared
fresh : Store -> Variable ! mut it @ it unique
fresh_hole : Store -> Ty ! mut it @ it unique
len : Store -> usize @ it shared
is_empty : Store -> bool @ it shared
variables : Store -> u32 @ it shared
all : Store -> &[Constraint] @ it shared
sites : Store -> &[crate::instantiation::Instantiation] @ it shared
locals : Store -> &[crate::query::Local] @ it shared
broadcast : Store -> crate::broadcast::Broadcast -> () ! none @ it unique, found shared
broadcasts : Store -> &[crate::broadcast::Broadcast] @ it shared
literal_hole : Store -> Span -> Ty ! none + mut it @ it unique, span owned
literals : Store -> &[(Span, Ty)] @ it shared
record : Store -> Span -> Ty -> () ! none @ it unique, span owned, shape owned
records : Store -> &[(Span, Ty)] @ it shared
typed : Store -> Span -> Ty -> () ! none @ it unique, span owned, seen owned
expressions : Store -> &[(Span, Ty)] @ it shared
used : Store -> &str -> Span -> Vec<(String, Ty)> -> () ! none @ it unique, function shared, span owned, variables owned
uses : Store -> &[crate::instantiation::Use] @ it shared
new : Store
measuring : &[voltaic_ast::Dimension] -> Store @ units shared
binds : &str -> bool @ name shared
Store.constraints field
Store.next field
Store.sites field
Store.locals field
Store.broadcasts field
Store.units field
Store.uses field
Store.literals field
Store.records field
Store.expressions field
Store.push method
Store.require method
Store.require_from method
Store.at method
Store.site method
Store.bind method
Store.let_bound method
Store.chain method
Store.chain_indices method
Store.fresh method
Store.fresh_hole method
Store.len method
Store.is_empty method
Store.variables method
Store.all method
Store.sites method
Store.locals method
Store.broadcast method
Store.broadcasts method
Store.literal_hole method
Store.literals method
Store.record method
Store.records method
Store.typed method
Store.expressions method
Store.used method
Store.uses method
Store.new method
Store.measuring method
hash vh1:5feac977669627978880dc0797cefb3ab762c89d2b68a52bd74cb734fae2ff8d Store
hash vh1:abe0d119893fa317369eb5643d27a0d76be18518579c576ecdc91b3dafbe3013 Store::push
hash vh1:73f22e46272149a5362e7c9be08ae5a016b5375d53f069ae697bf14b4e383444 Store::require
hash vh1:b78133122d058c95a586120a82ebb6e35f9aae3ca0a93bb11dc8fa3556cc6a28 Store::require_from
hash vh1:ce6662e80f57eaea01a85a49df6350643de7877fd64e239549e4c84a7ae41597 Store::at
hash vh1:d586079714c9bba43bce4fb881f948d8f493915b0c8269a3b17e7cabb72dcedd Store::site
hash vh1:6f54827855bd0852e51a601a1ad41dc14cadd139f7980836817e9714af2ec0dd Store::bind
hash vh1:571f4ab3376cfa8bf1c5bde56b8315b968fb2c291bfec4d03577231476428c90 Store::let_bound
hash vh1:3384924596e6c3feef128afad93f94165ade9ea14bb9a84b5da3726eecb6da3a Store::chain
hash vh1:e7ab8c76e114d999d6df7c0667e65ee0ca22e1a22dc20587c478e08902ca26e0 Store::chain_indices
hash vh1:6b6338b616766edcdb51ef4d7643b3eb427197ad75c4de371a19982ebf4efa86 Store::fresh
hash vh1:c9c7cea8c6601ec1b195de432fd4d0e0eef173d5c94a3f821f697b7a15884a63 Store::fresh_hole
hash vh1:dd9d08acf5a7843abbfc962fbccacd839df55615ed3b6a034cd5571763549248 Store::len
hash vh1:d4acaa1acec3392acb6022fb3bbaf98196589c6724ac8d1e560a0f0746358baa Store::is_empty
hash vh1:9b840f9d8761f324fb8b175faf5f8e24ae775c7bab6c09090ffce1d5a4e36b14 Store::variables
hash vh1:4b13a2cceae3872389d983342d8a601dcd0626e7d09b9df903f855cbfbd53c3b Store::all
hash vh1:1c8a50374e019e6b57fa44156332cf5278680a85f28949f00f2a90f7f747e326 Store::sites
hash vh1:7523cbcde38710ed4081f1eabe017b426b7680f73584fe38a08f7f6e9283eece Store::locals
hash vh1:713490039eb4047da1df14958c94a1b6234683679678c51c1d42f4f59ab0f41b Store::broadcast
hash vh1:2ce6a82ba7971f8a3bb3a06f6fc42a517c770e736d2f23918c0630f105c5de01 Store::broadcasts
hash vh1:b91686d4d57ba95ecf740da4e95d2299aaf3bfbf435c6749fb1e4dc8ab3e4a91 Store::literal_hole
hash vh1:26b8b4b65e6306c8012d916b9aaaad5b6f71ee4ee2fe42293cbb3858cf99625c Store::literals
hash vh1:44c509b8ee6b30d31dbce408a5ad848c60c9eb02c6aac7ffca3b190654f5d115 Store::record
hash vh1:3872fbaeeec67541ea28b261ca20cf2c052d87407a9b2d514c094973970dcc8e Store::records
hash vh1:ff63128e0b3cf0d8eb5ba6869673320d803561357137458ed63d612dd3649fae Store::typed
hash vh1:6defc83189913b7e3f4b14fb5d72905b65761b7ea332b603015f05910a97f116 Store::expressions
hash vh1:d11f92813982754291bfec66e9828b156f42954b68f5fb48f2ec6c7fe0b4b172 Store::used
hash vh1:95f3d16242c724626c20a349b959a4440c61e3c8e7b1d258c86cb5b0a55db1f8 Store::uses
hash vh1:c23f9c4cf002bb46e88e23e94d12a7d4d9fbf88553e5a7ef0df1b00feb840506 Store::new
hash vh1:ea1de331ec2fadc9a34b3fc0dd7ea11a5544078a92357f6c354e977189effbd1 Store::measuring
hash vh1:a0e166660467bab7cfcc2c48efc46090edd712e6eb64542b93b4afaa0295dfb9 binds
