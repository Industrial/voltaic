# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_type : &syn::Type -> Result<String, String> ! fail String + mut called + diverge @ ty shared
bounds : Vec<&syn::TypeParamBound> -> Result<String, String> ! fail String + mut called + diverge @ items shared
lift_bound : &syn::TypeParamBound -> Result<String, String> ! fail String + mut called + diverge @ one shared
type_path : &syn::Path -> Result<String, String> ! fail String + mut called + diverge @ path shared
generic_argument : &GenericArgument -> Result<(bool, String), String> ! fail String + mut called + diverge @ arg shared
spine : &str -> String ! mut arrow + mut depth + mut last @ text shared
atom : &str -> String @ text shared
hash vh1:44feabe596478b15f49d3579efe1ae7f2f95369938590167e1569fdcf09326ac lift_type
hash vh1:204543729a470d8793af0d0f8ffc5aca7b5ee45c6ca8598704ad617fa8f1ea7d type_path
hash vh1:be8c51f85737e4eca472313450358d51ab0165ff1cd0b84018c46003c17e4bf9 spine
hash vh1:489fbfb48e4952e862086d062225d0daa829546e1f50bd22d0ed36339cb40f60 atom
