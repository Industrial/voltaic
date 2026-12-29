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
hash vh1:7f7564e5cc429c33dd5e7019e0d69422d66543c27ab61e26477a08cd259dfe2a ADAPTER
hash vh1:f47339be6d9ab9dd062afe29b49c4f34d292bce6d67fef2e50847ed3e720e222 ADAPTER_VARIABLE
hash vh1:c144e47ef7aa2b03444d1b45fd713edde6c9aec20384891657c2f5d9be07391d Arrival
hash vh1:bddb9a3d2545f993b118ca253a56d87546f42f53e87364ae8d8678af78e680e5 dap_command
hash vh1:3c03c62705813805027acf7ee99d2446e0e11043d925fcf7b4dafc9f50b23f7c adapter_of
hash vh1:ea73200e14535b66f020ec722a2ab4b242898363e3ee060eba0ffb29391ad746 serve_with
hash vh1:8a9238699398e81b340ca15f3e7193182600cdc477e35758bcf6b480422c6ef9 pump
hash vh1:5fd12d7ce4964080a40286f32d39bbaad08a527eb4551073a9f30d5da3aeb2c4 relay
