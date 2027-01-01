# voltaic interface 1.0 — generated, do not edit
edition 4.0
dap_command : &[String] -> Result<(), String> ! fail String + io + diverge @ args shared
adapter_of : &[String] -> Result<Vec<String>, String> ! fail String + io + diverge @ args shared
serve_with : &[String] -> Box<dyn Read + Send> -> &mut dyn Write -> Result<(), String> ! fail String + io @ adapter shared, input shared, output shared
pump : Box<dyn Read + Send> -> mpsc::Sender<Arrival> -> bool -> () ! diverge @ input shared, sender shared, from_client shared
relay : &mut Proxy -> mpsc::Receiver<Arrival> -> &mut dyn Write -> &mut dyn Write -> Result<(), String> ! fail String @ proxy shared, arrivals shared, backend shared, client shared
ADAPTER : &str
ADAPTER_VARIABLE : &str
Arrival.0 field
Arrival.FromClient variant 1
Arrival.FromBackend variant 1
Arrival.Closed variant 0
hash vh1:73729af78d961811b921b498794c0e70bcecdc5d736022c7d8b53e2ea88d8549 ADAPTER
hash vh1:9a6f8f0bdad88330d3f17cb9e51203b8257ec9458e57b7f87909f192920b2098 ADAPTER_VARIABLE
hash vh1:c144e47ef7aa2b03444d1b45fd713edde6c9aec20384891657c2f5d9be07391d Arrival
hash vh1:4d859f90e28d691d52aca3bfc0743efff23007f679b0e623845ed15f847f32db dap_command
hash vh1:b15e4fdf448449ccf0298af1612b715bb3c2dc27ee4e4e8e6cb1bc39001d2113 adapter_of
hash vh1:1f662dd264034898d524fb8f821667e0aa7f970086dd6d8aedb05d61ec6fb715 serve_with
hash vh1:133a6f97ec33b2b78670fa4ba10033da4d8f99c78c6dc77e4737cff84db4ef4b pump
hash vh1:d0e7154ab05c53db6feae84b0c6b4b86e08d92be5b6e64e376982ac2fb3e3610 relay
