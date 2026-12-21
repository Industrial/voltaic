-- Industrial/voltaic#149: the first migration of `ledger.vlt`'s schema.
CREATE TYPE entry_kind AS ENUM ('debit', 'credit');

CREATE TABLE entries (
    id bigint PRIMARY KEY,
    kind entry_kind NOT NULL,
    amount integer NOT NULL,
    memo text,
    legacy_code text
);

CREATE TABLE scratch (
    id bigint PRIMARY KEY
);
