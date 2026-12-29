# voltaic interface 1.0 — generated, do not edit
edition 4.0
index : Variable -> u32 @ it owned
new : u32 -> Variable @ index owned
fmt : Variable -> &mut Formatter<'_> -> Result @ it shared, f shared
Variable.0 field
Variable.index method
Variable.new method
Variable.fmt method
instance Display Variable
hash vh1:66fc7f6ca958d97ce3ce65504982b55313157c6c193144671eff81a51ef2743f Variable
hash vh1:5730bdec4421ca28f76e1f805098beb322cbad8df661a3e9490b98b8c6a2b5a5 Variable::index
hash vh1:6b92490937025ac1fce68d024f98cd354e952d734e20cee964cd653fcf65b5bc Variable::new
