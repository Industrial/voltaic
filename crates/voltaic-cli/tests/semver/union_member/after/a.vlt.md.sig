# voltaic 2 signature sidecar — generated, do not edit
nonblank : &str -> Result<String, ParseError> ! fail ParseError @ text shared
number : &str -> Result<u16, std::num::ParseIntError> ! fail std::num::ParseIntError @ text shared
bounded : u16 -> Result<u16, RangeError> ! fail RangeError @ n owned
load : &str -> Result<u16, LoadError> ! fail ParseError + fail RangeError + fail std::num::ParseIntError @ text shared
RangeError.0 field
