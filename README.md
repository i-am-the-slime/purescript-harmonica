# purescript-harmonica

Motion that feels physical, with [Harmonica](https://github.com/charmbracelet/harmonica): springs that
settle and projectiles that fall. For PureScript compiled to Go with
[googoo](https://github.com/i-am-the-slime/iris-go-backend).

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

[purescript-bubbletea](https://github.com/i-am-the-slime/purescript-bubbletea)'s `Deploy` example springs its progress bar.

## Getting it

Take the [Go package set](https://github.com/rowtype-yoga/purescript-go-package-sets) and add `harmonica` from here:

```yaml
workspace:
  packageSet:
    url: https://raw.githubusercontent.com/rowtype-yoga/purescript-go-package-sets/go-0.1.18-20261126.3/packages.json
  extraPackages:
    harmonica:
      git: https://github.com/i-am-the-slime/purescript-harmonica.git
      ref: v0.2.0
```

You need googoo 0.1.18-go.5 or newer and Go 1.27.

## Changes from the old bindings

- `newSpring (fps 60) 6.0 0.5` became `spring { fps: 60, frequency: 6.0, damping: 0.5 }`, and
  `update s { pos, vel, target }` became `step s target { position, velocity }`.
- New: projectiles.

## Go only

There are no `.js` files: this package only works with googoo's Go backend. The specs:

```bash
googoo run --go -p harmonica --main Test.Main
```
