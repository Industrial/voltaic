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
hash vh1:127099227e098174a4aa44ba34189e4aa2b46967f8af019bdf56a9ad2fd9e998 Code
hash vh1:85b30a37bb51239a6af517856d6b32bf3d5d1cb13f5f56dcbe2974d409ce56f5 Code::number
hash vh1:74836dfc065a861d0a775d6065e432bde8a2422474826ddb0f6873dfb4a8ddf8 Code::text
hash vh1:12280c0f31ee035fe2e5150b8e2ef90338b1baf90c00b967db7c89ed96da40da Code::all
hash vh1:83dfaae4f0296e564bea5c8fbee8f1d1f719325fc16dfe4b9d97b0a29f0111ef DiagnosticCode
hash vh1:0b46c7980d76c26a307ff04b0df8b6bab868609f5dde82f8ba13ca8c636dfd9c DiagnosticCode::text
hash vh1:a97f56dcb858e3000f94be1dcc1da15d08175d8ab244bbafafd3805d85fc4129 DiagnosticCode::is_voltaic
hash vh1:3ad798852b22b2b4312d6605e9221d1eb23074e2c0b467a4cca3c8c2e2042328 Lint
hash vh1:c659889335f194c10b0d3ad9a6a279d0f65b6933a75abfeda84c22eb9454b5bb Lint::name
hash vh1:047c28a4acbb037d8aa20192644adf5d387038a2f098525c6a4bba7e2b5869ce Lint::code
hash vh1:460d39c6fd80b7b0b0769ce6745a63ffa33df93d2821dacc0f79eee1758bf7a8 Lint::allow_attribute
hash vh1:b7184e8fdbb82049512e67c7aa61b8c4869afd71558617090d38336e37c576fb Lint::allow_comment
hash vh1:6102369d4af2d30251dd2d4873c4ddb5c89d1c9be4290e392a80630701dfffaa Lint::all
hash vh1:6fc5694fc42d9615d3c16a6c0e3c44587e09acce0ca8603fe555855f3f4b6bc5 Lint::from_allow_attribute
hash vh1:2217148c4c75feb566f254c029a869e37c192645043cc14c800e0d9217e8c2ca Lint::from_allow_comment
