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
hash vh1:43d717bb9b842e4a4b655940a589eacab129dcae767f6e41fc5c6ea988c66a0c interface_version
hash vh1:b1f5ea1af84d9a1494f080a644294e6ad699e02fe5626a281119a20c3b546a8f Assessment
hash vh1:7be275ada2a8e3cf4a8c7897fdba851e87867d9f56782a090f99dc791d5b2b70 assess
hash vh1:78798eb361b39935c28c485f9a63e3dc036a37ba0d44538c4255ac7d109f0dfb Fact
hash vh1:431526acd7a7665fc063f906b2ffd1e4bc7bd885cad05afc51e9a7bb422379f2 fact_line
hash vh1:52b205a3a92f164c8935cce4214092fea3a25beb4aa7fde1c8f611df7d60e45d recognised
hash vh1:8f6201179964d05ba2809502a1c05176790e547fb58e4ed00ceef7a29f7bcb26 unknown_kinds
