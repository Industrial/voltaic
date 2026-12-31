# voltaic interface 1.0 — generated, do not edit
edition 4.0
collect_functions : Application -> &mut Vec<(String, usize)> -> () ! diverge @ it shared, out shared
orphaned : Application -> Vec<Fit> ! diverge @ it shared
fmt : Application -> &mut Formatter<'_> -> Result @ it shared, f shared
integer_kind : &str -> bool @ text shared
described : Fit -> String @ it shared
plus : Term -> &Term -> Term ! diverge @ it shared, other shared
scaled : Term -> i64 -> Term ! diverge @ it shared, factor shared
with_fits : Term -> &BTreeSet<Fit> -> Term @ it shared, more shared
fitting : Term -> &str -> Term ! diverge @ it shared, kind shared
trusted : Term -> Term ! diverge @ it shared
kind_in : Term -> &[(String, String)] -> Option<String> ! none @ it shared, env shared
typed : Term -> &[(String, String)] -> &str -> Term ! diverge @ it shared, env shared, fallback shared
all_fits : Term -> Vec<Fit> ! diverge @ it shared
minus : Term -> &Term -> Term ! diverge @ it shared, other shared
is_constant : Term -> bool @ it shared
mentions : Term -> Vec<&String> ! diverge @ it shared
functions : Term -> Vec<(String, usize)> ! diverge @ it shared
collect_functions : Term -> &mut Vec<(String, usize)> -> () ! diverge @ it shared, out shared
collect_applications : Term -> &mut Vec<Application> -> () ! diverge @ it shared, out shared
substituted : Term -> &BTreeMap<String, Term> -> Term ! mut out + diverge @ it shared, map shared
literal : i64 -> Term @ constant owned
variable : &str -> Term @ name shared
length_of : &str -> Term @ name shared
application : &str -> Vec<Term> -> Term @ function shared, args owned
fmt : Term -> &mut Formatter<'_> -> Result @ it shared, f shared
label : Comparison -> &str @ it owned
negated : Comparison -> Comparison ! diverge @ it owned
collect_words : Bits -> &mut Vec<String> -> () @ it shared, out shared
substituted : Bits -> &BTreeMap<String, Term> -> Bits ! mut out + diverge @ it shared, map owned
of_term : &Term -> Bits @ term shared
fmt : Bits -> &mut Formatter<'_> -> Result @ it shared, f shared
negated : Predicate -> Predicate ! diverge @ it shared
typed : Predicate -> &[(String, String)] -> Predicate ! diverge @ it shared, env owned
trusted : Predicate -> Predicate ! diverge @ it shared
fits : Predicate -> Vec<Fit> ! diverge @ it shared
collect_fits : Predicate -> &mut Vec<Fit> -> () ! diverge @ it shared, out shared
is_bitwise : Predicate -> bool ! diverge @ it shared
is_arithmetic : Predicate -> bool ! diverge @ it shared
mentions : Predicate -> Vec<String> ! diverge @ it shared
functions : Predicate -> Vec<(String, usize)> ! diverge @ it shared
collect_functions : Predicate -> &mut Vec<(String, usize)> -> () ! diverge @ it shared, out shared
applications : Predicate -> Vec<Application> ! diverge @ it shared
collect_applications : Predicate -> &mut Vec<Application> -> () ! diverge @ it shared, out shared
substituted : Predicate -> &BTreeMap<String, Term> -> Predicate ! mut out + diverge @ it shared, map owned
collect_mentions : Predicate -> &mut Vec<String> -> () ! diverge @ it shared, out shared
always : Predicate
never : Predicate
compare : Term -> Comparison -> Term -> Predicate @ left owned, op owned, right owned
fmt : Predicate -> &mut Formatter<'_> -> Result @ it shared, f shared
conjunct : &Predicate -> String @ p shared
LEN : &str
UNRESOLVED : &str
Application.function field
Application.args field
Application.collect_functions method
Application.orphaned method
Application.fmt method
Fit.term field
Fit.kind field
Fit.described method
Term.weights field
Term.applied field
Term.constant field
Term.fits field
Term.plus method
Term.scaled method
Term.with_fits method
Term.fitting method
Term.trusted method
Term.kind_in method
Term.typed method
Term.all_fits method
Term.minus method
Term.is_constant method
Term.mentions method
Term.functions method
Term.collect_functions method
Term.collect_applications method
Term.substituted method
Term.literal method
Term.variable method
Term.length_of method
Term.application method
Term.fmt method
Comparison.label method
Comparison.negated method
Bits.0 field
Bits.op field
Bits.left field
Bits.right field
Bits.collect_words method
Bits.substituted method
Bits.of_term method
Bits.fmt method
Predicate.left field
Predicate.op field
Predicate.right field
Predicate.0 field
Predicate.negated method
Predicate.typed method
Predicate.trusted method
Predicate.fits method
Predicate.collect_fits method
Predicate.is_bitwise method
Predicate.is_arithmetic method
Predicate.mentions method
Predicate.functions method
Predicate.collect_functions method
Predicate.applications method
Predicate.collect_applications method
Predicate.substituted method
Predicate.collect_mentions method
Predicate.always method
Predicate.never method
Predicate.compare method
Predicate.fmt method
Comparison.Below variant 0
Comparison.AtMost variant 0
Comparison.Same variant 0
Comparison.Different variant 0
Comparison.AtLeast variant 0
Comparison.Above variant 0
Bits.Word variant 1
Bits.Constant variant 1
Bits.Operation variant 3
Predicate.Compare variant 3
Predicate.Bitwise variant 3
Predicate.All variant 1
Predicate.Any variant 1
instance Display Application
instance Display Term
instance Display Bits
instance Display Predicate
hash vh1:4fc29057463bec1c8b909f22bcf06143d57284de8e1cca21ad2e19dfeba2cdd5 LEN
hash vh1:2b5ce4c50fc8c72c2c88782125e7b7cd93a06e95cabddae5fce3ab7d3e6c0450 Application
hash vh1:5da556f7a917509866b8ed2a40ed52437b561c930c974d60571b90a6c878cb84 UNRESOLVED
hash vh1:2f7309abb0ca3efab337803c3bffd59b978da137c66ae667775411848d1e414e integer_kind
hash vh1:d2744bb80677b2eba4a1a8b84f49e6d21a0960eb0c6bb19105c0768920f0ec0c Fit
hash vh1:074e31be69a23252231246de06415ecd98a3d45957cf280522c685328932fdbc Fit::described
hash vh1:f0d40686f0b88f9490f904eb300b0495a788f42d4f661b4f1cf829715a78bec4 Term
hash vh1:75c0a25760c1813154a65fb8c16ae90fbc51167f8a6a1fc8ca1dbdccd8e9aafd Term::plus
hash vh1:997809c6db01c2d5cf4f857482eb9449b19012c12f8d231840b33abd99a4a1a6 Term::scaled
hash vh1:431b1ddea796a82fcff8715d1191677a351393382529f8de713920d273891eda Term::fitting
hash vh1:cd03befaa31912109e23ad5c0c88c40f29cda4a5d46b3f25a4c7a758878add82 Term::trusted
hash vh1:9a9435627e7d878c753af5505040d045e30adc5c57d1a50ede9c018379ebf145 Term::kind_in
hash vh1:074e969a6ee4141648038992e31617b86c1251d01e0e1e7ee36117e704aec99e Term::typed
hash vh1:5eb981060ef6f8c1f968d420d2db30373743008c3e640e8961d0f292cc606280 Term::all_fits
hash vh1:be89d465042f6631c50627ce46a3c74e7ed231952aead79a513557c29b0084c8 Term::minus
hash vh1:e6ed2acca46d3235ee92778e8e1a8d98855731698abbf7cf8a280c72b95be1ac Term::is_constant
hash vh1:5e98b66f7b71d8712e43a1b4634de9295f1ecd39ede6fc1e3415ec21e3373762 Term::mentions
hash vh1:c33a4b6084a48690b725c26a0137a57d900dc72b0f7a28dc9a230a223f3fc4ef Term::functions
hash vh1:fb215002a819a8d3348fbfb0221b7c8a00c5c104fd6fd672f644c5b18ea96092 Term::collect_applications
hash vh1:e9dc912345dec3eca5bcd9a338c5acc7c924f3959946f1d59bc3aeb49eaaa58e Term::substituted
hash vh1:d3b78ccd6699ef767bb8a01ce4c4a8566c7f2972293824bfc526069f9fc63a15 Term::literal
hash vh1:b7fa1f3f8cf1a05a836c9777a119ca21ad90d5a0412adeee593d9390946aff14 Term::variable
hash vh1:63205db3f9fa7bdd1cf21ee8f64920470c46fe822b88bc60d73f52a01dc3b07c Term::length_of
hash vh1:3fbf75bbcaa2cb1ee6c69ae46c742ce423610b3e16c386601290c947e38c077b Term::application
hash vh1:ed0e5002362cf6b6dc5e779e8088e7e48e5231e9b83d4fb22348415b5bd05e6e Comparison
hash vh1:5bebfe914eef40f550afe9f515ad997f38d44187a8a5ff94264701319ee8d53d Comparison::label
hash vh1:edfa9eda65c6dc28a058d7a4ea0e215b20ff0aaaa61f9fc441351fc17d69a44c Comparison::negated
hash vh1:1daeef199cb51c541b5da613337e39853e35118645a131bcbd33aa3beaf2bf41 Bits
hash vh1:f3ed1ae32ba3bc8f0877bc422b0931ade8f93856ba69cdb1f330970b41cd6f56 Bits::collect_words
hash vh1:f7039f4b615e19a461dfc823593b32444fc0eb15dd3af3925898ea5b153e8abb Bits::substituted
hash vh1:5a4416c0afffd86ae8ee859851f3a8d93cb37da712f07c139140a509238e9028 Bits::of_term
hash vh1:f3c343610f035c9495a5edb38f3676b2e95729f5d6d564d65d88b7e35d6d63a6 Predicate
hash vh1:10721ac0b16494c0c745aa1e0e216e936a097d6e0b19cbfb52d1790bb2fe7b51 Predicate::negated
hash vh1:882b5f499a5733551dea40736db2545a8e23670257f8bb889aef461a31f3ae87 Predicate::typed
hash vh1:9b9898e607b6e0a1b1f987880cdc1743ab2f85265f72c3965420e05f7c94b8be Predicate::trusted
hash vh1:bf25c6637535605e76dfdc20941c426da674089f868d9f32445f3919f989770e Predicate::fits
hash vh1:a00856ff1c018b71a9b80ba7aaa7120b42bb70baafe9e0cb815560e191574923 Predicate::is_bitwise
hash vh1:c00b5856acbd49857988a986451d8f719fd7dfeba051bdfc6f67338da33bbcb8 Predicate::is_arithmetic
hash vh1:c02c07235d7776cac2c6f794641a2e4858c9d30d3b747633b8d48962081caddd Predicate::mentions
hash vh1:02232df3ad50693e59039ef6c29df12778ce40b535ec08c0627ed46a4551c045 Predicate::functions
hash vh1:a4386c8dda40f871bc7d7df832503d07724aa7b57a8e83308f761383c4266bec Predicate::applications
hash vh1:fe5d1342de64cb55b5cb58368e0292ed26a60eb80d5faf0fc31ca9eaa9cc1e8d Predicate::substituted
hash vh1:e493704f9ad869826efddbf9b2a33376e214269b896d3e72a3f85255e6005079 Predicate::always
hash vh1:c80000922d920620cce1ee7f4038c9a69429644e1b4eef70c24f8f3a692dacdd Predicate::never
hash vh1:719713596f4f3556c88e97fe32553e54a3922985c156c3c0e3d6c74e8a59adb1 Predicate::compare
