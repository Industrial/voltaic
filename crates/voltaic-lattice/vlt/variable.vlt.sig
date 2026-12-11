# voltaic 2 signature sidecar — generated, do not edit
index : Variable -> u32 @ self shared
new : u32 -> Variable @ index owned
fmt : Variable -> &mut Formatter<'_> -> Result @ self shared, f shared
Variable.0 field
Variable.index method
Variable.new method
Variable.fmt method
