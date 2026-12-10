# voltaic 2 signature sidecar — generated, do not edit
lean_name : &str -> String @ text shared
lean_path : &str -> String @ key shared
reserved : &str -> bool @ __vlt_a0 shared
argument : &str -> String @ text shared
applied : &str -> &[String] -> String @ head shared, parts shared
unwrapped : &str -> String ! mut depth @ text shared
effectful : &str -> bool @ text shared
enclosed_action : &str -> Option<String> ! none + mut depth @ text shared
returned : &str -> String ! mut depth @ text shared
