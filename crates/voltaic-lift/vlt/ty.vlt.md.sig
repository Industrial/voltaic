# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_type : &syn::Type -> Result<String, String> ! fail String + mut called + diverge @ ty shared
bounds : Vec<&syn::TypeParamBound> -> Result<String, String> ! fail String + mut called + diverge @ items shared
type_path : &syn::Path -> Result<String, String> ! fail String + mut called + diverge @ path shared
spine : &str -> String ! mut arrow + mut depth + mut last @ text shared
atom : &str -> String @ text shared
hash vh1:8194d40f6c0927feafbdff8cf416d3322d66991033d4c94be82ab911364936d4 lift_type
hash vh1:2a2c1fae09448920bcc975c0a49f361703d2741f8eeba7267a7a07772e5a7adc type_path
hash vh1:be8c51f85737e4eca472313450358d51ab0165ff1cd0b84018c46003c17e4bf9 spine
hash vh1:489fbfb48e4952e862086d062225d0daa829546e1f50bd22d0ed36339cb40f60 atom
