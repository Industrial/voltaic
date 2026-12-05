# voltaic 2 signature sidecar — generated, do not edit
lean_name : &str -> String @ text shared
lean_path : &str -> String @ key shared
reserved : &str -> bool @ text shared
argument : &str -> String @ text owned
applied : &str -> &[String] -> String @ head owned, parts shared
unwrapped : &str -> String @ text owned
effectful : &str -> bool @ text owned
enclosed_action : &str -> Option<String> ! none @ text shared
returned : &str -> String @ text shared
