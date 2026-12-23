# voltaic 2 signature sidecar — generated, do not edit
progress : Percent -> String @ p shared
main : () ! io
Percent.0 field
Port.0 field
Offset.0 field
Percent refines it.0 >= 0 and it.0 <= 100 by Percent::new
Port refines it.0 >= 1 and it.0 <= 65535 by Port::new
Offset refines it.0 >= -12 and it.0 <= 14 by Offset::new
