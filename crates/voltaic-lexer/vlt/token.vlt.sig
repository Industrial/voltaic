# voltaic 2 signature sidecar — generated, do not edit
is_structural : TokenKind -> bool @ it shared
is_ident : TokenKind -> bool @ it shared
ends_expression : TokenKind -> bool @ it shared
continues_line : TokenKind -> bool @ it shared
Token.kind field
Token.span field
Token.ws_before field
Token.fresh_line field
Token.leading field
Token.trailing field
TokenKind.0 field
TokenKind.parts field
TokenKind.raw field
TokenKind.text field
TokenKind.hashes field
TokenKind.open field
TokenKind.code field
TokenKind.indented field
TokenKind.is_structural method
TokenKind.is_ident method
TokenKind.ends_expression method
TokenKind.continues_line method
StrPart.0 field
StrPart.tokens field
StrPart.spec field
