###############################################################################
# This file includes helper functions to move the cursor to an element in a
# given direction (so that swiping or press a direction takes the user to an
# element in that direction). This necessitates a list of elements (see ui.rb)
###############################################################################

# function to get ui element at x, y coordinate
def get_element_at_point(elements, point)
	return elements.find { |element| point.inside_rect?(element) }
end

# function to find the next element in a given direction
def find_element_in_direction(elements, origin_element, direction)
	dx = 0
	dy = 0

	if direction == :left
		dx = -1
	elsif direction == :right
		dx = 1
	elsif direction == :up
		dy = 1
	elsif direction == :down
		dy = -1
	end

	Geometry.rect_navigate(
		rect: origin_element,
    rects: elements,
    left_right: dx,
    up_down: dy
		# wrap_x, wrap_y
	)
end

def get_next_selected_element(args, controls, elements)
	# if a control is directly navigating to an element, return that element
	# TODO

	next_element = nil
	if controls.up
		next_element = find_element_in_direction(elements, args.state.selected, :up)
	end
	if controls.down
		next_element = find_element_in_direction(elements, args.state.selected, :down)
	end
	if controls.left
		next_element = find_element_in_direction(elements, args.state.selected, :left)
	end
	if controls.right
		next_element = find_element_in_direction(elements, args.state.selected, :right)
	end

	if controls.exploring
		next_element = get_element_at_point(elements, args.inputs.mouse)
	end

	return next_element
end
