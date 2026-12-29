# voltaic interface 1.0 — generated, do not edit
edition 4.0
probe_rename : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ _path shared, text shared
renamed_line : &str -> String @ line shared
respelled : &str -> &str @ word owned
PROBE_RENAME : Rewrite
hash vh1:b55bbfa8222da2ea30f5fd9af560e7043b9032749b3ebce4b33f7c5316b654c1 PROBE_RENAME
