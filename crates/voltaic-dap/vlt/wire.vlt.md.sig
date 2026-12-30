# voltaic interface 1.0 — generated, do not edit
edition 4.0
read_message : &mut dyn BufRead -> Result<Option<Value>, String> ! fail String + mut length + diverge @ input shared
write_message : &mut dyn Write -> &Value -> Result<(), String> ! fail String @ output shared, message shared
hash vh1:c75f7e8ff49815f245e0a15a69c3d8027d90b624ca9495c58c1cca2431bcac57 read_message
hash vh1:a493b2ba818aa9183a90e9589b950150324c3e4163d99a98b5d608c672a24596 write_message
