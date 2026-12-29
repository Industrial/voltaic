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
hash vh1:2892a05ad945959d272c8ce23aa5f9e99591d9d3f07a1e0c4cb1a80c42ca3b67 format_template
hash vh1:611d9f7184c0153e3f106ec572d23738cac911ede6534af7bcb90e861dd4ad86 hole_position
hash vh1:1876070ae8afddfc87aa5e6d399a740fad9b583acb73873ce4b0419713a5c74b is_empty_hole
hash vh1:f70b4581e16121f13296913bb978156421ba05d29b21035330bfefa9d300cacf is_computed_hole
hash vh1:726ce453c56057b5c72d8ef5007c5d310c2b358577b374fde50df8aacbe3fe2a inlinable
hash vh1:7794d64c18478112438416a30145dc3cb2afe483a0f0ed2c8849f4b960deb236 holes
hash vh1:939d127b9cc431cc75087750d2b0c4470944704568e9299ae7c1f1bb686f4873 emit_inline_comment
hash vh1:047202dae01d26f2cd8f9de9131f29622577f88aa3a1c14547cca984e565697e nest
hash vh1:d5e4c45f1e8d168a17b7e97966082c71380110b08d0f03a3403547a8430795fe pad
hash vh1:7e18881f9485c87d237e207fedad6e48b8c96bd25e75e9a25beb56d5c09aeb3d pad_to
hash vh1:793a8ef026a1eccc10a3efa5ee7cf4faf2f90e9e3e4d2e54b9f8dea80e2ef723 rust_escapes
hash vh1:62eed6e404a19c27d064a8d7885977dd16ce92adb20f6f586a1faa69530a9d68 rust_hatch_text
hash vh1:4dfb0dbe19c8ddfb2ec46263230b2a6ee2749930826b6dc3ef1033c3627d0526 macro_verbatim
hash vh1:7869b27b326e7db18d2cab24470294f76b3a8aa119081650b4614a63ef948a9d LINE_ORIGIN
hash vh1:bc7dc46eb3d79f2fbbe6556f6357884471c6ed128b032fa1e204e11566a8132b LINE_ORIGIN_END
hash vh1:8139a6a994f11e6fd219c4c20a467d0dff777993d281d6f7ce98c8401d1bcef2 line_origin
hash vh1:fa38955126f5af95fb42b98cd97d11e1a4adc9f385a74c6dc08d36f2c00b8ca5 resolve_origin
hash vh1:6f792d013ec92222aac8b4548fb8645561f188e9b358aa3172369a97aea751c9 RUST_INDENT
hash vh1:ed22974485b48ef83b6005f6892ea550d4cfef5be24c0dda3616031cda442b77 Sink
hash vh1:bfb11abf0e169bf56e5134710b4446a4433958ccab98fc3ce5d60332fc37b896 Sink::mark
hash vh1:203c0a5aefe559e5d1a09e11cf8f4d384d2664e8da7924fecea7d57145278d41 Sink::unmark
hash vh1:d912c6e7df0f8220e56e818ec07b3745f8346e4cb63e6d4fc0f3967c838d0a2f Sink::push
hash vh1:f629725c6b2d54d35575a91f6c8777d33e671559619119e6128d7224bed3b7f0 Sink::push_str
hash vh1:69b9d219786e5357c75656dbe08fa7b0274a06a3794e31dc0cbfc46813a93d29 Sink::pop
hash vh1:a362e1efa0a72cbd3ee76251db1bd317995348fc23d0f07e2771ac83673c6c64 Sink::len
hash vh1:650415e7471820f637d24852744ba55f2e885912c8e7899cd4870b018a3005aa Sink::text_from
hash vh1:1b1946ef81d34937c7c5c807cdd00ebd04a2583690f0539f1a7383d1bd4c546c Sink::source_text
hash vh1:e13fc0d44f944c80b6f1cb8dba12cc7148f1bff5f51c7d4318bf7eb86cd2d12d Sink::insert_line
hash vh1:b0d1d473f3ed63b9f6d91b9ac713faf7ebfaddbfda9f271a1b86160c65dd728d Sink::ends_with
hash vh1:90067e0a148e7164c1d8ee227a12863e476fd4f1fa392cc399ddf15f149ac767 Sink::is_empty
hash vh1:12231ddab00cb8976fa6e93f56c374dbb337d2307a0ca28585517ec807a1bbf8 Sink::finish
hash vh1:dd7f682dc61287a185b553e3b3a67e5829338a2fce9b9274117956a559ff8c19 Sink::new
hash vh1:a56d4be90c6a7207f4f71e232af62abf4ef085298973e368fe5e256a91ae4c32 Sink::nested
hash vh1:7bc3d4f794c68b54ec93c03e991e5499e87c0a1373996f2973b677914d4f84fa emit_trivia
hash vh1:74b12fefcc5b19743067ccbb8e8b6ec2c92cca062cb9b5296ad43bd2477f8297 emit_trailing_trivia
hash vh1:63351dea4517addd947f7d17e4a80fe9a165affd7b254598fa314f34b77bf2fb line
