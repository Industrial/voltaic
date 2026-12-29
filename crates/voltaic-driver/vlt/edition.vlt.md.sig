# voltaic interface 1.0 — generated, do not edit
edition 4.0
manifest_edition : &Path -> Option<String> ! none + io + mut inside @ source shared
metadata_edition : &str -> Option<String> ! none + mut inside @ manifest shared
crate_edition : &Path -> Result<Edition, ParseFailure> ! fail ParseFailure + io + mut inside @ source shared
edition_key : &Path -> String ! io + mut inside @ source shared
parse_at : &Path -> &str -> Result<Program, ParseFailure> ! fail ParseFailure + io + mut inside @ source shared, text shared
hash vh1:695c8b32c53a42dfba273813e92fb2cb96652e8322faf863fe486f4f9ffd43f1 manifest_edition
hash vh1:2194e38a40f0271a4bf2f8c00fec18cdae4a7fe843123ec9ac7cbc358536e2ff metadata_edition
hash vh1:08743f9310762e1d9f495d39ae31ae775150f429a79b261bea001eacc0f98208 crate_edition
hash vh1:5debd850fcb25bc43c912838ae74d828509b78219e994f035b56ef635221bbc5 edition_key
hash vh1:e4356eb6fe31b2fd03cd65312844687fdff000d794fa00e88691b7923e392569 parse_at
