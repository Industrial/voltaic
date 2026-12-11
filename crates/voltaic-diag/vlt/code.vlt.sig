# voltaic 2 signature sidecar — generated, do not edit
number : Code -> u16 @ it shared
text : Code -> String @ it shared
is_lexical : Code -> bool @ it shared
all : &[Code]
text : DiagnosticCode -> String @ it shared
is_voltaic : DiagnosticCode -> bool @ it shared
from : Code -> DiagnosticCode @ code owned
name : Lint -> &str @ it shared
code : Lint -> Code @ it shared
allow_attribute : Lint -> String @ it shared
allow_comment : Lint -> String @ it shared
all : &[Lint]
from_allow_attribute : &str -> Option<Lint> ! none @ text shared
from_allow_comment : &str -> Option<Lint> ! none @ text shared
Code.number method
Code.text method
Code.is_lexical method
Code.all method
DiagnosticCode.0 field
DiagnosticCode.text method
DiagnosticCode.is_voltaic method
DiagnosticCode.from method
Lint.name method
Lint.code method
Lint.allow_attribute method
Lint.allow_comment method
Lint.all method
Lint.from_allow_attribute method
Lint.from_allow_comment method
