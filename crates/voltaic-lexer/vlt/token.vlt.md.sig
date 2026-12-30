# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
TokenKind.Ident variant 1
TokenKind.Kw variant 1
TokenKind.Label variant 1
TokenKind.UserOp variant 1
TokenKind.Int variant 1
TokenKind.Float variant 1
TokenKind.Str variant 2
TokenKind.RawStr variant 2
TokenKind.ByteStr variant 1
TokenKind.CStr variant 1
TokenKind.Char variant 1
TokenKind.Byte variant 1
TokenKind.Newline variant 0
TokenKind.Indent variant 0
TokenKind.Dedent variant 0
TokenKind.Eof variant 0
TokenKind.LParen variant 0
TokenKind.RParen variant 0
TokenKind.LBracket variant 0
TokenKind.RBracket variant 0
TokenKind.LBrace variant 0
TokenKind.RBrace variant 0
TokenKind.Eq variant 0
TokenKind.Arrow variant 0
TokenKind.DrawArrow variant 0
TokenKind.FatArrow variant 0
TokenKind.Compose variant 0
TokenKind.ComposeBack variant 0
TokenKind.Coalesce variant 0
TokenKind.CoalesceEq variant 0
TokenKind.Question variant 0
TokenKind.DotDotDot variant 0
TokenKind.DotDot variant 0
TokenKind.DotDotEq variant 0
TokenKind.DotParen variant 0
TokenKind.DotPlus variant 0
TokenKind.DotMinus variant 0
TokenKind.DotStar variant 0
TokenKind.DotSlash variant 0
TokenKind.DotPercent variant 0
TokenKind.AmpColon variant 0
TokenKind.Backslash variant 0
TokenKind.RustBlock variant 1
TokenKind.MacroBody variant 3
TokenKind.Dollar variant 0
TokenKind.At variant 0
TokenKind.AtAt variant 0
TokenKind.ColonColon variant 0
TokenKind.ColonEq variant 0
TokenKind.Colon variant 0
TokenKind.Comma variant 0
TokenKind.Dot variant 0
TokenKind.Semi variant 0
TokenKind.Plus variant 0
TokenKind.Minus variant 0
TokenKind.Star variant 0
TokenKind.Slash variant 0
TokenKind.Percent variant 0
TokenKind.PlusEq variant 0
TokenKind.MinusEq variant 0
TokenKind.StarEq variant 0
TokenKind.SlashEq variant 0
TokenKind.PercentEq variant 0
TokenKind.CaretEq variant 0
TokenKind.AmpEq variant 0
TokenKind.OrEq variant 0
TokenKind.ShlEq variant 0
TokenKind.ShrEq variant 0
TokenKind.EqEq variant 0
TokenKind.Ne variant 0
TokenKind.Lt variant 0
TokenKind.Gt variant 0
TokenKind.Le variant 0
TokenKind.Ge variant 0
TokenKind.AndAnd variant 0
TokenKind.OrOr variant 0
TokenKind.Bang variant 0
TokenKind.Amp variant 0
TokenKind.Or variant 0
TokenKind.Caret variant 0
TokenKind.Tilde variant 0
TokenKind.Shl variant 0
TokenKind.Shr variant 0
TokenKind.Superscript variant 1
TokenKind.MiddleDot variant 0
StrPart.Text variant 1
StrPart.Interp variant 2
hash vh1:27a64bea579de782d8fe7d8fa59efc5234600f8f712ee5062be8d0e6f81cf3ca Token
hash vh1:924b2c3e7ac070615b4a115d55fddebb495d7e3ed35b34561b8156e9e8ca18f6 TokenKind
hash vh1:2fd2672c1aaef454e489311983cd9031a3962c665e69d84f15c166d5b009e554 TokenKind::is_structural
hash vh1:648d997d81a46c1995594206a847930b4ff04143438ddc831d9d03ce5b87a4c4 TokenKind::is_ident
hash vh1:468532096b391d67c71a1353221660fbfdeb06b7871f52a898da100086983aff TokenKind::ends_expression
hash vh1:fedde489529a0ebc11c3080771ddb904471e8f27a5c8627bd608c22724112f27 TokenKind::continues_line
hash vh1:3f7f3d0aecf9b39223909032f0f4e8f56aafee5daec074c00b16664bac2b7860 StrPart
