###############################################################################
# This file manages touch and gesture interactions made for mobile and desktop;
# this includes "swipe" gestures, and "explore-by-touch"
###############################################################################

# function to process touch interactions
# returns hash with up, down, left, right, single_tap, double_tap, explore
def resolve_gesture(args)
	swipe_time_threshold = 25
	swipe_distance_threshold = 50
	double_tap_time_threshold = 50
	double_tap_distance_threshold = 50

	# if we aren't holding down or didn't just release, we aren't in a gesture
	if !args.inputs.mouse.key_held.left && !args.inputs.mouse.key_up.left
		return {}
	end

	start = args.inputs.mouse.click || args.inputs.mouse.previous_click

	dt = Kernel.global_tick_count - start.global_created_at

	# check if the gesture was quick enough to count as a swipe
	# (otherwise we'll treat it as an explore-by-touch)
	is_over_time_threshold = dt > swipe_time_threshold
	if is_over_time_threshold
		return { explore: true }
	end

	# check if they ended the gesture
	# (otherwise they are still swiping / tapping)
	if !args.inputs.mouse.key_up.left
		return {}
	end

	dx = (args.inputs.mouse.x - start.x)
	dy = (args.inputs.mouse.y - start.y)

	tap_dist_max = [dx.abs, dy.abs].max

	# check if we moved far enough to register as a swipe
	# (otherwise we'll treat this as a tap)
	if tap_dist_max > swipe_distance_threshold
		# check if we moved more horizontally or vertically
		if dx.abs > dy.abs
			return { right: true } if dx > 0
			return { left: true } if dx < 0
		elsif dy.abs > dx.abs
			return { up: true } if dy > 0
			return { down: true } if dy < 0
		end
	end

	# check if there was a previous tap, and if it was close and recent enough to make this a double tap
	if args.state.previous_tap
		tap_dt = args.inputs.mouse.key_up.left.global_created_at - args.state.previous_tap.global_created_at
		tap_distance = Geometry.distance(args.inputs.mouse.key_up.left, args.state.previous_tap)

		if tap_dt < double_tap_time_threshold &&
			 tap_distance < double_tap_distance_threshold
			return { single_tap: true, double_tap: true }
		end
	end

	args.state.previous_tap = args.inputs.mouse.key_up.left
	return { single_tap: true }
end
