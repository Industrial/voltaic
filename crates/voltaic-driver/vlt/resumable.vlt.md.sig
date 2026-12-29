# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
Next.Finish variant 0
Next.Goto variant 3
hash vh1:8ceb6130d1f0842fac88480173b0be86f314db89a11428703c1b4832e1a14ee9 DONE
hash vh1:eb0ad120dbaa2cb2245e0be2a9d7177f94d334b646ca161e592dd19e702b764f STEP
hash vh1:b334be0b311d482b20e11b730790d58fc4f2dc428af11eb0207301bd3402d6b7 SHAPE
hash vh1:ef07b9e4dedf934e149f8d6dc0653c8eb51911a39c648066365137fb43d4b0ac Field
hash vh1:6774e8574a02fb8dc9ad444fc7a347d4cc21a55ea8228d77856e83f528a0f5ba State
hash vh1:d3e223709146d52cf2eb5b664a965119fa886934bca9eb542afe10665f37579f Next
hash vh1:491cafdd3b9aedf3247ffaef6289129776fa6e28b27300f38b909a37204d04b3 Machine
hash vh1:6166414af8e5e9227e145cc6b3429d302c7cf3d9bbdd37adc4758f8cb2b464a8 Machine::refuse
hash vh1:696b18992138b63f18bab5ff4bd64c8c44c2e10c4d42d852664a444870dda067 Machine::is_checkpoint
hash vh1:c96de0f02ad02ae7e66cd95421d196f39a658ff4b21e20c4c44407738da60a3b Machine::holds
hash vh1:8e5ab014c22772d6e6d23f9439f4e20071b01097ebab2db48ab8f2258fa5c13e Machine::solved
hash vh1:1d641694d47e8bd70db9c61b14bb252103a1fcc652f81268b614ee6e60e15f8a Machine::bound
hash vh1:3c6c146f21a522668ac1809fdecfa87322ff3db5a9f915332f9c3b5a325730a9 Machine::live
hash vh1:c0cdcf146915942e2d56636a7c9d0e4de3ed160cc8f48e30b24343a7ed7b32d4 Machine::open_state
hash vh1:781984654e394ac02ef7331002cb4495620300d4f8dde2fd3cf7c41e722e39b9 Machine::await_at
hash vh1:d8ea32ed59c8ac25af17787f656db1dcff46eb7109a27e27aac76d10b55cf566 Machine::reshape
hash vh1:39269e029834f764037c4782e19115c8b2ca45b0adfbd782e6336901f978e2a5 Machine::fill
hash vh1:c3f6f0cea7840fff0aafa96c0afd4a3ba89ccbfcbfd07f19acfc73ad7c943bda Machine::goto
hash vh1:57c273b3b07f61130f342178940dc499cedc884745ac69ef3a033a452fb4d492 Machine::continued
hash vh1:e0bec8e86766686d6446207cbcda65ffabe0f6b8006fabe87721b7a882aa41fa Machine::transition
hash vh1:8cce2c39e8e481ae910e59e99af6793760a9a3a0c42b677bdc4efaf033043b58 Machine::enter
hash vh1:fc5756c096b8173f8cb0203f2c3be87e27b04a40cec67dfad79c2931b33b28c1 Machine::nest
hash vh1:60dbc41968631841bfb87a5614d5f78ad39398dde782af6dab75064247333dd5 Machine::segment
hash vh1:108cca88172d339b9a5080631149439d55856ba6d59a2731f76d8f6641791a74 variant
hash vh1:2eef35db0f6f8a3ca2b28ec6727119c75a38f4ad43de478e3b9a3cd889fa716f name_at
