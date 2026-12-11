# voltaic 2 signature sidecar — generated, do not edit
from_diagnostic : &Diagnostic -> Record @ diagnostic shared
to_json : Report -> String ! panic @ it shared
new : bool -> &[Diagnostic] -> Report @ ok owned, diagnostics shared
position : &str -> usize -> (usize, usize) @ source shared, offset shared
SCHEMA : u32
Record.code field
Record.severity field
Record.message field
Record.file field
Record.line field
Record.column field
Record.end_line field
Record.end_column field
Record.notes field
Record.help field
Record.from_diagnostic method
Report.schema field
Report.ok field
Report.diagnostics field
Report.out_of_date field
Report.to_json method
Report.new method
