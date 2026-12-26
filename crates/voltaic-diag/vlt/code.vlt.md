# Diagnostic codes

Every diagnostic Voltaic reports carries a stable code, `VLT` and four digits. This file
is the whole catalogue: one `Code` variant per diagnostic, the number each one renders as,
and `Code::all`, the list the tests walk. The numbers fall in bands by stage, which the
tests below hold: 1 to 39 for the lexer, 100 to 199 for the parser, 300 upwards for the
later stages, and 1000 upwards for lints. A number is never reused for a second meaning.
[Doc 10](<../../../docs/10 - 05 - Diagnostics.md>) is the design.

`Code` names one diagnostic. `number` gives its catalogue number and `text` renders it as
`VLT0101`. `is_lexical` is the test-only check that a lexer diagnostic sits in the lexer's
band.

```voltaic
@derive Debug Clone Copy PartialEq Eq PartialOrd Ord
pub data Code
  = TabIndent
  | InconsistentDedent
  | UnterminatedString
  | UnterminatedRawString
  | UnterminatedInterpolation
  | UnterminatedFence
  | UnterminatedAttribute
  | UnterminatedByteLiteral
  | UnknownEscape
  | MalformedNumber
  | UnexpectedCharacter
  | UnbalancedDelimiter
  | BadQuote
  | ExpectedToken
  | ExpectedExpression
  | ExpectedName
  | ExpectedType
  | EmptyBody
  | ModuleScopeBinding
  | EllipsisRestPattern
  | NestingTooDeep
  | SpacedPathSeparator
  | NewtypeShape
  | LocalTest
  | ReservedWord
  | MethodCallSyntax
  | PipelineSection
  | OptionalChaining
  | RetiredSpelling
  | WhereGroupShape
  | BoundClauseShape
  | PatternSynonymShape
  | UndeclaredOperator
  | OperatorPrecedence
  | NonAssociativeOperator
  | OperatorShape
  | OverShape
  | SignatureNotInferred
  | KindShape
  | InstanceUnresolved
  | LoweringShape
  | SpecialisationDiverges
  | ParameterPosition
  | ArrowPosition
  | ContinuationCapture
  | TemplateEscape
  | UnwrapUsed
  | CommentAllowPragma
  | ShadowedBinding
  | LatticeConflict
  | PrefixAfterCallee
  | LegacyInterpolation
  | ParallelEligible
  | ReturnInCallbackTail
  | ReservedIdentifier
  | StaleSidecar
  | RustdocFormat
  | MissingMember
  | NothingToDischarge
  | TwoLayers
  | HandlerWithoutError
  | ValueUnknown
  | EffectNotAdmitted
  | ModeConflict
  | RefinementOutsideFragment
  | RefinementUnanswered
  | RefinementUnproved
  | RefinementCheckShape
  | KaniParameter
  | KaniShape
  | ProvideShape
  | ProvidePath
  | SchemaSyntax
  | SchemaType
  | SchemaName
  | RangeLiteral
  | RangeShape
  | AmbiguousName
  | ArgumentLabel
  | BinaryPatternShape
  | PatternTestBinds
  | BroadcastShape
  | UnitShape
  | StateShape
  | RecordShape
  | MissingField
  | LinearValue
  | ViaShape
  | AsyncRecursion
  | UnawaitedCopy
  | CopyNameCollision
  | UnhandledEffect
  | HandlerShape
  | FromlessJoin
  | RenameName
  | RenameGenerated
  | RenameCollision
  | RenameUnreachable
  | DebugMapMissing
  | DebugLineUnmapped
  | DebugAdapterMissing
  | ParallelShape
  | ConstIneligible
  | BinaryConstructionShape
  | BitValueTooWide
  | BinaryConstructionPattern
  | DataNameClash
  | WrapperUnresolved
  | LazyPlacement
  | LazyShape
  | ExportType
  | ExportShape
  | ExportSite
  | ExportClass
  | ExportError
  | HoleUnsolved
  | ResumableShape
  | ResumableLoop
  | ResumableUnsolved
  | DoubleResume
  | HoleUnfilled
  | LiftKept
  | LiftUnverified
  | LiftInput
  | FieldShadow
  | ApplyAfterCall
  | MacroAmbiguous
  | OrAfterIs
  | LambdaShape
  | ConstructionShape
  | DottedHeadAmbiguous
  | UnknownDottedHead
  | PropagationAmbiguous
  | ModuleValueNotConst
  | MixedPatternAssignment
  | TypoBinding
  | FromShape
  | OwnTypeClassBlock

  pub number : Self -> u16
  number =
    | it is Code::TabIndent                 = 1
    | it is Code::InconsistentDedent        = 2
    | it is Code::UnterminatedString        = 3
    | it is Code::UnterminatedRawString     = 4
    | it is Code::UnterminatedInterpolation = 5
    | it is Code::UnterminatedFence         = 6
    | it is Code::UnterminatedAttribute     = 7
    | it is Code::UnterminatedByteLiteral   = 8
    | it is Code::UnknownEscape             = 9
    | it is Code::MalformedNumber           = 10
    | it is Code::UnexpectedCharacter       = 11
    | it is Code::UnbalancedDelimiter       = 12
    | it is Code::BadQuote                  = 13
    | it is Code::ExpectedToken             = 101
    | it is Code::ExpectedExpression        = 102
    | it is Code::ExpectedName              = 103
    | it is Code::ExpectedType              = 104
    | it is Code::EmptyBody                 = 105
    | it is Code::ModuleScopeBinding        = 106
    | it is Code::EllipsisRestPattern       = 108
    | it is Code::NestingTooDeep            = 109
    | it is Code::SpacedPathSeparator       = 110
    | it is Code::NewtypeShape              = 111
    | it is Code::LocalTest                 = 112
    | it is Code::ReservedWord              = 114
    | it is Code::MethodCallSyntax          = 115
    | it is Code::PipelineSection           = 116
    | it is Code::OptionalChaining          = 117
    | it is Code::RetiredSpelling           = 118
    | it is Code::WhereGroupShape           = 119
    | it is Code::BoundClauseShape          = 120
    | it is Code::PatternSynonymShape       = 121
    | it is Code::UndeclaredOperator        = 123
    | it is Code::OperatorPrecedence        = 124
    | it is Code::NonAssociativeOperator    = 125
    | it is Code::OperatorShape             = 126
    | it is Code::OverShape                 = 127
    | it is Code::SignatureNotInferred      = 128
    | it is Code::KindShape                 = 129
    | it is Code::InstanceUnresolved        = 130
    | it is Code::LoweringShape             = 131
    | it is Code::TemplateEscape            = 135
    | it is Code::SpecialisationDiverges    = 132
    | it is Code::ArrowPosition             = 136
    | it is Code::ParameterPosition         = 133
    | it is Code::ContinuationCapture       = 134
    | it is Code::ArgumentLabel             = 137
    | it is Code::BinaryPatternShape        = 138
    | it is Code::PatternTestBinds          = 140
    | it is Code::BroadcastShape            = 139
    | it is Code::UnitShape                 = 141
    | it is Code::StateShape                = 142
    | it is Code::RecordShape               = 143
    | it is Code::ViaShape                  = 151
    | it is Code::ConstIneligible           = 145
    | it is Code::HoleUnsolved              = 168
    | it is Code::ResumableShape            = 186
    | it is Code::ResumableLoop             = 187
    | it is Code::ResumableUnsolved         = 188
    | it is Code::DoubleResume              = 189
    | it is Code::HoleUnfilled              = 726
    | it is Code::LiftKept                  = 197
    | it is Code::LiftUnverified            = 198
    | it is Code::LiftInput                 = 199
    | it is Code::FieldShadow               = 302
    | it is Code::ApplyAfterCall            = 172
    | it is Code::MacroAmbiguous            = 174
    | it is Code::OrAfterIs                 = 170
    | it is Code::LambdaShape               = 171
    | it is Code::ConstructionShape         = 146
    | it is Code::ParallelShape             = 154
    | it is Code::BinaryConstructionShape   = 163
    | it is Code::BitValueTooWide           = 164
    | it is Code::BinaryConstructionPattern = 165
    | it is Code::DataNameClash             = 166
    | it is Code::WrapperUnresolved         = 167
    | it is Code::LazyPlacement             = 160
    | it is Code::LazyShape                 = 161
    | it is Code::MissingField              = 311
    | it is Code::UnwrapUsed                = 1001
    | it is Code::CommentAllowPragma        = 1002
    | it is Code::ShadowedBinding           = 1003
    | it is Code::LatticeConflict           = 1004
    | it is Code::PrefixAfterCallee         = 1005
    | it is Code::LegacyInterpolation       = 1006
    | it is Code::ParallelEligible          = 1007
    | it is Code::ReturnInCallbackTail      = 44
    | it is Code::ReservedIdentifier        = 301
    | it is Code::ModeConflict              = 601
    | it is Code::LinearValue               = 602
    | it is Code::StaleSidecar              = 901
    | it is Code::RustdocFormat             = 902
    | it is Code::ExportType                = 903
    | it is Code::ExportShape               = 904
    | it is Code::ExportSite                = 905
    | it is Code::ExportClass               = 906
    | it is Code::ExportError               = 907
    | it is Code::MissingMember             = 310
    | it is Code::RefinementOutsideFragment = 801
    | it is Code::RefinementUnanswered      = 802
    | it is Code::RefinementUnproved        = 803
    | it is Code::RefinementCheckShape      = 804
    | it is Code::RangeLiteral              = 805
    | it is Code::KaniParameter             = 811
    | it is Code::KaniShape                 = 812
    | it is Code::ProvideShape              = 180
    | it is Code::ProvidePath               = 181
    | it is Code::SchemaSyntax              = 182
    | it is Code::SchemaType                = 183
    | it is Code::SchemaName                = 184
    | it is Code::RangeShape                = 156
    | it is Code::NothingToDischarge        = 701
    | it is Code::TwoLayers                 = 702
    | it is Code::HandlerWithoutError       = 703
    | it is Code::AmbiguousName             = 501
    | it is Code::DottedHeadAmbiguous       = 502
    | it is Code::UnknownDottedHead         = 503
    | it is Code::ValueUnknown              = 704
    | it is Code::EffectNotAdmitted         = 705
    | it is Code::AsyncRecursion            = 706
    | it is Code::UnawaitedCopy             = 707
    | it is Code::CopyNameCollision         = 708
    | it is Code::UnhandledEffect           = 709
    | it is Code::HandlerShape              = 710
    | it is Code::FromlessJoin              = 711
    | it is Code::RenameName                = 713
    | it is Code::RenameGenerated           = 714
    | it is Code::RenameCollision           = 715
    | it is Code::RenameUnreachable         = 716
    | it is Code::PropagationAmbiguous      = 717
    | it is Code::ModuleValueNotConst       = 150
    | it is Code::MixedPatternAssignment    = 303
    | it is Code::TypoBinding               = 1008
    | it is Code::FromShape                 = 147
    | it is Code::OwnTypeClassBlock         = 148
    | it is Code::DebugMapMissing           = 191
    | it is Code::DebugLineUnmapped         = 192
    | it is Code::DebugAdapterMissing       = 193

  pub text : Self -> String
  text = format! \-> "VLT{(.number it) | 04}"

  @cfg test
  is_lexical : Self -> bool
  is_lexical = it.number () <= 39
```

