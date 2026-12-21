-- Not part of `ledger.vlt`'s schema: `provide.rs` copies this into a scratch
-- copy of `ledger/` to show that a new migration regenerates the types.
ALTER TABLE ledger_entries ADD COLUMN closed boolean NOT NULL;
