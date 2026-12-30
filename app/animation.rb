################################################################################
# this file is for animating objects, based on Coroutines and Animation in
# PICO-8 video, see https://github.com/JRJurman/dragonruby-fibers-and-animations
################################################################################

# function to queue animations into our state.routines
# example:
# async(args) do
# 	animate(args.state.player, :x, 96, 30, easing: :smooth_start, power: 3)
# 	wait 10
# end
def async args, &func
	args.state.routines << Fiber.new(&func)
end

# take an object, and animate one of its keys to a value over a number of frames;
# this updates the object directly
def animate object, key, value, frames, easing: :smooth_start, power: 1
	init_value = object[key]

	frames.times do |frame|
		object[key] = Easing.send(
			easing,
			initial: init_value,
			final: value,
			perc: (frame + 1).fdiv(frames),
			power: power
		)
		Fiber.yield
	end
end

# if we need to delay between two animate calls in a fiber
def wait frames
	frames.times do
		Fiber.yield
	end
end
