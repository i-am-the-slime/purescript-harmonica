package harmonica

import (
	"github.com/charmbracelet/harmonica"
	. "github.com/purescript-native/go-runtime"
)

func init() {
	exports := Foreign("Harmonica")

	exports["fpsImpl"] = func(n_ Any) Any {
		return harmonica.FPS(n_.(int))
	}

	exports["newSpringImpl"] = func(dt_, angularFreq_, damping_ Any) Any {
		return harmonica.NewSpring(dt_.(float64), angularFreq_.(float64), damping_.(float64))
	}

	exports["updateImpl"] = func(spring_, pos_, vel_, target_ Any) Any {
		s := spring_.(harmonica.Spring)
		newPos, newVel := s.Update(pos_.(float64), vel_.(float64), target_.(float64))
		return Dict{"pos": newPos, "vel": newVel}
	}
}
