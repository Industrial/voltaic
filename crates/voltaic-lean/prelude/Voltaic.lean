/-
  The prelude every model emitted by `voltaic lean` imports.

  Core Lean 4 only: no Mathlib, so a model checks in seconds.

  Machine integers are bounded, and arithmetic that can overflow returns a
  `Run`, so an overflow is a value a theorem can talk about and not a silent
  wrap. `usize` is modelled at 64 bits.
-/
namespace Voltaic

/-- Why a run stopped without a value. -/
inductive Panic where
  | overflow
  | divideByZero
  | outOfBounds
  deriving DecidableEq, Repr

/-- A computation that returns a value or panics. -/
abbrev Run (α : Type) := Except Panic α

@[simp] theorem Run.ok_bind {α β : Type} (a : α) (f : α → Run β) :
    (Except.ok a >>= f) = f a := rfl

@[simp] theorem Run.error_bind {α β : Type} (e : Panic) (f : α → Run β) :
    ((Except.error e : Run α) >>= f) = Except.error e := rfl

@[simp] theorem Run.pure_eq {α : Type} (a : α) : (pure a : Run α) = Except.ok a := rfl

/-- An unsigned integer of `bits` bits. -/
structure U (bits : Nat) where
  val : Nat
  lt : val < 2 ^ bits
  deriving DecidableEq

abbrev U8 := U 8
abbrev U16 := U 16
abbrev U32 := U 32
abbrev U64 := U 64
abbrev Usize := U 64

namespace U

/-- The largest value of the type. -/
def max (bits : Nat) : Nat := 2 ^ bits - 1

theorem val_le_max {bits : Nat} (a : U bits) : a.val ≤ max bits := by
  have := a.lt
  unfold max
  omega

/-- Build a value from a natural number that is known to fit. -/
def ofNat {bits : Nat} (n : Nat) (h : n < 2 ^ bits) : U bits := ⟨n, h⟩

/-- Build a value by clamping at the type's maximum. -/
def clamp {bits : Nat} (n : Nat) : U bits :=
  ⟨min n (2 ^ bits - 1), by
    have : 0 < 2 ^ bits := Nat.two_pow_pos bits
    omega⟩

theorem clamp_val {bits : Nat} (n : Nat) :
    (clamp n : U bits).val = min n (max bits) := rfl

instance {bits : Nat} {n : Nat} : OfNat (U bits) n :=
  ⟨⟨n % 2 ^ bits, Nat.mod_lt _ (Nat.two_pow_pos bits)⟩⟩

@[simp] theorem ofNat_val {bits : Nat} (n : Nat) :
    (OfNat.ofNat n : U bits).val = n % 2 ^ bits := rfl

instance {bits : Nat} : Repr (U bits) := ⟨fun a _ => repr a.val⟩
instance {bits : Nat} : Ord (U bits) := ⟨fun a b => compare a.val b.val⟩
instance {bits : Nat} : LT (U bits) := ⟨fun a b => a.val < b.val⟩
instance {bits : Nat} : LE (U bits) := ⟨fun a b => a.val ≤ b.val⟩
instance {bits : Nat} (a b : U bits) : Decidable (a < b) := inferInstanceAs (Decidable (a.val < b.val))
instance {bits : Nat} (a b : U bits) : Decidable (a ≤ b) := inferInstanceAs (Decidable (a.val ≤ b.val))

theorem ext {bits : Nat} {a b : U bits} (h : a.val = b.val) : a = b := by
  cases a; cases b; simp_all

end U

/-- `a + b`, which panics on overflow. -/
def add {bits : Nat} (a b : U bits) : Run (U bits) :=
  if h : a.val + b.val < 2 ^ bits then .ok ⟨a.val + b.val, h⟩ else .error .overflow

/-- `a - b`, which panics when `b` is larger. -/
def sub {bits : Nat} (a b : U bits) : Run (U bits) :=
  if h : b.val ≤ a.val then .ok ⟨a.val - b.val, by have := a.lt; omega⟩ else .error .overflow

