# voltaic interface 1.0 — generated, do not edit
edition 4.0
render : &[Diagnostic] -> bool -> String ! mut n + diverge @ diagnostics shared, plain shared
anchor_span : &str -> Span -> Span @ source shared, span owned
clamped_width : &str -> Span -> usize -> usize @ source shared, span shared, column shared
caret_width : &str -> Span -> usize @ source shared, span shared
line_col : &str -> usize -> (usize, usize) @ source shared, offset shared
snippet_line : &str -> usize -> usize -> Option<(usize, &str, usize)> ! none + mut n + diverge @ source shared, line owned, col owned
plain_one : &Diagnostic -> String ! mut n + diverge @ d shared
explained : &Diagnostic -> Option<String> ! none @ d shared
graphical_one : &Diagnostic -> String @ d shared
new : &Diagnostic -> Reportable ! none @ d owned
fmt : Reportable -> &mut Formatter<'_> -> Result @ it shared, f shared
fmt : Reportable -> &mut Formatter<'_> -> Result @ it shared, f shared
code : Reportable -> Option<Box<dyn Display + '_>> ! none @ it shared
severity : Reportable -> Option<miette::Severity> ! none @ it shared
help : Reportable -> Option<Box<dyn Display + '_>> ! none @ it shared
source_code : Reportable -> Option<&dyn miette::SourceCode> ! none @ it shared
labels : Reportable -> Option<Box<dyn Iterator<Item = miette::LabeledSpan> + '_>> ! none @ it shared
Reportable.message field
Reportable.code field
Reportable.help field
Reportable.span field
Reportable.source field
Reportable.severity field
Reportable.new method
Reportable.fmt method
Reportable.code method
Reportable.severity method
Reportable.help method
Reportable.source_code method
Reportable.labels method
instance Display Reportable
instance Debug Reportable
instance Error Reportable
instance MietteDiagnostic Reportable
hash vh1:0b1de45de84081940db5b8adfcf0df854cc2861c9b1414bef04c54a8e4ec76e2 render
hash vh1:c0449dfb685e484efa9b3d45ec4644295de917c793ce014f6bdf99475cefd42f line_col
