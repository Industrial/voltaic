import Voltaic

namespace Arithmetic

structure Counter where
  count : Voltaic.U32
  step : Voltaic.U32
  deriving DecidableEq, Repr

def Counter.next (self : Counter) : Voltaic.Run Voltaic.U32 := do
  Voltaic.add self.count self.step

def Counter.behind (self : Counter) (target : Voltaic.U32) : Voltaic.U32 :=
  Voltaic.saturating_sub target self.count

def Counter.advance (self : Counter) (times : Voltaic.U32) : Voltaic.Run Voltaic.U32 := do
  let travelled ← Voltaic.mul self.step times
  Voltaic.add self.count travelled

def Counter.capped (self : Counter) (limit : Voltaic.U32) : Voltaic.Run Voltaic.U32 := do
  let reached ← Counter.next self
  if (reached > limit) then do
    pure limit
  else do
    pure reached

def Counter.settle (self : Counter) (limit : Voltaic.U32) : Voltaic.Run Voltaic.U32 := do
  if (self.count > limit) then do
    Voltaic.sub self.count limit
  else do
    Voltaic.sub limit self.count

def double (n : Voltaic.U32) : Voltaic.Run Voltaic.U32 := do
  Voltaic.mul n 2

def average (a : Voltaic.U32) (b : Voltaic.U32) : Voltaic.Run Voltaic.U32 := do
  Voltaic.div (← Voltaic.add a b) 2

def within (low : Voltaic.U32) (high : Voltaic.U32) (n : Voltaic.U32) : Bool :=
  (low <= n) && (n <= high)

def ratio (whole : Voltaic.U32) (part : Voltaic.U32) : Voltaic.Run Voltaic.U32 := do
  let scaled ← double part
  Voltaic.div scaled whole

end Arithmetic
