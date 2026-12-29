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
hash vh1:b3f37cbdadd7b3b8e7b6a5a14d8d7ccc698d7aabf6eba57be0cf516a3bc1d9b3 format_template
hash vh1:611d9f7184c0153e3f106ec572d23738cac911ede6534af7bcb90e861dd4ad86 hole_position
hash vh1:1876070ae8afddfc87aa5e6d399a740fad9b583acb73873ce4b0419713a5c74b is_empty_hole
hash vh1:509e8136b361a1cbf0f34dd8d3bdd9240411dd09953dbb0fc48653d119f02848 is_computed_hole
hash vh1:726ce453c56057b5c72d8ef5007c5d310c2b358577b374fde50df8aacbe3fe2a inlinable
hash vh1:f2486bfcd3bf706c748af8436174b36de7d0271dc3495b941db4965e37a8db64 holes
hash vh1:c99fdd701783da10bd55e198db3b6212c8325c380b6dc98890e3806b23466da6 emit_inline_comment
hash vh1:ae29c59f7066658e53aac2c34640b366dbe1104d546fcb8bd9186066b1e4ab63 nest
hash vh1:53b93b968c10a6ed6ad1a49fcb853bd6cca497ef40e71cc58301e3e5d74d072f pad
hash vh1:604b6bb4c96ca9ac2c392c1c49431888c558868a3d9a0cdf8cd97cb9f2253a4f pad_to
hash vh1:1e8c964549fa4e20a19bcfada9592075a87626ee6d5e3d0cdfca6fbbdd11a958 rust_escapes
hash vh1:6e335e0f1d5ad7b52eac04e04820c66fefa176d16b44961c5f8c0f9fcaab2732 rust_hatch_text
hash vh1:b94cfb00976d89d4f47aa55a84b5b3546456cb7939a962ae69d026db63f3709b macro_verbatim
hash vh1:7869b27b326e7db18d2cab24470294f76b3a8aa119081650b4614a63ef948a9d LINE_ORIGIN
hash vh1:bc7dc46eb3d79f2fbbe6556f6357884471c6ed128b032fa1e204e11566a8132b LINE_ORIGIN_END
hash vh1:8139a6a994f11e6fd219c4c20a467d0dff777993d281d6f7ce98c8401d1bcef2 line_origin
hash vh1:a6c807e157f88983d8bc5f718e167233a31027dfe3269711f8db5b6043cd9b39 resolve_origin
hash vh1:6f792d013ec92222aac8b4548fb8645561f188e9b358aa3172369a97aea751c9 RUST_INDENT
hash vh1:ed22974485b48ef83b6005f6892ea550d4cfef5be24c0dda3616031cda442b77 Sink
hash vh1:bfb11abf0e169bf56e5134710b4446a4433958ccab98fc3ce5d60332fc37b896 Sink::mark
hash vh1:203c0a5aefe559e5d1a09e11cf8f4d384d2664e8da7924fecea7d57145278d41 Sink::unmark
hash vh1:bd5271be2d476a9bafd03eded228cddc81ee24c277d94713e44a8660b8f85cec Sink::push
hash vh1:6b3a36680004d67bb202ab5f8a47b72e4148234bf0a830b2822cf6d65d186890 Sink::push_str
hash vh1:69b9d219786e5357c75656dbe08fa7b0274a06a3794e31dc0cbfc46813a93d29 Sink::pop
hash vh1:a362e1efa0a72cbd3ee76251db1bd317995348fc23d0f07e2771ac83673c6c64 Sink::len
hash vh1:650415e7471820f637d24852744ba55f2e885912c8e7899cd4870b018a3005aa Sink::text_from
hash vh1:b9e5b281f8bd3a6f3ceaf6207d5bfce185ed09d145a67604409833c6736ff631 Sink::source_text
hash vh1:999c69dd2f2b568c710acd73c55ea8b8baf9d4eef5c0388be4b56520634026bc Sink::insert_line
hash vh1:b0d1d473f3ed63b9f6d91b9ac713faf7ebfaddbfda9f271a1b86160c65dd728d Sink::ends_with
hash vh1:90067e0a148e7164c1d8ee227a12863e476fd4f1fa392cc399ddf15f149ac767 Sink::is_empty
hash vh1:7387d9845320acf8f29ab00abbd04813ea0f47bb2844260c3f4ad5bdac484c58 Sink::finish
hash vh1:dd7f682dc61287a185b553e3b3a67e5829338a2fce9b9274117956a559ff8c19 Sink::new
hash vh1:a56d4be90c6a7207f4f71e232af62abf4ef085298973e368fe5e256a91ae4c32 Sink::nested
hash vh1:b331a8707d9a0f79a94bc34b91cf35db57b83715645f994e89d839459ac25fda emit_trivia
hash vh1:92163636dc384e0f46c12436f6fa2764ed5c3c5ca1ceece0effa357284088a1e emit_trailing_trivia
hash vh1:fe2d80874c763d5211032857807b23ea756304c729d9a27644a609468c028986 line
