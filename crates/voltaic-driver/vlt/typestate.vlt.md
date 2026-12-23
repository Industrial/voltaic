# Help for a method called in the wrong state

A type indexed by a state has its methods declared per state, so calling one on a
value in another state is rustc's E0599, "no method named …", with nothing about
states in it. `state_help` adds the missing sentence. It reads the method and the type
out of rustc's message with `between`, finds the states under which the program
declares that method with `states_with`, and attaches help that lists them. A
diagnostic that already has help, or is not E0599, is returned unchanged.

```voltaic
import voltaic_ast::{ClassMember, Item, Program, TypeApp}
import voltaic_diag::Diagnostic

pub state_help : &Program -> Diagnostic -> Diagnostic
state_help program found =
  | found.help.is_some () || found.code.text () != "E0599" =
    return found
  Some named = between (&found.message) "no method named `" "`" else return found
  Some held = between (&found.message) "found for struct `" "`" else return found
  head   = (held.split '<').next ().unwrap_or ""
  states = states_with (program.items.as_slice ()) head $ &named
  | states.is_empty () =
    return found
  listed : Vec String = (states.iter ().map (\s -> format! \-> "`{s}`")).collect ()
  mut shown           = found
  shown.help := Some $ format! \-> "`{named}` is written under {(.join " and " listed)}, and this value is a `{held}`: call it on a value in that state"
  shown

states_with : &[Item] -> &str -> &str -> Vec String
states_with items head named =
  mut found : Vec String = Vec::new ()
  mut walk = items.iter ()
  loop
    Some item = walk.next () else break
    | item is Item::Instance block && block.r#class.is_none () && block.target.head.text == head && concrete (&block.target) && declares (block.members.as_slice ()) named =
      args : Vec String = (block.target.args.iter ().map (\a -> a.text.clone ())).collect ()
      found.push $ format! \-> "{head} {(.join " " args)}"
  found

concrete : &TypeApp -> bool
concrete target = !target.args.is_empty () && target.vars ().is_empty ()

declares : &[ClassMember] -> &str -> bool
declares members named = members.iter ().any (\m -> method_named m named)

method_named : &ClassMember -> &str -> bool
method_named (ClassMember::Method f) named = f.name.text == named
method_named _ _ = false

between : &str -> &str -> &str -> Option String
between text open close =
  after  = (text.split_once open)? .1
  inside = (after.split_once close)? .0
  Some $ inside.to_string ()
```
