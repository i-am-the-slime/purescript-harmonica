module Test.Main where

import Prelude

import Data.Array (foldl, range)
import Data.Identity (Identity(..))
import Data.Newtype (un)
import Effect (Effect)
import Effect.Aff (launchAff_)
import Effect.Class (liftEffect)
import Harmonica as Harmonica
import Test.Exit (exit)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual, shouldSatisfy)
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner (defaultConfig, evalSpecT)
import Test.Spec.Summary (successful)

main :: Effect Unit
main = launchAff_ do
  results <- un Identity (evalSpecT (defaultConfig { exit = false }) [ consoleReporter ] specs)
  unless (successful results) (exit 1 # liftEffect)

specs :: Spec Unit
specs = describe "Harmonica" do
  it "settles a spring at its target" do
    (frames 300 (Harmonica.step critical 10.0) still).position `shouldSatisfy` near 10.0

  it "overshoots when it bounces" do
    peak (Harmonica.step bouncy 10.0) `shouldSatisfy` (_ > 10.0)

  it "doesn't overshoot when critically damped" do
    peak (Harmonica.step critical 10.0) `shouldSatisfy` (_ <= 10.0)

  it "springs a bar towards its target, as in the README" do
    let bouncy = Harmonica.spring { fps: 60, frequency: 7.0, damping: 0.6 }
    let bar = { position: 0.0, velocity: 0.0 }
    let bar' = Harmonica.step bouncy 1.0 bar
    bar'.position `shouldSatisfy` (_ > 0.0)

  it "lets a ball fall down the screen" do
    let ball = Harmonica.projectile
          { fps: 60, position: { x: 0.0, y: 0.0, z: 0.0 }, velocity: { x: 2.0, y: -5.0, z: 0.0 }, acceleration: Harmonica.terminalGravity }
    let landed = frames 120 Harmonica.fly ball
    landed.position.y `shouldSatisfy` (_ > 0.0)

  it "times frames" do
    Harmonica.frameTime 60 `shouldSatisfy` near (1.0 / 60.0)

  it "throws projectiles" do
    let thrown = Harmonica.projectile { fps: 10, position: origin, velocity: { x: 1.0, y: 0.0, z: 0.0 }, acceleration: Harmonica.gravity }
    let landed = frames 10 Harmonica.fly thrown
    landed.position.x `shouldSatisfy` near 1.0
    landed.velocity.y `shouldSatisfy` near (-9.81)
    landed.acceleration `shouldEqual` Harmonica.gravity
  where
  still = { position: 0.0, velocity: 0.0 }
  origin = { x: 0.0, y: 0.0, z: 0.0 }
  critical = Harmonica.spring { fps: 60, frequency: 6.0, damping: 1.0 }
  bouncy = Harmonica.spring { fps: 60, frequency: 6.0, damping: 0.2 }
  frames :: forall a. Int -> (a -> a) -> a -> a
  frames n f start = foldl (\x _ -> f x) start (range 1 n)
  peak f = (foldl (\acc _ -> { motion: f acc.motion, highest: max acc.highest (f acc.motion).position }) { motion: still, highest: 0.0 } (range 1 300)).highest
  near expected actual = actual > expected - 0.01 && actual < expected + 0.01
