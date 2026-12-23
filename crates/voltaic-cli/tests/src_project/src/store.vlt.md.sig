# voltaic 2 signature sidecar — generated, do not edit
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
