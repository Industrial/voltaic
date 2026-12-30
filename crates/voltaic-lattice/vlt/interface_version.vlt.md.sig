# voltaic interface 1.0 — generated, do not edit
edition 4.0
shown : InterfaceVersion -> String @ it shared
interface_version : &str -> InterfaceVersion @ text shared
assess : &str -> Assessment @ text owned
fact_line : &str -> Option<Fact> ! none @ line shared
recognised : &str -> bool @ line shared
unknown_kinds : &str -> Vec<String> @ text shared
InterfaceVersion.major field
InterfaceVersion.minor field
InterfaceVersion.shown method
Assessment.0 field
Assessment.1 field
Fact.0 field
Assessment.Current variant 0
Assessment.Legacy variant 0
Assessment.NewerMinor variant 2
Assessment.NewerMajor variant 1
Fact.EditionLine variant 1
Fact.VariantLine variant 1
Fact.InstanceLine variant 1
Fact.MacroLine variant 1
Fact.HashLine variant 1
hash vh1:4554105168bff90f58ea5282bd9cf27d4bb370733b2762c43e131f4f8c4bc99a InterfaceVersion
hash vh1:d64cef8af3ca29ecbe47fc6d239ecbe6e82791836cdcb4b8e2ec8a9055c1cb5e InterfaceVersion::shown
hash vh1:bd38e17aaec46e4455038784f4cee61931a72037246f1cbc55715bb7ced6b74d interface_version
hash vh1:b1f5ea1af84d9a1494f080a644294e6ad699e02fe5626a281119a20c3b546a8f Assessment
hash vh1:ed7241d3b7147d9985b079ca72358aba24166bb249cd0ce959241692f02202da assess
hash vh1:78798eb361b39935c28c485f9a63e3dc036a37ba0d44538c4255ac7d109f0dfb Fact
hash vh1:045e2f974ea43117e429ad0bff3eb2d5f85c81b9dd78d9d4ab9e7b9aa577e62f fact_line
hash vh1:c017e6de2b3d420f622bcca753d878d4ffebcd40fb09a0ba0d95dc720576ae49 recognised
hash vh1:fd5f58fddcb04ce2d9a6a98a3a20d38bdeaaf6dad62c06b4a859b2e941f69c40 unknown_kinds
