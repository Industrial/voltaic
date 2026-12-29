# voltaic interface 1.0 — generated, do not edit
edition 4.0
value : Item -> u64 @ it shared
add : Inventory -> &str -> u32 -> u64 -> () @ it unique, name shared, qty owned, cents owned
remove : Inventory -> &str -> u32 -> Result<u32, StoreError> ! fail StoreError + mut item @ it unique, name shared, qty owned
total : Inventory -> u64 @ it shared
report : Inventory -> String @ it shared
empty : Inventory
StoreError.0 field
StoreError.1 field
Item.name field
Item.qty field
Item.cents field
Inventory.items field
Inventory.add method
Inventory.remove method
Inventory.report method
StoreError.Missing variant 1
StoreError.Short variant 2
hash vh1:c788c549b43031ba8b480da99c3dd3821afbfbcff6862d6a54eebc876fd820cd StoreError
hash vh1:0d9cd2530bc440f8e47d912879e00f4bc687e0765e8ffb929cabd5475bda9423 Item
hash vh1:7e66f9581272f8101759325af21ec74394380549be52cf9bae5cbbdeedf87ddd Item::value
hash vh1:8f8909b1816e8f45efb3cde59c52cf41f98cb49070fb033ac20c5c8ed0e51f9a Inventory
hash vh1:9961581acbb5a23e1d8a01e9a65498f6e4b484ec68dca56edd51aec4346c64d2 Inventory::add
hash vh1:af01dcdcd1a616e404ab018327abac83ae2c4e468057a5d540e9487c0bfe40e6 Inventory::remove
hash vh1:8094efb83f4d433b71a79847f5ac22c89fd9034c688946bc1264f397e024da8e Inventory::total
hash vh1:70dcb40725eba529110007948b8a8a07cc2e8c79163fd6e46fdd05c99044b2ce Inventory::report
hash vh1:cd5d71b506f788c9d2121634bfc0eb0ce68e9b99c6201cfb4a7a7e5d988eb61d empty
