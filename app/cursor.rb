###############################################################################
# this file is for drawing a fat border around whatever element is selected
###############################################################################

def draw_cursor(args)
	cursor_gap = 3
  cursor_width = 6

  # if we don't have a selection (e.g. on confirmation phases) draw nothing
	target_element = args.state.selected
  if target_element.nil?
    return
  end

	# todo - make configurable
  cursor_color = { r: 84, g: 107, b: 207 }

  # top edge
  args.outputs.sprites << {
    x: target_element.x - (cursor_width + cursor_gap),
    y: target_element.y + target_element.h + cursor_gap,
    w: target_element.w + ((cursor_width + cursor_gap)*2),
    h: cursor_width,
    path: :solid,
    **cursor_color
  }

  # bottom edge
  args.outputs.sprites << {
    x: target_element.x - (cursor_width + cursor_gap),
    y: target_element.y - (cursor_width + cursor_gap),
    w: target_element.w + ((cursor_width + cursor_gap)*2),
    h: cursor_width,
    path: :solid,
    **cursor_color
  }

  # left edge
  args.outputs.sprites << {
    x: target_element.x - (cursor_width + cursor_gap),
    y: target_element.y - (cursor_width + cursor_gap),
    w: cursor_width,
    h: target_element.h + (cursor_width + cursor_gap)*2,
    path: :solid,
    **cursor_color
  }

  # right edge
  args.outputs.sprites << {
    x: target_element.x + target_element.w + cursor_gap,
    y: target_element.y - (cursor_width + cursor_gap),
    w: cursor_width,
    h: target_element.h + (cursor_width + cursor_gap)*2,
    path: :solid,
    **cursor_color
  }
end
