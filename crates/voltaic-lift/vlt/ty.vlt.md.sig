# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_type : &syn::Type -> Result<String, String> ! fail String + mut called + diverge @ ty shared
bounds : Vec<&syn::TypeParamBound> -> Result<String, String> ! fail String + mut called + diverge @ items shared
type_path : &syn::Path -> Result<String, String> ! fail String + mut called + diverge @ path shared
spine : &str -> String ! mut arrow + mut depth + mut last @ text shared
atom : &str -> String @ text shared
hash vh1:e5cb0e962220bd2456a4f5613ea117dd84fcba5e1eea9d004405bf098ad0d080 lift_type
hash vh1:e3798a50228c22e0b0d78f0d5ade131e44a55114647879bc7600aceb6c561b62 type_path
hash vh1:be8c51f85737e4eca472313450358d51ab0165ff1cd0b84018c46003c17e4bf9 spine
hash vh1:489fbfb48e4952e862086d062225d0daa829546e1f50bd22d0ed36339cb40f60 atom
