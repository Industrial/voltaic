# Moving functions into members, for the migrator

An older generation wrote every function at the top level. `members` proposes the
current layout for such a file: each function whose first parameter is one of the
file's data types becomes a member of that type. It returns a rewritten copy and a
record of what it did, and the migrator decides what to keep. `docs/MIGRATION.md` is
the guide.

`Moved` is the result: the rewritten program, how many functions moved, the reason for
each that was kept, and for each moved function its index, name and class.

```voltaic
@!voltaic::propagate

import voltaic_ast::{ClassMember, DataDecl, FnDecl, Item, Program, Span}

@derive Debug Clone PartialEq Eq
pub data Moved
  pub program Program
  pub moved   usize
  pub kept    (Vec String)
  pub indices (Vec usize)
  pub names   (Vec String)
  pub classes (Vec (Option String))
```

`members_among` first sorts the file's data types by whether they are generic, then
decides an owner for each function with `owner_of`. A function that shares its name
with a member of a parameterised class is kept. With `restrict` set, only the
functions at the `allowed` indices move.

```voltaic
pub members : &Program -> Moved
members program = members_among program false $ &Vec::new ()

pub members_among : &Program -> bool -> &[usize] -> Moved
members_among program restrict allowed =
  mut declared : Vec String          = Vec::new ()
  mut generic : Vec String           = Vec::new ()
  mut shaped : Vec String            = Vec::new ()
  mut spelled : Vec (String, String) = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Data decl && !is_unit decl             =
      declared.push $ decl.name.text.clone ()
      | !decl.generics.is_empty () = spelled.push $ (decl.name.text.clone (), spelling decl)
    | item is Item::Data decl && decl.generics.is_empty () = shaped.push $ decl.name.text.clone ()
    | item is Item::Data decl                              = generic.push $ decl.name.text.clone ()
    | _                                                    = ()
  mut owners : Vec (Option String) = Vec::new ()
  mut classes_of : Vec (Option String) = Vec::new ()
  mut known : Vec crate::attach::Known = Vec::new ()
  mut param_members : Vec (String, String) = Vec::new ()
  mut class_sigs : Vec (String, String, Span) = Vec::new ()
  mut kept : Vec String = Vec::new ()
  mut seen = program.items.iter ()
  loop
    Some item = seen.next () else break
    | item is Item::Fn decl =
      verdict = owner_of decl (&declared) (&generic) (&shaped) $ &spelled
      chosen  = crate::attach::attaching_class (known.as_slice ()) (&decl.name.text)
      shadow  = param_members.iter ().find (\pair -> pair.1 == decl.name.text)
      | verdict is Ok _ && shadow.is_some () && chosen.is_none ()         =
        owners.push None
        classes_of.push None
        kept.push $ format! \-> "member of a class with parameters: {(shadow.unwrap ()).0}"
      | verdict is Ok _ && restrict && !allowed.contains (&owners.len ()) =
        owners.push None
        classes_of.push None
      | verdict is Ok owner                                               =
        owners.push $ Some owner
        classes_of.push chosen
      | verdict is Err reason                                             =
        owners.push None
        classes_of.push None
        | !reason.is_empty () = kept.push reason
    | item is Item::Class c =
      owners.push None
      classes_of.push None
      known.push $ crate::attach::requirements_of c
      mut each = c.members.iter ()
      loop
        Some member = each.next () else break
        | !c.params.is_empty () && member is ClassMember::Method f = param_members.push (c.name.text.clone (), f.name.text.clone ())
        | member is ClassMember::Method f                          = class_sigs.push (c.name.text.clone (), f.name.text.clone (), f.span)
    | _                     =
      owners.push None
      classes_of.push None
  mut items : Vec Item = Vec::new ()
  mut moved = 0
  mut indices : Vec usize = Vec::new ()
  mut names : Vec String = Vec::new ()
  mut kinds : Vec (Option String) = Vec::new ()
  mut at = 0
  loop
    Some item = program.items.get at else break
    owner = owners[at].clone ()
    at += 1
    | owner.is_some () =
      moved += 1
      indices.push $ at - 1
      names.push $ owner.clone ().unwrap ()
      kinds.push $ classes_of[at - 1].clone ()
      continue
    items.push $ item.clone ()
    | item is Item::Data decl =
      wanted = Some $ decl.name.text.clone ()
      mut order : Vec (Option String) = vec! \-> None
      mut pos = 0
      loop
        Some other = program.items.get pos else break
        mine = owners[pos].clone ()
        | other is Item::Fn _ && mine == wanted && !order.contains (&classes_of[pos]) = order.push $ classes_of[pos].clone ()
        pos += 1
      mut turn = 0
      loop
        Some group = order.get turn else break
        turn += 1
        mut nth = 0
        loop
          Some other = program.items.get nth else break
          mine = owners[nth].clone ()
          | other is Item::Fn found && mine == wanted && classes_of[nth] == group.clone () =
            mut member = found.clone ()
            member.member := true
            member.class_block := group.clone ()
            | group is Some written && class_sigs.iter ().find (\held -> &held.0 == written && held.1 == member.name.text) is Some held =
              member.span := (held.2.0, member.span.1)
            items.push $ Item::Fn member
          nth += 1
  mut out = program.clone ()
  out.items := items
  Moved {
    program = out,
    moved,
    kept,
    indices,
    names,
    classes = kinds,
  }
```

`owner_of` reads the owner off the first parameter's written type and gives the reason
when there is none.

```voltaic
is_unit : &DataDecl -> bool
is_unit decl =
  Some only = decl.constructors.first () else return false
  | decl.constructors.len () != 1           = false
  | &only.fields is ConstructorFields::Unit = true
  | _                                       = false

spelling : &DataDecl -> String
spelling decl = format! \-> "{decl.name.text}<{(.join ", " $ decl.generics)}>"

squeezed : &str -> String
squeezed text = (text.replace " " "").to_lowercase ()

owner_of : &FnDecl -> &[String] -> &[String] -> &[String] -> &[(String, String)] -> Result String String
owner_of decl declared generic shaped spelled =
  | decl.member =
    return Err $ String::new ()
  Some found = crate::attach::receiver_of decl else return Err $ String::new ()
  written = found.1.text.clone ()
  name =
    | spelled.iter ().find (\pair -> squeezed (&pair.1) == squeezed (&written)) is Some pair = pair.0.clone ()
    | _                                                                                      = written
  mut copy = decl.clone ()
  taken    = (crate::scope::bound_in_fn $ &mut copy).iter ().any (\pair -> pair.0 == "it")
  | found.2 != "it" && taken                              =
    return Err $ String::from "receiver renamed to it would capture"
  | declared.contains (&name) && decl.clauses.len () != 1 =
    return Err $ String::from "several clauses"
  | declared.contains (&name)                             =
    return Ok name
  | generic.contains (&name)                              =
    return Err $ String::from "generic type"
  | shaped.contains (&name)                               =
    return Err $ String::from "type is a newtype or union"
  Err $ String::from "type declared elsewhere, or not spelled by value"
```
