import Voltaic

namespace Lookup

structure Entry where
  key : Voltaic.U32
  weight : Voltaic.U32
  deriving DecidableEq, Repr

structure Table where
  rows : List (Option Entry)
  deriving DecidableEq, Repr

def Table.size (it : Table) : Voltaic.Usize :=
  Voltaic.len it.rows

def Table.row (it : Table) (line : Voltaic.Usize) : Option Entry := do
  let «at» ← Voltaic.checked_sub line 1
  let slot ← Voltaic.get it.rows «at»
  Voltaic.as_ref slot

def Table.weight_of (it : Table) (line : Voltaic.Usize) : Option Voltaic.U32 := do
  let found ← Table.row it line
  some found.weight

def Table.has (it : Table) (line : Voltaic.Usize) : Bool :=
  match (Table.row it line) with
    | (some _) => true
    | none => false

def Table.weight_or (it : Table) (line : Voltaic.Usize) (fallback : Voltaic.U32) : Voltaic.U32 :=
  match (Table.weight_of it line) with
    | (some weight) => weight
    | none => fallback

def Table.doubled_weight (it : Table) (line : Voltaic.Usize) (fallback : Voltaic.U32) : Voltaic.Run Voltaic.U32 := do
  match (Table.weight_of it line) with
    | (some weight) => do
      Voltaic.add weight weight
    | none => do
      pure fallback

end Lookup
