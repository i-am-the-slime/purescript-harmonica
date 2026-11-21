package ffi

import "github.com/charmbracelet/harmonica"

type SpringType = harmonica.Spring

func SpringImpl(frameTime, frequency, damping float64) harmonica.Spring {
	return harmonica.NewSpring(frameTime, frequency, damping)
}

func StepImpl[R any](motion func(float64) func(float64) R, s harmonica.Spring, position, velocity, target float64) R {
	nextPosition, nextVelocity := s.Update(position, velocity, target)
	return motion(nextPosition)(nextVelocity)
}

func FrameTimeImpl(fps int32) float64 { return harmonica.FPS(int(fps)) }
