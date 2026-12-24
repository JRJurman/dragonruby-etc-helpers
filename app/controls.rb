###############################################################################
# this file manages all the possible controller / gestures / keyboard mappings
# and allows players to update those mappings to other buttons
###############################################################################

require 'app/gestures.rb'

def resolve_controls(args)
	gestures = resolve_gesture(args)

	# direct navigation (example to be removed)
	args.state.direct_navigation_map ||= {
		keyboard: {
			j: 5,
			k: 6,
			l: 7,
		},
		controller: {
			w: 5,
			n: 6,
			e: 7,
		}
	}

	args.state.control_mapping ||= {
		up: {
			keyboard: [:up, :w_scancode],
			controller: [:up],
			gesture: [:up],
		},
		down: {
			keyboard: [:down, :s_scancode],
			controller: [:down],
			gesture: [:down],
		},
		left: {
			keyboard: [:left, :a_scancode],
			controller: [:left],
			gesture: [:left],
		},
		right: {
			keyboard: [:right, :d_scancode],
			controller: [:right],
			gesture: [:right],
		},
		confirm: {
			keyboard: [:enter, :space],
			controller: [:s],
			gesture: [:double_tap],
		},
		direct_navigation: {
			keyboard: [:j, :k, :l],
			controller: [:w, :n, :e],
			gesture: [],
		},
	}

	if !gestures.empty?
		puts gestures
	end

	mapped_controls = args.state.control_mapping.transform_values do | input_mappings |
		input_mappings[:keyboard].any? { |key| args.inputs.keyboard.key_up?(key) } ||
		input_mappings[:controller].any? { |button| args.inputs.controller_one.key_up?(button) } ||
		input_mappings[:gesture].any? { |gesture| gestures[gesture] }
	end

	element_id = nil
	if mapped_controls.direct_navigation
		# determine what element we need to focus
		_, element_id = args.state.direct_navigation_map.keyboard.find { |key, id| args.inputs.keyboard.key_up?(key) } ||
										args.state.direct_navigation_map.controller.find { |button, id| args.inputs.controller_one.key_up?(button) }
	end

	pressed_confirm = mapped_controls.confirm

	# determine if we pressed / swiped a specific direction
	pressed_up = mapped_controls.up
	pressed_down = mapped_controls.down
	pressed_left = mapped_controls.left
	pressed_right = mapped_controls.right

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
		confirm: pressed_confirm,
		direct_navigation: element_id
	}
end
