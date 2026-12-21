-- The second: every statement alters what `001_init.sql` created.
ALTER TABLE entries ALTER COLUMN amount TYPE bigint;
ALTER TABLE entries ADD COLUMN account varchar(64) NOT NULL;
ALTER TABLE entries DROP COLUMN legacy_code;
ALTER TABLE entries RENAME COLUMN memo TO note;
ALTER TYPE entry_kind ADD VALUE 'reversal';
DROP TABLE scratch;
