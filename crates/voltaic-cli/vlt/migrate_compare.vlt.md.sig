# voltaic interface 1.0 — generated, do not edit
edition 4.0
compounded_alike : &Path -> &str -> &str -> bool @ path shared, original shared, migrated shared
recorded_alike : &Path -> &str -> &str -> bool @ path shared, recorded shared, migrated shared
compounded : &str -> String @ text shared
compound_line : &str -> String @ line shared
compound_with : &str -> &str -> &str -> &str -> Option<String> ! none @ indent shared, place shared, rest shared, op shared
regrouped : &str -> Vec<String> @ text shared
uncommented : &str -> String @ text shared
hash vh1:3a4ac076767d173184dc81b76f40aad4e6af6317abd5e0cc3c4d633e94ef6f01 compounded_alike
hash vh1:fb469f70e28db3e44a4b57f05307644456e7ac56877909921b9dc4e8ecef5624 recorded_alike
hash vh1:34034bf818236bc8e7a30572a81a99dbf30495ba783336ae60a4b499d33da3db compounded
hash vh1:6b81d8194588c553720d91b60a736fea6f173774779ad8120dc983bb2101f186 regrouped
hash vh1:2f055a90b72e306bf93de892e850a6643734842db6378b2d513c5d9ff63e7493 uncommented
