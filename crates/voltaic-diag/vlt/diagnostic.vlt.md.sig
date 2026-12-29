# voltaic interface 1.0 — generated, do not edit
edition 4.0
is_fatal : Severity -> bool @ it owned
to_miette : Severity -> miette::Severity @ it owned
fmt : Diagnostic -> &mut Formatter<'_> -> Result @ it shared, f shared
Severity.is_fatal method
Severity.to_miette method
Diagnostic.code field
Diagnostic.severity field
Diagnostic.message field
Diagnostic.span field
Diagnostic.related field
Diagnostic.notes field
Diagnostic.help field
Diagnostic.path field
Diagnostic.source field
Diagnostic.fmt method
Severity.Error variant 0
Severity.Warning variant 0
instance Display Diagnostic
instance Error Diagnostic
hash vh1:d2fd7e5cdadc03fb5fb5c62949e5afda50c6dd0b6f84156590d9e3cad36d12f8 Severity
hash vh1:424954052f149f1e9fa4c827da3f65ef9dec0834b0361656f11db4215a6ecab2 Severity::is_fatal
hash vh1:2ed57dac8b92b722c0d32d53fce0e8731684eda58a38f8d7e3683a5f69e6a676 Severity::to_miette
hash vh1:41485d8206e8f2cfa5ee064c9db642af5218295aecdd67c9f10e665afab203d0 Diagnostic
