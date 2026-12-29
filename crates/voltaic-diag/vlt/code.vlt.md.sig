# voltaic interface 1.0 — generated, do not edit
edition 4.0
number : Code -> u16 @ it owned
text : Code -> String @ it owned
is_lexical : Code -> bool @ it owned
all : &[Code]
text : DiagnosticCode -> String @ it shared
is_voltaic : DiagnosticCode -> bool @ it shared
from : Code -> DiagnosticCode @ code owned
name : Lint -> &str @ it owned
code : Lint -> Code @ it owned
allow_attribute : Lint -> String @ it owned
allow_comment : Lint -> String @ it owned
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
Code.TabIndent variant 0
Code.InconsistentDedent variant 0
Code.UnterminatedString variant 0
Code.UnterminatedRawString variant 0
Code.UnterminatedInterpolation variant 0
Code.UnterminatedFence variant 0
Code.UnterminatedAttribute variant 0
Code.UnterminatedByteLiteral variant 0
Code.UnknownEscape variant 0
Code.MalformedNumber variant 0
Code.UnexpectedCharacter variant 0
Code.UnbalancedDelimiter variant 0
Code.BadQuote variant 0
Code.ExpectedToken variant 0
Code.ExpectedExpression variant 0
Code.ExpectedName variant 0
Code.ExpectedType variant 0
Code.EmptyBody variant 0
Code.ModuleScopeBinding variant 0
Code.EllipsisRestPattern variant 0
Code.NestingTooDeep variant 0
Code.SpacedPathSeparator variant 0
Code.NewtypeShape variant 0
Code.LocalTest variant 0
Code.ReservedWord variant 0
Code.MethodCallSyntax variant 0
Code.PipelineSection variant 0
Code.OptionalChaining variant 0
Code.RetiredSpelling variant 0
Code.WhereGroupShape variant 0
Code.BoundClauseShape variant 0
Code.PatternSynonymShape variant 0
Code.UndeclaredOperator variant 0
Code.OperatorPrecedence variant 0
Code.NonAssociativeOperator variant 0
Code.OperatorShape variant 0
Code.OverShape variant 0
Code.SignatureNotInferred variant 0
Code.KindShape variant 0
Code.InstanceUnresolved variant 0
Code.LoweringShape variant 0
Code.SpecialisationDiverges variant 0
Code.ParameterPosition variant 0
Code.ArrowPosition variant 0
Code.ContinuationCapture variant 0
Code.TemplateEscape variant 0
Code.UnwrapUsed variant 0
Code.CommentAllowPragma variant 0
Code.ShadowedBinding variant 0
Code.LatticeConflict variant 0
Code.PrefixAfterCallee variant 0
Code.LegacyInterpolation variant 0
Code.ParallelEligible variant 0
Code.ReturnInCallbackTail variant 0
Code.ReservedIdentifier variant 0
Code.StaleSidecar variant 0
Code.RustdocFormat variant 0
Code.InterfaceNewerMajor variant 0
Code.InterfaceNewerMinor variant 0
Code.MissingMember variant 0
Code.NothingToDischarge variant 0
Code.TwoLayers variant 0
Code.HandlerWithoutError variant 0
Code.ValueUnknown variant 0
Code.EffectNotAdmitted variant 0
Code.ModeConflict variant 0
Code.RefinementOutsideFragment variant 0
Code.RefinementUnanswered variant 0
Code.RefinementUnproved variant 0
Code.RefinementCheckShape variant 0
Code.KaniParameter variant 0
Code.KaniShape variant 0
Code.ProvideShape variant 0
Code.ProvidePath variant 0
Code.SchemaSyntax variant 0
Code.SchemaType variant 0
Code.SchemaName variant 0
Code.RangeLiteral variant 0
Code.RangeShape variant 0
Code.AmbiguousName variant 0
Code.ArgumentLabel variant 0
Code.BinaryPatternShape variant 0
Code.PatternTestBinds variant 0
Code.BroadcastShape variant 0
Code.UnitShape variant 0
Code.StateShape variant 0
Code.RecordShape variant 0
Code.MissingField variant 0
Code.LinearValue variant 0
Code.ViaShape variant 0
Code.AsyncRecursion variant 0
Code.UnawaitedCopy variant 0
Code.CopyNameCollision variant 0
Code.UnhandledEffect variant 0
Code.HandlerShape variant 0
Code.FromlessJoin variant 0
Code.RenameName variant 0
Code.RenameGenerated variant 0
Code.RenameCollision variant 0
Code.RenameUnreachable variant 0
Code.RefactorCertificate variant 0
Code.DebugMapMissing variant 0
Code.DebugLineUnmapped variant 0
Code.DebugAdapterMissing variant 0
Code.ParallelShape variant 0
Code.ConstIneligible variant 0
Code.BinaryConstructionShape variant 0
Code.BitValueTooWide variant 0
Code.BinaryConstructionPattern variant 0
Code.DataNameClash variant 0
Code.WrapperUnresolved variant 0
Code.LazyPlacement variant 0
Code.LazyShape variant 0
Code.ExportType variant 0
Code.ExportShape variant 0
Code.ExportSite variant 0
Code.ExportClass variant 0
Code.ExportError variant 0
Code.HoleUnsolved variant 0
Code.ResumableShape variant 0
Code.ResumableLoop variant 0
Code.ResumableUnsolved variant 0
Code.DoubleResume variant 0
Code.HoleUnfilled variant 0
Code.LiftKept variant 0
Code.LiftUnverified variant 0
Code.LiftInput variant 0
Code.FieldShadow variant 0
Code.ApplyAfterCall variant 0
Code.MacroAmbiguous variant 0
Code.OrAfterIs variant 0
Code.LambdaShape variant 0
Code.ConstructionShape variant 0
Code.DottedHeadAmbiguous variant 0
Code.UnknownDottedHead variant 0
Code.PropagationAmbiguous variant 0
Code.ModuleValueNotConst variant 0
Code.MixedPatternAssignment variant 0
Code.TypoBinding variant 0
Code.FromShape variant 0
Code.OwnTypeClassBlock variant 0
Code.EditionUnknown variant 0
DiagnosticCode.Voltaic variant 1
DiagnosticCode.Foreign variant 1
Lint.Unwrap variant 0
Lint.Shadow variant 0
instance From<Code> DiagnosticCode
hash vh1:4681aa06268b17971a60eabb7f65ff9e3a385c93b134037cc4d10538146436cb Code
hash vh1:64b8ca18a4cc9a86710cf46a87cc5aba98d3f8cf9ced7ad73c2895f32691b97c Code::number
hash vh1:89b629041bbd7ad8eaeec0980bcc0f432dafe24f6cb1b7d90573b1b2c14d23b5 Code::text
hash vh1:12c372cc61819bd4c923631bfb677996b7111ba910a40246969370c4e869b92d Code::all
hash vh1:83dfaae4f0296e564bea5c8fbee8f1d1f719325fc16dfe4b9d97b0a29f0111ef DiagnosticCode
hash vh1:707d4ed139d52387ca37e54bfaef2b8fc5c74ab02aeb19650f1bad9c945411af DiagnosticCode::text
hash vh1:a97f56dcb858e3000f94be1dcc1da15d08175d8ab244bbafafd3805d85fc4129 DiagnosticCode::is_voltaic
hash vh1:3ad798852b22b2b4312d6605e9221d1eb23074e2c0b467a4cca3c8c2e2042328 Lint
hash vh1:c659889335f194c10b0d3ad9a6a279d0f65b6933a75abfeda84c22eb9454b5bb Lint::name
hash vh1:892827aef75d48d26ba6c2324e0bc9740d178fa202c048d55273c6c5e0e5295d Lint::code
hash vh1:460d39c6fd80b7b0b0769ce6745a63ffa33df93d2821dacc0f79eee1758bf7a8 Lint::allow_attribute
hash vh1:b7184e8fdbb82049512e67c7aa61b8c4869afd71558617090d38336e37c576fb Lint::allow_comment
hash vh1:6102369d4af2d30251dd2d4873c4ddb5c89d1c9be4290e392a80630701dfffaa Lint::all
hash vh1:8fb23e0d2183fef7ad73f979297bae87a94b71ebfdcfd6fb4a798b9145f88367 Lint::from_allow_attribute
hash vh1:f29c3cd8861b99b7e728a1e26689e4b2b428f2aa9e19fe00641b88d13107ef48 Lint::from_allow_comment
