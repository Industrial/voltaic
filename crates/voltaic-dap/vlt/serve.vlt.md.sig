# voltaic interface 1.0 — generated, do not edit
edition 4.0
dap_command : &[String] -> Result<(), String> ! fail String + io + diverge @ args shared
adapter_of : &[String] -> Result<Vec<String>, String> ! fail String + io + diverge @ args shared
gather : &[String] -> &mut Vec<String> -> Result<(), String> ! fail String + diverge @ args shared, adapter shared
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
hash vh1:8f88b5a6d6e2b5023aa50ff62e7cfb785e07e944d9b7f855e12b562f480ee786 dap_command
hash vh1:a7fe385393e3a33eee931f724b48149546d1c8fbcca9d259723181b9c1eea29d adapter_of
hash vh1:95e6f1639660797b742d8c4a97d1b3a5b66fc4aa6080ac02cfdc505e65c26859 serve_with
hash vh1:38fb2b60bfa9a7904e4949020b6178b83cec4a978c657b23ea0ea97b3f0a876f pump
hash vh1:71209ed93d2890f560102e7751629a70271c59b389c02ae028536af9dd6693ab relay
