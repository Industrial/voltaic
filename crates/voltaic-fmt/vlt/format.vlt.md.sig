# voltaic interface 1.0 — generated, do not edit
edition 4.0
render : ?18 -> usize -> &str -> String @ it shared, __vlt_a1 shared, __vlt_a2 shared
format : &Program -> &str -> String ! mut decl + mut pair + mut table + mut top + diverge @ program owned, source owned
format_keeping_ladders : &Program -> &str -> String ! mut decl + mut pair + mut table + mut top + diverge @ program owned, source owned
format_with : &Program -> &str -> bool -> String ! mut decl + mut pair + mut table + mut top + diverge @ program shared, source shared, kept shared
format_items : &[Item] -> &str -> String ! mut decl + mut pair + mut table + mut top + diverge @ items shared, source owned
trimmed_tail : String -> String ! diverge @ text owned
merged_imports : &[Item] -> Vec<Item> ! mut decl + mut pair + mut top @ items shared
import_run : Vec<ImportDecl> -> Vec<Item> ! mut decl + mut pair + mut top @ run shared
stays_on_top : &Trivia -> bool @ trivium shared
mergeable : &ImportDecl -> Option<(String, Vec<String>)> ! none @ decl shared
braced : &str -> Vec<String> -> String @ prefix shared, names shared
render : Item -> usize -> &str -> String @ it shared, indent owned, src owned
render : Stmt -> usize -> &str -> String @ it shared, indent owned, src owned
render : Expr -> usize -> &str -> String @ it shared, indent owned, src owned
render : Pattern -> usize -> &str -> String @ it shared, _indent shared, _src shared
import_group : &ImportDecl -> u8 @ decl shared
enter : ArityTable -> ArityScope @ table shared
arity_of : &str -> Option<usize> ! none + diverge @ name shared
keeps_ladders : bool
label_of : Span -> Option<String> ! none + diverge @ span shared
written : Span -> String ! diverge @ span shared
keep : Span -> () @ span shared
kept : Span -> bool @ span shared
in_block : bool
block : bool -> bool @ inside shared
flat : bool
flatten : bool -> bool @ inside shared
drop : ArityScope -> () @ it unique
written : ArityTable -> Span -> String ! diverge @ it shared, span shared
gather : ArityTable -> &[Item] -> &mut Vec<String> -> () @ it unique, items shared, ambiguous shared
arity_of : ArityTable -> &str -> Option<usize> ! none + diverge @ it shared, name shared
label_of : ArityTable -> Span -> Option<String> ! none + diverge @ it shared, span shared
labelled : ArityTable -> &[ArgLabel] -> ArityTable @ it owned, found shared
from_items : &[Item] -> ArityTable @ items shared
dotted : &str -> Span -> String @ text shared, span shared
dotted_type : &str -> Span -> String ! diverge @ text shared, span shared
bang_call : &[Expr] -> bool @ args shared
bare_lambda : Span -> bool ! diverge @ span shared
worded : usize -> usize -> &str -> bool @ from owned, to owned, word shared
worded_not : Span -> bool ! diverge @ span shared
Item.render method
Stmt.render method
Expr.render method
Pattern.render method
ArityScope.previous field
ArityScope.enter method
ArityScope.arity_of method
ArityScope.keeps_ladders method
ArityScope.label_of method
ArityScope.written method
ArityScope.keep method
ArityScope.kept method
ArityScope.in_block method
ArityScope.block method
ArityScope.flat method
ArityScope.flatten method
ArityScope.drop method
ArityTable.arities field
ArityTable.labels field
ArityTable.keeps_ladders field
ArityTable.source field
ArityTable.kept field
ArityTable.in_block field
ArityTable.flat field
ArityTable.written method
ArityTable.gather method
ArityTable.arity_of method
ArityTable.label_of method
ArityTable.labelled method
ArityTable.from_items method
instance Render Item
instance Render Stmt
instance Render Expr
instance Render Pattern
instance Drop ArityScope
Render.render requires &self -> usize -> &str -> String
hash vh1:57b4275c4230540597da025f0048e77519fb2aa86e39ec1f07dd110513c9e691 Render
hash vh1:e5bf4716685714aef6fd2e45a0d61e46de8ae913baf15217f805d9ed82d4e26f format
hash vh1:1f7083fd5fc27b05bdf173ad459e1ff04b91923d504e13d0788f8e64d188d496 format_keeping_ladders
hash vh1:2ad9fe9feba2d272527b0eb351c8a9c8e31a5f2e2e8dfabe6a59dfaca9506b60 format_items
hash vh1:dba6300ed262b6baeab9771222d7bcad4cf22f83f58e4f09f240986853f8a048 trimmed_tail
hash vh1:e277a50f174f8e660f5e823c115b8272bdda6a95c19d4e9cf305321c2c8e06d7 merged_imports
hash vh1:d4320f4855ea06200ace4ad722d869f560b534bb753a7aa28e1886bf490f3e08 import_run
hash vh1:3958cbd3322dc1afc259d635d339519e23b52f0bc10dd58d483324eba182a0a9 stays_on_top
hash vh1:5592a962c146b90c8c67995c965feb89a95038409d0b1c728746a064f696bd67 mergeable
hash vh1:8f72a71a338a65c69a5b583d5cc08cba9edb3bf6692b1aa5e6b1a84856713fea braced
hash vh1:58044aaff6c07e1977b3e742a7af6dade08d198bb2b1812e61b41887311753f8 import_group
hash vh1:e8b59e7b0aefc36ecc6b262cac9d6e81714b955cfec1ef7e8df190d6c39b3c25 ArityScope
hash vh1:1e93da11b18471fa66e3d1f3ec786d2be8bbad5f4b0bddc922ea3ada1ac8ece3 ArityScope::enter
hash vh1:6de12fce86002e0bc4fc51d81750748a300f5f73889eb81148ffa44f7c6dd0a2 ArityScope::arity_of
hash vh1:c256c98957f838e6e25ca56a2226212d67c23d3377137f8b9945c6ce2d2466b5 ArityScope::keeps_ladders
hash vh1:9f2e3405e3533a26f1479ea30300f483dc028a78ce540a3563315866be16460f ArityScope::label_of
hash vh1:8912179fccb1a4cbd9160f62d98de2ee4085204eec4f6889edeb2a8218cd1e37 ArityScope::written
hash vh1:d4879ee61d0e9be37938f5c76b9d4524b77209639c4391e147c67939b59919ae ArityScope::keep
hash vh1:298425ffc7623528ae6131f9651a965599262dc27e85ea6aa558175cf313c9e2 ArityScope::kept
hash vh1:3f146bfe3cc792c0464a183722484b85ea69184bf18eee5c7a1d07c3cb60877d ArityScope::in_block
hash vh1:0edcb5648ffb65d71d54aec7a63409fc1579c415051b8a1ba337a216eca3b1de ArityScope::block
hash vh1:b84c089659c59f4f21998de2865a7b839db3373212afa15acd6037dd10f42b17 ArityScope::flat
hash vh1:378904c2203e84a6e730074ce84297336d9a1c27a843b66199165a5486a0a072 ArityScope::flatten
hash vh1:a51cee3a2ee769412a1db55aa7ff6f772075f3366bde39154143431417b25512 ArityTable
hash vh1:9849bfb5b501b15bbbfa9ae4a4fb6c6efb1d312bd7c91c7903337f1f6d23c420 ArityTable::written
hash vh1:3e9c47e549d39358097b97d1e464af1edfd371c5d2fc790ad7f71ac757aff545 ArityTable::arity_of
hash vh1:362bcddef0cd5f2012778244b688ffee5e49a686bc61162e9a277a6aab369ee0 ArityTable::label_of
hash vh1:1973e1af7c2589077013f6417c34f426a4513a144cd6b01f4cbef9a380ef5971 ArityTable::labelled
hash vh1:88987afe9597b135bb340236e2f8a357ccacf719046208d401a49d3b6adf115d ArityTable::from_items
hash vh1:55bc997bf9908ce9160089eca62064754d00ee832748a59bc2eff766ddfc9e8c dotted
hash vh1:9918070aca8513d47e762b5a6fa9d8b2c5fa9f74d1766d7e17948c32a563113a dotted_type
hash vh1:5d21a156fb6eabcb597021f9ef416ec86688fda3dcefe714e98ae1dd25d9c87d bang_call
hash vh1:43269a0de32597d03f203772e0d478a7b723760b4b9cc9f03d5e6f4bea0781a8 bare_lambda
hash vh1:151d883911392fb42c3a0956dc36c42a8f690f4aad09a91b73bae3dfba1c4e41 worded
hash vh1:6b8c9c692fea6743e4403c98523927404c2d724a4ba88b0cd9cadd21cde5119f worded_not
