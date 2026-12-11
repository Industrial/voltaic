import Voltaic

namespace Arithmetic

structure Counter where
  count : Voltaic.U32
  step : Voltaic.U32
  deriving DecidableEq, Repr

def Counter.next (it : Counter) : Voltaic.Run Voltaic.U32 := do
  Voltaic.add it.count it.step

def Counter.behind (it : Counter) (target : Voltaic.U32) : Voltaic.U32 :=
  Voltaic.saturating_sub target it.count

def Counter.advance (it : Counter) (times : Voltaic.U32) : Voltaic.Run Voltaic.U32 := do
  let travelled ← Voltaic.mul it.step times
  Voltaic.add it.count travelled

def Counter.capped (it : Counter) (limit : Voltaic.U32) : Voltaic.Run Voltaic.U32 := do
  let reached ← Counter.next it
  if (reached > limit) then do
    pure limit
  else do
    pure reached

def Counter.settle (it : Counter) (limit : Voltaic.U32) : Voltaic.Run Voltaic.U32 := do
  if (it.count > limit) then do
    Voltaic.sub it.count limit
  else do
    Voltaic.sub limit it.count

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
