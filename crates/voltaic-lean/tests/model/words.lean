import Voltaic

namespace Words

inductive Colour where
  | Red
  | Green
  | Blue
  deriving DecidableEq, Repr

def Colour.from_text (__vlt_a0 : String) : Option Colour :=
  match __vlt_a0 with
    | "red" => some Colour.Red
    | "green" => some Colour.Green
    | "blue" | "azure" => some Colour.Blue
    | _ => none

def Colour.text (it : Colour) : String :=
  match it with
    | Colour.Red => "red"
    | Colour.Green => "green"
    | Colour.Blue => "blue"

def Colour.is_warm (it : Colour) : Bool :=
  it == Colour.Red

end Words
