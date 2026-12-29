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
hash vh1:8bc6d5359c8d5b937247ef3b77519f6ef340748cdfd309604feefeb7a1042f4f dap_command
hash vh1:589dee75143d2e2a83f39c4df807a2a2d08d574b12850fd5dde3147b5c448def adapter_of
hash vh1:479324a17b273ed0d361536a4a09e5258443be1575334d9d938e44132c2d6194 serve_with
hash vh1:3dd6d63b6cbb756f4787c6ebf37a972c9c58a51ce2827efa903aa74ff245cc63 pump
hash vh1:6725d9f98a059bcff6821ff76d5c408cee882f4676a0c2b6dc0771cf5b2c07c9 relay
