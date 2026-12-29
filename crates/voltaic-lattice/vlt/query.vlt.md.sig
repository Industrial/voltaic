# voltaic interface 1.0 — generated, do not edit
edition 4.0
is_binder : Local -> bool @ it shared
covers : Local -> usize -> bool @ it shared, offset shared
reaches : Local -> usize -> bool @ it shared, offset shared
type_at : Query -> usize -> Option<Typing> ! none @ it shared, offset shared
type_of : Query -> Span -> Option<Ty> ! none @ it shared, span shared
scope_at : Query -> usize -> Vec<Named> ! none @ it shared, offset shared
definition_of : Query -> &str -> Option<Span> ! none @ it shared, name shared
binder_at : Query -> usize -> Option<Local> ! none @ it shared, offset shared
uses_of : Query -> &Local -> Vec<Span> ! none @ it shared, binder shared
lets : Query -> Vec<(Span, Ty)> @ it shared
local_at : Query -> usize -> Option<&Local> ! none @ it shared, offset shared
binder_of : Query -> &str -> usize -> Option<&Local> ! none @ it shared, name shared, offset shared
defined_by : Query -> &Local -> Option<&Inferred> ! none @ it shared, local shared
mode_of : Query -> &Local -> Option<Mode> ! none @ it shared, local shared
of : &Program -> Query @ program shared
importing : &Program -> &crate::declarations::Declarations -> Query @ program shared, imported shared
Local.name field
Local.span field
Local.ty field
Local.site field
Local.written field
Local.visible field
Local.is_binder method
Local.covers method
Local.reaches method
Typing.name field
Typing.span field
Typing.ty field
Typing.row field
Typing.mode field
Named.name field
Named.scheme field
Named.span field
Named.site field
Query.report field
Query.outcome field
Query.type_at method
Query.type_of method
Query.scope_at method
Query.definition_of method
Query.binder_at method
Query.uses_of method
Query.lets method
Query.local_at method
Query.binder_of method
Query.defined_by method
Query.mode_of method
Query.of method
Query.importing method
Site.Let variant 0
Site.Parameter variant 0
Site.Matched variant 0
Site.Defined variant 0
Site.Reference variant 0
hash vh1:6340d3aba9cfc5fa773415c1548234e4dc1160fc5ae1f67b9d9cf7ffdf02d8d9 Site
hash vh1:d055ad7746810ed31f60edddd49a9b2709de8ce7827f5e560655ee6a77ca8ad7 Local
hash vh1:d038949bccbe8140549844ce4ec2a781df77465f4a09e64176e493be73361cc5 Local::is_binder
hash vh1:a2e875d62cab8ecf2f8a70b3aa61a976f51dfab33bab68015ac12aa7d27238fd Local::covers
hash vh1:9e3d82daab5f4f2d137c34f36a7bb7742a23132b82c295d786f651b473beba23 Local::reaches
hash vh1:3a309111af3a8cf01ae93952234eae6f753f9984d8e5fc67588cdab92c339644 Typing
hash vh1:b51a6f5e7f25b5250953fa1fe8116c051e2ae5adb0234c142a4edb85383f89a0 Named
hash vh1:f2fcf772fbe72b9ff339e1f04be17ec3ee70b522c9417b4ab672962355e6871b Query
hash vh1:e7457cddc01e8c41ed265408c6d797dbd1c18f95812d83caa969fe029ce353cc Query::type_at
hash vh1:6e62f724e39046527bf716b65633a7d8d5ed6d1b33eab2748df49543a54c7315 Query::type_of
hash vh1:113e34bc6a1b4e45603fdae2af92f586db52d1afcce280875d8549582193817b Query::scope_at
hash vh1:31458e69b7dfadbe30af727356ec0f9ef9b98d44b64ecb815b89c5d490ec5f24 Query::definition_of
hash vh1:fb30d088feaaa735ee193dc45907bb613a189d4deb0f33d4e7afddf565e12bb8 Query::binder_at
hash vh1:bda613752a212fa8bb011d56e5da3286cb208fdd19512940c2bb86272e8cc924 Query::uses_of
hash vh1:a61e0a1663dd7658ebb77fc887e85dd64eab99bbfc7877ce9ef52cc6fd369700 Query::lets
hash vh1:84554ed45eef8a31b1cb5e3fc4748042c3a713c639c9ad00ca9f4e300ca71982 Query::of
hash vh1:37204792bf3999f5dd7381ae92fd77131fe8e41ff3998e61bfc64a2112cd6ac1 Query::importing