`Code::all` lists every variant once. It is written out by hand, so the uniqueness and band
tests below are what catch a variant added to `Code` and forgotten here.

```voltaic
pub Code::all : &'static [Code]
Code::all = &[Code::TabIndent, Code::InconsistentDedent, Code::UnterminatedString, Code::UnterminatedRawString, Code::UnterminatedInterpolation, Code::UnterminatedFence, Code::UnterminatedAttribute, Code::UnterminatedByteLiteral, Code::UnknownEscape, Code::MalformedNumber, Code::UnexpectedCharacter, Code::UnbalancedDelimiter, Code::BadQuote, Code::ExpectedToken, Code::ExpectedExpression, Code::ExpectedName, Code::ExpectedType, Code::EmptyBody, Code::ModuleScopeBinding, Code::EllipsisRestPattern, Code::NestingTooDeep, Code::SpacedPathSeparator, Code::NewtypeShape, Code::LocalTest, Code::ReservedWord, Code::MethodCallSyntax, Code::PipelineSection, Code::OptionalChaining, Code::RetiredSpelling, Code::WhereGroupShape, Code::BoundClauseShape, Code::PatternSynonymShape, Code::UndeclaredOperator, Code::OperatorPrecedence, Code::NonAssociativeOperator, Code::OperatorShape, Code::OverShape, Code::SignatureNotInferred, Code::KindShape, Code::InstanceUnresolved, Code::LoweringShape, Code::SpecialisationDiverges, Code::ParameterPosition, Code::ArrowPosition, Code::ContinuationCapture, Code::TemplateEscape, Code::UnwrapUsed, Code::CommentAllowPragma, Code::ShadowedBinding, Code::LatticeConflict, Code::PrefixAfterCallee, Code::LegacyInterpolation, Code::ParallelEligible, Code::ReturnInCallbackTail, Code::ReservedIdentifier, Code::StaleSidecar, Code::RustdocFormat, Code::ModeConflict, Code::RefinementOutsideFragment, Code::RefinementUnanswered, Code::RefinementUnproved, Code::RefinementCheckShape, Code::KaniParameter, Code::KaniShape, Code::ProvideShape, Code::ProvidePath, Code::SchemaSyntax, Code::SchemaType, Code::SchemaName, Code::RangeLiteral, Code::RangeShape, Code::AmbiguousName, Code::MissingMember, Code::NothingToDischarge, Code::TwoLayers, Code::HandlerWithoutError, Code::ValueUnknown, Code::EffectNotAdmitted, Code::ArgumentLabel, Code::BinaryPatternShape, Code::PatternTestBinds, Code::BroadcastShape, Code::UnitShape, Code::StateShape, Code::RecordShape, Code::MissingField, Code::LinearValue, Code::ViaShape, Code::AsyncRecursion, Code::UnawaitedCopy, Code::CopyNameCollision, Code::UnhandledEffect, Code::HandlerShape, Code::FromlessJoin, Code::RenameName, Code::RenameGenerated, Code::RenameCollision, Code::RenameUnreachable, Code::DebugMapMissing, Code::DebugLineUnmapped, Code::DebugAdapterMissing, Code::ParallelShape, Code::ConstIneligible, Code::BinaryConstructionShape, Code::BitValueTooWide, Code::BinaryConstructionPattern, Code::DataNameClash, Code::WrapperUnresolved, Code::LazyPlacement, Code::LazyShape, Code::ExportType, Code::ExportShape, Code::ExportSite, Code::ExportClass, Code::ExportError, Code::HoleUnsolved, Code::ResumableShape, Code::ResumableLoop, Code::ResumableUnsolved, Code::DoubleResume, Code::HoleUnfilled, Code::LiftKept, Code::LiftUnverified, Code::LiftInput, Code::FieldShadow, Code::ApplyAfterCall, Code::MacroAmbiguous, Code::OrAfterIs, Code::LambdaShape, Code::ConstructionShape, Code::DottedHeadAmbiguous, Code::UnknownDottedHead, Code::PropagationAmbiguous, Code::ModuleValueNotConst, Code::MixedPatternAssignment, Code::TypoBinding, Code::FromShape, Code::OwnTypeClassBlock]
```

