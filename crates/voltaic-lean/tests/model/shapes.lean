import Voltaic

namespace Shapes

abbrev Pair := (Voltaic.U32 × Voltaic.U32)

def LIMIT : Voltaic.U32 := 100

structure Point where
  x : Voltaic.U32
  y : Voltaic.U32
  deriving DecidableEq, Repr

structure Meters where
  field0 : Voltaic.U64
  deriving DecidableEq, Repr, Ord

instance : LT Meters := ltOfOrd
instance : LE Meters := leOfOrd

structure Marker where
  deriving DecidableEq, Repr

inductive Level where
  | Low
  | Mid
  | High
  deriving DecidableEq, Repr, Ord

instance : LT Level := ltOfOrd
instance : LE Level := leOfOrd

inductive Shape where
  | Dot
  | Circle : Voltaic.U32 → Shape
  | Rect (wide : Voltaic.U32) (tall : Voltaic.U32)
  deriving DecidableEq, Repr

def origin : Point :=
  { x := 0, y := 0 : Point }

def corner (size : Voltaic.U32) : Point :=
  { x := size, y := size : Point }

def swap (pair : Pair) : Pair :=
  (pair.2, pair.1)

def raw (distance : Meters) : Voltaic.U64 :=
  distance.1

def at_least (floor : Level) (level : Level) : Bool :=
  level >= floor

def is_round (shape : Shape) : Bool :=
  match shape with
    | (Shape.Circle _) => true
    | Shape.Dot | (Shape.Rect ..) => false

def unit : Marker :=
  Marker.mk

end Shapes
