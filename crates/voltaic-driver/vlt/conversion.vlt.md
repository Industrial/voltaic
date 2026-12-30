# A `?` that needs a `From`

`?` converts the error it raises into the error the function declares, through `From`.
When that instance does not exist, rustc's message is about a trait bound in generated
code. This check finds the case first and reports it at the `?`, naming both types.

`check` marks every `?` in the program. For each function with a written return type
whose error is a declared type, it compares that error with the error Lattice inferred
at each `?` directly inside the function, and refuses the site when the two differ and
no conversion is known.

```voltaic
import voltaic_ast.{ClassMember, ConstructorFields, Expr, FnDecl, Item, Program, Span, Visibility}
import voltaic_diag.Code
import voltaic_lattice.{Declarations, Obligation, Outcome, Store, Ty}

import crate.annotate.Unresolved

STANDARD : &[&str] = &["std", "core", "alloc"]

pub(crate) check : &mut Program -> &Store -> &Outcome -> &Declarations -> Vec Unresolved
check program store outcome known =
  marks = RefCell.new $ Vec.new!
  crate.visit.rewrite_program program (crate.visit.Pass.Joins $ &marks)
  sites   = marks.into_inner!
  imports = crate.dependency.imported_paths program
  local   = local_conversions program $ imports.as_slice!
  closed  = not program.items.iter!.any is_module
  found   = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    it1 = (functions_of item).into_iter!
    loop
      Some f = it1.next! else break
      | &f.sig.ret is Some written and declared_error (&voltaic_lattice.read written) known is Some declared =
        wanted = canonical (&declared) $ imports.as_slice!
        it2 = sites.iter!
        loop
          Some site = it2.next! else break
          | not site.1 or not within f.span site.0 or sites.iter!.any (b -> not b.1 and within f.span b.0 and within b.0 site.0) = ()
          | raised_error store outcome known site.0 is Some raised                                                               =
            source = canonical (&raised) $ imports.as_slice!
            | source == wanted or not lacks_from program known local.as_slice! closed imports.as_slice! (&wanted) (&source) = ()
            | _                                                                                                             = found.push (Unresolved
              name: f.name.text.clone!
              shown: format "`?` raises `{raised}` here, and `{f.name.text}` declares its error as `{declared}`, which has no `From<{raised}>`"
              span: site.0
              code: Code.FromlessJoin
              related: vec (written.span, format "`{declared}` is declared as the error type here"))
  found
```

`mark_site` records a `?` and, separately, each closure or block that bounds one, so a
`?` inside a closure is not charged to the enclosing function.

```voltaic
pub(crate) mark_site : &mut Expr -> &RefCell (Vec (Span, bool)) -> ()
mark_site e marks =
  | e is Expr.Try { span, .. }                                                                                      = marks.borrow_mut!.push (*span, true)
  | e is Expr.Lambda { .. } or Expr.AsyncBlock { .. } or Expr.TryBlock { .. } or Expr.Item { .. } or Expr.Do { .. } = marks.borrow_mut!.push (e.span!, false)
  | _                                                                                                               = ()

within : Span -> Span -> bool
within outer inner = outer.0 <= inner.0 and inner.1 <= outer.1

is_module : &Item -> bool
is_module (Item.Module _) = true
is_module _ = false

functions_of : &Item -> Vec (&FnDecl)
functions_of item =
  found = Vec.new!
  | item is Item.Fn f           = found.push f
  | item is Item.Instance block =
    it = block.members.iter!
    loop
      Some member = it.next! else break
      | member is ClassMember.Method f = found.push f
  | _                           = ()
  found
```

`declared_error` reads the error type out of a written `Result`, and `raised_error`
finds the type Lattice gave the operand of a `?`.

```voltaic
declared_error : &Ty -> &Declarations -> Option String
declared_error written known = 'done
  Ty.Con {
    name,
    args,
  } = known.expand written else break 'done None
  | name != "Result" or args.len! != 2 = None
  | _                                  = nominal $ &args[1]

raised_error : &Store -> &Outcome -> &Declarations -> Span -> Option String
raised_error store outcome known at = 'done
  it = store.all!.iter!
  loop
    Some c = it.next! else break
    | c.provenance.span != at                                 = ()
    | &c.obligation is Obligation.Payload { recv, shape, .. } =
      | not is_result shape = ()
      | _                   =
        Ty.Con {
          name,
          args,
        } = known.expand (&outcome.resolved recv) else break 'done None
        | name != "Result" or args.len! != 2 =
          break 'done None
        break 'done ~nominal $ &args[1]
  None
```

