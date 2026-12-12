import Voltaic

namespace Equations

inductive Shape where
  | Dot
  | Line : Voltaic.U32 → Shape
  | Square : Voltaic.U32 → Shape
  deriving DecidableEq, Repr

def both (__vlt_a0 : Bool) (__vlt_a1 : Bool) : Bool :=
  match __vlt_a0, __vlt_a1 with
    | true, true => true
    | _, _ => false

def area (__vlt_a0 : Shape) : Voltaic.Run Voltaic.U32 := do
  match __vlt_a0 with
    | Shape.Dot => do
      pure 0
    | (Shape.Line _) => do
      pure 0
    | (Shape.Square side) => do
      Voltaic.mul side side

def swap_if (__vlt_a0 : Bool) (pair : (Voltaic.U32 × Voltaic.U32)) : (Voltaic.U32 × Voltaic.U32) :=
  match __vlt_a0, pair with
    | true, pair =>
      let (a, b) := pair
      (b, a)
    | false, pair => pair

end Equations
