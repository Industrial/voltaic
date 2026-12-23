# app

Industrial/voltaic#149: `@voltaic::provide` fills `module db` with a type per
table and enum of `app.sql`, before Lattice runs, so `label` below is
typed like any other function. `users` becomes `Users` with no singularising,
a nullable column becomes `Option`, the column `type` keeps its name, and the
module's `@derive` applies to every generated type.

```voltaic
@voltaic::provide "app.sql"
@derive Debug Clone PartialEq
module db
  pub label : &Users -> String
  label u = u.name.clone ()

main : ()
main =
  statuses = vec! \-> db::AccountStatus::Active \-> db::AccountStatus::Suspended \-> db::AccountStatus::InReview
  ada = db::Users {
    id = 1,
    name = "ada".to_string (),
    email = None,
    status = statuses[0].clone (),
    score = Some 0.5,
    r#type = "admin".to_string (),
  }
  tag = db::UserTags {
    user_id = ada.id,
    tag = "first".to_string (),
  }
  println! \-> "{(db::label (&ada))} {ada.id} {(ada.email.is_none ())} {(ada.status == statuses[0])} {statuses.len ()}"
  println! \-> "{tag.user_id} {tag.tag} {ada.r#type} {ada.score | ?}"
  ()
```
