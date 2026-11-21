-- | A PureScript wrapper for `github.com/charmbracelet/harmonica` — a tiny
-- | physics library for damped-spring animation. Pair with a renderer for
-- | natural-feeling motion (springs settle, projectiles ballistically arc).
module Harmonica
  ( Spring
  , fps
  , newSpring
  , update
  ) where

import Data.Function.Uncurried (Fn3, Fn4, runFn3, runFn4)

foreign import data Spring :: Type

foreign import fpsImpl :: Int -> Number

-- | `fps n` is the delta-time corresponding to `n` frames per second.
-- | Pass the result as `deltaTime` to `newSpring`.
fps :: Int -> Number
fps = fpsImpl

foreign import newSpringImpl :: Fn3 Number Number Number Spring

-- | `newSpring deltaTime angularFrequency dampingRatio`.
-- |
-- | - `deltaTime`: seconds per simulation step (use `fps 60`).
-- | - `angularFrequency`: stiffness — higher = faster bounce.
-- | - `dampingRatio`: 0 = no friction; 1 = critically damped; >1 = overdamped.
newSpring :: Number -> Number -> Number -> Spring
newSpring = runFn3 newSpringImpl

foreign import updateImpl
  :: Fn4 Spring Number Number Number
       { pos :: Number, vel :: Number }

-- | Advance one simulation step. Returns the next position and velocity
-- | given the current pair plus the equilibrium (target) position.
update
  :: Spring
  -> { pos :: Number, vel :: Number, target :: Number }
  -> { pos :: Number, vel :: Number }
update s { pos, vel, target } = runFn4 updateImpl s pos vel target