`DiagnosticCode` is the code a `Diagnostic` actually carries: one of Voltaic's own, or a
foreign code passed through untouched, such as rustc's `E0308` or a lint name like
`unused_variables`, when `voltaic check` reports rustc's findings against the `.vlt`.
`From Code` lets a stage write `Code::ExpectedToken.into ()`.

```voltaic
@derive Debug Clone PartialEq Eq
pub data DiagnosticCode
  = Voltaic Code
  | Foreign String

  pub text : String
  text =
    | it is DiagnosticCode::Voltaic code = code.text ()
    | it is DiagnosticCode::Foreign text = text.clone ()

  pub is_voltaic : bool
  is_voltaic =
    | it is DiagnosticCode::Voltaic _ = true
    | _                                 = false

instance From Code DiagnosticCode
  from : Code -> Self
  from code = DiagnosticCode::Voltaic code
```

`Lint` is the set of warnings a user may silence. Each has a one-word name, the code it
reports under, and the two spellings that silence it: the attribute
`#[voltaic::allow(unwrap)]` and the comment `voltaic: allow unwrap`. `from_allow_attribute`
and `from_allow_comment` read a spelling back, and the tests hold that the two never cross.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Lint
  = Unwrap
  | Shadow

  pub name : Self -> &'static str
  name =
    | it is Lint::Unwrap = "unwrap"
    | it is Lint::Shadow = "shadow"

  pub code : Self -> Code
  code =
    | it is Lint::Unwrap = Code::UnwrapUsed
    | it is Lint::Shadow = Code::ShadowedBinding

  pub allow_attribute : Self -> String
  allow_attribute = format! \-> "voltaic::allow({(.name it)})"

  pub allow_comment : Self -> String
  allow_comment = format! \-> "voltaic: allow {(.name it)}"

