# purescript-harmonica

Motion that feels physical, with [Harmonica](https://github.com/charmbracelet/harmonica): springs that
settle and projectiles that fall. For PureScript compiled to Go with
[Iris](https://github.com/i-am-the-slime/purescript-analyzer/tree/iris-go).

```purescript
import Harmonica as Harmonica

bouncy = Harmonica.spring { fps: 60, frequency: 7.0, damping: 0.6 }

-- every frame, move a little closer to where you want to be:
bar' = Harmonica.step bouncy target bar
```

A `Motion` is `{ position, velocity }`. `frequency` is how stiff the spring is; `damping` below
`1.0` bounces, `1.0` settles as fast as it can without bouncing, and above `1.0` it creeps.

Projectiles fly a frame at a time:

```purescript
ball = Harmonica.projectile
  { fps: 60, position: { x: 0.0, y: 0.0, z: 0.0 }, velocity: { x: 2.0, y: -5.0, z: 0.0 }, acceleration: Harmonica.terminalGravity }

ball' = Harmonica.fly ball
```

`terminalGravity` points down the screen, where rows grow downwards; `gravity` points down where y
grows upwards.

[purescript-bubbletea](../purescript-bubbletea)'s `Deploy` example springs its progress bar.

## Changes from the old bindings

- `newSpring (fps 60) 6.0 0.5` became `spring { fps: 60, frequency: 6.0, damping: 0.5 }`, and
  `update s { pos, vel, target }` became `step s target { position, velocity }`.
- New: projectiles.

## Go only

There are no `.js` files: this package only works with Iris's Go backend. Run `./test.sh` for the
specs.
