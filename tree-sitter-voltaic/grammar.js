/// <reference types="tree-sitter-cli/dsl" />

// The Voltaic grammar for tree-sitter.
//
// Plan 41 (`docs/36 - 41 - Tree-sitter Grammar.md`). §1.2 is the decision that
// shapes every rule below: this grammar aims at **highlighting, folding and
// selection**, not at parity with `voltaic-parser`. The compiler is the
// authority on what parses, and a grammar claiming to be a second one would
// make every disagreement a bug report against the wrong component.
//
// So it is **precise about the off-side rule** — items, statements, blocks and
// the indent tokens the external scanner supplies — and **deliberately flat
// inside an expression**: an expression is a run of operands and operators,
// not a precedence cascade. That avoids a second copy of `BinaryOp::power`,
// which plan 34 §10.13 found is exactly the kind of table that drifts silently
// while both spellings still compile. A highlight query colours a token, not a
// tree shape, so the flatness costs nothing the queries wanted.
//
// What it does cost is stated in §1.2 and §6: this grammar cannot answer *is
// this program valid*, structural selection inside an expression is coarser
// than a full grammar's, and row 46's inventory must compare token kinds and
// block structure rather than productions.

module.exports = grammar({
	name: "voltaic",

	// The off-side rule, from `src/scanner.c`. Nothing else can produce these:
	// tree-sitter's lexer has no notion of a column.
	externals: ($) => [
		$._newline,
		$._indent,
		$._dedent,
		$._fenced_comment,
		$._token_tree_break,
		$._bracket_break,
	],

	// Horizontal space and comments are invisible everywhere. A **newline** is
	// not in this list, which is what makes the scanner's job possible: a
	// newline is significant where the grammar expects one of the three
	// externals, and whitespace where it does not — so a bracketed continuation
	// line works without the scanner knowing about brackets.
	//
	// `_bracket_break` is the exception, and it is the scanner's: a line break
	// where none of the three layout tokens is valid — inside `{`…`}`, `[`…`]`
	// or `(`…`)`. The internal lexer cannot skip a `\n` there, so before it a
	// record written one field per line, which is the canonical layout, was an
	// ERROR from its first brace. It is an extra rather than a `\n` in the
	// regex above because a bare `\n` would also swallow the line break the
	// scanner declines on an inconsistent dedent, and that one must stay an
	// error.
	extras: ($) => [/[ \t\r]/, $.comment, $._bracket_break],

	word: ($) => $.identifier,

	// `do` is **reserved, and is never an identifier** — plan 55 leaf 7,
	// `VLT0114`. §1.7 retired the construct and §9 decision 4 kept the word, for
	// plan 60's sake, and this is how the second parser says the same thing: a
	// reserved word may not be matched where `word` — `identifier` — is expected.
	// Until plan 105 `do` appeared in no rule, so every way of writing it was an
	// error; it now opens `bind_block` and nothing else (corrected 2026-12-01).
	//
	// Two weaker versions were tried first. **Leaving it out** made `do` lex as
	// an identifier, so `found = do` parsed clean and the grammar and the
	// compiler disagreed about a reserved word. **Listing it in
	// `_expression_part`** fixed the highlighting and not the refusal: it became
	// a legal expression, and `found = do` parsed as a binding to a keyword.
	//
	// It also keeps `"do"` a token, which `highlights.scm` needs: a query may
	// only name a node the grammar has, and `editors.rs` derives its keyword
	// set from the literals in this file.
	//
	// `found = do` with a block under it is a construct again since plan 105 —
	// the plain `do` of `bind_block` — while `do = 2` is still an ERROR node,
	// which `test/corpus/block_expressions.txt` asserts. `VLT0114` is the
	// authority on the refusal; this makes the word a keyword rather than an
	// identifier, which is what an editor needs.
	//
	// Named through [`reserved_word`](#reserved_word) rather than as a bare
	// `"do"`: tree-sitter answers *"Reserved word 'do' must be a token"* for a
	// literal that no rule produces, so the word needs a rule of its own and
	// that rule is reachable from nowhere else.
	reserved: {
		global: ($) => [$.reserved_word],
	},

	// Ambiguities that are **the language's**, not this grammar's, and which
	// tree-sitter's GLR resolves by exploring both readings.
	//
	// `f (x) = y` is an equation and `f (x)` is a call, and the two are
	// indistinguishable until the `=` — which is exactly how `voltaic-parser`
	// resolves it: `looks_like_a_binding` scans forward to an `=` at depth zero
	// because, in its own words, *"its `=` is an unknown distance away"*. A
	// conflict here is the same decision made by a different mechanism, and
	// declaring it is more honest than a precedence that would silently prefer
	// one reading.
	conflicts: ($) => [
		// #507: a bare lambda shares its parameters with a pattern, an operand
		// and a handler binder, and its `_` with a hole and a guard's catch-all;
		// the `->` decides. Six are doc 139 §1.3's probe's; the first two come from
		// `_` becoming an operand (a hole) beside a guard's `_` and an assignment.
		[$.guard, $.wildcard],
		[$.assignment, $._expression_part],
		[$._expression_part, $.lambda, $.else_clause],
		[$._expression_part, $.typed_parameter],
		[$._pattern, $._expression_part, $.lambda],
		[$._pattern, $.lambda],
		[$.equation, $._pattern, $._expression_part, $.lambda],
		[$._expression_part, $.lambda],
		// #521: `MAX : usize = 1024` is a module value and, to its `=`, a
		// signature; dynamic precedence picks the value.
		[$._module_value, $.signature, $._pattern, $._expression_part],
		[$._signature_part, $._value_type_part],
		// #509: after a `.` the parser cannot tell `x.f!` from the member
		// access `x.f` until the glued `!`, so both readings are carried.
		[$._expression_part, $.bang_call, $.section],
		[$._expression_part, $.bind_block, $.bang_call],
		[$._expression_part, $.bang_call],
		// #523: a class block at the left margin, `std.fmt.Display Square` with
		// members under it, shares its first words with an equation, a statement
		// and a constraint clause; the `_indent` and the `=` decide.
		[$.class_block, $.constraints, $._pattern, $._expression_part],
		[$.class_block, $._pattern, $._expression_part],
		[$.class_block, $._expression_part],
		[$.class_block, $.constraints, $.equation, $._pattern, $._expression_part],
		[$.class_block, $.equation, $._pattern, $._expression_part],
		[$.constructor, $.block_constructor],
		// Row v2: whether an indented macro body ends its statement is decided by
		// the token after its `_dedent`, so both readings are carried that far.
		[$.macro_body, $._macro_block_call],
		// Row 99 wave 2: an indented ladder after `=` is a value ladder or a
		// block whose first statement is a ladder; `ladder_expression` wins.
		[$.guard_ladder, $.ladder_statement],
		[$.ladder_statement],
		[$._expression, $.section],
		[$._expression_part, $.section],
		[$._item, $._statement],
		[$.constraints, $.instance_declaration],
		[$._pattern, $._expression_part],
		// #565: `..`, `..=` and `@` are one literal token shared by a pattern run
		// and an expression, so the token after the run decides.
		[$.pattern_run, $._expression_part],
		[$.rest_pattern, $._expression_part],
		[$.binary_pattern, $._expression_part],
		// #466: a line opening with `<<` is a binary pattern bound by `=` or a
		// construction; the token after the first field decides.
		[$.bit_field, $._bit_operand],
		[$._expression_part, $.binary_construction],
		[$._expression_part, $.binary_construction, $.binary_pattern],
		[$.binding, $._expression_part],
		[$.binding],
		[$.equation, $._expression_part],
		[$.equation, $._pattern, $._expression_part],
		[$.equation, $._pattern],
		[$.equation],
		[$.label, $.lifetime],
		[$._expression_part, $.quantity],
		[$._expression_part, $._pattern, $.quantity],
		[$.parenthesized_pattern, $.parenthesized],
		[$.record_pattern, $.record_literal],
		[$.record_pattern_field, $.record_literal_field],
		[$.signature, $._expression_part],
		[$.signature, $._pattern, $._expression_part],
		[$.slice_pattern, $.list],
		[$.type_expression],
		// #320: in a data block `plus n = …` (a member) and `side f64` (a field)
		// share their first two words; the `=` decides.
		[$._pattern, $.type_expression],
		[$.parenthesized_pattern, $.type_expression],
		[$._signature_part, $.type_expression],
		[$._signature_group, $.type_expression],
		// #141: `unit N = kg·m` declares a unit and `unit x = pure x` defines a
		// function named `unit`; what follows the `=` decides.
		[$.unit_declaration, $._pattern],
	],

	rules: {
		source_file: ($) => repeat(choice($._item, $._newline)),

		// ---------------------------------------------------------------- items

		_item: ($) =>
			choice(
				$.import,
				$.module,
				$.data_declaration,
				$.type_alias,
				$.class_declaration,
				$.instance_declaration,
				$.errors_declaration,
				$.test_declaration,
				$.const_declaration,
				alias($._module_value, $.const_declaration),
				$.extern_block,
				$.inline_rust,
				// Plan 87, and **before** `equation` deliberately. `pattern Origin
				// = (0, 0)` is a perfectly good equation — a name, a parameter, a
				// body — so without this rule the grammar parsed it with **zero
				// `ERROR` nodes** and the wrong shape. That is the trap `AGENTS.md`
				// records twice: a reading that is merely wrong costs nothing at the
				// gate, where a reading that fails is caught immediately.
				$.pattern_synonym,
				// Plan 90, and **before** `signature` and `equation` for the reason
				// `pattern_synonym` is: `infixl 6 <+> = merge` is a perfectly good
				// equation to a grammar that does not know better — a name, a
				// literal parameter, a body — so without this rule it parses with
				// **zero `ERROR` nodes** and the wrong shape. `AGENTS.md` records
				// that trap twice; the compiler hit the same thing from the other
				// side, where the *clause loop* claimed the line.
				$.operator_declaration,
				// #141, before `equation` for `pattern_synonym`'s reason: `unit m`
				// is a name and a parameter to a grammar that does not know better.
				$.unit_declaration,
				$.signature,
				$.equation,
				$.attribute,
				// #523 (doc 141 §4.1): a class block at the left margin is the home of
				// an instance for a type declared elsewhere, `std.fmt.Display Square`
				// with its members under it. One for a type the file declares is
				// `VLT0179`, the compiler's refusal; the grammar reads both alike.
				$.class_block,
			),

		// `pub`, `pub(crate)`, `pub(super)`, `pub(in path)`. Voltaic
		// spells this as Rust does.
		//
		// A **token**, not a rule: as a rule its optional `(crate)` competed
		// with an equation's parenthesised parameter, and
		// `pub(crate) type Depth = f64` came out as an ERROR on `pub`
		// plus a pattern `(crate)`. Lexing it as one unit removes the ambiguity
		// instead of declaring a conflict for it, which is the right trade for a
		// form with no internal structure any query wants.
		visibility: (_) =>
			token(
				/pub(\((crate|super|in [A-Za-z_][A-Za-z0-9_]*(::[A-Za-z_][A-Za-z0-9_]*)*)\))?/,
			),

		import: ($) =>
			seq(
				optional($.visibility),
				"import",
				field("path", $.import_path),
				// The alias is usually a **type**: `… as Sorted`. Wanting a lowercase
				// identifier made `Sorted` the error and read as a problem with `as`.
				optional(
					seq("as", field("alias", choice($.type_identifier, $.identifier))),
				),
				$._newline,
			),

		// Not `path`: an import may end in a brace list — `std::fmt::{self, Write}`
		// — which no expression path does. #512 (doc 141 §1.2): the 4.0 spelling
		// separates segments with `.`, `import std.collections.{BTreeMap, BTreeSet}`
		// and `import a.b.*`, and the window reads both.
		import_path: ($) =>
			token(
				/[A-Za-z_][A-Za-z0-9_]*((::|\.)[A-Za-z_*][A-Za-z0-9_*]*)*((::|\.)\{[^}]*\})?/,
			),

		module: ($) =>
			seq(
				optional($.visibility),
				"module",
				field("name", $.identifier),
				choice($.block, $._newline),
			),

		// `data Name = A | B`, and the indented form. Both shapes are the
		// author's choice and the grammar keeps both, which is the same
		// conclusion plan 34 §10.30 reached from the other side.
		// Plan 45 leaf 1. The body is one string token and stays opaque: Voltaic
		// never parses it, so a grammar that looked inside would be claiming to
		// know Rust. Highlighting it as a string is honest and is what an editor
		// can act on.
		// Plan 45 leaf 1's item form, plus plan 64 leaf 4's layout body. Both
		// spellings, because the lexer produces one token for the string form
		// and another for the indented block, and the parser accepts either.
		//
		// #524 (doc 141 §5.1): the layout body is **Rust**, and since 4.0 moves
		// `unsafe`, `extern`, `union` and `static` into it, it is read as the
		// verbatim body of a macro is: a balanced tree of opaque leaves. It was a
		// Voltaic statement block, which only worked while the Rust in it happened
		// to look like Voltaic; `unsafe { *p }` and `fn f() -> u32 { … }` do not.
		// `prec(1)`: in a module body an item and a statement are both live, and
		// the layout form is then also `_rust_block_hatch` as a statement; the
		// item reading is the one the compiler takes.
		inline_rust: ($) =>
			prec(
				1,
				seq(
					"rust",
					choice(
						seq(field("code", $.string), $._newline),
						field("code", alias($._indented_macro_body, $.rust_body)),
					),
				),
			),

		// Plan 64 leaf 4's expression position. `rust` opening a *value* rather
		// than an item: `markup = rust` with the DSL on the lines under it.
		rust_hatch: ($) => prec(-1, seq("rust", field("code", $.string))),

		// The layout form ends with its own `_dedent`, so it is a block value
		// (`_block_expression`) and not a part of the flat run: as a part, the
		// line after the block joined the binding the block was the value of.
		_rust_block_hatch: ($) =>
			seq("rust", field("code", alias($._indented_macro_body, $.rust_body))),

		// Plan 45 leaf 3. The declarations are signatures, which the grammar
		// already has a rule for — doc 01 §26's FFI requirement needs no shape of
		// its own beyond the block.
		extern_block: ($) =>
			seq(
				"extern",
				field("abi", $.string),
				$._newline,
				$._indent,
				repeat1(choice($.signature, $._newline)),
				$._dedent,
			),

		data_declaration: ($) => choice($._plain_data, $._indexed_data),

		// #142: a record indexed by a declared set of states,
		// `data DoorState s => Door s`, whose parameters come after the name
		// because no field need mention them.
		_indexed_data: ($) =>
			seq(
				optional($.visibility),
				"data",
				$.constraints,
				field("name", $.type_identifier),
				repeat1($.identifier),
				choice(alias($._field_block, $.record_fields), $._newline),
			),

		_plain_data: ($) =>
			seq(
				optional($.visibility),
				choice("data", "newtype", "union"),
				// Doc 86 §4.3's opt-out, between the keyword and the name:
				// `data !Copy Token { kind u64 }`. Spelled here rather than folded
				// into a general attribute because it is the only one, and a rule
				// that admitted `!Anything` would accept what the emitter refuses.
				optional(seq("!", alias("Copy", $.type_identifier))),
				field("name", $.type_identifier),
				choice(
					seq(
						"=",
						$._constructors,
						choice(
							seq(optional($.deriving), $._newline),
							// On its own indented line, which is what the corpus writes:
							// `data Point = Point { … }` then `  deriving (Debug)`.
							// Terminated by the **dedent**: after `deriving (Debug)` the
							// next real line is at column zero, so the scanner emits
							// DEDENT and never a NEWLINE.
							seq($._indent, $.deriving, $._dedent),
							$._member_block,
						),
					),
					// #786: the class blocks and members of a type whose constructors
					// stand on their own lines follow them in the same indented block.
					seq(
						$._indent,
						$._alternatives,
						repeat(
							choice(
								$.equation,
								$.signature,
								$.class_block,
								$.attribute,
								$._newline,
							),
						),
						$._dedent,
					),
					alias($._field_block, $.record_fields),
					seq("=", alias($.block_constructor, $.constructor)),
					// #156: a ranged integer, `data Percent = 0..=100`, with an
					// optional representation after it, `data Port = 1..=65535 u16`.
					seq("=", $.int_range, $._newline),
					// Doc 87 §4.1: the headless forms. `data Point { x f64, y f64 }`
					// and `data Tag String` — a single constructor named after the
					// type, so `= Point` would be a word carrying no information.
					seq(
						choice($.record_fields, repeat1($.type_expression)),
						optional($.data_refinement),
						choice(
							seq(optional($.deriving), $._newline),
							seq($._indent, $.deriving, $._dedent),
							$._member_block,
						),
					),
				),
			),

		// #564: a refined type, `data Port u16 where it.0 >= 1 && it.0 <= 49151`.
		// The predicate is an expression over `it`, the same one the compiler
		// parses after the constructors.
		data_refinement: ($) => seq("where", field("predicate", $._expression)),

		int_range: ($) =>
			seq(
				optional("-"),
				field("low", $.number),
				"..=",
				optional("-"),
				field("high", $.number),
				optional(field("repr", $.identifier)),
			),

		_constructors: ($) => sep1($.constructor, "|"),

		_field_block: ($) =>
			seq(
				$._indent,
				repeat1(
					choice(
						seq($.field_declaration, $._newline),
						// #320: a member written under its type, `area = side * side`.
						// The equation ends on its own newline or dedent.
						$.equation,
						// #320: the signature of a member under its type,
						// `and_then : self -> impl Fn(u64) -> Tally -> Tally`.
						$.signature,
						// #418: a class block, a type at member indent with its
						// members indented under it.
						$.class_block,
						// #523: `@allow dead_code` above a class block or a member.
						$.attribute,
					),
				),
				$._dedent,
			),

		// #523 (doc 141 §4.1): the 4.0 home of an instance. The header may name
		// a foreign class by its dotted path (`std.fmt.Display`), carry a
		// constraint clause (`std.fmt.Display a => std.fmt.Display`), or be
		// `Self` for the type's inherent members; a member may carry an attribute.
		class_block: ($) =>
			seq(
				optional($.constraints),
				field(
					"class",
					choice(
						$.type_identifier,
						alias($._class_path, $.path),
						$.self_expression,
					),
				),
				repeat($.type_expression),
				$._indent,
				repeat1(choice($.equation, $.signature, $.attribute, $._newline)),
				$._dedent,
			),

		// What may stand indented under a `data` whose constructors are already
		// written: members, their signatures, class blocks and attributes. #523
		// put the class blocks there, under `data Meters f64` or
		// `data Server = Server`, where only a `deriving` line could stand before.
		//
		// `prec.dynamic`: under `data Server = Server` the same block also reads
		// as a record constructor with no fields and only members, and the
		// compiler reads it as members of the one constructor already written.
		_member_block: ($) =>
			prec.dynamic(
				1,
				seq(
					$._indent,
					optional(seq($.deriving, $._newline)),
					repeat1(
						choice(
							$.equation,
							$.signature,
							$.class_block,
							$.attribute,
							$._newline,
						),
					),
					$._dedent,
				),
			),

		block_constructor: ($) =>
			seq(
				field("name", $.type_identifier),
				alias($._field_block, $.record_fields),
			),

		_row: ($) =>
			choice(
				seq($.constructor, $._newline),
				alias($.block_constructor, $.constructor),
			),

		_alternatives: ($) =>
			seq(
				seq("=", $._row),
				repeat(seq("|", $._row)),
				optional(seq($.deriving, $._newline)),
			),

		constructor: ($) =>
			seq(
				field("name", $.type_identifier),
				optional(
					choice(
						$.record_fields,
						repeat1($.type_expression),
						// #522 (doc 141 §3.1): `errors`' conversion moves into `data`,
						// `| Parse from std.num.ParseIntError "not a number: {0}"`.
						seq("from", field("source", $.type_expression)),
					),
				),
				// Doc 86 §4.4: a trailing string literal makes the declaration an
				// error type, and the emitter it reaches is the one `errors` used —
				// enum, `Display`, `Error`. The construct is deleted; its output is
				// not.
				field("message", optional($.string)),
			),

		record_fields: ($) =>
			seq(
				"{",
				optional(seq(sep1($.field_declaration, ","), optional(","))),
				"}",
			),

		// Plan 52 made `:` declare the type and `=` supply the value, which made
		// `data Point = Point { x : f64, y : f64 }` Rust's struct syntax with the
		// token unchanged.
		//
		// Doc 87 §4.1 takes the `:` back out: `name Type` removes one token per
		// field — the largest repeated-token class after signature lines — and
		// frees `:` for ascription. The `:` form stays admitted because the
		// compiler's own 105 `.vlt` files are written in it and row 103 is what
		// migrates them, so both spell a field for the duration of the turn.
		field_declaration: ($) =>
			seq(
				optional($.visibility),
				field("name", $.identifier),
				optional(":"),
				// #136 (doc 115 §5): `name (f String)` applies a constructor
				// variable. It reads exactly as a receiver pattern does, so the
				// field takes that node, and the absent `=` is what makes it a field.
				field("type", choice($.type_expression, $.receiver_pattern)),
			),

		deriving: ($) => seq("deriving", "(", sep1($.type_identifier, ","), ")"),

		type_alias: ($) =>
			seq(
				optional($.visibility),
				"type",
				field("name", $.type_identifier),
				// An associated type in a `class` or `instance` body: generic
				// parameters as Rust spells them, and a definition that only an
				// `instance` supplies. The compiler refuses a top-level alias with
				// no `=`; this rule does not need to.
				optional($._angle_group),
				// #136 (doc 115 §5.3): a top-level synonym's parameters, written
				// as lowercase names, `type Id a = a`. A synonym may stand where a
				// constructor is expected, and the specialiser expands it.
				repeat(field("parameter", $.identifier)),
				// Plan 98 (#31): the owner of an associated type written outside an
				// `instance` block, `type Item Square = f64`.
				optional(field("owner", $.type_identifier)),
				optional(seq("=", field("type", $.type_expression))),
				$._newline,
			),

		// Plan 67: the head carries the **trait's own** parameters, and usually
		// none. The single required `field("variable", $.identifier)` this
		// replaced is the one of the row's three surface changes the examples
		// sweep would have caught on its own — `class Shape` and
		// `class Convert t u` were both an `ERROR` node under it. The other two,
		// `&self` in a signature and a three-name `instance` head, parse under the
		// old grammar as an identifier run and so have corpus cases of their own
		// in `test/corpus/marked_receiver.txt`.
		class_declaration: ($) =>
			seq(
				optional($.visibility),
				// Issue #44: `unsafe class` is Rust's `unsafe trait`.
				optional("unsafe"),
				"class",
				optional($.class_supers),
				field("name", $.type_identifier),
				repeat(field("parameter", $.identifier)),
				choice($.block, $._newline),
			),

		// A `class`'s superclasses: trait names alone, where `constraints` reads a
		// trait *and* the variable it bounds. A superclass constrains `Self`,
		// which has no spelling to read — plan 67 leaf 2.
		class_supers: ($) =>
			prec(
				1,
				seq(
					choice(
						seq("(", sep1($.type_identifier, ","), ")"),
						sep1($.type_identifier, ","),
					),
					"=>",
				),
			),

		// The head's names, the last of which is the implementing type — plan 67
		// leaf 3. A **lowercase** name among them is why
		// `[$.constraints, $.instance_declaration]` is in the conflict list:
		// `instance Convert f64 Meters` begins exactly like the constraint clause
		// `Convert f64 =>`, and `constraints`' own `prec(1)` committed to that
		// reading and then found no `=>`. Measured as `(ERROR (identifier))` on
		// the `f64`; an all-uppercase run such as `instance Show Point Thing` was
		// unaffected, which is how the gap survived to here.
		// `infixl 6 <+> = merge` — plan 90.
		//
		// The three fixity words are **literals**, so they are grammar keywords
		// and every highlighter colours them; the compiler reads them
		// contextually, which is the same deliberate disagreement `pattern`
		// carries and which `COLOURED_BUT_NOT_A_KEYWORD` declares.
		//
		// `user_operator` is its own token rather than a run of operator
		// characters. A flat run is the shape `AGENTS.md` warns about — it would
		// accept `<` then `+` then `>` with no `ERROR` node, so the gate would be
		// green for a spelling the lexer rejects. An explicit alternation of the
		// twelve admissible spellings cannot do that, and it keeps the grammar's
		// vocabulary identical to `ASSIGNABLE_OPERATORS`' by construction —
		// `every_assignable_operator_is_in_the_grammar` asserts the two lists
		// agree.
		operator_declaration: ($) =>
			seq(
				field("fixity", choice("infixl", "infixr", "infix")),
				field("precedence", $.number),
				field("operator", $.user_operator),
				"=",
				field("target", $._expression),
				$._newline,
			),

		// #141: `unit m`, and a derived unit `unit N = kg·m/s²`. The compiler reads
		// `unit` contextually, so it joins `infixl` and `pattern` in
		// `COLOURED_BUT_NOT_A_KEYWORD`.
		unit_declaration: ($) =>
			seq(
				optional($.visibility),
				"unit",
				field("name", choice($.identifier, $.type_identifier)),
				optional(seq("=", field("definition", $.unit_expression))),
				$._newline,
			),

		// A unit is written without spaces, `m/s²` or `m/s^2`, so every
		// separator and power is `token.immediate`: `9.81 m/s² * t` keeps its
		// spaced `*` as arithmetic, which is the compiler's rule too.
		unit_expression: ($) =>
			prec.left(
				seq($._unit_factor, repeat(seq($.unit_separator, $._unit_factor))),
			),

		_unit_factor: ($) =>
			prec.left(
				seq(choice($.identifier, $.type_identifier), optional($.unit_power)),
			),

		unit_separator: (_) => token.immediate(prec(1, choice("/", "*", "·"))),

		unit_power: ($) =>
			choice(
				token.immediate(/[⁰¹²³⁴⁵⁶⁷⁸⁹⁻]+/),
				seq(token.immediate("^"), optional(token.immediate("-")), $.number),
			),

		// `9.81 m/s²`: a number with its unit. Above a bare number followed by a
		// name, because the compiler reads a declared unit there first.
		quantity: ($) =>
			prec.dynamic(
				1,
				seq(field("value", $.number), field("unit", $.unit_expression)),
			),

		user_operator: (_) =>
			choice(
				"<+>",
				"<->",
				"<*>",
				"</>",
				"<%>",
				"<|>",
				"<&>",
				"<^>",
				"<=>",
				"<~>",
				"<$>",
				"<?>",
			),

		instance_declaration: ($) =>
			seq(
				// Issue #44: `unsafe instance` is Rust's `unsafe impl`.
				optional("unsafe"),
				"instance",
				// Plan 84 leaf 4's verbatim binder, which is what closes
				// `blanket_impl`. Exclusive with `constraints` in the compiler
				// (§1.6), and both optional here because a grammar does not need to
				// enforce what the parser refuses.
				optional($.given_binder),
				optional($.constraints),
				field(
					"target",
					repeat1(
						choice($.type_identifier, $.identifier, $.path, $.type_application),
					),
				),
				choice($.block, $._newline),
			),

		// Plan 105's higher-kinded instance head, `instance Monad (Result e)`:
		// a constructor applied to the arguments it keeps, parenthesised so the
		// head's last name is still the one being implemented. Its own node and
		// not a flat run of names, because `instance Monad Result e` is a
		// different head and the tree should say which one was written.
		type_application: ($) =>
			seq(
				"(",
				field("constructor", choice($.type_identifier, $.path)),
				repeat1(
					field("argument", choice($.type_identifier, $.identifier, $.path)),
				),
				")",
			),

		// `given <…>` on an `instance` head — **delimited, not a flat run**.
		//
		// `signature_type` can hold `given` as one more literal in its flat
		// `repeat1` because nothing follows the type run on that line. Here the
		// **target** follows, so a flat run would swallow it: `given <T: Display>
		// Describe T` would parse with `Describe T` inside the binder and no
		// target at all, and `AGENTS.md` records what that costs — a flat
		// `repeat1(choice(…))` accepts the wrong reading with no `ERROR` node, so
		// the gates go green while the grammar is wrong.
		//
		// `_angle_group` recurses so a nested `<…>` closes correctly:
		// `given <T: Into<String>>` has two groups and tree-sitter's own lexer
		// reads `>>` as two `>` tokens, which is the whole reason this can be a
		// plain pair rather than the depth arithmetic `capture_type` does over
		// Voltaic's `Shr` and `Compose`.
		given_binder: ($) => seq("given", $._angle_group),

		_angle_group: ($) =>
			seq(
				"<",
				repeat(
					choice(
						$.type_identifier,
						$.identifier,
						$.lifetime,
						$.number,
						"const",
						"mut",
						// `dyn` and `impl` are **deliberately absent**. Both reach this
						// group through `$.identifier`, because neither is a literal
						// anywhere else in the grammar — and listing them here made
						// them grammar keywords, which `every_grammar_keyword_is_coloured`
						// then demanded of all three highlighters. A keyword set that
						// grows as a side effect of a punctuation list is the kind of
						// drift that test exists to catch, and it caught this.
						"?",
						":",
						",",
						"=",
						"+",
						"(",
						")",
						"[",
						"]",
						";",
						"&",
						"*",
						"::",
						$._angle_group,
					),
				),
				">",
			),

		// Not a `prec(1)` since plan 67, and that one token of precedence is what
		// made `instance Convert f64 Meters` an `(ERROR (identifier))` on the
		// `f64`: a constraint item and a target name are the same two tokens, the
		// precedence committed the table to the constraint reading, and then
		// `Meters` arrived where `,` or `=>` was expected. The declared
		// `[$.constraints, $.instance_declaration]` conflict is what should decide
		// it, and a precedence beats a declared conflict — `tree-sitter generate`
		// said so, by calling the conflict *unnecessary*.
		//
		// An all-uppercase head such as `instance Show Point Thing` was never
		// affected, because `Thing` cannot be a constraint's variable. That is how
		// a three-name head looked like it already worked.
		// #523 (doc 141 §4.2): a bound may name its class by a dotted path,
		// `std.fmt.Display a =>`.
		constraints: ($) =>
			seq(
				sep1(
					seq(
						choice($.type_identifier, alias($._class_path, $.path)),
						$.identifier,
					),
					",",
				),
				"=>",
			),

		errors_declaration: ($) =>
			seq(
				optional($.visibility),
				"errors",
				field("name", $.type_identifier),
				choice($._newline, seq($._indent, repeat1($.error_variant), $._dedent)),
			),

		error_variant: ($) =>
			seq(
				choice(
					seq("from", $._path_text, "as", field("name", $.type_identifier)),
					seq(field("name", $.type_identifier), repeat($.type_expression)),
				),
				field("message", $.string),
				$._newline,
			),

		test_declaration: ($) =>
			seq("test", field("description", $.string), choice($.block, $._newline)),

		const_declaration: ($) =>
			seq(
				optional($.visibility),
				choice("const", "static"),
				// SCREAMING_CASE, so it lexes as a `type_identifier`. A rule wanting a
				// lowercase name rejected every constant in the corpus.
				field("name", choice($.type_identifier, $.identifier)),
				// Plan 98 (#31): the owner of an associated constant written outside
				// an `instance` block, `const CORNERS Square : u32 = 4`.
				optional(field("owner", $.type_identifier)),
				":",
				field("type", $.type_expression),
				// The value is **optional**: a `class` member declares
				// `const SIDES : u32` and an `instance` supplies the `= 4`. rustc
				// decides which is allowed where, as AGENTS.md prescribes, and a rule
				// that required one errored on every class in the corpus.
				optional(seq("=", field("value", $._expression))),
				$._newline,
			),

		// A function's type signature line. Told apart from an equation by the
		// `:`, which is the same single token the parser uses — plan 52 made it
		// `:` in every type position, so this is also what a typed binding and an
		// ascription are spelled with. The two readings of `total : i32 = 42` are
		// a declared conflict rather than a precedence, for the reason the header
		// gives about `f (x) = y`: which one it is depends on a `=` an unknown
		// distance away.
		//
		// Plan 67 disclosed one shape that lost that conflict: a signature with a
		// parenthesis in it *inside a block* — `a : u32 -> ()`, and plan 105's
		// `bind : m<a> -> (a -> m<b>) -> m<b>` in a `class` — came out as an
		// `expression_statement` holding an `ascription`, with **no `ERROR`
		// node**. `prec.dynamic` could not fix it, because the signature reading
		// was not losing a choice: it was already dead. `_signature_group` has
		// the cause and the fix.
		// #521 (doc 140 §10.1): a module-scope value is written with its type
		// and value on one line and no `const`, `MAX : usize = 1024`, and the
		// compiler infers the `const`. It is a `const_declaration` to the queries,
		// which is what it lowers to. A signature's flat run also takes `=`
		// (`Iterator<Item = u8>`), so the line reads as a signature too, and this
		// reading wins by dynamic precedence. An item only: inside a block the
		// same line is a binding with an ascription.
		_module_value: ($) =>
			prec.dynamic(
				// 2, not 1: a juxtaposed type, `Cell u32`, carries -1 of its own.
				2,
				seq(
					optional($.visibility),
					field("name", choice($.type_identifier, $.identifier)),
					":",
					field("type", alias(repeat1($._value_type_part), $.signature_type)),
					"=",
					field("value", $._expression),
					$._newline,
				),
			),

		signature: ($) =>
			seq(
				optional($.visibility),
				// A **type identifier is admitted too**, because the compiler
				// admits one: plan 59 shares a literal binding as a `const` only
				// when its name is upper case (§11.8), and an upper-case name
				// lexes here as a `type_identifier`. Nothing else at item level
				// begins `Upper :`, so there is nothing for this to be ambiguous
				// against — `data`, `class` and `type` all carry a keyword.
				// Plan 98 (#31): `Square::unit : Self`, the signature of a member that
				// takes no `self`.
				optional(seq(field("owner", $.type_identifier), $._owner_separator)),
				field(
					"name",
					choice($.identifier, $.type_identifier, alias("unit", $.identifier)),
				),
				":",
				field("type", $.signature_type),
				$._newline,
			),

		// Everything after the `:`, as one node. Not decomposed into parameter
		// and return types: a signature's arrows, constraints and markers are a
		// type-level language of their own, and §1.2's answer is that a highlight
		// query wants the tokens rather than the shape.
		signature_type: ($) => repeat1($._signature_part),

		// #512 (doc 141 §1.1): an associated function is `Counter.start` in 4.0,
		// `Counter::start` in 3.x. The `.` is glued, as it is in the compiler's
		// path, so `Counter .start` is not an owner.
		_owner_separator: (_) => choice("::", token.immediate(".")),

		// Plan 105. A parenthesis in a signature is a **delimited group**, not
		// two more punctuation tokens in the flat run, and the reason is the
		// external scanner rather than the grammar: inside an indented block a
		// `)` ahead makes `scanner.c` emit the `_newline` that closes the line
		// whenever the grammar says one is valid. In a flat run one is valid
		// after every token, so the signature ended before its own `)` and the
		// expression reading was the only one left. Inside an open group a
		// `_newline` is not valid, so the scanner leaves the `)` alone.
		//
		// Measured with `tree-sitter parse -d`, which shows the zero-width
		// `_newline` arriving at the `)`.
		//
		// Issue #94 ran the same input with the other two closers the scanner
		// watches for, `]` and `}`, which until then rode in `_type_punctuation`
		// as flat tokens. `f : [u8; 4] -> u8` in a `class` or `instance` block
		// was the same silent `expression_statement`, and `f : Grid<{ 4 }> -> u8`
		// an `ERROR` that swallowed the rest of the block. Both are groups now,
		// and both are hidden, so a module-scope tree is unchanged.
		_signature_group: ($) =>
			choice(
				seq("(", repeat($._signature_part), ")"),
				seq("[", repeat($._signature_part), "]"),
				seq("{", repeat($._signature_part), "}"),
			),

		_signature_part: ($) =>
			choice(
				$._signature_group,
				$.type_identifier,
				$.identifier,
				$.lifetime,
				// An array's length is a literal or a constant's name, so a
				// signature holds numbers too — `zeros : [u8; 4]`.
				$.number,
				"->",
				"=>",
				"async",
				"const",
				// Plan 45 leaf 2's `unsafe fn` marker, in the signature for
				// `async`'s reason: it sits inside the type run.
				"unsafe",
				// Issue #44's FFI export marker, `extern "C"`, after `unsafe` as
				// Rust's function qualifiers order it. The ABI is a string.
				"extern",
				$.string,
				// `&mut T`, and plan 67's `&mut self`. A reserved word, so it is not
				// reached through `$.identifier` — and until plan 67 nothing in the
				// corpus had a `&mut` in a signature at all, so `increment : &mut
				// Self -> ()` from doc 18 §2.5's own example parsed as an
				// `expression_statement` with an `ascription` and **no `ERROR`
				// node** — which is why the examples sweep could not report it.
				"mut",
				// Plan 84's verbatim binder, and the two keywords it brings into
				// the type run: `given <…>` opens the parameter list, and a
				// signature-position `where` carries the predicates — doc 03
				// §14.2's role for that position, which was declared and
				// unimplemented until that row.
				//
				// Added as literals in this flat `repeat1` because that is what
				// the rule already is, and `AGENTS.md` is explicit about the cost:
				// a flat run accepts `>>` then `>` with no `ERROR` node, so the
				// gates went green before `grammar.js` knew `>>>`. The check that
				// answers is therefore `tree-sitter parse` on
				// `test/corpus/binder.txt` and not the examples sweep.
				//
				// `for` is **not** here and does not need to be: a higher-ranked
				// bound's `for<'a>` reaches this run through `$.identifier`, since
				// `for` is a Voltaic keyword only in a loop position.
				"given",
				"where",
				// #320: in a data block a member's signature shares `name :` with
				// a field, and the field's type opens with this literal `&`, which
				// the lexer prefers to the one inside `_type_punctuation`.
				"&",
				// #143's open record, `{ name String .. }`: the `..` that stands for
				// the fields the function does not read. A literal here rather than
				// in `_type_punctuation`, because `..` is already a token of its own
				// (a rest pattern's) and the lexer prefers it to two `.`s.
				"..",
				$._type_punctuation,
				// `<Item = u64>`. A literal rather than in `_type_punctuation` since
				// #521, whose module value `MAX : usize = 1024` ends its type at
				// the `=`: the two readings must lex the line alike.
				"=",
				// #141's unit after a number type, `f64 m/s²`.
				$.unit_separator,
				$.unit_power,
			),

		// #521: a module value's type, the signature run's parts with no
		// top-level `=` (it ends the type) and no `->` (a module value is not
		// a function, and without the arrow `f : impl Iterator<Item = u8>` cannot
		// read as a value `u8 >`).
		_value_type_part: ($) =>
			choice(
				$._signature_group,
				$.type_identifier,
				$.identifier,
				$.lifetime,
				$.number,
				"mut",
				"&",
				// So `Monad m => …` lexes as the signature's `=>` and not as the
				// value's `=`: the two readings must lex alike.
				"=>",
				$._type_punctuation,
			),

		_type_punctuation: (_) =>
			token(
				choice(
					"<",
					">",
					",",
					"::",
					";",
					"&",
					"*",
					"'",
					// Plan 84's verbatim binder needs three more, and all three were
					// found by **running the input** rather than by reading this rule:
					// `tree-sitter parse` on `given <const N: usize> [u8; N]`,
					// `<Item = u64>` and `?Sized` reported an `ERROR` node at the `:`,
					// the `=` and the `?` respectively.
					//
					// Worth recording how nearly that was missed. The first check was
					// `tree-sitter parse examples/binder.vlt.md` run from inside
					// `tree-sitter-voltaic/`, where that path does not exist — the
					// command failed, a grep for `ERROR` found none, and it read as a
					// clean parse. `AGENTS.md` says to run the input; it does not say
					// the run can lie about which input it ran.
					":",
					"?",
					// `impl Future<Output = T> + Send + 'static`, which was an
					// `ERROR` at the `+` until the `async_move_block` probe wrote one.
					"+",
					// #604: a field or method in a postcondition, `where result <= xs.len`.
					".",
					// A macro in type position, `caps![Db, Clock]`.
					"!",
				),
			),

		// `name pats = body`, with an inline or indented body, an optional guard
		// ladder, and an optional `where`.
		equation: ($) =>
			seq(
				optional($.visibility),
				// Upper case admitted for `signature`'s reason: plan 59 shares a
				// literal binding as a `const` only when its name is upper case,
				// and both halves of the declaration have to spell the same name.
				// Plan 98 (#31): `Square::unit = …`, a member that takes no `self`,
				// defined the way it is called.
				optional(seq(field("owner", $.type_identifier), $._owner_separator)),
				field(
					"name",
					choice($.identifier, $.type_identifier, alias("unit", $.identifier)),
				),
				// #565: a receiver pattern is a parameter and not a `_pattern`, so a
				// statement opening `(g x)` is not read as one: its static
				// precedence chose it before the missing `=` could rule it out.
				field("parameters", repeat(choice($._pattern, $.receiver_pattern))),
				choice(
					seq(
						"=",
						field("body", $._expression),
						// A `where` **replaces** the newline: its `_indent` absorbs the
						// line break, so asking for a newline first consumed the
						// indentation it needed. `g = x` then `  where` is the shape.
						choice($._newline, $.where_clause),
					),
					// A block-bearing body ends with its own `_dedent`, so there is no
					// newline left for the equation to consume — `label age =` and its rows
					// plus its arms. Spelled as a separate branch rather than by making
					// the newline optional: an optional significant token made this rule
					// ambiguous with itself.
					seq(
						"=",
						field("body", $._block_expression),
						optional($.where_clause),
					),
					// A **labelled** block on the equation's own line (#278):
					// `f x = 'search` with the block indented under it. It opens with
					// a label, so it cannot be read as the clause's statement list the
					// way an unlabelled `block_expression` could, and it ends on its
					// own `_dedent`.
					seq(
						"=",
						field("body", alias($._labelled_block, $.block_expression)),
						optional($.where_clause),
					),
					// Row v2: `view = rsx!` with the body indented under it, which ends
					// on its own `_dedent` as a block expression does.
					seq(
						"=",
						field("body", alias($._macro_block_call, $.macro_call)),
						optional($.where_clause),
					),
					// A clause's indented body is a **statement list**, and that is
					// token-for-token a bare `block_expression`. Plan 55 leaf 7 kept
					// the two apart by keeping `block_expression` out of
					// `_block_expression` — see the note there — rather than by
					// precedence, which tree-sitter rejected twice.
					seq(
						"=",
						$._indent,
						field("body", repeat1($._statement)),
						$._dedent,
						optional($.where_clause),
					),
					// The receiver on the `=` line and the pipeline's stages indented
					// beneath it — `examples/application.vlt.md`'s multi-line `.` chain,
					// and the one layout it says parses.
					//
					// A **pre-existing** gap, found by this row's sweep and not caused
					// by it: the example arrived in plan 51, after the grammar's last
					// change, and the same file fails identically when its signatures
					// are written back as `::`. Without this branch the scanner's
					// INDENT (preferred over NEWLINE, `scanner.c` line 322) had only
					// `where_clause` to land in, so the body came out as an ERROR
					// reaching into the next line.
					seq(
						"=",
						field("body", $._expression),
						$._indent,
						repeat1($.continuation),
						// The canonical layout breaks every pipeline, so `where` now
						// routinely follows the last stage at the stages' own depth:
						// `grid = pairs`, `  |> .collect`, `  where`. That `where` is
						// inside the continuation block rather than one level in from
						// the equation, so it is a `where_clause` without the indent
						// the other branches' `where_clause` opens.
						optional(alias($._where_body, $.where_clause)),
						$._dedent,
						optional($.where_clause),
					),
					seq($._indent, $.guard_ladder, $._dedent, optional($.where_clause)),
				),
			),

		// One indented continuation line of the expression above it. A run of
		// `_expression_part`s like any other — a stage opens with `.`, which is
		// in the `operator` token — so it needs no shape beyond the line.
		continuation: ($) => seq($._expression, $._newline),

		guard_ladder: ($) => repeat1($.guard),

		// A row's body is inline, or an indented statement list as an equation's
		// is (`examples/guards.vlt.md`'s blocks; Industrial/voltaic#194). The list
		// ends on its own `_dedent`, so the next row follows with no newline.
		guard: ($) =>
			seq(
				"|",
				field("condition", choice("_", $.condition)),
				"=",
				choice(
					seq(field("body", $._expression), $._newline),
					// What `case_arm` admitted before plan 99 wave 2 deleted it
					// (#32): an inline assignment, and the three exits (#15). Each
					// carries the `_newline` that ends the row.
					field("body", $.assignment),
					field("body", $.break_statement),
					field("body", $.continue_statement),
					field("body", $.return_statement),
					seq($._indent, field("body", repeat1($._statement)), $._dedent),
				),
			),

		// Plan 61 leaf 0: an entry is a binding, a **function declaration** or a
		// statement, and the first two are what doc 03 §8.3 always specified.
		//
		// `$.signature` and `$.equation` are the module-scope productions,
		// reused — the same reuse the Rust parser makes of `Parser::function`.
		// Before them this rule was `repeat1($._statement)`, which produced no
		// `ERROR` on `even : u64 -> bool` and modelled it as an
		// `expression_statement` holding an `ascription` and two bare
		// `operator`s. A hollow reading is what plan 51 exists to catch and
		// what an ERROR-only check cannot see.
		where_clause: ($) => seq($._indent, $._where_body, $._dedent),

		_where_body: ($) =>
			seq(
				"where",
				$._indent,
				repeat1(choice($.signature, $.equation, $._statement)),
				$._dedent,
			),

		// --------------------------------------------------------- class members

		// The item reading wins a tie: `pure a = Ok a` in an `instance` body is
		// an equation, not a binding of the pattern `pure a`. The tie used to
		// fall that way by itself, and #507's lambda alternatives tipped it.
		block: ($) =>
			seq(
				$._indent,
				repeat1(choice(prec.dynamic(1, $._item), $._statement)),
				$._dedent,
			),

		// ----------------------------------------------------------- statements

		_statement: ($) =>
			choice(
				// Plan 55 leaf 5: a declaration is a block element. The set is the
				// Rust parser's `starts_a_declaration` rather than `_item` —
				// `test_declaration` and `module` are absent on purpose, because
				// `VLT0112` refuses a local `test` (rustc does not collect a nested
				// `#[test]`) and a bodiless `module` loads a file. Accepting here
				// what the compiler refuses is exactly the drift this grammar is
				// cross-checked to prevent.
				//
				// Listed inline rather than behind a hidden helper, so the
				// ambiguity against a `module` body is literally the already
				// declared `[$._item, $._statement]` conflict. A helper rule put a
				// third symbol in between, which that pair does not cover and no
				// precedence can settle — it is a reduce/reduce between two
				// containing rules, and the Rust parser answers it by which
				// function called: `items_until_dedent` or `statement_block`.
				$.import,
				$.data_declaration,
				$.type_alias,
				$.class_declaration,
				$.instance_declaration,
				$.errors_declaration,
				$.const_declaration,
				// Plan 88 leaf 3, **before** `assignment` and `expression_statement`:
				// `over (.a.b) f x` is a perfectly good call applied to three atoms, so
				// without this rule it parses with **zero `ERROR` nodes** and the wrong
				// shape. The literal `over` makes it a grammar keyword, which
				// `COLOURED_BUT_NOT_A_KEYWORD` declares — `pattern` and the three
				// fixity words are the precedent, and the compiler reads all of
				// them contextually on purpose.
				$.over_update,
				$.binding,
				$.assignment,
				$.ladder_statement,
				$.loop_statement,
				$.break_statement,
				$.continue_statement,
				$.return_statement,
				$.draw_statement,
				$.handler_statement,
				$.await_statement,
				$.expression_statement,
				$.attribute,
				$._newline,
			),

		binding: ($) =>
			seq(
				optional("mut"),
				// A **run**, so a destructuring binding can hold an `@` or an `or`.
				field("pattern", $.pattern_run),
				optional(seq(":", field("type", $.type_expression))),
				"=",
				field(
					"value",
					choice(
						seq($._expression, $.else_tail),
						seq($._expression, $._newline),
						$._block_expression,
						// The one position a bare block stands in — plan 55 leaf 7, and
						// `examples/control.vlt.md`'s `shadowed` and `first_square_over`.
						// See `_block_expression`'s note for why it is named here and
						// not there.
						$.block_expression,
						// Doc 87 §5.7's ladder, here for the same reason and reached the
						// same way: `value_or_ladder` is called from `try_binding` alone,
						// so the grammar accepts the set the parser accepts.
						$.ladder_expression,
						// Row v2: an indented macro body ends on its own `_dedent`.
						alias($._macro_block_call, $.macro_call),
					),
				),
			),

		// Doc 87 §5.6: the binding's `else` tail, which replaced `guard … is p
		// else …` when row 99 wave 2 deleted the keyword. Inline or indented —
		// `guard`'s was always indented and §5.6's example is inline, so both are
		// admitted and the new spelling covers every use of the old one.
		else_tail: ($) =>
			seq(
				"else",
				choice(
					$.break_statement,
					$.continue_statement,
					$.return_statement,
					$.statement_block,
					seq($._expression, $._newline),
				),
			),

		// Plan 54 made `:=` the assignment operator and left `=` as a binding,
		// so this rule now takes six operators rather than five. `:=` is in
		// `assignment_operator` beside the compound forms because Rust spells
		// all six with `=` and the compiler's own AST holds them in one node
		// with an optional `BinaryOp` — one rule here keeps the two parsers
		// agreeing on the shape.
		//
		// No precedence is needed against `:` or `::`: tree-sitter's lexer
		// takes the longest match, and `:=` is longer than `:` while neither
		// it nor `::` is a prefix of the other.
		// `over (.addr.city) .to_uppercase u` — plan 88 leaf 3.
		//
		// Three fields, each an operand rather than a full expression, which is
		// the compiler's own reading: `over_update` parses the function and the
		// place with `atom`, because a bare `.to_uppercase` in head position
		// would otherwise take the place as its receiver.
		over_update: ($) =>
			seq(
				"over",
				// `choice`, and the reason is this grammar's declared flatness rather
				// than an oversight: `section` is `( operator operand )` or
				// `( operand operator )`, so a **one**-segment selector `(.age)` lands
				// there, and a composed one `(.addr.zip.code)` is a flat `.`-led run
				// and lands in `parenthesized`. Both are accepted here; which of them
				// is a path is the compiler's question, and `VLT0127` is its answer.
				//
				// Demanding `section` alone was tried first and put an `ERROR` node
				// inside every composed selector — found by `tree-sitter parse` on the
				// example, which is §1.4's instruction and `AGENTS.md`'s.
				field("selector", choice($.section, $.parenthesized)),
				field("function", $._expression_part),
				field("place", $._expression_part),
				$._newline,
			),

		assignment: ($) =>
			seq(
				// **`_` is admitted as a target**, because the compiler admits one:
				// `_ := e` emits Rust's own discard assignment `_ = e;` and compiles
				// clean. It is not reached through `$._expression` — a bare `_` there
				// is a `wildcard` *pattern*, so `_ := pick 1 2` parsed as a binding
				// of a wildcard and then reported the `:=` as an `ERROR`.
				//
				// Pre-existing, and `examples/hole.vlt.md` is the first corpus file to
				// write the construct — which is how plan 85 found it. The
				// `docs/GRAMMAR.md` assignment row lists *"a name, a field, an index,
				// a deref target and Rust's destructuring assignment"* and did not
				// list this one.
				choice(
					seq(
						field("target", choice($._expression, $.wildcard)),
						field("operator", $.assignment_operator),
					),
					// #511 (doc 140 §5.1): plain `=` reassigns in 4.0, `p.x = 10`,
					// `*r = 50`. A name alone on the left is still a binding to this
					// grammar: whether `x = 1` binds or reassigns is the scope's
					// question, and `binding` wins that tie by dynamic precedence. A
					// place no pattern can be, a field or a dereference, can only be
					// an assignment. `_ = e` stays a binding of the wildcard.
					// -3, not -1: a binding whose ascription is a juxtaposed type,
					// `xs : Vec u32 = …`, carries -1 of its own.
					prec.dynamic(
						-3,
						seq(
							field("target", $._expression),
							field("operator", alias("=", $.assignment_operator)),
						),
					),
				),
				field("value", $._expression),
				$._newline,
			),

		// `??=` is listed and accepted by no rule in the compiler — doc 18 §7
		// retires it in favour of its expanded form, and the token survives
		// only so the grammar does not report an ERROR on source the lexer
		// still produces a token for.
		assignment_operator: (_) =>
			token(
				choice(
					":=",
					"+=",
					"-=",
					"*=",
					"/=",
					"%=",
					"^=",
					"&=",
					"|=",
					"<<=",
					">>=",
					"??=",
				),
			),

		// Doc 87 §5.7 at statement position: row 99 wave 2 deleted `if`, and
		// a ladder written where a statement is replaces it. The rows are the
		// equation's `guard` rows unchanged. A blank line ends a ladder in the
		// compiler; blank lines are layout here, so two ladders separated by
		// one read as one node, which only a highlighter sees.
		ladder_statement: ($) => repeat1($.guard),

		loop_statement: ($) => seq(optional($.label), "loop", $.statement_block),

		statement_block: ($) => seq($._indent, repeat1($._statement), $._dedent),

		break_statement: ($) =>
			seq("break", optional($.label), optional($._expression), $._newline),
		continue_statement: ($) => seq("continue", optional($.label), $._newline),
		return_statement: ($) => seq("return", optional($._expression), $._newline),
		draw_statement: ($) =>
			seq(
				"with",
				field("name", $.identifier),
				"=",
				field("value", $._expression),
				$._newline,
			),

		// #135: `with h` and the code it handles indented below it. The handler
		// is any expression; a `with` whose next tokens are a name and `=` is the
		// callback bind above.
		// #526 (doc 141 §7.3): `with h` is culled and `do h` is its 4.0
		// spelling, `do Console` or `do Prefixed prefix: "!! "` with the body
		// indented under it. `do` with no handler is still `bind_block`; the
		// token after the word decides.
		handler_statement: ($) =>
			seq(
				choice("with", $.reserved_word),
				field("handler", $._expression),
				field("body", $.statement_block),
			),

		// `<-` is `await` and nothing else — doc 30.
		await_statement: ($) =>
			seq(
				optional(field("pattern", $._pattern)),
				"<-",
				field("value", $._expression),
				$._newline,
			),

		expression_statement: ($) =>
			choice(
				seq($._expression, $._newline),
				$._block_expression,
				// Row v2: an indented macro body ends on its own `_dedent`, as a block
				// does, so as the last statement of a block it takes no `_newline`.
				alias($._macro_block_call, $.macro_call),
			),

		// A condition is one or more operands joined by `&&`, where an operand
		// may be a pattern test — `Some v = o`. Kept as a rule rather than folded
		// into the flat expression because `locals.scm` wants the bindings a
		// pattern test introduces.
		// #506: a ladder condition splits on `and` where it splits on `&&`.
		condition: ($) =>
			sep1(choice($.pattern_test, $._expression), choice("&&", "and")),

		// Plan 60: **scrutinee first**, joined by `is`. The pattern is still a
		// run — `Some v` and `Poll::Ready v` are two patterns juxtaposed — and
		// it now sits after the keyword, where `is` is what ends the
		// scrutinee's expression.
		//
		// `is` makes this cheaper than the `=` form was, not dearer: a keyword
		// cannot be mistaken for the `=` of a binding or of a record literal
		// field, so the comment this replaces — about a static resolution
		// discarding the reading the parser needs — no longer has a case to
		// describe.
		pattern_test: ($) =>
			seq(
				field("source", $._expression),
				"is",
				field("pattern", $.pattern_run),
			),

		// #595: the tail of a pattern test used as a value, `head is Some _`.
		// The scrutinee is the run before it, as an `as` cast's operand is.
		is_test: ($) =>
			prec.dynamic(
				-1,
				seq(
					"is",
					field("pattern", alias($._greedy_pattern_run, $.pattern_run)),
				),
			),

		// `pattern_run` is left-associative, so in a flat run it would stop
		// after one pattern and leave `3` of `Some 3` to the expression. After
		// `is` the run takes every pattern it can, as the compiler does.
		_greedy_pattern_run: ($) =>
			prec.right(
				seq(
					choice($._pattern, "or", "@", "..="),
					repeat(choice($._pattern, "or", "|", "@", "..=")),
				),
			),

		// ------------------------------------------------------------- patterns

		_pattern: ($) =>
			choice(
				$.wildcard,
				$.identifier,
				$._freed_word,
				// `Poll::Ready v` — a constructor reached through a module is a path,
				// and `examples/async.vlt.md` writes one in a condition.
				$.path,
				$.type_identifier,
				$.number,
				$.string,
				$.char,
				$.rest_pattern,
				$.slice_pattern,
				$.binary_pattern,
				$.record_pattern,
				$.parenthesized_pattern,
				$.ref_pattern,
				$.refined_parameter,
			),

		// A refined parameter in an equation head (#36): `(xs where xs.len > 0)`,
		// or with the subject implied (#554, #321 row 11c), `(xs where len > 0)`.
		// The two spellings differ only inside the predicate, which is an
		// expression either way, so one rule covers both. It had no rule until
		// #554: `tests/refine/` is not swept, so nothing reported the `ERROR`.
		refined_parameter: ($) =>
			prec(
				3,
				seq(
					"(",
					field("name", $.identifier),
					"where",
					field("predicate", $._expression),
					")",
				),
			),

		ref_pattern: ($) =>
			prec(3, seq("ref", optional("mut"), field("name", $.identifier))),

		wildcard: (_) => "_",
		rest_pattern: (_) => "..",

		// The elements are **runs**: `[_head, rest @ ..]` has an `@` in one of
		// them, which a single pattern cannot hold.
		slice_pattern: ($) => seq("[", optional(sep1($.pattern_run, ",")), "]"),

		// #145: Erlang's bit syntax over a byte slice, `<<version:4, ihl:4, rest @
		// ..>>`. A field is a name, `_` or an integer, a `:` and its width in bits;
		// the tail is `..` or `rest @ ..`. `<<` and `>>` are the shift operators
		// everywhere else, but a pattern never holds a shift.
		binary_pattern: ($) =>
			seq("<<", sep1(choice($.bit_field, $.binary_tail), ","), ">>"),

		bit_field: ($) =>
			seq(
				field("value", choice($.identifier, $.wildcard, $.number)),
				":",
				field("width", $.number),
				optional($.byte_order),
			),

		// #467: `length:16/le` is a little-endian field. Big-endian is the
		// default, and `/be` says so.
		byte_order: (_) => seq("/", choice("le", "be")),

		binary_tail: ($) =>
			seq(optional(seq(field("name", $.identifier), "@")), $.rest_pattern),

		record_pattern: ($) =>
			prec(
				1,
				seq(
					field("path", $.type_identifier),
					"{",
					// One field per line is the canonical layout in a binding (#120), so
					// the last field may take a trailing comma, as in a record literal.
					// The rest marker `..` is last when present and takes no comma, like
					// a literal's `...base`.
					// Written as a run of `field,` and an optional comma-free last entry
					// rather than `sep1` plus an optional trailing comma: that spelling
					// lost `Point { x, y = b, } = p` to the record-literal reading.
					repeat(seq($.record_pattern_field, ",")),
					optional(choice($.record_pattern_field, $.rest_pattern)),
					"}",
				),
			),

		record_pattern_field: ($) =>
			seq(
				field("name", $.identifier),
				optional(seq("=", field("pattern", $._pattern))),
			),

		// Every parenthesised pattern: a group, a tuple, an `or` alternation, an
		// `@` binding, a range. **One** rule, because the text does not tell a
		// one-element tuple from a group — plan 33 §10.3 settled that by the
		// **comma**, which is a distinction the AST needs and a highlighter does
		// not. Two rules made `(p)` ambiguous, and tree-sitter said so.
		parenthesized_pattern: ($) =>
			seq("(", optional(sep1($.pattern_run, ",")), optional(","), ")"),

		// Plan 98 (#31): a receiver pattern whose type a parenthesised run cannot
		// hold, `(r Reader<'a>)` or `(s impl Display)`. `(s Square)` is still a
		// parenthesised run of two patterns, which is all a highlighter needs.
		receiver_pattern: ($) =>
			prec(
				2,
				seq(
					"(",
					field("binder", $.identifier),
					field(
						"type",
						choice(
							seq(
								choice($.type_identifier, $.identifier),
								optional($._angle_group),
							),
							seq("impl", $.type_identifier),
						),
					),
					")",
				),
			),

		// A run of patterns and the operators that join them: what sits in a
		// constructor's argument list, a `case` arm's head, and each slot of the
		// rule above.
		// `prec.left` because a `repeat1` is ambiguous with itself: two adjacent
		// runs and one longer run are the same text. Left means the longest match
		// wins, which is the reading a reader has — `Some (Some v)` is one
		// pattern and not two sitting beside each other.
		pattern_run: ($) =>
			prec.left(
				seq(
					choice($._pattern, "or", "@", "..="),
					repeat(choice($._pattern, "or", "|", "@", "..=")),
				),
			),

		// ---------------------------------------------------------- expressions

		// §1.2's flat rule: a run of operands and operators. Not a precedence
		// cascade, and not a mistake — see the file header.
		_expression: ($) =>
			prec.left(repeat1(choice($._expression_part, $.argument_label))),

		// #148: `transfer from: a to: b`. A label is a name glued to its `:`
		// (`token.immediate`), so the spaced `e : T` stays an `ascription`. A
		// path's or a turbofish's `::` is the longer token where the label's
		// `:` would start, so it wins the match. A map comprehension's key is
		// read by `_unlabelled_expression` below.
		argument_label: ($) =>
			seq(field("name", $.identifier), token.immediate(":")),

		// Inside `{ … }` a glued `k:` is a map key, never a label, which is
		// the compiler's rule too: `{p.name: p.age | p in people}`.
		_unlabelled_expression: ($) => prec.left(repeat1($._expression_part)),

		_expression_part: ($) =>
			choice(
				$.lambda,
				$.comprehension,
				$.section,
				$.parenthesized,
				$.list,
				$.binary_construction,
				$.record_literal,
				$.bang_call,
				$.macro_call,
				$.rust_hatch,
				$.path,
				$.identifier,
				$._freed_word,
				$.type_identifier,
				$.self_expression,
				$.typed_hole,
				$.quantity,
				$.number,
				$.string,
				$.raw_string,
				$.char,
				$.boolean,
				$.lifetime,
				$.ascription,
				// Plan 90, **before** `$.operator`. Without it `a <+> b` lexes as
				// `<`, `+`, `>` — three `operator` nodes, no `ERROR`, and the
				// highlighter colours three operators where the author wrote one.
				// That is `AGENTS.md`'s flat-`repeat1` trap exactly, and it was
				// found by running the input rather than by reading the rule.
				$.user_operator,
				$.operator,
				// #466: `<<` and `>>` are their own tokens, shared with
				// `binary_construction`, so the parser rather than the lexer decides
				// between a shift and a construction: inside `operator`, the literal
				// in `binary_construction` would win the lex and a shift would never
				// parse.
				alias("<<", $.operator),
				alias(">>", $.operator),
				// #565: `..`, `..=` and `@` are also literal tokens of `pattern_run`,
				// and the lexer prefers a literal to the `operator` token. Where a
				// statement opens with `(`, a pattern and an expression are both
				// live, so the literal is what gets lexed, and an expression that
				// could not take it lost `(2..n).len ()` to the pattern reading.
				alias("..", $.operator),
				// #509: `.` is a literal token of `bang_call`, so the same applies.
				alias(".", $.operator),
				// Plan 85's hole, `f _ 1`. It lexed as an `identifier` until #507
				// made `_` a lambda parameter, `(_ -> 0)`: where that is live the
				// literal `_` is what gets lexed, so the run takes it too.
				$.wildcard,
				alias("..=", $.operator),
				alias("@", $.operator),
				// Keywords, not part of the `operator` token: inside
				// `token(choice(…))` they form one anonymous token, which competed
				// with the literal `"as"` in the `import` rule and broke
				// `import … as Sorted`. A keyword belongs where tree-sitter's
				// extraction can see it as one.
				"as",
				// #595: `e is P` as a value. The test is a `bool` wherever one may
				// stand, so its `is P` tail is one more part of the flat run. A
				// ladder condition still reads `pattern_test`, which is where a
				// pattern binds, and wins the tie by dynamic precedence.
				$.is_test,
				// #506 (doc 139 §3.1): the 4.0 boolean words, at the symbols' rungs.
				// Keywords so every highlighter colours them; contextual in the
				// compiler until refusal, and here too, because a word tree-sitter
				// cannot take in a state is lexed as the identifier it also is.
				"and",
				"or",
				"not",
			),

		// A value that **is** a block: it ends with its own `_dedent` and so
		// terminates the statement holding it. Kept out of `_expression_part`
		// for that reason — a block in the middle of an operand run would have
		// no way to end, and it is not a shape the corpus has. `case … of` was
		// the first member until plan 99 wave 2 deleted it (#32): rows on one
		// scrutinee are its `match`, and `ladder_statement` reads them.
		// `block_expression` is deliberately **not** here — plan 55 leaf 7.
		// Every other member opens with a keyword, so the position it stands in
		// is unambiguous; a bare block opens with an `_indent`, and this rule is
		// reached from `equation`'s body, where an `_indent` already means the
		// clause's own statement list. Including it gave GLR two readings of
		// every indented equation body, and neither precedence nor
		// associativity resolved it (tree-sitter named the pair both times).
		//
		// The Rust parser has the same split without stating it: `clause` reads
		// a statement list itself, and `prefix` — where `block_expr` lives — is
		// reached only where a **value** is wanted. `binding` is that position
		// here.
		_block_expression: ($) =>
			choice(
				$.async_block,
				$.unsafe_block,
				$.bind_block,
				alias($._rust_block_hatch, $.rust_hatch),
			),

		// Doc 87 §5.7: §2.2's ladder, admissible wherever a value is. The shape is
		// the equation's own — `_indent`, the ladder, `_dedent` — minus the
		// `where_clause`, which a guard list cannot carry in either position (doc
		// 97 §10.24).
		//
		// Named in `binding` and kept **out** of `_block_expression`, for
		// `block_expression`'s reason and not a new one: `_block_expression` is
		// reached from `equation` too, where an `_indent`-initial rule is ambiguous
		// with the statement-list branch. Tried the other way first and it broke
		// `first_square_over` in `examples/control.vlt.md` — the very example the note
		// on that branch cites.
		ladder_expression: ($) =>
			prec.dynamic(1, seq($._indent, $.guard_ladder, $._dedent)),

		// Plan 55 leaf 7: an indented block **is** an expression, and `'name`
		// labels one. `do` and `do 'label` spelled this until the leaf retired
		// the keyword and reserved the word (`VLT0114`), so what left this rule
		// is one literal.
		//
		// Reached from `binding` only, for the reason `_block_expression`
		// records.
		block_expression: ($) => seq(optional($.label), $.statement_block),

		// `block_expression`'s labelled form alone, for `equation` (#278).
		_labelled_block: ($) => seq($.label, $.statement_block),

		// `do` — reserved, and produced only through this rule, which
		// `bind_block` opens with. Named here because `reserved` needs a token
		// to point at; see the note beside it.
		reserved_word: (_) => "do",
		// `async move` owns its captures; doc 03 §14.3, amended 2026-11-20.
		async_block: ($) => seq("async", optional("move"), $.statement_block),
		// Plan 45 leaf 2. The fourth construct of this shape.
		unsafe_block: ($) => seq("unsafe", $.statement_block),
		// Plan 86's named bind — the fifth construct of this shape, and the only
		// one whose modifier carries more than a word.
		//
		// It opens with `$.reserved_word` rather than a bare `"do"`, and that is
		// forced rather than stylistic: `do` is a **globally reserved** word in
		// this grammar (see the `reserved` block near the top), so no other rule
		// may produce the literal. Reusing the node the reservation points at is
		// what lets the word be a construct again without taking the reservation
		// away from every other position — which is exactly the split the
		// compiler makes, where `bind_block` reads `do .name` and raises
		// `VLT0114` for every other `do`.
		//
		// Plan 105 adds the **plain** `do`, whose bind is the instance's rather
		// than a method the author names — so the `.name` is optional, and a
		// `do` is a construct only when a statement block follows it. `do = 2`
		// is still an `ERROR`, which `test/corpus/block_expressions.txt` asserts.
		bind_block: ($) =>
			seq(
				$.reserved_word,
				optional(seq(".", field("method", $.identifier))),
				$.statement_block,
			),

		// Plan 87's pattern synonym.
		//
		// `"pattern"` is a **literal here and not a reserved word**, which is the
		// compiler's own split: reserving it was tried and reverted because
		// `pattern` is a field name in four of `voltaic-ast`'s declarations. The
		// upper-case name is what disambiguates — `pattern Origin = …` is this
		// rule, and `pattern = Some 1` or `pattern : Vec<Pattern>` is an ordinary
		// binding or signature, both of which this compiler's own source
		// contains.
		//
		// A literal makes `pattern` a *grammar keyword*, so
		// `every_grammar_keyword_is_coloured` demands it of all three
		// highlighters — and because it is not a `Keyword`,
		// `every_coloured_keyword_is_still_in_the_grammar` then wants it in
		// `COLOURED_BUT_NOT_A_KEYWORD`. That is exactly where `from` sits, for
		// exactly this reason, and it carries the same disclosed cost: a field
		// named `pattern` is coloured as syntax.
		pattern_synonym: ($) =>
			seq(
				"pattern",
				field("name", $.type_identifier),
				field("parameters", repeat($.identifier)),
				"=",
				field("body", $._pattern),
				$._newline,
			),

		// Plan 64's macro invocation: `name! \-> e`, one arrow per argument.
		//
		// `token.immediate("!")` is the **adjacency** rule — it matches only
		// with no whitespace before it, which is what tells `foo!` from
		// `! foo`. §6 discloses that this is the rule plan 52 struck from
		// `::`, and that a small token budget is why it comes back.
		//
		// `prec.right` so the arrows are taken by the macro rather than
		// leaving `\-> e` to be read as a lambda standing beside it: a
		// `lambda` is an `_expression_part` too, and the juxtaposition run in
		// `_expression` would otherwise have two readings of every argument.
		macro_call: ($) =>
			prec.right(
				1,
				seq(
					field("name", choice($.identifier, $.path, $.type_identifier)),
					token.immediate("!"),
					choice(
						field("body", $.macro_body),
						repeat(
							seq(
								"\\",
								"->",
								// A block is named here for the reason `binding` names it:
								// `$._expression` excludes it, because a bare block opens with
								// an `_indent` and including it in the juxtaposition run gives
								// GLR two readings of every indented body. A position that can
								// take one says so.
								field("argument", choice($._expression, $.block_expression)),
							),
						),
					),
				),
			),

		// #509 (doc 139 §6.1): `x.f!` is the method call with no arguments, and
		// never a macro, because Rust has no method macros — the token before the
		// name decides, type-free. So unlike a bare `name!` it takes no verbatim
		// body: an indented block after `do h.with!` is the `do`'s body, and a
		// glued `[` after it is an index, `counts.borrow_mut![at]`. The `.` is
		// the `operator` token's, read here as a literal for the same reason
		// `..` is (#565): where both are live the literal is what gets lexed.
		bang_call: ($) =>
			prec.dynamic(
				1,
				seq(
					alias(".", $.operator),
					field("name", $.identifier),
					token.immediate("!"),
				),
			),

		// Row v2's verbatim body: `name! { … }`, `name! ( … )`, `name! [ … ]`, or
		// an indented block under a bare `name!`. The compiler lexes it as one
		// Rust token tree and copies it through, so nothing inside is Voltaic;
		// here it is a balanced tree of opaque leaves, which is what an editor
		// needs to fold it and to keep a `}` in a string from closing it. The
		// indented form opens on `_indent` and not `_newline`: the scanner emits
		// an `_indent` directly where one is valid, as after `async`, so a bare
		// `unreachable!` before a dedent still takes its `_newline` and ends.
		macro_body: ($) =>
			choice(
				seq("{", repeat($._token_tree), "}"),
				seq("(", repeat($._token_tree), ")"),
				seq("[", repeat($._token_tree), "]"),
				$._indented_macro_body,
			),

		_indented_macro_body: ($) =>
			seq($._indent, repeat1(choice($._token_tree, $._newline)), $._dedent),

		_macro_block_call: ($) =>
			seq(
				field("name", choice($.identifier, $.path, $.type_identifier)),
				token.immediate("!"),
				field("body", alias($._indented_macro_body, $.macro_body)),
			),

		_token_tree: ($) =>
			choice(
				seq("{", repeat($._token_tree), "}"),
				seq("(", repeat($._token_tree), ")"),
				seq("[", repeat($._token_tree), "]"),
				$.string,
				$.rust_comment,
				$.rust_char,
				$.rust_token,
				$._token_tree_break,
			),

		rust_comment: (_) =>
			token(
				prec(
					2,
					choice(
						seq("//", /[^\n]*/),
						seq("/*", /[^*]*\*+([^/*][^*]*\*+)*/, "/"),
					),
				),
			),

		rust_char: (_) => token(prec(1, /'([^'\\\n]|\\[^'\n]+)'/)),

		rust_token: (_) => token(prec(-1, /[^\s(){}\[\]"]+/)),

		lambda: ($) =>
			prec.left(
				choice(
					$._backslash_lambda,
					// #507 (doc 139 §4.1): the 4.0 lambda has no backslash. Its
					// parameters are names, `_`, `()` and bracketed patterns, and a
					// typed parameter is bracketed, `(c : char) -> …`: an unbracketed
					// one is a real conflict with an ascription (§1.3). Where it may
					// stand, the start of a slot, is the compiler's rule (`VLT0171`);
					// here every reading is carried to the `->`, which settles it.
					//
					// `prec.dynamic(-1)`: in a 3.x `instance` block a member's
					// signature, `size : Self -> u32`, also reads as an ascription
					// followed by a nullary lambda, and the signature is meant.
					// A nullary one costs one more, so `(() -> 1)` is a lambda over
					// the unit pattern and not a unit value beside `-> 1` (row 5).
					prec.dynamic(
						-2,
						seq(
							optional("move"),
							"->",
							field(
								"body",
								choice($._expression, $._block_expression, $.block_expression),
							),
						),
					),
					prec.dynamic(
						-1,
						seq(
							optional("move"),
							field(
								"parameters",
								repeat1(
									choice(
										$.identifier,
										$.wildcard,
										$.parenthesized_pattern,
										seq("(", $.typed_parameter, ")"),
									),
								),
							),
							"->",
							field(
								"body",
								choice($._expression, $._block_expression, $.block_expression),
							),
						),
					),
				),
			),

		_backslash_lambda: ($) =>
			prec.left(
				seq(
					// `move` precedes the backslash, as `lambda` in the
					// parser reads it: `move \-> e`.
					optional("move"),
					"\\",
					// `repeat` rather than `repeat1`: the **nullary** lambda is
					// reachable in the surface and was an `ERROR` node here,
					// invisibly, because it appeared in no corpus file. Plan 59
					// §11.10 gave it a job — a factory is a nullary lambda over
					// the binding's name — and `examples/bindings.vlt.md` is the
					// first file to write one.
					field(
						"parameters",
						repeat(
							choice(
								$.identifier,
								$.parenthesized_pattern,
								"mut",
								$.typed_parameter,
							),
						),
					),
					"->",
					// A block modifier is a lambda body too: `move \-> async move`
					// with the block indented beneath, the shape `use_resource` and
					// `from_async` take. `_expression` cannot reach one, nor a
					// bare indented block — `move \->` with a clone above the
					// `async move`, which is the Dioxus idiom.
					field(
						"body",
						choice($._expression, $._block_expression, $.block_expression),
					),
				),
			),

		// `\x : u32 y : u32 -> x + y`: a lambda parameter with its type. The
		// type is one `type_expression`, which is what ends it before the next
		// parameter, the same rule a constructor's juxtaposed arguments use.
		// Issue #123.
		typed_parameter: ($) =>
			seq(
				field("name", choice($.identifier, $.parenthesized_pattern)),
				":",
				field("type", $.type_expression),
			),

		comprehension: ($) =>
			choice(
				seq(
					"[",
					field("element", $._expression),
					"|",
					sep1(choice($.generator, $._expression), ","),
					"]",
				),
				seq(
					"{",
					field("element", $._unlabelled_expression),
					optional(seq(":", field("value", $._unlabelled_expression))),
					"|",
					sep1(choice($.generator, $._expression), ","),
					"}",
				),
			),

		generator: ($) =>
			// #648: a binder may be a parenthesised pattern. `(k, v) in xs` is
			// also a well-formed expression run, so the generator reading is
			// preferred dynamically; a static precedence cannot decide it.
			prec.dynamic(
				1,
				seq(
					field("binder", choice($.identifier, $.parenthesized_pattern)),
					"in",
					field("source", $._expression),
				),
			),

		// `(> 0)`, `(0 <)`, `(.name)`. A real rule because `highlights.scm`
		// wants the operator coloured as one, and because the parentheses are
		// part of the form rather than grouping around it.
		//
		// **Two arms left with plan 57 and neither was replaced**, because the
		// right-section arm already covers what they spelled: `.` is
		// in the `operator` token and an identifier is an
		// `_expression_part`, so `(.age)` matches `seq($.operator,
		// $._expression_part)` without a rule of its own.
		//
		// Keeping the explicit `seq(".", $.identifier)` is what **broke** the
		// grammar on the row's own corpus: an anonymous string token beats
		// `operator`'s `token(choice(…))` at the same position, so every
		// `(.len xs)` committed to a section and then found no `)` — fourteen
		// examples with an `ERROR` node. One token for `.` is what lets GLR pick
		// the reading that closes.
		//
		// A bare `.name` outside parentheses needs nothing here either: §1.2's
		// flat expression rule is a run of parts, and `.` is a part. The
		// method-versus-field distinction is **positional** — prefix calls,
		// postfix selects — and a flat rule cannot see position, so both colour
		// the same. A rule that tried gave `m.0` a MISSING identifier, because
		// a tuple index is a `.` and a number.
		section: ($) =>
			seq(
				"(",
				choice(
					seq($.operator, $._expression_part),
					seq($._expression_part, $.operator),
					// `.` is lexed as `bang_call`'s literal where that is live (#509),
					// so the field section `(.age)` names it too.
					seq(alias(".", $.operator), $._expression_part),
				),
				")",
			),

		// A comma list, so `(a, b)` and `x.m (a, b)` both land here. The comma
		// used to ride in the `operator` token, which is how removing the
		// separators from that list took two more files down with it.
		// `: T` — doc 18 §6's ascription, and a **real rule** rather than a `:`
		// operator followed by whatever comes next. The type is a type:
		// `: Result<i32, core::num::ParseIntError>` has commas inside angle
		// brackets, and the flat expression run has no comma in it since the
		// separators left the `operator` token.
		ascription: ($) => seq(":", $.type_expression),

		parenthesized: ($) =>
			seq(
				"(",
				optional(sep1(seq($._expression, optional($.else_clause)), ",")),
				optional(","),
				")",
			),
		// Wave 7 (#289): `else` inside parentheses is the infix discharge, with
		// an optional binder for the handler form `e else x -> body`.
		else_clause: ($) =>
			seq(
				"else",
				// `prec.dynamic` since #507: `e -> 2` is also a bare lambda, and a
				// handler's binder is the reading doc 139 §4.1 row 12 keeps.
				optional(prec.dynamic(1, seq(field("binder", $.identifier), "->"))),
				$._expression,
			),
		// #466: `<<version:4, ihl:4, rest>>` builds bytes, the inverse of
		// `binary_pattern`. A field's value is an operand: a name, a number, a
		// path or a bracketed expression, since an unbracketed operator inside
		// would run into the closing `>>`. The last element may go without a
		// width, and it is the tail whose bytes are appended.
		binary_construction: ($) =>
			seq(
				"<<",
				sep1($.bit_value, ","),
				optional(seq(",", field("tail", $._bit_operand))),
				">>",
			),

		bit_value: ($) =>
			seq(
				field("value", $._bit_operand),
				":",
				field("width", $.number),
				optional($.byte_order),
			),

		_bit_operand: ($) =>
			choice(
				$.identifier,
				$.number,
				$.path,
				$.parenthesized,
				$.self_expression,
				$.bit_call,
			),

		// #792: `payload.len!:24`, which `voltaic fmt` writes without the
		// brackets, since a `!` call ends where the `:` starts. A run of field
		// reads after the operand, ending in one or more `!` calls.
		bit_call: ($) =>
			seq(
				choice($.identifier, $.parenthesized, $.self_expression),
				repeat(seq(alias(".", $.operator), $.identifier)),
				repeat1($.bang_call),
			),

		list: ($) =>
			seq(
				"[",
				optional(sep1($._expression, ",")),
				optional(seq(";", $._expression)),
				"]",
			),

		record_literal: ($) =>
			prec(
				1,
				seq(
					// A plain variable too: `r = p { x = 99 }` is the functional-update
					// form over a binding, which `examples/record.vlt.md` writes.
					field("path", choice($.type_identifier, $.path, $.identifier)),
					"{",
					// Doc 03 §9.1's spread entry, `...base`, is last when present.
					optional(
						choice(
							seq(
								sep1($.record_literal_field, ","),
								optional(choice(seq(",", $.record_spread), ",")),
							),
							$.record_spread,
						),
					),
					"}",
				),
			),

		record_spread: ($) => seq("...", field("base", $._expression)),

		record_literal_field: ($) =>
			seq(
				field("name", $.identifier),
				optional(seq("=", field("value", $._expression))),
			),

		// A type, in the positions where a type is the only thing possible — a
		// record field, an alias, a `const`'s annotation, a constructor's
		// arguments.
		//
		// Unlike `signature_type`, this one has structure, and the difference is
		// the position rather than inconsistency. A signature is a type-level
		// language with arrows, constraints and markers, and §1.2's answer there
		// is that a query wants the tokens. Here a type is **one** type, and
		// `repeat1($.type_expression)` is how a constructor's juxtaposed
		// arguments are spelled — so the rule has to know where one ends.
		type_expression: ($) =>
			choice(
				$.lifetime,
				seq(
					choice($.type_identifier, $.path),
					"<",
					sep1($.type_expression, ","),
					">",
				),
				prec.dynamic(
					-1,
					seq(
						choice($.type_identifier, $.path),
						repeat1(
							choice(
								$.type_identifier,
								$.path,
								$.identifier,
								$.lifetime,
								seq("(", sep1($.type_expression, ","), ")"),
								$.arrow_type,
							),
						),
					),
				),
				$.type_identifier,
				$.path,
				$.identifier,
				// #141: a number type with its unit, `f64 m/s²`. Below the bare
				// name, so a typed lambda parameter `\x : u32 y` still ends at `u32`.
				prec.dynamic(-1, seq($.identifier, $.unit_expression)),
				// `&'static str`, `&mut String`: the lifetime and the `mut` are both
				// optional and both precede the type.
				seq("&", optional($.lifetime), optional("mut"), $.type_expression),
				seq("*", $.type_expression),
				// A function pointer, `fn(u8, u8) -> u8`: Rust's own spelling,
				// written through unchanged. Issue #20 item 1.
				prec.right(
					seq(
						"fn",
						"(",
						optional(sep1($.type_expression, ",")),
						")",
						optional(seq("->", $.type_expression)),
					),
				),
				// A tuple type, and `()` — the unit type, and the commonest return
				// type in the corpus.
				seq("(", optional(sep1($.type_expression, ",")), ")"),
				// A tuple field's own marker, `Qid (pub u64)`: the parentheses
				// hold one visibility and one type.
				seq("(", $.visibility, $.type_expression, ")"),
				// An array or a slice: `[u8; 4]`, `[i32]`.
				seq(
					"[",
					$.type_expression,
					optional(seq(";", choice($.number, $.identifier, $.type_identifier))),
					"]",
				),
				$.arrow_type,
				// #525: `fn (u8 -> u8)` asks for the pointer where a parenthesised
				// arrow would be `impl Fn`; in an ascription it is the same pointer.
				seq("fn", $.arrow_type),
			),

		// #525 (doc 141 §6.1): a parenthesised arrow is a function type,
		// `(i32 -> i32)`, `Fold (i32 -> i32 -> i32)`, in a field, a variant, an
		// ascription or as another type's argument. Which Rust it lowers to, and
		// where it is refused (`VLT0136`), is the compiler's question; a signature
		// reads its arrows in its own flat run.
		arrow_type: ($) =>
			seq("(", $.type_expression, repeat1(seq("->", $.type_expression)), ")"),

		// --------------------------------------------------------------- tokens

		operator: (_) =>
			token(
				choice(
					"+",
					"-",
					"*",
					"/",
					"%",
					"==",
					"!=",
					"<=",
					">=",
					"<",
					">",
					"&&",
					"||",
					"!",
					"&",
					"|",
					"^",
					// Plan 66's composition, above the shifts so a three-character
					// token is never read as its two-character prefix. tree-sitter
					// lexes the longest valid token rather than the first listed, so
					// the position is documentation here and load-bearing in
					// `OPERATOR_TABLE`.
					">>>",
					"<<<",
					"~",
					"..",
					"..=",
					"...",
					"??",
					"$",
					"?",
					// `?.` left with optional chaining — plan 57 leaf 4. `?` and `.`
					// are two tokens now, and the glued spelling is `VLT0117`.
					"@",
					"@@",
					// #146's broadcasts, each one token as the lexer has them, so
					// `xs .* ys` is one operator between two operands rather than a
					// `.` and a `*`.
					".+",
					".-",
					".*",
					"./",
					".",
					"::",
					// `=`, `->`, `=>`, `,`, `;` and `:` are **separators**, not
					// operators, and a flat expression rule that accepted them ate the
					// construct around it: a guard's `| n % 2 == 0 = Some (n / 2)` had
					// its `=` taken by the condition, leaving the guard no body. Each
					// belongs to a rule that names it.
				),
			),

		// #524–#527: the words that left the keyword list are names again. Each
		// still opens its 3.x construct where that construct can stand, which is
		// what the compiler's `contextual_keywords` reads. Read as a name at the
		// lowest precedence, so where the construct also parses (`fn (x) -> …`)
		// the construct wins, as it does in the compiler.
		_freed_word: ($) =>
			prec(
				-1,
				alias(
					choice(
						"union",
						"static",
						"extern",
						"unsafe",
						"fn",
						"impl",
						"continue",
						"return",
						"with",
						"newtype",
						"errors",
						"deriving",
						"instance",
					),
					$.identifier,
				),
			),

		// `r#type` is plan 45 leaf 4's raw identifier: a Rust keyword used as a
		// name. The `r#` alternative comes first so it is preferred over
		// reading the `r` as an ordinary identifier's first character.
		identifier: (_) => /r#[a-z_][A-Za-z0-9_]*|[a-z_][A-Za-z0-9_]*/,
		type_identifier: (_) => /[A-Z][A-Za-z0-9_]*/,
		// #512 (doc 141 §1.1): a 4.0 path is dotted, `Shape.Circle`,
		// `std.fmt.Formatter`, `u8.MAX`. A dotted run is a path to this grammar
		// only when its last segment is capitalised: `x.len` is a member access
		// and stays an identifier, an operator and an identifier, and no
		// grammar without the resolver can tell `std.cmp.max` from a field
		// chain. A constructor in a pattern and a type in a signature, the
		// two places a flat run cannot read a `.`, always end capitalised.
		path: (_) =>
			token(
				choice(
					/[A-Za-z_][A-Za-z0-9_]*(::[A-Za-z_][A-Za-z0-9_]*)+/,
					/([A-Za-z_][A-Za-z0-9_]*\.)+[A-Z][A-Za-z0-9_]*/,
				),
			),
		// A class block's head, which since #523 may stand at the left margin.
		// Narrower than `path`, ending capitalised in both spellings: there an
		// equation's `Counter::start` is also live, and the full `path` token,
		// as the longest match, took it whole and left the owner unread.
		_class_path: (_) =>
			token(/([A-Za-z_][A-Za-z0-9_]*(::|\.))+[A-Z][A-Za-z0-9_]*/),
		_path_text: (_) =>
			token(/[A-Za-z_][A-Za-z0-9_]*((::|\.)[A-Za-z_][A-Za-z0-9_]*)*/),

		// `Self` only: `self` stopped being a keyword at #320 and is an
		// identifier here, which the compiler refuses as `VLT0118`.
		self_expression: (_) => token("Self"),
		typed_hole: (_) => token(prec(1, /\?[a-z_][A-Za-z0-9_]*/)),
		label: (_) => token(/'[a-z_][A-Za-z0-9_]*/),
		lifetime: (_) => token(/'[a-z_][A-Za-z0-9_]*/),

		number: (_) =>
			token(/[0-9][0-9_]*(\.[0-9][0-9_]*)?([eE][-+]?[0-9]+)?[a-zA-Z0-9_]*/),
		boolean: (_) => token(choice("true", "false")),

		// **One regex each**, not a `token(seq(regex, regex, string))`: as a
		// sequence the raw form did not match at all and `r#"he said "yes""#`
		// lexed as the identifier `r`. A literal is the place where one regex
		// is both shorter and easier to check.
		//
		// A block string is tried first, or its opening quotes read as an empty
		// string followed by one more.
		//
		// Industrial/voltaic#315: `{x}` and `{x | spec}` are holes, `{{` and `}}` are
		// literal braces and a lone `}` is literal. A hole may hold a string of its
		// own, so the single-line form reads `{` to its `}` with quoted runs and one level of
		// braces (a record literal) inside.
		string: (_) =>
			token(
				choice(
					/"""([^"]|"[^"]|""[^"])*"""/,
					/"([^"\\\n{}]|\\[^\n]|\{\{|\}\}|\}|\{([^{}"\n]|"([^"\\\n]|\\[^\n])*"|\{([^{}"\n]|"([^"\\\n]|\\[^\n])*")*\})*\})*"/,
				),
			),

		// `r"…"`, `r#"…"#`, and the `b` and `c` prefixes doc 03 §11.2 lists.
		raw_string: (_) =>
			token(
				choice(
					// `([^"]|"[^#])*"#` cannot match `r#"he said "yes""#`: the body's
					// last quote can only be taken by `"[^#]`, which then steals the
					// terminator's own. A greedy **run** of quotes ending the body
					// leaves one behind for it.
					/[bc]?r#"([^"]|"+[^#"])*"*"#/,
					/[bc]?r"[^"]*"/,
					/[bc]"([^"\\\n]|\\[^\n])*"/,
				),
			),

		char: (_) => token(seq(/[b]?'/, choice(/[^'\\]/, seq("\\", /./)), "'")),

		// Doc 18 §5.1's markers. `-- |` and `-- !` are doc comments and `{- -}` is
		// a fence; all four are one node, because a highlight query wants one
		// colour and the emitter is what cares about the difference.
		//
		// The fence is **external**, because it nests: `{- a {- b -} c -}` is one
		// comment and a regex cannot count. Getting it wrong miscolours everything
		// after a nested comment, which is the most visible kind of highlighting
		// bug there is — and `examples/lexical.vlt` has one.
		comment: ($) => choice($._line_comment, $._fenced_comment),

		_line_comment: (_) => token(seq("--", /[^\n]*/)),

		// `#[…]` and `#![…]`. Trivia to the compiler (plan 18 §1.3), a node here,
		// because an editor colours it and a fold may contain it.
		attribute: ($) =>
			choice(
				seq(token(choice("#[", "#![")), /[^\]]*/, "]", $._newline),
				seq(token(prec(2, choice("@!", "@"))), /[^\n]*/, $._newline),
			),
	},
});

/// One or more `rule`, separated by `separator`.
function sep1(rule, separator) {
	return seq(rule, repeat(seq(separator, rule)));
}