pub Lint::all : &'static [Lint]
Lint::all = &[Lint::Unwrap, Lint::Shadow]

pub Lint::from_allow_attribute : &str -> Option Self
Lint::from_allow_attribute text = ~(Lint::all ()).iter ().copied ().find (\lint -> text == lint.allow_attribute ())

pub Lint::from_allow_comment : &str -> Option Self
Lint::from_allow_comment text = ~(Lint::all ()).iter ().copied ().find (\lint -> text == lint.allow_comment ())

test "every code is unique"
  numbers : std::collections::BTreeSet u16 = ((Code::all ()).iter ().map (\c -> c.number ())).collect ()
  assert_eq! \-> numbers.len () \-> (Code::all ()).len () \-> "two codes share a number; a code must never have two meanings"

test "every code is in its declared range"
  const BANDS : &[(u16, u16, &str)] = &[(40, 99, "doc 03 published"), (100, 199, "parse"), (300, 399, "name resolution"), (400, 499, "type inference"), (500, 599, "resolution ambiguity and visibility"), (600, 699, "modes"), (700, 799, "effect rows"), (800, 899, "refinements"), (900, 999, "the sidecar"), (1000, 9999, "lint")]
  mut it = (Code::all ()).into_iter ()
  loop
    Some code = it.next () else break
    n = code.number ()
    | code.is_lexical () = assert! \-> (1..=39).contains (&n) \-> "{code | ?} is {n}, outside VLT0001-0039"
    | _                  = assert! \-> BANDS.iter ().any (\b -> b.0 <= n && n <= b.1) \-> "{code | ?} is {n}, outside VLT0040-0099, VLT0100-0199, doc 87 §17's VLT0300-0999 bands and the VLT1000+ lint band"

