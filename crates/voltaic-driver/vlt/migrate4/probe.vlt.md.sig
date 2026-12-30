# voltaic interface 1.0 — generated, do not edit
edition 4.0
probe_rename : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ _path shared, text shared
renamed_line : &str -> String @ line shared
respelled : &str -> &str @ word owned
PROBE_RENAME : Rewrite
hash vh1:ee267c69eb3bdfc563be4d1d34eeab9e3cd04d3e4dc51e8cc786ede65010161a PROBE_RENAME
