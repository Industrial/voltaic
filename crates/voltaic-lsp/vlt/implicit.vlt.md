# Inferred borrows, `mut` and `move`

The emitter writes a `&` or `&mut` before an argument the callee borrows (#514), `mut` on a
binding a use mutates (#518) and `move` on a closure that escapes (#519), none of which the
source spells. This module shows each as an inlay hint where it lands, so the fact is
visible at the site, as [doc 141 §2](<../../../docs/140 - 141 - What Is Implicit.md#2-the-shape-every-inference-takes>)
requires: `&` and `&mut ` before the argument, `mut ` before the binder, `move ` before the
closure. It is a different module from the one showing inferred types
([`inferred`](inferred.vlt.md)), and reads the driver's
[`implicit_marks`](../../voltaic-driver/vlt/borrow.vlt.md#what-the-editor-shows), which
answers the same inferences the build makes.

```voltaic
import lsp_types::{InlayHint, InlayHintLabel, InlayHintTooltip, Range, Uri}

import crate::serve::{offset_of, position_of}
```

`hints` turns each mark inside the requested range into a hint placed before the text it
belongs to, with a tooltip naming the inference. The document's path is the URI's, so the
dependency and sibling signatures are read from where the file is.

```voltaic
pub(crate) hints : &str -> &Uri -> Range -> Vec InlayHint
hints source uri within =
  low       = offset_of source within.start
  high      = offset_of source within.end
  path      = std::path::PathBuf::from $ uri.path ().as_str ()
  mut found = Vec::new ()
  mut it = (voltaic_driver::implicit_marks (&path) source).into_iter ()
  loop
    Some mark = it.next () else break
    | mark.0 < low || mark.0 > high =
      continue
    found.push (InlayHint {
      position = position_of source mark.0,
      label = InlayHintLabel::String $ mark.1.clone (),
      kind = None,
      text_edits = None,
      tooltip = Some $ InlayHintTooltip::String $ mark.2.to_string (),
      padding_left = None,
      padding_right = None,
      r#data = None,
    })
  found
```
