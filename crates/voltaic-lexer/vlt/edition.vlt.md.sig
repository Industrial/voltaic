# voltaic 2 signature sidecar — generated, do not edit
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
