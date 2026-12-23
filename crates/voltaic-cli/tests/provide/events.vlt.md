# events

Industrial/voltaic#149: the second format. `@voltaic::provide` reads a JSON
Schema file: each schema under `$defs` and the titled root object become a
type. A property outside `required`, or one whose `type` admits `null`, is
an `Option`; an array is a `Vec`; a `$ref` is the type it names; and the
attribute maps a string `format`, here `date-time` written `date_time`, to a type of the
author's choosing.

```voltaic
@voltaic::provide "events.json" date_time = u64
@derive Debug Clone PartialEq
module wire
  pub describe : &Event -> String
  describe e = format! \-> "{e.id} {e.actor.name} {e.tags.len ()}"

main : ()
main =
  ada = wire::Actor {
    name = "ada".to_string (),
    admin = Some true,
  }
  event = wire::Event {
    id = 7,
    kind = wire::EventKind::InReview,
    tags = vec! \-> "a".to_string () \-> "b".to_string (),
    actor = ada,
    weight = Some 0.5,
    note = None,
    retries = Some 3,
    seen_at = Some 1700000000,
    grid = Some $ vec! \-> vec! \-> true \-> false,
  }
  println! \-> "{(wire::describe (&event))} {(event.kind == wire::EventKind::InReview)} {event.note.is_none ()}"
  kinds = vec! \-> wire::EventKind::Created \-> wire::EventKind::Deleted \-> wire::EventKind::InReview
  println! \-> "{event.weight | ?} {event.retries | ?} {event.seen_at | ?} {event.grid | ?} {event.actor.admin | ?} {kinds.len ()}"
  ()
```
