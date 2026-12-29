# voltaic interface 1.0 — generated, do not edit
edition 4.0
name : Edition -> &str @ it owned
reserved : Edition -> &[&'static str] @ it owned
is_shipped : Edition -> bool @ it owned
from_name : &str -> Option<Edition> ! none @ __vlt_a0 shared
DEFAULT_EDITION : Edition
NEWEST_EDITION : Edition
EDITIONS : &[Edition]
TEST_EDITION_VARIABLE : &str
Edition.name method
Edition.reserved method
Edition.is_shipped method
Edition.from_name method
Edition.FourZero variant 0
Edition.Test variant 0
hash vh1:995808b4a2a89c06e22900e0ca91351ea9eb10ed331b7c9e4e03796c435f9a97 Edition
hash vh1:825ba15a37529447c59e20cab314da6a0a3e75d351b67a66922a038ee53e9f51 Edition::name
hash vh1:a2baeacf5515af20fb3a000493f69cc4cb804a8ebc64bf5f59d58c93194e88ed Edition::reserved
hash vh1:b4470009ff30fdb542b8f9b72e631df8e87622bace8b27bd29995774082632f3 Edition::is_shipped
hash vh1:ef61bd3de80b709458c8dd038925ad4484a99881d37c0e867b36fbb0f36e3e52 Edition::from_name
hash vh1:7dbe64fbf18dc3110b66621fc4b6640de73230ee6ab727589997268feeb28a0b DEFAULT_EDITION
hash vh1:3f6baa09a3464df16c17601a92dc82c1a42577e26f73bed298303b0eb73cf28d NEWEST_EDITION
hash vh1:8909f01f1fc281c5237126c28e1b5ca08e1971e046c417c500d31f8d66230217 EDITIONS
hash vh1:e52a9a206a11beab68749a784353fc8399c168d8f7f2019e2d1e113a27341ab5 TEST_EDITION_VARIABLE
