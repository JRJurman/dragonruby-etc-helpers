###############################################################################
# this file manages all the possible controller / gestures / keyboard mappings
# and allows players to update those mappings to other buttons
###############################################################################

require 'app/gestures.rb'

def resolve_controls(args)
	gestures = resolve_gesture(args)

	if !gestures.empty?
		puts gestures
	end

	pressed_confirm = args.inputs.keyboard.key_up.enter || args.inputs.controller_one.key_up.a || gestures.double_tap

	# determine if we pressed / swiped a specific direction
	# (args.inputs handles both controller and keyboard)
	pressed_up = args.inputs.key_up.up || gestures.up
	pressed_down = args.inputs.key_up.down || gestures.down
	pressed_left = args.inputs.key_up.left || gestures.left
	pressed_right = args.inputs.key_up.right || gestures.right

	up_down = 0
	if pressed_up || pressed_down
		up_down = pressed_up ? 1 : -1
	end

	left_right = 0
	if pressed_left || pressed_right
		left_right = pressed_left ? -1 : 1
	end

	# if we aren't holding a mouse button down, but we are moving, then this is a hover
	# also check that we aren't in the middle of a gesture
	is_hovering = args.inputs.mouse.moved && !args.inputs.mouse.key_held.left && gestures.empty?
	is_exploring = gestures.explore || is_hovering

	return {
		up: pressed_up,
		down: pressed_down,
		up_down: up_down,
		left: pressed_left,
		right: pressed_right,
		left_right: left_right,
		exploring: is_exploring,
		confirm: pressed_confirm
	}
end