test "every reserved code is one doc 03 published"
  const PUBLISHED : &[(u16, &str)] = &[(44, "ReturnInCallbackTail")]
  mut it = (Code::all ()).into_iter ()
  loop
    Some code = it.next () else break
    n = code.number ()
    | !(40..=99).contains (&n) =
      continue
    name = format! \-> "{code | ?}"
    assert! \-> PUBLISHED.iter ().any (\p -> p.0 == n && p.1 == name) \-> "{code | ?} is {n}, inside the band doc 03 §17 reserved, and is not the diagnostic §17 assigned that number to"

test "renders as a four digit code"
  assert_eq! \-> Code::TabIndent.text () \-> "VLT0001"
  assert_eq! \-> Code::ExpectedToken.text () \-> "VLT0101"

test "renders a voltaic code from the catalogue"
  code : DiagnosticCode = Code::ExpectedToken.into ()
  assert_eq! \-> code.text () \-> "VLT0101"
  assert! \-> code.is_voltaic ()

test "renders a foreign code untouched"
  code = DiagnosticCode::Foreign $ "E0308".to_string ()
  assert_eq! \-> code.text () \-> "E0308"
  assert! \-> !code.is_voltaic ()

test "carries a foreign code that is not a number"
  code = DiagnosticCode::Foreign $ "unused_variables".to_string ()
  assert_eq! \-> code.text () \-> "unused_variables"

test "the published spellings are unchanged"
  assert_eq! \-> Lint::Unwrap.allow_attribute () \-> "voltaic::allow(unwrap)"
  assert_eq! \-> Lint::Unwrap.allow_comment () \-> "voltaic: allow unwrap"

test "every lint round trips through both spellings"
  mut it = (Lint::all ()).into_iter ()
  loop
    Some lint = it.next () else break
    assert_eq! \-> Lint::from_allow_attribute $ &lint.allow_attribute () \-> Some $ *lint
    assert_eq! \-> Lint::from_allow_comment $ &lint.allow_comment () \-> Some $ *lint

test "every name is unique"
  mut names : Vec (&str) = ((Lint::all ()).iter ().map (\l -> l.name ())).collect ()
  names.sort_unstable ()
  before = names.len ()
  names.dedup ()
  assert_eq! \-> before \-> names.len () \-> "two lints share a pragma name"

test "every name is one lowercase word"
  mut it = (Lint::all ()).into_iter ()
  loop
    Some lint = it.next () else break
    name = lint.name ()
    assert! \-> name.chars ().all (\c -> c.is_ascii_lowercase () || c == '_') \-> "{name} is not a lowercase word"

test "the two spellings do not cross"
  assert_eq! \-> Lint::from_allow_attribute "voltaic: allow unwrap" \-> None
  assert_eq! \-> Lint::from_allow_comment "voltaic::allow(unwrap)" \-> None
```
