; Voltaic highlighting — plan 41 leaf 4.
;
; A query colours a **token**, which is why §1.2's flat expression rule costs
; nothing here: nothing below asks about a tree shape inside an expression.
;
; Criterion 5 pairs this file with plan 40's semantic-token table — the two are
; the same mapping for two consumers, and two highlighters that disagree are
; worse than one.

; ------------------------------------------------------------------ keywords

; Plan 49 added the last four. They were in `grammar.js` from plan 45 and in
; no highlighter, because nothing compared the two lists — `editors.rs`'s
; `every_grammar_keyword_is_coloured` now does, for this file and for the Vim
; and TextMate copies of the same list.
;
; `then` and `do` left this list with plan 55 leaf 7, for two different
; reasons. `then`'s construct is gone and so is the word. `do` is still
; **reserved** (`VLT0114`) and is coloured one line down: `grammar.js` declares
; it through `reserved` and a `reserved_word` rule, so what the grammar has is
; the named node and not a `"do"` token — and a query may only name a node the
; grammar has, a hard `Invalid node type` error rather than a dead pattern.
[
  "import" "module" "data" "newtype" "type" "class" "instance" "errors"
  "test" "const" "static" "deriving" "from" "as" "where" "given" "pattern"
  "else" "in" "loop" "break" "continue"
  "return" "is" "with" "async"
  "mut" "ref" "move" "or" "and" "not" "fn"
  "infix" "infixl" "infixr" "unit"
  "over"
  "rust" "unsafe" "extern" "union" "impl"
] @keyword

; `do` — reserved, and the production of no rule, so it is a node of its own.
; `editors.rs`'s `NOT_KEYWORDS` names it for that reason, as it names `true`,
; `false`.
(reserved_word) @keyword

; Plan 90. A declared operator is an operator, however it is spelled.
(user_operator) @operator

(visibility) @keyword

; `Self` is its own token, not a keyword. `self` is an identifier since #320.
(self_expression) @variable.builtin

; A typed hole (#53, doc 126): `?name` where an expression goes. One token, so
; the `?` and the name are one colour.
(typed_hole) @variable.special

; ---------------------------------------------------------------- literals

(number) @number
(boolean) @constant.builtin
(string) @string
(raw_string) @string
(char) @character
(comment) @comment
(lifetime) @label
(label) @label

; ------------------------------------------------------------------- names

(type_identifier) @type
(path) @namespace

; A declaration's own name, which an editor shows in bold or in its outline.
(signature name: (identifier) @function)
(equation name: (identifier) @function)
(data_declaration name: (type_identifier) @type.definition)
(type_alias name: (type_identifier) @type.definition)
(class_declaration name: (type_identifier) @type.definition)
(errors_declaration name: (type_identifier) @type.definition)
(module name: (identifier) @namespace)
(const_declaration name: (type_identifier) @constant)
(const_declaration name: (identifier) @constant)
(field_declaration name: (identifier) @property)
(record_literal_field name: (identifier) @property)
(record_pattern_field name: (identifier) @property)
(argument_label name: (identifier) @property)
(test_declaration description: (string) @string.special)

; #154: `par` is an identifier to the grammar, because the compiler reads it
; as a keyword only directly before a list comprehension. A grammar literal
; would make every other `par` an `ERROR`, so the word is coloured by position.
(_ (identifier) @keyword . (comprehension) (#eq? @keyword "par"))

; #549: `resume frame answer` is likewise an application to the grammar. The
; compiler reads the word as a keyword when it heads two arguments, so it is
; coloured where a name follows it.
(_ (identifier) @keyword . (identifier) (#eq? @keyword "resume"))

(identifier) @variable

; --------------------------------------------------------------- operators

(operator) @operator
(ascription) @operator
; `.` is in the `operator` token above, so plan 57's `.name` needs no pattern
; of its own — the sigil colours as an operator and the name as a name. A rule
; that coloured a *method* differently would have to tell `.len xs` from
; `xs.len`, which is a question about position, and §1.2's flat expression rule
; cannot see position. Both colour the same, deliberately.
(attribute) @attribute

[ "(" ")" "[" "]" "{" "}" ] @punctuation.bracket
; `:` and not `::` since plan 52: `:` introduces a type in every position that
; has one, and `::` is a path separator that never stands alone — a path lexes
; as one `(path)` token and the `_type_punctuation` run inside a signature is
; hidden, so `"::"` is no longer a node this query could name. A query naming a
; node the grammar does not have is an error rather than a no-op, which is what
; `the_highlight_query_loads_and_matches` catches.
[ "," ";" "|" "=" ":" "->" "=>" "\\" ] @punctuation.delimiter
