# voltaic interface 1.0 — generated, do not edit
edition 4.0
nonblank : &str -> Result<String, ParseError> ! fail ParseError @ text shared
number : &str -> Result<u16, std::num::ParseIntError> ! fail std::num::ParseIntError @ text shared
bounded : u16 -> Result<u16, RangeError> ! fail RangeError @ n owned
load : &str -> Result<u16, LoadError> ! fail ParseError + fail RangeError + fail std::num::ParseIntError @ text shared
RangeError.0 field
hash vh1:07b73f617adccd55ee4d9113e7b5e285d916167868c9d072d1203783eca569b8 load
