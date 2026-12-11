# voltaic 2 signature sidecar — generated, do not edit
join : Mode -> Mode -> Mode @ other owned, self owned
permits : Mode -> Mode -> bool @ needed shared, self shared
label : Mode -> &str @ self shared
emits : Mode -> &str @ self shared
least : Mode
greatest : Mode
of_receiver : &str -> Option<Mode> ! none @ name shared
of_written : &Ty -> Mode @ written shared
fmt : Mode -> &mut Formatter<'_> -> Result @ self shared, f shared
Mode.join method
Mode.permits method
Mode.label method
Mode.emits method
Mode.least method
Mode.greatest method
Mode.of_receiver method
Mode.of_written method
Mode.fmt method
