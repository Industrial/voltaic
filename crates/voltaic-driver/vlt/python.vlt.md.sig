# voltaic interface 1.0 — generated, do not edit
edition 4.0
export : &mut Program -> &Path -> &[Inferred] -> &Outcome -> Vec<Unresolved> ! io + mut at + mut end + mut left + mut rest + panic + diverge @ program shared, from shared, definitions shared, outcome shared
exported_names : &Program -> Vec<String> @ program shared
named_exports : &[Trivia] -> &str -> &mut Vec<String> -> () @ leading shared, name shared, found shared
gathered : &Path -> Vec<(String, String)> ! io @ from shared
classes_of : &Program -> Vec<String> @ program shared
check_class : &mut DataDecl -> &[Seen] -> &[String] -> &mut Vec<Unresolved> -> &mut Vec<Export> -> &mut Vec<(String, Item)> -> () ! diverge @ d shared, seen shared, classes shared, open shared, exported shared, methods shared
check_function : &mut FnDecl -> &[Seen] -> &[Inferred] -> &Outcome -> &[String] -> &mut Vec<Unresolved> -> &mut Vec<Export> -> () ! mut left + mut rest + diverge @ f shared, seen shared, definitions shared, outcome shared, classes shared, open shared, exported shared
peel : &Ty -> usize -> (Vec<Ty>, Ty) ! mut left + mut rest + diverge @ ty shared, count shared
exportable : &Ty -> &[String] -> &[String] -> Option<String> ! none + diverge @ ty shared, generics owned, classes owned
result_of : &Ty -> Option<(Ty, Ty)> ! none @ __vlt_a0 shared
named_error : &Ty -> &[String] -> Option<String> ! none @ ty shared, generics shared
is_str : &Ty -> bool @ __vlt_a0 shared
exportable_con : &str -> &[Ty] -> &[String] -> &[String] -> Option<String> ! none + diverge @ name shared, args shared, generics owned, classes owned
take_seen : &mut Vec<Trivia> -> &mut Vec<Seen> -> bool -> &str -> () @ leading shared, found shared, inner shared, replacement shared
words_of : &str -> Option<Vec<String>> ! none @ text shared
module_of : &[String] -> Option<String> ! none @ words shared
is_name : &str -> bool @ text shared
is_root : &Path -> bool @ from shared
refuse_nested : &mut [Item] -> &mut Vec<Unresolved> -> () ! panic + diverge @ items shared, open shared
refuse_site : &[Seen] -> &str -> &mut Vec<Unresolved> -> () @ seen shared, shown shared, open shared
end_of : &Program -> Span ! mut end @ program shared
glue : &str -> &str -> &[String] -> Span -> Item @ crate_path shared, pyname shared, names shared, at owned
attribute : &str -> Span -> Trivia @ text shared, at owned
refusal : String -> Span -> Unresolved @ shown owned, span owned
shape : &str -> Span -> Unresolved @ shown shared, span owned
site : String -> Span -> Unresolved @ shown owned, span owned
class_refusal : String -> Span -> Unresolved @ shown owned, span owned
error_refusal : String -> Span -> Unresolved @ shown owned, span owned
has_named_fields : &ConstructorFields -> bool @ __vlt_a0 shared
Seen.words field
Seen.span field
Export.name field
Export.binding field
Export.span field
hash vh1:0a69d8fa812eba26cd1d314b5b04bb1745c14595da8e5287a9966ce6efa92792 export
hash vh1:f1d241d0acf5fb2e3c1dffcbb61173b81e7c91b890c2b273b7f75d175005ee09 exported_names
