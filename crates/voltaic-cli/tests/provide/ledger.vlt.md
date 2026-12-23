# ledger

Industrial/voltaic#149: a migrations directory. `@voltaic::provide` names a
directory, and its `.sql` files are applied in name order, so the types are
those of the schema after the last migration: `entries` was created, had a
column retyped, one added, one dropped and one renamed, and was then
renamed itself.

```voltaic
@voltaic::provide "ledger"
@derive Debug Clone PartialEq
module db
  pub signed : &LedgerEntries -> i64
  signed e =
    | e.kind == EntryKind::Debit = -e.amount
    | _                          = e.amount

main : ()
main =
  entry = db::LedgerEntries {
    id = 1,
    kind = db::EntryKind::Debit,
    amount = 4000000000,
    note = "rent".to_string (),
    account = "main".to_string (),
  }
  kinds = vec! \-> db::EntryKind::Debit \-> db::EntryKind::Credit \-> db::EntryKind::Reversal
  println! \-> "{entry.id} {(db::signed (&entry))} {entry.note} {entry.account} {kinds.len ()}"
  ()
```
