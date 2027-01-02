# voltaic interface 1.0 — generated, do not edit
edition 4.0
read_message : &mut dyn BufRead -> Result<Option<Value>, String> ! fail String + mut closed + mut length + diverge @ input shared
write_message : &mut dyn Write -> &Value -> Result<(), String> ! fail String @ output shared, message shared
hash vh1:6ca735345a0d7d2da1b487fe08bdb77a937d185bcb44e4b641574df252f0715e read_message
hash vh1:a493b2ba818aa9183a90e9589b950150324c3e4163d99a98b5d608c672a24596 write_message
