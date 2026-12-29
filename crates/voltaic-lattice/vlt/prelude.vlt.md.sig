# voltaic interface 1.0 — generated, do not edit
edition 4.0
prelude_constructors : &Program -> bool -> &mut Store -> Vec<(String, Scheme)> @ program shared, deep shared, store shared
WRITTEN : &str
propagates : &Program -> bool @ program shared
legacy_reading : bool
enter : PropagationReading
drop : PropagationReading -> () @ it unique
PropagationReading.previous field
PropagationReading.enter method
PropagationReading.drop method
instance Drop PropagationReading
hash vh1:3ec248713b1d2fd240a6907e3ec879915ec1bdd3ce5dc8a0160f9b95875a9b9e prelude_constructors
hash vh1:7f2fe061cfaeb0d2f5ffd693d4a97c48b886cbcc2b117649b526ea091ded8f5d WRITTEN
hash vh1:d7a9d5bb91788ae8c32c5b4a6050112cc4d1d16108623700748b809021aaf95a propagates
hash vh1:6c2fbde67a70d887b3037b248fb73532d0d2330fe3fec853590dff69107274c4 legacy_reading
hash vh1:9038064bba342750b2f500496d9e8de968faf0ce05be3906d9c507952478bb91 PropagationReading
hash vh1:4aaced789fcd9490fe9bd2d69cbf68fe8b90805bc8ff1e6c8c4b37935bf94af4 PropagationReading::enter
