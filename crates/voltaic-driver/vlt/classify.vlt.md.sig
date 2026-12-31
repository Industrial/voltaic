# voltaic interface 1.0 — generated, do not edit
edition 4.0
fmt : Class -> &mut Formatter<'_> -> Result @ it shared, f shared
markers : Vec<Marker>
add : &mut Vec<Marker> -> &str -> &str -> Class -> () @ into shared, needle shared, construct shared, kind shared
at_end : &mut Vec<Marker> -> &str -> &str -> Class -> () @ into shared, needle shared, construct shared, kind shared
at_start : &mut Vec<Marker> -> &str -> &str -> Class -> () @ into shared, needle shared, construct shared, kind shared
at : &mut Vec<Marker> -> &str -> &str -> Class -> Position -> () @ into shared, needle shared, construct shared, kind owned, position owned
of_class : Verdict -> Class -> Vec<&Finding> @ it shared, wanted shared
classify : &str -> Verdict ! mut worst @ source shared
refinement_line : &str -> bool @ text shared
classify_code : &str -> Verdict ! mut bytes + mut i + mut kept + mut worst + diverge @ source shared
composed : &str -> Vec<Finding> @ source shared
refused : &str -> Vec<Finding> ! mut bytes + mut i + diverge @ source shared
is_macro_body : &TokenKind -> bool @ __vlt_a0 shared
manual_finding : (usize, String) -> Finding @ refusal shared
is_composition : &TokenKind -> bool @ __vlt_a0 shared
opens_an_operand : &TokenKind -> bool @ __vlt_a0 shared
code_only : &str -> String ! mut bytes + mut i + diverge @ source owned
blanked : &str -> (&TokenKind -> bool ! e) -> String ! mut bytes + mut i + diverge + e @ source shared, hidden shared
is_literal : &TokenKind -> bool @ __vlt_a0 shared
hits : &str -> &Marker -> bool @ text owned, marker shared
opens_a_statement : &str -> &str -> bool @ text shared, raw shared
mentions : &str -> &str -> bool @ text shared, raw owned
is_word : &str -> bool @ needle shared
is_word_byte : &str -> bool @ held shared
is_comment : &str -> bool @ text shared
record : Tally -> Class -> () ! mut ? + mut it @ it unique, kind shared
count : Tally -> Class -> usize @ it shared, kind shared
blocking : Tally -> usize @ it shared
new : Tally
KEPT_AS_WRITTEN : &str
COMPOSITION : &str
Class.fmt method
Marker.needle field
Marker.construct field
Marker.kind field
Marker.position field
Finding.line field
Finding.construct field
Finding.kind field
Verdict.kind field
Verdict.findings field
Verdict.of_class method
Tally.files field
Tally.by_class field
Tally.record method
Tally.count method
Tally.blocking method
Tally.new method
Class.Auto variant 0
Class.Review variant 0
Class.Manual variant 0
Position.Anywhere variant 0
Position.AtEnd variant 0
Position.AtStart variant 0
instance Display Class
hash vh1:dd77237a6448b94e638924c06bf70290e8d7ad4875f3947a4daef38403a19450 Class
hash vh1:b4a2f16513e8de9386f9fadf041c7cd4aa6f4aa5dd613854f47bf440d9ec6d77 Position
hash vh1:c83757e13d66f93248826401733a7254e3ab76486453ee698111b04c4710290d Marker
hash vh1:33fb9365f0d83c8acc03263edfa2cc70b1b7cbb8295038767cc5dac026be0917 markers
hash vh1:667ae0387ba7d996a962982aad3f5bc2534994f5cb64fed5665c62b979719cad Finding
hash vh1:3ed038ce1cc35fdc94cf3a51ddfef27500f970c984160507e0706a63189d5a1b Verdict
hash vh1:051d2c1cce5fee74242a3d2e69c2288c5292fc42ce92c3f66b9062782edbd47b Verdict::of_class
hash vh1:73434f0885754b57cc17b6e2f906d90f9d8c4e2711101def5b068138389ed0aa classify
hash vh1:26d3aabc6d9109d7db731cdb0438dfdba1bb719898327f7ded70edaf54a93446 KEPT_AS_WRITTEN
hash vh1:4f40cbdbef5fca0ecf3f2c6646ebba8641382fc70cffd86778bbcb1c257d4872 classify_code
hash vh1:7cf7e04e7443b682bef21da03cd07851176d352b154c9c345eb739ef03f94199 COMPOSITION
hash vh1:f65baf8d918a51d31274eb9513ef394e07cc89e315913819cd75426aa53bc8ea code_only
hash vh1:ea66be73329a249eac0e904b08a529995f7787b97ad952910664286b640dfc47 hits
hash vh1:441e64c5a6dd7f9a37b28fa5e3b349dc3fd3882ac3b591f249a66f7a0298b65d opens_a_statement
hash vh1:d8c2d1abf5b5323d84a75f3f688858e0eda0be78960a665298f10b5edfc3093e mentions
hash vh1:18f47fec8d189a95a8c5f2df27e5a7c464d22ea9e63e51ec872a03ea4d4b540f Tally
hash vh1:7723e9f2e4542c3377157cbfd52d407a2eb5e0916d84a17b948cfde06772a55e Tally::record
hash vh1:ece553170a848e811126d69e873251c1768584dad01e3a1caf9515ebb6eebc69 Tally::count
hash vh1:11f2fa4c5588df005baf6adb39519d1edfe964410e85866be3a434ebdd3a3157 Tally::blocking
hash vh1:cdd3c1cbbae74c5491a030da024577ad111882672904e0844eb40c13c5838c2c Tally::new
