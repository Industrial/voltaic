# voltaic 2 signature sidecar — generated, do not edit
parse : &str -> Option<Port> ! none + diverge @ text shared
Port.0 field
Port.parse method
Port refines it.0 >= 1 and it.0 <= 49151 by Port::parse
