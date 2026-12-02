import Voltaic

namespace Lookup

structure Entry where
  key : Voltaic.U32
  weight : Voltaic.U32
  deriving DecidableEq, Repr

structure Table where
  rows : List (Option Entry)
  deriving DecidableEq, Repr

def Table.size (self : Table) : Voltaic.Usize :=
  Voltaic.len self.rows

def Table.row (self : Table) (line : Voltaic.Usize) : Option Entry := do
  let «at» ← Voltaic.checked_sub line 1
  let slot ← Voltaic.get self.rows «at»
  Voltaic.as_ref slot

def Table.weight_of (self : Table) (line : Voltaic.Usize) : Option Voltaic.U32 := do
  let found ← Table.row self line
  some found.weight

def Table.has (self : Table) (line : Voltaic.Usize) : Bool :=
  match (Table.row self line) with
    | (some _) => true
    | none => false

def Table.weight_or (self : Table) (line : Voltaic.Usize) (fallback : Voltaic.U32) : Voltaic.U32 :=
  match (Table.weight_of self line) with
    | (some weight) => weight
    | none => fallback

def Table.doubled_weight (self : Table) (line : Voltaic.Usize) (fallback : Voltaic.U32) : Voltaic.Run Voltaic.U32 := do
  match (Table.weight_of self line) with
    | (some weight) => do
      Voltaic.add weight weight
    | none => do
      pure fallback

end Lookup