/-- `a * b`, which panics on overflow. -/
def mul {bits : Nat} (a b : U bits) : Run (U bits) :=
  if h : a.val * b.val < 2 ^ bits then .ok ⟨a.val * b.val, h⟩ else .error .overflow

/-- `a / b`, which panics when `b` is zero. -/
def div {bits : Nat} (a b : U bits) : Run (U bits) :=
  if b.val = 0 then .error .divideByZero
  else .ok ⟨a.val / b.val, Nat.lt_of_le_of_lt (Nat.div_le_self _ _) a.lt⟩

/-- `a % b`, which panics when `b` is zero. -/
def rem {bits : Nat} (a b : U bits) : Run (U bits) :=
  if b.val = 0 then .error .divideByZero
  else .ok ⟨a.val % b.val, Nat.lt_of_le_of_lt (Nat.mod_le _ _) a.lt⟩

/-- `a.saturating_add(b)`. -/
def saturating_add {bits : Nat} (a b : U bits) : U bits := U.clamp (a.val + b.val)

/-- `a.saturating_sub(b)`. -/
def saturating_sub {bits : Nat} (a b : U bits) : U bits :=
  ⟨a.val - b.val, by have := a.lt; omega⟩

/-- `a.checked_add(b)`. -/
def checked_add {bits : Nat} (a b : U bits) : Option (U bits) :=
  if h : a.val + b.val < 2 ^ bits then some ⟨a.val + b.val, h⟩ else none

/-- `a.checked_sub(b)`. -/
def checked_sub {bits : Nat} (a b : U bits) : Option (U bits) :=
  if h : b.val ≤ a.val then some ⟨a.val - b.val, by have := a.lt; omega⟩ else none

theorem saturating_add_val {bits : Nat} (a b : U bits) :
    (saturating_add a b).val = min (a.val + b.val) (U.max bits) := rfl

theorem saturating_sub_val {bits : Nat} (a b : U bits) :
    (saturating_sub a b).val = a.val - b.val := rfl

theorem add_ok {bits : Nat} (a b : U bits) (h : a.val + b.val < 2 ^ bits) :
    add a b = .ok ⟨a.val + b.val, h⟩ := by
  simp [add, h]

theorem add_overflow {bits : Nat} (a b : U bits) (h : ¬ a.val + b.val < 2 ^ bits) :
    add a b = .error .overflow := by
  simp [add, h]

theorem checked_sub_eq_some {bits : Nat} (a b r : U bits) :
    checked_sub a b = some r ↔ b.val ≤ a.val ∧ r.val = a.val - b.val := by
  unfold checked_sub
  by_cases h : b.val ≤ a.val
  · simp only [h, dite_true, Option.some.injEq, true_and]
    constructor
    · intro e; rw [← e]
    · intro e; exact U.ext e.symm
  · simp [h]

/-- A `Vec` or a slice is a list. Its length saturates at `usize::MAX`. -/
def len {α : Type} (xs : List α) : Usize := U.clamp xs.length

/-- `xs.is_empty()`. -/
def is_empty {α : Type} (xs : List α) : Bool := xs.isEmpty

/-- `xs.get(i)`. -/
def get {α : Type} (xs : List α) (i : Usize) : Option α := xs[i.val]?

/-- `xs[i]`, which panics out of bounds. -/
def index {α : Type} (xs : List α) (i : Usize) : Run α :=
  match xs[i.val]? with
  | some x => .ok x
  | none => .error .outOfBounds

/-- `o.as_ref()`: a reference is the value itself in the model. -/
def as_ref {α : Type} (o : Option α) : Option α := o

/-- `o.is_none()`. -/
def is_none {α : Type} (o : Option α) : Bool := o.isNone

/-- `o.is_some()`. -/
def is_some {α : Type} (o : Option α) : Bool := o.isSome

end Voltaic
