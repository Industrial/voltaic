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
hash vh1:fa1b0c5b93ecb81dce95c8a6448f0941f6c5c9c5d612c73699a3ee111bac3344 Edition
hash vh1:80151d68e23c7653c85bf40e0212fc072ab65ab12053ffcd996ef09a5f7baee2 Edition::name
hash vh1:52797bed512331a70f73ff212ce3cc3363d3c24537c4f05cc29a9bb56c681b8d Edition::reserved
hash vh1:53796e29676a133b04bde87f7fa3367a17972d3a3585f08ace8aa965ebbc9f05 Edition::is_shipped
hash vh1:ef61bd3de80b709458c8dd038925ad4484a99881d37c0e867b36fbb0f36e3e52 Edition::from_name
hash vh1:e8c7d7e01bdfcc861e8cea20cf2ed91801a31107e3bd4c3c0c05bff019a82c3c DEFAULT_EDITION
hash vh1:f67e14851bf51c582e0cefb5320d01ff0aae7d909c806b3cf30b516cd619aeb8 NEWEST_EDITION
hash vh1:e3db281cdf564abb0a54d5a3f0cfa04d4f1a4d848abef44f691ba91be35badd0 EDITIONS
hash vh1:e52a9a206a11beab68749a784353fc8399c168d8f7f2019e2d1e113a27341ab5 TEST_EDITION_VARIABLE
