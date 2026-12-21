-- The third, which sorts after `002` by name, not by number.
ALTER TABLE entries ALTER COLUMN note SET NOT NULL;
ALTER TABLE entries RENAME TO ledger_entries;
