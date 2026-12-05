import Voltaic

namespace Words

inductive Colour where
  | Red
  | Green
  | Blue
  deriving DecidableEq, Repr

def Colour.from_text (text : String) : Option Colour :=
  match text with
    | "red" => some Colour.Red
    | "green" => some Colour.Green
    | "blue" | "azure" => some Colour.Blue
    | _ => none

def Colour.text (self : Colour) : String :=
  match self with
    | Colour.Red => "red"
    | Colour.Green => "green"
    | Colour.Blue => "blue"

def Colour.is_warm (self : Colour) : Bool :=
  self == Colour.Red

end Words
