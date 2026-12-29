# voltaic interface 1.0 — generated, do not edit
edition 4.0
read : &Expr -> Result<Predicate, Refusal> ! fail Refusal + mut digits + diverge @ e owned
reading : &Expr -> bool -> Result<Predicate, Refusal> ! fail Refusal + mut digits + diverge @ e owned, bits shared
term_of : &Expr -> Result<Term, Refusal> ! fail Refusal + diverge @ e owned
bitwise : &Expr -> bool @ e shared
bit_symbol : BinaryOp -> Option<&str> ! none @ __vlt_a0 shared
bits_of : &Expr -> Result<Bits, Refusal> ! fail Refusal + mut digits + diverge @ e owned
literal_of : &str -> Option<i128> ! none + mut digits @ text shared
path_of : &Expr -> Result<String, Refusal> ! fail Refusal @ e owned
no_arguments : &[Expr] -> bool @ __vlt_a0 shared
comparison_of : BinaryOp -> Option<Comparison> ! none @ __vlt_a0 shared
shown : &Expr -> String @ e shared
divisor_label : BinaryOp -> &str @ __vlt_a0 shared
RULE_PRODUCT : &str
RULE_DIVISION : &str
RULE_CALL : &str
RULE_IMPURE : &str
RULE_ARITY : &str
RULE_SHAPE : &str
RULE_MIXED : &str
Refusal.subterm field
Refusal.rule field
Refusal.span field
hash vh1:fe69547652027f7f8938eeb0890440e8ac7697db5f9e3eeda4272c9f9570ee35 Refusal
hash vh1:ef1be4b1f36c9df1259395f9a765e0aa2ae8dbe60379868267f530f799a6d075 RULE_PRODUCT
hash vh1:43cc0476c415368c0e4a595efaade793418fade15ac5d6ce1c0e11f1ae1bee49 RULE_DIVISION
hash vh1:e69a2ae804ff15829f22b7636e4dcc804739dfd548a6e72fd027766f9fd9a4c2 RULE_CALL
hash vh1:b34b46b235af1fe11c28cb2eba066e2e62cdb4978d99b712f2d3957d6dec0fd9 RULE_IMPURE
hash vh1:1ae6df74c691aa9f957add76cbedfdbfb1d10c5553be7f83e69a03a8257238ee RULE_ARITY
hash vh1:61dd9f4afd5c8c2e1a2cd9c1d4235608c761d5293dec112062b812076d9adb79 RULE_SHAPE
hash vh1:e08ce9b721b5783061dbac6c70ee4e5781f08fe09361366fc9f3c1fd7a545f11 RULE_MIXED
hash vh1:11af1539c67d8dad9d822393471b223dabb4f77756272991557e033fd14c7d07 read
hash vh1:e3ce7d447df7e8b8b7579dca1cc57d060b1790b562dd9f5feeefaa119a0a5596 term_of
hash vh1:b13a6062fffb356a0d9427105f16a5d7b0687932de4267d5a1393e2624b3a333 bitwise
hash vh1:6bd6272792b5cc3d82cec028d0841a092fac321f51ecd06e7a9939e7fa97517a bits_of
hash vh1:0c40acd4b60bf2dd19342c4989648a2348508d42a26c2c7730f13652ad057acd literal_of
hash vh1:6ba197d29db749a007d7006822f8e3340c81c60960393ba47547c0554b301eb9 no_arguments
