# voltaic 2 signature sidecar — generated, do not edit
needs : Next -> Vec<String> @ it shared
refuse : Machine -> Code -> String -> Span -> &str -> () @ it shared, code owned, shown owned, span owned, name shared
is_checkpoint : Machine -> &Stmt -> bool @ it shared, stmt shared
holds : Machine -> &Expr -> bool @ it shared, e owned
solved : Machine -> &str -> Span -> Option<String> ! none @ it shared, name shared, within shared
bound : Machine -> Vec<Field> -> &Stmt -> Vec<Field> @ it shared, env shared, stmt shared
live : Machine -> &[Field] -> &[Stmt] -> &Next -> Vec<Field> @ it shared, env shared, rest shared, next shared
open_state : Machine -> Vec<Field> -> Span -> Vec<Stmt> -> usize @ it shared, fields owned, span owned, body owned
await_at : Machine -> usize -> () ! mut held @ it shared, at shared
reshape : Machine -> usize -> Vec<Field> -> () ! mut held @ it shared, at shared, fields shared
fill : Machine -> usize -> Vec<Stmt> -> () ! mut held @ it shared, at shared, body shared
goto : Machine -> usize -> Option<String> -> Next @ it shared, at owned, bump owned
continued : Machine -> &[Field] -> &[Stmt] -> &Next -> Span -> Next ! mut at + mut env + mut held + diverge @ it shared, env shared, rest shared, next shared, span shared
transition : Machine -> &Next -> Span -> Expr @ it shared, next shared, span owned
enter : Machine -> usize -> &[Field] -> &str -> &Expr -> Span -> Expr @ it shared, at shared, fields shared, slot owned, value owned, span owned
nest : Machine -> &Stmt -> &Expr -> &[Stmt] -> Vec<Field> -> &Next -> Vec<Stmt> -> Vec<Stmt> ! mut at + mut env + mut held + diverge @ it shared, stmt shared, call shared, rest shared, start shared, next shared, done shared
segment : Machine -> &[Stmt] -> Vec<Field> -> &Next -> Vec<Stmt> ! mut at + mut env + mut held + diverge @ it shared, stmts shared, start shared, next owned
bumped : &Option<String> -> &str -> Span -> Option<Expr> ! none @ bump shared, name owned, span owned
stray : &Expr -> bool @ e shared
variant : usize -> String @ at shared
incremented : &str -> Span -> Expr @ name owned, span owned
name_at : &str -> Span -> Expr @ name shared, span owned
DONE : &str
STEP : &str
SHAPE : &str
Field.name field
Field.ty field
Field.is_mut field
Field.span field
State.fields field
State.body field
State.span field
State.awaits field
Next.target field
Next.fields field
Next.bump field
Next.needs method
Machine.owner field
Machine.shape field
Machine.nested field
Machine.checkpoints field
Machine.suspensions field
Machine.locals field
Machine.outcome field
Machine.states field
Machine.open field
Machine.refuse method
Machine.is_checkpoint method
Machine.holds method
Machine.solved method
Machine.bound method
Machine.live method
Machine.open_state method
Machine.await_at method
Machine.reshape method
Machine.fill method
Machine.goto method
Machine.continued method
Machine.transition method
Machine.enter method
Machine.nest method
Machine.segment method
