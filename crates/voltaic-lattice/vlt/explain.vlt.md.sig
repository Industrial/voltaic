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
hash vh1:f24296569086b964fcac02c14f644ba1772bf0601231f7327b08e2decc4665a6 explain
hash vh1:9985a01ace123ccf3cfe1d1686a1a473481273fdcf87889df2ab99258e06e590 rendered
hash vh1:d3847ee4aede9bc303a3c5793739d1b5511ccdcb642ec6c1b85afc5bf1b844c2 summarise
hash vh1:18b681f4e0bc8c3346d708aa87a5fa828ceb95660aa26036c58042718b6b3441 contradicted
