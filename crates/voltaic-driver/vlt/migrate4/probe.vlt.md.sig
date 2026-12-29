# voltaic interface 1.0 — generated, do not edit
edition 4.0
probe_rename : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ _path shared, text shared
renamed_line : &str -> String @ line shared
respelled : &str -> &str @ word owned
PROBE_RENAME : Rewrite
hash vh1:68783d73150d5751eeb045554370bc9d4c27de3a29d675ac77ac79d9d6a18dab PROBE_RENAME
