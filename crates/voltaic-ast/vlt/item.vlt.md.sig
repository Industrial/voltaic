# voltaic interface 1.0 — generated, do not edit
edition 4.0
span : Item -> Span @ it shared
bounds : IntRange -> Option<(i128, i128)> ! none @ it shared
width : IntRange -> Option<String> ! none @ it shared
integer_value : &str -> Option<i128> ! none @ text shared
width_limits : &str -> Option<(i128, i128)> ! none @ name shared
plain : ClauseBody -> Option<&Block> ! none @ it shared
is_states : DataDecl -> bool @ it shared
phantoms : DataDecl -> Vec<String> @ it shared
mentions_word : &ConstructorFields -> &str -> bool @ fields shared, word shared
powers : Fixity -> u8 -> (u8, u8) @ it owned, precedence shared
keyword : Fixity -> &str @ it owned
from_keyword : &str -> Option<Fixity> ! none @ __vlt_a0 shared
leading : &Item -> &[Trivia] @ item shared
via_derive : &Trivia -> Option<(Vec<String>, Vec<String>)> ! none @ t shared
primitive_type : &str -> bool @ __vlt_a0 shared
returns_unit : Signature -> bool @ it shared
rust_text : TypeApp -> String @ it shared
vars : TypeApp -> Vec<&str> @ it shared
is_lifetime : &str -> bool @ text shared
is_var : &str -> bool @ text shared
rust_name : &str -> String @ text shared
rust_text : Visibility -> String @ it shared
INTEGER_WIDTHS : &[(&str, i128, i128)]
Program.items field
Program.span field
Program.trailing field
Program.labels field
Program.units field
ArgLabel.name field
ArgLabel.span field
Item.0 field
Item.span method
ClassDecl.name field
ClassDecl.params field
ClassDecl.supers field
ClassDecl.members field
ClassDecl.heads field
ClassDecl.visibility field
ClassDecl.is_unsafe field
ClassDecl.span field
ClassDecl.leading field
ClassMember.name field
ClassMember.generics field
ClassMember.value field
ClassMember.leading field
ClassMember.ty field
ClassMember.visibility field
ClassMember.0 field
Clause.patterns field
Clause.body field
Clause.wheres field
Clause.span field
Clause.trailing field
Clause.leading field
Clause.refinements field
IntRange.low field
IntRange.high field
IntRange.repr field
IntRange.span field
IntRange.bounds method
IntRange.width method
Refinement.param field
Refinement.name field
Refinement.predicate field
Refinement.span field
ClauseBody.0 field
ClauseBody.plain method
ConstDecl.name field
ConstDecl.owner field
ConstDecl.ty field
ConstDecl.value field
ConstDecl.is_static field
ConstDecl.inferred field
ConstDecl.visibility field
ConstDecl.span field
ConstDecl.leading field
Constraint.trait_name field
Constraint.var field
Constraint.span field
SignatureHead.types field
SignatureHead.bounds field
SignatureHead.r#given field
SignatureHead.predicates field
SignatureHead.ensures field
SignatureHead.is_const field
SignatureHead.is_async field
SignatureHead.is_unsafe field
SignatureHead.abi field
Constructor.name field
Constructor.fields field
Constructor.field_visibility field
Constructor.message field
Constructor.from field
Constructor.leading field
Constructor.span field
ConstructorFields.0 field
DataDecl.name field
DataDecl.generics field
DataDecl.constructors field
DataDecl.derives field
DataDecl.no_copy field
DataDecl.is_newtype field
DataDecl.is_union field
DataDecl.visibility field
DataDecl.span field
DataDecl.leading field
DataDecl.refinement field
DataDecl.params field
DataDecl.bounds field
DataDecl.range field
DataDecl.is_states method
DataDecl.phantoms method
ErrorVariant.name field
ErrorVariant.fields field
ErrorVariant.from field
ErrorVariant.message field
ErrorVariant.leading field
ErrorVariant.span field
ErrorsDecl.name field
ErrorsDecl.variants field
ErrorsDecl.visibility field
ErrorsDecl.inferred field
ErrorsDecl.span field
ErrorsDecl.leading field
ExternBlock.abi field
ExternBlock.decls field
ExternBlock.span field
ExternBlock.leading field
FieldDecl.name field
FieldDecl.ty field
FieldDecl.visibility field
FieldDecl.leading field
FieldDecl.span field
Fixity.powers method
Fixity.keyword method
Fixity.from_keyword method
FnDecl.name field
FnDecl.owner field
FnDecl.sig field
FnDecl.clauses field
FnDecl.visibility field
FnDecl.span field
FnDecl.leading field
FnDecl.trailing field
FnDecl.member field
FnDecl.class_block field
ForeignFn.name field
ForeignFn.sig field
ForeignFn.span field
ForeignFn.leading field
Guard.condition field
Guard.body field
Guard.span field
ImportDecl.path field
ImportDecl.alias field
ImportDecl.visibility field
ImportDecl.span field
ImportDecl.leading field
InlineRust.code field
InlineRust.span field
InlineRust.leading field
InstanceDecl.r#class field
InstanceDecl.target field
InstanceDecl.constraints field
InstanceDecl.r#given field
InstanceDecl.members field
InstanceDecl.is_unsafe field
InstanceDecl.span field
InstanceDecl.leading field
ModuleDecl.name field
ModuleDecl.items field
ModuleDecl.visibility field
ModuleDecl.span field
ModuleDecl.leading field
OperatorDecl.spelling field
OperatorDecl.fixity field
OperatorDecl.precedence field
OperatorDecl.target field
OperatorDecl.span field
OperatorDecl.leading field
Param.name field
Param.ty field
Param.span field
PatternSynonym.name field
PatternSynonym.params field
PatternSynonym.body field
PatternSynonym.span field
PatternSynonym.leading field
Signature.params field
Signature.ret field
Signature.generics field
Signature.bounds field
Signature.r#given field
Signature.predicates field
Signature.ensures field
Signature.is_const field
Signature.is_async field
Signature.is_unsafe field
Signature.abi field
Signature.span field
Signature.returns_unit method
TestDecl.description field
TestDecl.body field
TestDecl.span field
TestDecl.leading field
TypeAlias.name field
TypeAlias.generics field
TypeAlias.owner field
TypeAlias.ty field
TypeAlias.visibility field
TypeAlias.span field
TypeAlias.leading field
TypeApp.head field
TypeApp.args field
TypeApp.span field
TypeApp.rust_text method
TypeApp.vars method
TypeApp.is_lifetime method
TypeApp.is_var method
TypeApp.rust_name method
Visibility.0 field
Visibility.rust_text method
Item.Fn variant 1
Item.Data variant 1
Item.Type variant 1
Item.Class variant 1
Item.Instance variant 1
Item.Errors variant 1
Item.Test variant 1
Item.Import variant 1
Item.Module variant 1
Item.Const variant 1
Item.InlineRust variant 1
Item.Extern variant 1
Item.PatternSynonym variant 1
Item.OperatorDecl variant 1
Item.UnitDecl variant 1
ClassMember.AssocType variant 4
ClassMember.AssocConst variant 5
ClassMember.Method variant 1
ClauseBody.Plain variant 1
ClauseBody.Guarded variant 1
ConstructorFields.Unit variant 0
ConstructorFields.Tuple variant 1
ConstructorFields.Record variant 1
Fixity.LeftAssoc variant 0
Fixity.RightAssoc variant 0
Fixity.NonAssoc variant 0
Visibility.Private variant 0
Visibility.Public variant 0
Visibility.Crate variant 0
Visibility.Super variant 0
Visibility.In variant 1
hash vh1:6ec2ff8a3fb9545581b19e7e9bac77d58548f5910fe13ec5af1451be51a6cb95 Program
hash vh1:15d74819dd9834f82dfaafccd9914a56433f4748671a6e188b14319c1ee5b2de ArgLabel
hash vh1:c1afa9288c6ad38d2e3ced2689713cd420477e2b0c6e09a7de9bd09dc9d8c9e5 Item
hash vh1:e85f9386a7ce89b336e4f2f394eb61a53404607d9a437c4689faddee1f64eb19 Item::span
hash vh1:482f89aeb73b9ac5b968a2508972836cca6a11d86fa5fdd2b9a81b3878c20039 ClassDecl
hash vh1:9bac814edca7b28f2b166cdd75dab5d484155e7f27c85d6bc0b63803c514e78c ClassMember
hash vh1:90448dfed832c6c27de08e104667f4a3957137425f3a2b73d787bf57f7582fa8 Clause
hash vh1:c39fdb4aace91cdf0fdb87d1eba502c855958a51262920ce599c83d91ed9b241 INTEGER_WIDTHS
hash vh1:ddd13d4dcd5ab81fef358cc00e0d97f1db18a242d7c7e82020ab126f5ae84779 IntRange
hash vh1:7e10ebb5876250a49e1c9e850c85d9f6cba4fbb00ccdc6c0746aedafb6734849 IntRange::bounds
hash vh1:22694732e4bbb91e32b2ffbfc369df1b6af3c03b8326fb78039910a1f8798a30 IntRange::width
hash vh1:86c89fe94897100d2d12515fe733596217476e163bb24bdb8ff70139b7758a4b integer_value
hash vh1:28c08b72f1f314695032e55f00797d1aceaac561d9724bf1ec36d0fa19e8f053 width_limits
hash vh1:b8d58bbc43724ea8155613e3e58d5cda770617da7023278b63ea6e8c1d9da085 Refinement
hash vh1:90520aec54719a959be1a32eddca4d23b6132e9224856b027ef5a82adcf295ef ClauseBody
hash vh1:b930c682b41438a502577678365b087531d7cb67823ea33fa8b46eeef84fa8c0 ClauseBody::plain
hash vh1:8dfb1334784e5be228ce26462fa18b26ea9fcc03031aafb2e377493165d91a6d ConstDecl
hash vh1:387f3f98b39c7abf581a98849aa83d273ecbeaf1000103bbcafc84ec6abc2a50 Constraint
hash vh1:05f8ffaae8201055a8c9d4d715e44c3bd69e461ed27f99e5bef2bf777ccc94cd SignatureHead
hash vh1:9d4da45d96116ce1292ffd8758d40ff1b5e1c17bea745bbbab1099c1caa9b4ac Constructor
hash vh1:b5d0cf28fe0dbc884f2b31c28c8bdbfff745ff795fa1c10639dde9dd7b36005f ConstructorFields
hash vh1:28aa1822f2d52e7ccda1e6ac599205ea9f94d3965790d266a9ed37427cfcc303 DataDecl
hash vh1:0d314e4485f50ec8b41a2bc857835d261622e15fe449579b25f07f7f70e74504 DataDecl::is_states
hash vh1:23b22118362b69f4b0342c3b49e860320b5fd52508cc8ba1b9a2ded087f7a5f6 DataDecl::phantoms
hash vh1:75dfb2367f8393e5823c4a38946b3d16ef8e4636baf010a34bc89d9c7f7cd89a ErrorVariant
hash vh1:491299c9e10659cb8e60fda34eb58e92f56b7aba8c081eb03411e588d4d18662 ErrorsDecl
hash vh1:d7d3e06ca231ec54808add0970202785981f7df922fa7080c20d3ef4f40aadf0 ExternBlock
hash vh1:d9d820c6f7416ff3ad3c4dffe9eb2add5fc4c11c12b485aeee221d59ebb3a171 FieldDecl
hash vh1:de236c9a49982eb80c2bb9ead5bf13cfa84a3b4223a1eb6e16a3f678a11a86b7 Fixity
hash vh1:4b3081a976f6ee41fdf1ef94381ffc69bb8848e4986a44d4f9c98d92601d2f57 Fixity::powers
hash vh1:c2a27b3cce9fcd605628d7b0d225ad9d1bf19d10645f89a63df246966b3cd6a5 Fixity::keyword
hash vh1:abc2f476f16d34d7b751383783d042ff6d0c73a1ba4649229bc678ca39def88d Fixity::from_keyword
hash vh1:99961e1c8def22dfec2b35a393dcd765844673985c60d81792d62b63ecd22576 FnDecl
hash vh1:9db919199df63b41145fbd51ecef96c984327f62c5c1de2312fe01c9d9446211 ForeignFn
hash vh1:8f3995d0666f93c89bcb176b4d0ae04bd9560dfbf05e8bc9afb3dfb172dc28f0 Guard
hash vh1:ec4225feac972ab6de77be671777084cd9ced191aa2d4c0d7270f71c11ba07fe ImportDecl
hash vh1:0dbbf35a7b538ddf44ee557c8ddcc27659ee7b2692a4dc8f32de11b08b6f106c InlineRust
hash vh1:403ead3a74bb0712f742f5193aee88edb74d4484da176d84fd9d15badc9a6ba6 InstanceDecl
hash vh1:7f9b2f49199afee8c9469a70ec8de8bc661706e4ff251126cdda97522278a01d leading
hash vh1:4d4c6ba739cf65ae8592eb18572e8528a23ac5282a62888c1b2bdce2f9a6fcaa via_derive
hash vh1:278fe6b64cf4793e1f5bab7eda14f76962277b234f730445a75fdbf5a4cd363c ModuleDecl
hash vh1:c1ad4243997df58eabba02330d7a1b892d7c17b6369c95a1ef899759b3ab91e4 OperatorDecl
hash vh1:0707b0a6794383b67df05d15574386c4d52c54aabc5406bf329c956ba3078253 Param
hash vh1:f1b50f422d4c88c410c36c3cfd84514f9a61101afe0931882a351981c256f29a PatternSynonym
hash vh1:011e2badbf8ed4b3351008f23b188f90030782954521fc2166d44a5309aaf072 primitive_type
hash vh1:c839450c5ffbfeb137798dad8275cee5be14496cf2ab4489d34bfdae9e6956bf Signature
hash vh1:22ba67ca3fd3729fa1b1f211a1e17b36a79e83bc2ee518dc2079679f9f4ceccf Signature::returns_unit
hash vh1:75f84d475cbaf9146417d9b5a2ec3e80e20f9489dbba7293791b4d7c867b1fe0 TestDecl
hash vh1:4b954f67659d381dfe2fb9d25cb1686717a958ab9e5325e147d04618e4d0510e TypeAlias
hash vh1:fe8a75bb4323586d50d6a0ff59936b269c31452bba2713a5a504571e65fdd7a8 TypeApp
hash vh1:888adfb637dce86e9b05fbdf3d4d99f3b0b86f3a2dac79170d657b1292d32396 TypeApp::rust_text
hash vh1:0e7a9a24ce23007c19e7bb12b730abedce3d1cc5c05915f43e940efa9dde46c4 TypeApp::vars
hash vh1:26b2dcd56170b25074a377b438107523bc07aef57aabe9cd17619c02c76858f7 TypeApp::is_lifetime
hash vh1:f885116bc1975522370e9e24ff3620e2cf57534e382017b86c50301b9166af4c TypeApp::is_var
hash vh1:e94bc53c826f51624f2b12ac458c4d5950834dd4b7459c89b2c07e635b7ee348 TypeApp::rust_name
hash vh1:ad59fcd6a400feaa34f7dd40794a75762d6caefa76a9bb542a3bace61ee98847 Visibility
hash vh1:f2510ade5f8a46b0cd1a7df13409dbaa9ac90a8d695db383ed23259986ca1156 Visibility::rust_text
