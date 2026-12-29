# voltaic interface 1.0 — generated, do not edit
edition 4.0
steps : usize -> &Store -> Vec<Step> @ index shared, store shared
explain : usize -> &Store -> String @ index shared, store shared
rendered : usize -> &Store -> &str -> String @ index shared, store shared, source shared
summarise : &Obligation -> String @ obligation shared
contradicted : &Obligation -> &crate::unify::Mismatch -> String @ obligation owned, mismatch shared
Step.depth field
Step.phrasing field
Step.summary field
Step.span field
hash vh1:4bd20af9c8489ed5123f4e739a555a6b334d1c51145a1915879e3905e49073bd Step
hash vh1:710dd81e57db6fc8b8d99c91f3950c96e1b7ac9046c2851c4ff08cc705c07f8a steps
hash vh1:a1d0a16691a535e021422371a9b8df9965db0a377cc1dc6bd1ace0ce74297a9c explain
hash vh1:9ad074b93685dec70a6f26f6ec016981efa2284dd23641cff1fa5d591745ade4 rendered
hash vh1:d3847ee4aede9bc303a3c5793739d1b5511ccdcb642ec6c1b85afc5bf1b844c2 summarise
hash vh1:18b681f4e0bc8c3346d708aa87a5fa828ceb95660aa26036c58042718b6b3441 contradicted
