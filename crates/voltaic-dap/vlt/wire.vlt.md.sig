# voltaic interface 1.0 — generated, do not edit
edition 4.0
read_message : &mut dyn BufRead -> Result<Option<Value>, String> ! fail String + mut length + diverge @ input shared
write_message : &mut dyn Write -> &Value -> Result<(), String> ! fail String @ output shared, message shared
hash vh1:8a0ef58ca4ff2fdc3385d7ee44ca45185445f27fae2bb554b04f6ee8844a3bc2 read_message
hash vh1:c4527134d35465e85094c81edb6a195342798dd3c482f7bda040aa495d15c3dd write_message
