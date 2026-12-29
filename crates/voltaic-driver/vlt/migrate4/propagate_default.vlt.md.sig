# voltaic 2 signature sidecar — generated, do not edit
default_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ path shared, text shared
attribute : &str -> bool @ line shared
without : &[&str] -> usize -> bool -> String @ lines shared, at shared, gap shared
PROPAGATE_DEFAULT : Rewrite
