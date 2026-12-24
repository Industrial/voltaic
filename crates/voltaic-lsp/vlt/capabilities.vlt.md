# What the server advertises

`capabilities` is the `ServerCapabilities` sent in answer to `initialize`. Documents are
synchronised whole on every change, and a save carries the text. The server provides
document symbols, formatting, hover, go-to-definition, completion, references, rename,
folding ranges, inlay hints, code lenses, one command (inline evaluation's
`voltaic.evaluate`), code actions of the rewrite kind, and full-document semantic
tokens. `crates/voltaic-cli/tests/status.rs` reads the `*_provider` fields of this file,
so the list of capabilities in `docs/STATUS.md` follows what is written here.

```voltaic
import lsp_types::{CodeActionKind, CodeActionOptions, CodeActionProviderCapability, CodeLensOptions, CompletionOptions, ExecuteCommandOptions, FoldingRangeProviderCapability, HoverProviderCapability, OneOf, SaveOptions, SemanticTokenType, SemanticTokensFullOptions, SemanticTokensLegend, SemanticTokensOptions, SemanticTokensServerCapabilities, ServerCapabilities, TextDocumentSyncCapability, TextDocumentSyncKind, TextDocumentSyncOptions, TextDocumentSyncSaveOptions, WorkDoneProgressOptions}

pub capabilities : ServerCapabilities
capabilities =
  base = ServerCapabilities::default ()
  base {
    text_document_sync = Some $ TextDocumentSyncCapability::Options (TextDocumentSyncOptions {
      open_close = Some true,
      change = Some TextDocumentSyncKind::FULL,
      will_save = None,
      will_save_wait_until = None,
      save = Some $ TextDocumentSyncSaveOptions::SaveOptions (SaveOptions {
        include_text = Some true,
      }),
    }),
    document_symbol_provider = Some $ OneOf::Left true,
    document_formatting_provider = Some $ OneOf::Left true,
    hover_provider = Some $ HoverProviderCapability::Simple true,
    definition_provider = Some $ OneOf::Left true,
    completion_provider = Some $ completion_options (),
    references_provider = Some $ OneOf::Left true,
    rename_provider = Some $ OneOf::Left true,
    folding_range_provider = Some $ FoldingRangeProviderCapability::Simple true,
    inlay_hint_provider = Some $ OneOf::Left true,
    code_lens_provider = Some (CodeLensOptions {
      resolve_provider = Some false,
    }),
    execute_command_provider = Some (ExecuteCommandOptions {
      commands = vec! \-> crate::evaluations::COMMAND.to_string (),
      work_done_progress_options = WorkDoneProgressOptions::default (),
    }),
    code_action_provider = Some $ CodeActionProviderCapability::Options (CodeActionOptions {
      code_action_kinds = Some $ action_kinds (),
      work_done_progress_options = WorkDoneProgressOptions::default (),
      resolve_provider = None,
    }),
    semantic_tokens_provider = Some $ SemanticTokensServerCapabilities::SemanticTokensOptions (SemanticTokensOptions {
      work_done_progress_options = WorkDoneProgressOptions::default (),
      legend = SemanticTokensLegend {
        token_types = token_types (),
        token_modifiers = Vec::new (),
      },
      range = None,
      full = Some $ SemanticTokensFullOptions::Bool true,
    }),
  }
```

`token_types` is the semantic-token legend. Its order is the index
`serve`'s `token_index` answers, so the two change together; the legend is the lexer's
token kinds, renamed ([doc 35 §1.4](<../../../docs/35 - 40 - LSP.md#14-semantic-tokens-are-the-lexers-output-renamed>)),
plus `property` for a field a member reads by its bare name (#516).
`action_kinds` names the one code action kind offered, and `completion_options` asks
the client to request completion after a `.`.

```voltaic
pub(crate) token_types : Vec SemanticTokenType
token_types = vec! \-> SemanticTokenType::KEYWORD \-> SemanticTokenType::TYPE \-> SemanticTokenType::FUNCTION \-> SemanticTokenType::VARIABLE \-> SemanticTokenType::NUMBER \-> SemanticTokenType::STRING \-> SemanticTokenType::OPERATOR \-> SemanticTokenType::COMMENT \-> SemanticTokenType::PROPERTY

pub(crate) action_kinds : Vec CodeActionKind
action_kinds = vec! \-> CodeActionKind::REFACTOR_REWRITE

pub(crate) completion_options : CompletionOptions
completion_options =
  base = CompletionOptions::default ()
  base {
    trigger_characters = Some $ vec! \-> ".".to_string (),
  }
```