`canonical` spells a type by its imported path so the two sides compare.
`local_conversions` lists the `From` instances this file declares: an `instance From`, and a `from` row of an `errors` block or, since #522, of a `data`.

```voltaic
nominal : &Ty -> Option String
nominal t = 'done
  Ty.Con {
    name,
    args,
  } = t else break 'done None
  last = (name.rsplit "::").next!
  | not args.is_empty! or not last.chars!.next!.is_some_and (c -> c.is_ascii_uppercase!) = None
  | _                                                                                    = Some $ name.clone!

canonical : &str -> &[(String, String)] -> String
canonical text imports =
  | text.contains "::"                                       = text.to_string!
  | imports.iter!.find (pair -> pair.1 == text) is Some pair = pair.0.clone!
  | _                                                        = text.to_string!

local_conversions : &Program -> &[(String, String)] -> Vec (String, String)
local_conversions program imports =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Instance block and &block.r#class is Some named and named.head.text == "From" =
      source =
        | named.args.len! == 1 and named.args[0].text.chars!.next!.is_some_and (c -> c.is_ascii_uppercase!) = canonical (&named.args[0].text) imports
        | _                                                                                                 = "*".to_string!
      found.push (block.target.head.text.clone!, source)
    | item is Item.Errors e                                                                      =
      it1 = e.variants.iter!
      loop
        Some v = it1.next! else break
        | v.from and v.fields.len! == 1 = found.push (e.name.text.clone!, canonical (&v.fields[0].text) imports)
        | v.from                        = found.push (e.name.text.clone!, "*".to_string!)
    | item is Item.Data d                                                                        =
      it2 = d.constructors.iter!
      loop
        Some c = it2.next! else break
        | c.from and &c.fields is ConstructorFields.Tuple fields and fields.len! == 1 = found.push (d.name.text.clone!, canonical (&fields[0].text) imports)
        | c.from                                                                      = found.push (d.name.text.clone!, "*".to_string!)
    | _                                                                                          = ()
  found
```

`lacks_from` decides whether to refuse, and it does so only where the instance would
have to be visible. One case is a declared error that is a private type of this file,
in a file with no nested modules: the instance must be local. The other is a declared
error from a dependency raised from a type of the same crate or of the standard
library: the instance must be in that dependency's sidecar. Everywhere else the check
stays silent and leaves the question to rustc.

```voltaic
lacks_from : &Program -> &Declarations -> &[(String, String)] -> bool -> &[(String, String)] -> &str -> &str -> bool
lacks_from program known local closed imports wanted source =
  | private_here program wanted                                                                                                                       = closed and not local.iter!.any (c -> c.0 == wanted and (c.1 == source or c.1 == "*"))
  | not declares program wanted and from_dependency known wanted and not declares program source and (same_crate wanted source or is_standard source) = not known.conversions.iter!.any (c -> canonical (&c.0) imports == wanted and (c.1 == "*" or canonical (&c.1) imports == source))
  | _                                                                                                                                                 = false

private_here : &Program -> &str -> bool
private_here program name = program.items.iter!.any (item -> is_private_type item name)

is_private_type : &Item -> &str -> bool
is_private_type (Item.Data d) name = d.name.text == name and d.visibility == Visibility.Private
is_private_type (Item.Errors e) name = e.name.text == name and e.visibility == Visibility.Private
is_private_type _ _ = false

declares : &Program -> &str -> bool
declares program name = program.items.iter!.any (item -> declared_name item == Some name)

declared_name : &Item -> Option (&str)
declared_name (Item.Data d) = Some $ d.name.text.as_str!
declared_name (Item.Errors e) = Some $ e.name.text.as_str!
declared_name (Item.Type t) = Some $ t.name.text.as_str!
declared_name _ = None

from_dependency : &Declarations -> &str -> bool
from_dependency known name =
  | (name.split_once "::").map (pair -> pair.0) is Some head = known.dependencies.iter!.any (d -> d == head)
  | _                                                        = false

same_crate : &str -> &str -> bool
same_crate wanted source =
  | (wanted.split_once "::").map (pair -> pair.0) is Some head = (source.split_once "::").is_some_and (pair -> pair.0 == head)
  | _                                                          = false

is_standard : &str -> bool
is_standard name =
  | name == "String" = true
  | _                = (name.split_once "::").is_some_and (pair -> STANDARD.contains (&pair.0))

is_result : &Ty -> bool
is_result (Ty.Con { name, .. }) = name == "Result"
is_result _ = false
```
