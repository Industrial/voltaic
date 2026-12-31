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
ArityScope.drop method
ArityTable.arities field
ArityTable.labels field
ArityTable.keeps_ladders field
ArityTable.source field
ArityTable.kept field
ArityTable.in_block field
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
hash vh1:74e29eaefd37b370d75229d8d2f39a84066f416dfacd9bad6c5afe613b11a6bd format
hash vh1:2fb9286a0740a1cd4baac9e25fca9a9549183ac90b20f9dc8424de23c440d184 format_keeping_ladders
hash vh1:20c719518f52e1496d8bc44163b24d88b519cb5f066870a9ba55c7153e24c582 format_items
hash vh1:dba6300ed262b6baeab9771222d7bcad4cf22f83f58e4f09f240986853f8a048 trimmed_tail
hash vh1:e277a50f174f8e660f5e823c115b8272bdda6a95c19d4e9cf305321c2c8e06d7 merged_imports
hash vh1:d4320f4855ea06200ace4ad722d869f560b534bb753a7aa28e1886bf490f3e08 import_run
hash vh1:3958cbd3322dc1afc259d635d339519e23b52f0bc10dd58d483324eba182a0a9 stays_on_top
hash vh1:5592a962c146b90c8c67995c965feb89a95038409d0b1c728746a064f696bd67 mergeable
hash vh1:8f72a71a338a65c69a5b583d5cc08cba9edb3bf6692b1aa5e6b1a84856713fea braced
hash vh1:58044aaff6c07e1977b3e742a7af6dade08d198bb2b1812e61b41887311753f8 import_group
hash vh1:e8b59e7b0aefc36ecc6b262cac9d6e81714b955cfec1ef7e8df190d6c39b3c25 ArityScope
hash vh1:f7757a6e79b804ad4a7b79642f8628d699a6a157ec33a043fc55ffa830115392 ArityScope::enter
hash vh1:1762d9f97267864e604d3b30ed93e71d093927ece278d8b77d1a9ed31f9b42bb ArityScope::arity_of
hash vh1:c256c98957f838e6e25ca56a2226212d67c23d3377137f8b9945c6ce2d2466b5 ArityScope::keeps_ladders
hash vh1:05221d6b470e8308a61b2eb8aa2b228bf259c9953652d40a43d74480285093f9 ArityScope::label_of
hash vh1:4de42e5c1a24e118a0bbd5a03a5cd87eb82c588bcceceb078576012be058f9b2 ArityScope::written
hash vh1:d4879ee61d0e9be37938f5c76b9d4524b77209639c4391e147c67939b59919ae ArityScope::keep
hash vh1:298425ffc7623528ae6131f9651a965599262dc27e85ea6aa558175cf313c9e2 ArityScope::kept
hash vh1:3f146bfe3cc792c0464a183722484b85ea69184bf18eee5c7a1d07c3cb60877d ArityScope::in_block
hash vh1:0edcb5648ffb65d71d54aec7a63409fc1579c415051b8a1ba337a216eca3b1de ArityScope::block
hash vh1:eaa9974c985b158e1b45d6d2021fc678005ef42126f6b7897c868fcdd4c653eb ArityTable
hash vh1:e29e2ebc43357524056062d65e579e706dbab7b5976b39a96b7831d848e8e14e ArityTable::written
hash vh1:1c1cda43d70ce3535da4ba52e40b8de91ea0c2c7f83959380508ce2f41a6a049 ArityTable::arity_of
hash vh1:b3d8c44a93e02179e31b76ed564562fc7ba5b8e55ed1247e902cd030462c6fdf ArityTable::label_of
hash vh1:8602b675d109f1269a88a73fe43e16ae52a9b354cc6be6bdf25dd135e24b7cb0 ArityTable::labelled
hash vh1:c1f92aeaf0cc4b224c63b1df2b87f22bf0b9af1e086477e8d2abf7966dc33a5b ArityTable::from_items
hash vh1:7089af6a27628baae9450d4e76abd0612e9ea75419418a7edf03365847fca798 dotted
hash vh1:650571799434523e71717cfdb63ed6bd9ca87059444d64aa1e28f19782149987 dotted_type
hash vh1:5d21a156fb6eabcb597021f9ef416ec86688fda3dcefe714e98ae1dd25d9c87d bang_call
hash vh1:e2f6b1624ac80df86364284d334e2179667d1133f86392eee97e15a2ed405b29 bare_lambda
hash vh1:4733d0b7a0d373c03bed8e3a2903f119f2f913989102adcb41ab3a07764fd459 worded
hash vh1:fef42e5dca3bef1f8369d0282f8c6516dd0532d3adbae1d56678403979947c59 worded_not
