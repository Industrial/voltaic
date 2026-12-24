# voltaic 2 signature sidecar — generated, do not edit
probe_rename : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ _path shared, text shared
renamed_line : &str -> String @ line shared
respelled : &str -> &str @ word owned
PROBE_RENAME : Rewrite
