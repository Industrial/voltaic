/-
  Theorems about the golden models in `../tests/model/`.

  The models are emitted by `voltaic lean`; nothing here is generated. Each
  theorem is about a fixture's `.vlt` as its author wrote it, for every input.
  `scripts/lean-check.sh` checks this file after the models it imports.
-/
import Voltaic
import words
import arithmetic
import lookup
import shapes

namespace Proofs

open Voltaic

/-! ## `words.vlt` -/
section
open Words

/-- Every colour's spelling reads back as that colour. -/
theorem from_text_text (c : Colour) : Colour.from_text c.text = some c := by
  cases c <;> rfl

/-- No two colours share a spelling. -/
theorem text_injective (a b : Colour) (h : a.text = b.text) : a = b := by
  have := from_text_text a
  rw [h, from_text_text b] at this
  exact (Option.some.inj this).symm

/-- `from_text` accepts one spelling that `text` never produces. -/
theorem azure_is_not_canonical : Colour.from_text "azure" = some Colour.Blue ∧
    ∀ c : Colour, c.text ≠ "azure" := by
  refine ⟨rfl, ?_⟩
  intro c
  cases c <;> decide

end

/-! ## `arithmetic.vlt` -/
section
open Arithmetic

/-- `next` returns the sum exactly when the sum fits. -/
theorem next_ok (c : Counter) (h : c.count.val + c.step.val < 2 ^ 32) :
    c.next = .ok ⟨c.count.val + c.step.val, h⟩ := by
  simp [Counter.next, add, h]

/-- `next` panics exactly when the sum does not fit: the overflow is in the model. -/
theorem next_overflow (c : Counter) (h : ¬ c.count.val + c.step.val < 2 ^ 32) :
    c.next = .error .overflow := by
  simp [Counter.next, add, h]

/-- `behind` never exceeds its target, and it cannot panic: it is not in `Run`. -/
theorem behind_le (c : Counter) (target : U32) : (c.behind target).val ≤ target.val := by
  simp [Counter.behind, saturating_sub_val]

/-- `settle` subtracts in both branches and still never panics, because each
    subtraction is guarded by the comparison above it. -/
theorem settle_never_panics (c : Counter) (limit : U32) :
    ∃ r, c.settle limit = .ok r := by
  unfold Counter.settle
  by_cases h : c.count > limit
  · have hle : limit.val ≤ c.count.val := Nat.le_of_lt h
    simp [h, sub, hle]
  · have hle : c.count.val ≤ limit.val := Nat.le_of_not_lt h
    simp [h, sub, hle]

/-- Whatever `capped` returns is at most the limit. -/
theorem capped_le (c : Counter) (limit r : U32) (h : c.capped limit = .ok r) :
    r.val ≤ limit.val := by
  unfold Counter.capped at h
  cases hn : c.next with
  | error e => simp [hn] at h
  | ok reached =>
    by_cases hgt : reached > limit
    · simp [hn, hgt] at h
      rw [← h]
      exact Nat.le_refl _
    · simp [hn, hgt] at h
      rw [← h]
      exact Nat.le_of_not_lt hgt

end

/-! ## `lookup.vlt` -/
section
open Lookup

/-- Line 0 has no row, in any table. -/
theorem row_zero (t : Table) : t.row 0 = none := by
  have h : checked_sub (0 : Usize) 1 = none := by decide
  simp [Table.row, h]

/-- `has` agrees with `row`. -/
theorem has_eq (t : Table) (line : Usize) : t.has line = (t.row line).isSome := by
  unfold Table.has
  cases t.row line <;> rfl

/-- `weight_or` returns the fallback exactly when there is no weight. -/
theorem weight_or_none (t : Table) (line : Usize) (fallback : U32)
    (h : t.weight_of line = none) : t.weight_or line fallback = fallback := by
  simp [Table.weight_or, h]

end

/-! ## `shapes.vlt` -/
section
open Shapes

/-- Swapping a pair twice gives the pair back. -/
theorem swap_swap (p : Pair) : swap (swap p) = p := rfl

/-- `at_least` is reflexive. -/
theorem at_least_refl (l : Level) : at_least l l = true := by
  cases l <;> decide

end

end Proofs
