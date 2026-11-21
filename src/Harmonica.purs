-- | Motion that feels physical: springs that settle, projectiles that fall.
-- |
-- |     bouncy = Harmonica.spring { fps: 60, frequency: 6.0, damping: 0.5 }
-- |
-- |     -- every frame:
-- |     motion' = Harmonica.step bouncy target motion
module Harmonica
  ( Spring
  , spring
  , Motion
  , step
  , frameTime
  , Projectile
  , Point
  , projectile
  , fly
  , gravity
  , terminalGravity
  ) where

import Prelude

-- | A damped spring, ready to step at a frame rate.
foreign import data Spring :: Type

-- | - `fps`: how often you `step`.
-- | - `frequency`: how stiff: higher is faster.
-- | - `damping`: below `1.0` it bounces, `1.0` settles as fast as it can
-- |   without bouncing, above `1.0` it creeps.
spring :: { fps :: Int, frequency :: Number, damping :: Number } -> Spring
spring { fps, frequency, damping } = springImpl (frameTime fps) frequency damping

-- | Where something is and how fast it's going.
type Motion = { position :: Number, velocity :: Number }

-- | One frame further towards the target.
step :: Spring -> Number -> Motion -> Motion
step s target { position, velocity } = stepImpl (\p v -> { position: p, velocity: v }) s position velocity target

-- | Seconds per frame.
frameTime :: Int -> Number
frameTime = frameTimeImpl

foreign import springImpl :: Number -> Number -> Number -> Spring
foreign import stepImpl :: forall r. (Number -> Number -> r) -> Spring -> Number -> Number -> Number -> r
foreign import frameTimeImpl :: Int -> Number

type Point = { x :: Number, y :: Number, z :: Number }

-- | Something thrown: where it is, how fast it goes, how it speeds up.
type Projectile =
  { frameTime :: Number
  , position :: Point
  , velocity :: Point
  , acceleration :: Point
  }

projectile :: { fps :: Int, position :: Point, velocity :: Point, acceleration :: Point } -> Projectile
projectile { fps, position, velocity, acceleration } = { frameTime: frameTime fps, position, velocity, acceleration }

-- | One frame of flight.
fly :: Projectile -> Projectile
fly p = p { position = p.position `plus` scaled p.velocity, velocity = p.velocity `plus` scaled p.acceleration }
  where
  scaled v = { x: v.x * p.frameTime, y: v.y * p.frameTime, z: v.z * p.frameTime }
  plus a b = { x: a.x + b.x, y: a.y + b.y, z: a.z + b.z }

-- | Down, where y grows upwards.
gravity :: Point
gravity = { x: 0.0, y: -9.81, z: 0.0 }

-- | Down, where y grows downwards, as rows on a terminal do.
terminalGravity :: Point
terminalGravity = { x: 0.0, y: 9.81, z: 0.0 }
