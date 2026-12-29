# voltaic interface 1.0 — generated, do not edit
edition 4.0
git : &Path -> &[&str] -> Result<String, String> ! fail String + io @ dir shared, args shared
repository_root : &Path -> Result<PathBuf, String> ! fail String + io @ path shared
checkout_base : &Path -> &str -> &str -> &[String] -> Result<PathBuf, String> ! fail String + io @ root shared, purpose shared, revision owned, paths shared
sources_under : &Path -> Vec<PathBuf> ! io + diverge @ dir shared
collect_sources : &Path -> &mut Vec<PathBuf> -> () ! io + diverge @ dir shared, found shared
hash vh1:b92263a9f305d78f2623df81d09fef58276e83ee92b4ae42f9837a3e3831aad0 git
hash vh1:5440235f0abb15a7f8c31114f27c665e7f459a290a22981ca56ad97e7244b4b7 repository_root
hash vh1:21dcf8e6115ad380e9d4739b4e8af7f6be8928c679972e661946047d69090ffb checkout_base
hash vh1:28cdc401d1028b85d1fd9074f87767f77ad140b2cff3afa19dc43f474f925035 sources_under
