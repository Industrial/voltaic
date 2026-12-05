/-
  Why each condition of `WellFormed` is there: a map that breaks it, and what
  happens to it. Industrial/voltaic#67, leaf 4. Each line is checked by `decide`.
-/
import MapProof

namespace Voltaic.Diag.Map

def good : Origin := ⟨(0, 0), 1, 1, 1⟩

/-- `slots_ok`: a zero column is written and then refused. -/
example : parse_map (render_map ⟨"a.vlt".toList, [some ⟨(0, 0), 1, 0, 1⟩]⟩)
    = .error (.zero 1) := by decide

/-- `path_nonempty`: an empty path is written and then refused. -/
example : parse_map (render_map ⟨[], [some good]⟩) = .error .noSource := by decide

/-- `path_one_line`: a line break in the path is written and then read as a record. -/
example : parse_map (render_map ⟨"a\nb".toList, [some good]⟩)
    = .error (.noLineNumber 1) := by decide

/-- `path_no_trailing_cr`: the map reads back with no error and a different path. -/
example : parse_map (render_map ⟨"a.vlt\r".toList, [some good]⟩)
    = .ok ⟨"a.vlt".toList, [some good]⟩ := by decide

/-- Spans are not stored: the map reads back with no error and a zero span. -/
example : parse_map (render_map ⟨"a.vlt".toList, [some ⟨(10, 15), 2, 3, 5⟩]⟩)
    = .ok ⟨"a.vlt".toList, [some ⟨(0, 0), 2, 3, 5⟩]⟩ := by decide

/-- Not a limit: a path with spaces, even doubled or leading, survives. The
    theorem needs no condition on spaces. -/
example : parse_map (render_map ⟨" my  file.vlt".toList, [some good, none]⟩)
    = .ok ⟨" my  file.vlt".toList, [some good, none]⟩ := by decide

/-- A blank line is skipped but still counted, so every record after it is
    refused as out of order. Only blank lines at the end are harmless. -/
example : parse_map "voltaic-map 1 a.vlt\n\n1 1 1 1\n".toList
    = .error (.outOfOrder 2 1) := by decide

example : parse_map "voltaic-map 1 a.vlt\n1 1 1 1\n\n".toList
    = .ok ⟨"a.vlt".toList, [some good]⟩ := by decide

/-- `parse_map` reads more than `render_map` writes: a leading `+` and leading
    zeros are accepted, so two different files can describe one map. -/
example : parse_map "voltaic-map +1 a.vlt\n01 +1 001 1\n".toList
    = .ok ⟨"a.vlt".toList, [some good]⟩ := by decide

end Voltaic.Diag.Map
