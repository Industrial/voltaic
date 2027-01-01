# voltaic interface 1.0 — generated, do not edit
edition 4.0
double_braces : &str -> String @ literal shared
format_template : &[StrInterpPart] -> usize -> bool -> (String, Vec<String>) ! none + mut empties + mut pos + mut rest + mut seen + mut it + diverge @ parts shared, indent shared, positional shared
hole_position : &Expr -> Option<usize> ! none @ __vlt_a0 shared
is_empty_hole : &StrInterpPart -> bool @ part shared
is_computed_hole : &StrInterpPart -> usize -> bool @ part shared, indent shared
inlinable : &str -> bool @ text shared
holes : &[Expr] -> Vec<usize> ! none + mut pos + mut rest + mut seen + mut it + diverge @ args shared
emit_inline_comment : &mut Sink<'_> -> Option<&Trivia> -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ out unique, trivia shared
nest : &[(&str, &Expr)] -> &[String] -> &str -> usize -> bool -> (String, Vec<String>) ! mut pos + mut rest + mut seen + mut it + panic + diverge @ draws shared, guards shared, item shared, base owned, inside shared
pad : &mut Sink<'_> -> usize -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ out unique, n shared
pad_to : &mut String -> usize -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ out unique, n shared
rust_escapes : &str -> String ! none + mut pos + mut rest + mut seen + mut it + diverge @ raw shared
rust_hatch_text : &str -> usize -> String ! none + mut pos + mut rest + mut seen + mut it + diverge @ code shared, indent shared
macro_verbatim : &str -> char -> &str -> bool -> usize -> usize -> String ! none + mut common + mut pos + mut rest + mut seen + mut it + diverge @ name shared, open shared, body shared, indented shared, at shared, indent shared
line_origin : usize -> usize -> String @ at shared, breaks shared
resolve_origin : &str -> &str -> Option<usize> ! none + mut pos + mut seen + diverge @ source shared, marker shared
mark : Sink -> Span -> () ! mut it @ it unique, span shared
unmark : Sink -> () ! mut it @ it unique
push : Sink -> char -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique, ch shared
push_str : Sink -> &str -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique, s shared
pop : Sink -> Option<char> ! none @ it unique
len : Sink -> usize @ it shared
text_from : Sink -> usize -> String @ it shared, at shared
source_text : Sink -> Span -> String @ it shared, span shared
insert_line : Sink -> usize -> &str -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique, at shared, text shared
ends_with : Sink -> &str -> bool @ it shared, s owned
is_empty : Sink -> bool @ it shared
finish : Sink -> &str -> (String, SourceMap) ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique, source_path owned
close_line : Sink -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique
origin_of : Sink -> Span -> Option<Origin> ! none @ it shared, span owned
gen_col_of_current_line : Sink -> usize @ it shared
take_origin : Sink -> &str -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique, part shared
write_text : Sink -> &str -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique, s shared
new : &str -> Sink @ source owned
nested : &str -> Sink @ source owned
write_str : Sink -> &str -> std::fmt::Result ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique, s shared
emit_trivia : &mut Sink<'_> -> &[Trivia] -> usize -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ out unique, trivia shared, indent shared
emit_trailing_trivia : &mut Sink<'_> -> &[Trivia] -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ out shared, trivia shared
line : &mut Sink<'_> -> usize -> &str -> &str -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ out unique, indent shared, marker shared, text shared
LINE_ORIGIN : char
LINE_ORIGIN_END : char
RUST_INDENT : usize
Sink.out field
Sink.source field
Sink.current field
Sink.origins field
Sink.nested field
Sink.pinned field
Sink.mark method
Sink.unmark method
Sink.push method
Sink.push_str method
Sink.pop method
Sink.len method
Sink.text_from method
Sink.source_text method
Sink.insert_line method
Sink.ends_with method
Sink.is_empty method
Sink.finish method
Sink.origin_of method
Sink.gen_col_of_current_line method
Sink.take_origin method
Sink.write_text method
Sink.new method
Sink.nested method
Sink.write_str method
instance Write Sink<'_>
hash vh1:7238d8e43062d837faf4414d35a57e1a928278554b70f723a3045354946105fe double_braces
hash vh1:ab59ee965460500318da331fbaaad5d9029d6d33b3724802c113587d5c53b339 format_template
hash vh1:611d9f7184c0153e3f106ec572d23738cac911ede6534af7bcb90e861dd4ad86 hole_position
hash vh1:1876070ae8afddfc87aa5e6d399a740fad9b583acb73873ce4b0419713a5c74b is_empty_hole
hash vh1:55695c048d5a229db477aa696fd5c4be880856c3d1ecd2590b600e9824556a43 is_computed_hole
hash vh1:726ce453c56057b5c72d8ef5007c5d310c2b358577b374fde50df8aacbe3fe2a inlinable
hash vh1:879248b8f093d43334a03443bad72853258292e36f3112e6ff7afe09b4d81eb7 holes
hash vh1:a3b46b01932bf47abba191c9695bc21ba382a429c6682a9905476585bde54731 emit_inline_comment
hash vh1:898521e44efda661b47dc1bcacd45a59c26663bda0201616ac134e0058d05c8d nest
hash vh1:16172e548ee1434ede5f4af057b6ed79e0cad33c2f632b3527bd3502d667491a pad
hash vh1:46138053eba4aaf625a6b1854d210029679dd33cce06afdf99ce8c18da55c6f0 pad_to
hash vh1:0f5519a0ac7db3c2a4dcd4aca1e69f104976496dd9d0c39397b86a2a055b79a7 rust_escapes
hash vh1:528a4466828b713e8d098bdcbc8c9edb2fb052a2a05114ed7d610290183e136b rust_hatch_text
hash vh1:df2f50e21e6cf0babf7be310611de363b115f4b2e1c2e1c56a08d616de1324c9 macro_verbatim
hash vh1:f0d4ed39d633d60596f5907526f23b7450ba58bd80cd232edf81372595dd7801 LINE_ORIGIN
hash vh1:4a3afdf7abb20ef11250b48b06f18ed3620ddc41373a906a423b4e0c48623e82 LINE_ORIGIN_END
hash vh1:f276a295f6d8a47583aa9417d09ea6f0047a2fa102a9ef9a73e9c8065357024c line_origin
hash vh1:fa38955126f5af95fb42b98cd97d11e1a4adc9f385a74c6dc08d36f2c00b8ca5 resolve_origin
hash vh1:88d9482ca7844c62539a5db44340ea60907cacb79c2eac8cf4bb4b75a2ce43c2 RUST_INDENT
hash vh1:ed22974485b48ef83b6005f6892ea550d4cfef5be24c0dda3616031cda442b77 Sink
hash vh1:bfb11abf0e169bf56e5134710b4446a4433958ccab98fc3ce5d60332fc37b896 Sink::mark
hash vh1:203c0a5aefe559e5d1a09e11cf8f4d384d2664e8da7924fecea7d57145278d41 Sink::unmark
hash vh1:585b99e03bef72ee0a85f4744d9d81392422eabab7612de2772372eaad2e0e36 Sink::push
hash vh1:3d118c49ddd88fbec2d90a7a99729c2a4b12bfda86dc6d35fb095202d9bfd10c Sink::push_str
hash vh1:69b9d219786e5357c75656dbe08fa7b0274a06a3794e31dc0cbfc46813a93d29 Sink::pop
hash vh1:a362e1efa0a72cbd3ee76251db1bd317995348fc23d0f07e2771ac83673c6c64 Sink::len
hash vh1:650415e7471820f637d24852744ba55f2e885912c8e7899cd4870b018a3005aa Sink::text_from
hash vh1:1b1946ef81d34937c7c5c807cdd00ebd04a2583690f0539f1a7383d1bd4c546c Sink::source_text
hash vh1:54ca81d2fe004ffac439457ec00e79d75a1e624d3b2dd69d2c68bb726fb8e169 Sink::insert_line
hash vh1:b0d1d473f3ed63b9f6d91b9ac713faf7ebfaddbfda9f271a1b86160c65dd728d Sink::ends_with
hash vh1:90067e0a148e7164c1d8ee227a12863e476fd4f1fa392cc399ddf15f149ac767 Sink::is_empty
hash vh1:cf8325f0567ce681df41a68209cd3faaa5822198728ecf36b499d91feeb533c3 Sink::finish
hash vh1:dd7f682dc61287a185b553e3b3a67e5829338a2fce9b9274117956a559ff8c19 Sink::new
hash vh1:a56d4be90c6a7207f4f71e232af62abf4ef085298973e368fe5e256a91ae4c32 Sink::nested
hash vh1:f8f2de6e9a529772ff5e3469e41533d8749ead8b210c908ccf8d183c990288ea emit_trivia
hash vh1:a8cdaa463f2bc6cce953405c11126d8cfcc0bd4a0996a1681ff65c333c8006cc emit_trailing_trivia
hash vh1:f8e7fb664c3e6b105001b6d9c46544d43692a871c4818dcc72da92225427740e line
