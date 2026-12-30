# Moving functions into members, for the migrator

An older generation wrote every function at the top level. `members` proposes the
current layout for such a file: each function whose first parameter is one of the
file's data types becomes a member of that type. It returns a rewritten copy and a
record of what it did, and the migrator decides what to keep. `docs/MIGRATION.md` is
the guide.

`Moved` is the result: the rewritten program, how many functions moved, the reason for
each that was kept, and for each moved function its index, name and class.

```voltaic
import voltaic_ast.{ClassMember, DataDecl, FnDecl, Item, Program, Span}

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
members program = members_among program false $ &Vec.new!

pub members_among : &Program -> bool -> &[usize] -> Moved
members_among program restrict allowed =
  declared : Vec String          = Vec.new!
  generic : Vec String           = Vec.new!
  shaped : Vec String            = Vec.new!
  spelled : Vec (String, String) = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Data decl and not is_unit decl        =
      declared.push $ decl.name.text.clone!
      | not decl.generics.is_empty! = spelled.push $ (decl.name.text.clone!, spelling decl)
    | item is Item.Data decl and decl.generics.is_empty! = shaped.push $ decl.name.text.clone!
    | item is Item.Data decl                             = generic.push $ decl.name.text.clone!
    | _                                                  = ()
  owners : Vec (Option String) = Vec.new!
  classes_of : Vec (Option String) = Vec.new!
  known : Vec crate.attach.Known = Vec.new!
  param_members : Vec (String, String) = Vec.new!
  class_sigs : Vec (String, String, Span) = Vec.new!
  kept : Vec String = Vec.new!
  seen = program.items.iter!
  loop
    Some item = seen.next! else break
    | item is Item.Fn decl =
      verdict = owner_of decl declared generic shaped $ spelled
      chosen  = crate.attach.attaching_class known.as_slice! (&decl.name.text)
      shadow  = param_members.iter!.find (pair -> pair.1 == decl.name.text)
      | verdict is Ok _ and shadow.is_some! and chosen.is_none!              =
        owners.push None
        classes_of.push None
        kept.push $ format "member of a class with parameters: {(shadow.unwrap!).0}"
      | verdict is Ok _ and restrict and not allowed.contains (&owners.len!) =
        owners.push None
        classes_of.push None
      | verdict is Ok owner                                                  =
        owners.push $ Some owner
        classes_of.push chosen
      | verdict is Err reason                                                =
        owners.push None
        classes_of.push None
        | not reason.is_empty! = kept.push reason
    | item is Item.Class c =
      owners.push None
      classes_of.push None
      known.push $ crate.attach.requirements_of c
      each = c.members.iter!
      loop
        Some member = each.next! else break
        | not c.params.is_empty! and member is ClassMember.Method f = param_members.push (c.name.text.clone!, f.name.text.clone!)
        | member is ClassMember.Method f                            = class_sigs.push (c.name.text.clone!, f.name.text.clone!, f.span)
    | _                    =
      owners.push None
      classes_of.push None
  items : Vec Item = Vec.new!
  moved = 0
  indices : Vec usize = Vec.new!
  names : Vec String = Vec.new!
  kinds : Vec (Option String) = Vec.new!
  at = 0
  loop
    Some item = program.items.get at else break
    owner = owners[at].clone!
    at += 1
    | owner.is_some! =
      moved += 1
      indices.push $ at - 1
      names.push $ owner.clone!.unwrap!
      kinds.push $ classes_of[at - 1].clone!
      ()
    | _              =
      items.push $ item.clone!
      | item is Item.Data decl =
        wanted = Some $ decl.name.text.clone!
        mut order : Vec (Option String) = vec None
        mut pos = 0
        loop
          Some other = program.items.get pos else break
          mine = owners[pos].clone!
          | other is Item.Fn _ and mine == wanted and not order.contains (&classes_of[pos]) = order.push $ classes_of[pos].clone!
          pos += 1
        mut turn = 0
        loop
          Some group = order.get turn else break
          turn += 1
          mut nth = 0
          loop
            Some other = program.items.get nth else break
            mine = owners[nth].clone!
            | other is Item.Fn found and mine == wanted and classes_of[nth] == group.clone! =
              mut member = found.clone!
              member.member = true
              member.class_block = group.clone!
              | group is Some written and class_sigs.iter!.find (held -> &held.0 == written and held.1 == member.name.text) is Some held =
                member.span = (held.2.0, member.span.1)
              items.push $ Item.Fn member
            nth += 1
  out = program.clone!
  out.items = items
  Moved program: out moved: moved kept: kept indices: indices names: names classes: kinds
```

`owner_of` reads the owner off the first parameter's written type and gives the reason
when there is none.

```voltaic
is_unit : &DataDecl -> bool
is_unit decl =
  | decl.constructors.first! is Some only =
    | decl.constructors.len! != 1            = false
    | &only.fields is ConstructorFields.Unit = true
    | _                                      = false
  | _                                     = false

spelling : &DataDecl -> String
spelling decl = format "{decl.name.text}<{(.join ", " $ decl.generics)}>"

squeezed : &str -> String
squeezed text = (text.replace " " "").to_lowercase!

owner_of : &FnDecl -> &[String] -> &[String] -> &[String] -> &[(String, String)] -> Result String String
owner_of decl declared generic shaped spelled =
  | decl.member = Err $ String.new!
  | _           =
    | crate.attach.receiver_of decl is Some found =
      written = found.1.text.clone!
      name =
        | spelled.iter!.find (pair -> squeezed (&pair.1) == squeezed (&written)) is Some pair = pair.0.clone!
        | _                                                                                   = written
      copy  = decl.clone!
      taken = (crate.scope.bound_in_fn $ &mut copy).iter!.any (pair -> pair.0 == "it")
      | found.2 != "it" and taken                            = Err $ String.from "receiver renamed to it would capture"
      | declared.contains (&name) and decl.clauses.len! != 1 = Err $ String.from "several clauses"
      | declared.contains (&name)                            = Ok name
      | generic.contains (&name)                             = Err $ String.from "generic type"
      | shaped.contains (&name)                              = Err $ String.from "type is a newtype or union"
      | _                                                    = Err $ String.from "type declared elsewhere, or not spelled by value"
    | _                                           = Err $ String.new!
```
