# voltaic interface 1.0 — generated, do not edit
edition 4.0
read_message : &mut dyn BufRead -> Result<Option<Value>, String> ! fail String + mut length + diverge @ input shared
write_message : &mut dyn Write -> &Value -> Result<(), String> ! fail String @ output shared, message shared
hash vh1:4a3d66f171a9d71ff745a87acb1cf1965bd00cc9c3e0c5f8bb8ea2d259f02dc3 read_message
hash vh1:a493b2ba818aa9183a90e9589b950150324c3e4163d99a98b5d608c672a24596 write_message
