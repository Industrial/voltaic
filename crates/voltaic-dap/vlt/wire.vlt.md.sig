# voltaic 2 signature sidecar — generated, do not edit
read_message : &mut dyn BufRead -> Result<Option<Value>, String> ! fail String + mut length + diverge @ input shared
write_message : &mut dyn Write -> &Value -> Result<(), String> ! fail String @ output shared, message shared
