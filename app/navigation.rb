###############################################################################
# This file includes helper functions to move the cursor to an element in a
# given direction (so that swiping or press a direction takes the user to an
# element in that direction). This necessitates a list of elements (see ui.rb)
###############################################################################

def get_next_selected_element(args, controls, elements)
	# if a control is directly navigating to an element, return that element
	if controls.direct_navigation
		direct_element = elements.find { |element| element.id == controls.direct_navigation }
		return direct_element
	end

	next_element = nil
	next_element = Geometry.rect_navigate(
		rect: args.state.selected,
		rects: elements,
		left_right: controls.left_right,
		up_down: controls.up_down
	)

	if controls.exploring
		next_element = elements.find { |element| args.inputs.mouse.inside_rect?(element) }
	end

	return next_element
end
