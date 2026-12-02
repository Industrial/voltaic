import Voltaic

namespace Declined

structure Tally where
  total : Voltaic.U32
  deriving DecidableEq, Repr

def Tally.doubled (self : Tally) : Voltaic.Run Voltaic.U32 := do
  Voltaic.mul self.total 2

def twice_doubled (tally : Tally) : Voltaic.Run Voltaic.U32 := do
  Voltaic.add (← Tally.doubled tally) (← Tally.doubled tally)

end Declined

-- not modelled: fn Tally.bump: a `&mut self` method has no model
-- not modelled: fn Tally.described: the macro `format!` has no model
-- not modelled: fn sum: a `mut` binding has no model
-- not modelled: fn parse: type `Result` with 2 arguments has no model
-- not modelled: fn through_sum: calls `sum`, which has no model
-- not modelled: fn factorial: a recursive function has no model
