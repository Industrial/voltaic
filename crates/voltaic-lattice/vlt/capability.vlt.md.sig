# voltaic interface 1.0 — generated, do not edit
edition 4.0
supplies : Handler -> Span -> &str -> bool @ it shared, at shared, effect shared
operation : Capabilities -> &str -> Option<&Operation> ! none @ it shared, name shared
needs_of : Capabilities -> &str -> Vec<String> @ it shared, name shared
unique : Capabilities -> &str -> bool @ it shared, effect shared
reach_at : Capabilities -> Span -> Option<&Reach> ! none @ it shared, at shared
handler_at : Capabilities -> Span -> Option<&Handler> ! none @ it shared, binder shared
capabilities : &Program -> &Store -> &Outcome -> Capabilities ! mut grew + mut reach + diverge @ program shared, store shared, outcome shared
attach_needs : &mut [Inferred] -> &Program -> &Store -> &Declarations -> () ! mut definition + mut grew + mut reach + diverge @ definitions shared, program shared, store shared, known shared
operations_of : &Program -> Vec<Operation> @ program shared
associated_type : &ClassMember -> bool @ __vlt_a0 shared
taken_names : &Program -> Vec<String> @ program shared
boundary : char -> bool @ c shared
takers_of : &Program -> Vec<String> @ program shared
walk_item : &Item -> &mut Walk -> () ! diverge @ item shared, walk shared
walk_fn : &FnDecl -> &mut Walk -> () ! diverge @ f shared, walk shared
walk_block : &Block -> &mut Walk -> () ! diverge @ block shared, walk shared
walk_guard : &Guard -> &mut Walk -> () ! diverge @ row shared, walk shared
walk_condition : &Condition -> &mut Walk -> () ! diverge @ condition shared, walk shared
walk_arm : &CaseArm -> &mut Walk -> () ! diverge @ arm shared, walk shared
walk_all : &[Expr] -> &mut Walk -> () ! diverge @ items shared, walk shared
walk_expr : &Expr -> &mut Walk -> () ! diverge @ e shared, walk shared
handlers_of : &Program -> &Store -> &Outcome -> &[Operation] -> &[(Span, Span, Option<String>, Option<String>)] -> Vec<Handler> ! diverge @ program shared, store shared, outcome shared, operations shared, scopes shared
handled_type : &Store -> &Outcome -> &(Span, Span, Option<String>, Option<String>) -> (Option<String>, bool) ! diverge @ store shared, outcome shared, scope shared
spelled_type : &Expr -> Option<String> ! none @ e shared
head_of : &str -> String @ text shared
type_end : char -> bool @ c shared
type_name : &Ty -> (Option<String>, bool) ! diverge @ t shared
settle : &[Operation] -> &[Handler] -> &mut Vec<Reach> -> &[String] -> Vec<(String, Vec<String>)> ! mut grew + mut reach + diverge @ operations shared, handlers owned, reaches shared, takers shared
wanted_by : &str -> &[Operation] -> &[(String, Vec<String>)] -> Vec<String> @ name shared, operations shared, needs shared
supplier : &[Handler] -> Span -> &str -> Option<Span> ! none + mut best @ handlers shared, at shared, effect shared
Operation.effect field
Operation.name field
Operation.unique field
Handler.binder field
Handler.extent field
Handler.place field
Handler.handled field
Handler.borrowed field
Handler.effects field
Handler.supplies method
Reach.name field
Reach.span field
Reach.owner field
Reach.effects field
Capabilities.operations field
Capabilities.handlers field
Capabilities.reaches field
Capabilities.needs field
Capabilities.operation method
Capabilities.needs_of method
Capabilities.unique method
Capabilities.reach_at method
Capabilities.handler_at method
Walk.mentions field
Walk.binders field
Walk.scopes field
hash vh1:68bbbad0a3cb2ad7f47bba42b5ba5367cc394fbca7fb158e86aa65e159281f09 Operation
hash vh1:2e91f11bd5f471cb546cdb0e33e784b3733cef8098f6744fb1f8a0e3a52dd88c Handler
hash vh1:f41d80e686010e7db66cb6d8abebb7e488259946498ded0d6a5347d04343391f Handler::supplies
hash vh1:159c18b2b6d47c8fb9a6fb246da0dd893dc107b3c75389ae55018c6318df00b4 Reach
hash vh1:6698959a075184cf7e0a81f379a81586e5b4f686745f1538b7d0bdcb08228d97 Capabilities
hash vh1:36e88ab19dd0d450bd09693c080170792e1af21edfbb394e8ed16d5e68903a70 Capabilities::operation
hash vh1:8d30528aee85f3b40ddfe5843a2c37884be0d3bbc94ea92b61f4141328029a6d Capabilities::needs_of
hash vh1:5cbb9bcaa2e8e52e36a17f9568bd4aaa109709dc1eac72f32df27c2d3144c9e6 Capabilities::unique
hash vh1:b33e27a28f899fcf4d4e4d4c74fd2075864ec230909884e01e1fe1c49b7ac8de Capabilities::reach_at
hash vh1:ff10fc7e29136d4b891b2aa870bdc5a20bab3181932fc7b4fb383ae5766303a5 Capabilities::handler_at
hash vh1:bfef75eaf200bed92650f430a700cee74fa3dfd5fd2d1596a565329db79a3b35 capabilities
hash vh1:2896a047852e9d22c1f7b02e22486cbbd56aaa6d5268cb311a737bf0c5a295f6 attach_needs
hash vh1:dfb954f0fc64eeb264564686584fdddb512d748704e401a7d363993148560e1c spelled_type
