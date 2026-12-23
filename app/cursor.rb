###############################################################################
# this file is for drawing a fat border around whatever element is selected
###############################################################################

def draw_cursor(args)
  args.state.clock ||= 0
  if args.state.cursor_should_animate
    args.state.clock = 0
    args.state.cursor_should_animate = false
  end
  smooth_percent = Easing.smooth_start(
    start_at: 0,
    end_at: 6,
    tick_count: args.state.clock,
    power: 5
  )

	cursor_gap = 3
  cursor_width = 6

  # if we don't have a selection (e.g. on confirmation phases) draw nothing
  if args.state.selected.nil?
    return
  end

	# todo - make configurable
  cursor_color = { r: 84, g: 107, b: 207 }

  prev = args.state.previous_selected
  new = args.state.selected

  y = (prev.y * (1 - smooth_percent)) + (new.y * smooth_percent)
  x = (prev.x * (1 - smooth_percent)) + (new.x * smooth_percent)
  w = (prev.w * (1 - smooth_percent)) + (new.w * smooth_percent)
  h = (prev.h * (1 - smooth_percent)) + (new.h * smooth_percent)

  # top edge
  args.outputs.sprites << {
    x: x - (cursor_width + cursor_gap),
    y: y + h + cursor_gap,
    w: w + ((cursor_width + cursor_gap)*2),
    h: cursor_width,
    path: :solid,
    **cursor_color
  }

  # bottom edge
  args.outputs.sprites << {
    x: x - (cursor_width + cursor_gap),
    y: y - (cursor_width + cursor_gap),
    w: w + ((cursor_width + cursor_gap)*2),
    h: cursor_width,
    path: :solid,
    **cursor_color
  }

  # left edge
  args.outputs.sprites << {
    x: x - (cursor_width + cursor_gap),
    y: y - (cursor_width + cursor_gap),
    w: cursor_width,
    h: h + (cursor_width + cursor_gap)*2,
    path: :solid,
    **cursor_color
  }

  # right edge
  args.outputs.sprites << {
    x: x + w + cursor_gap,
    y: y - (cursor_width + cursor_gap),
    w: cursor_width,
    h: h + (cursor_width + cursor_gap)*2,
    path: :solid,
    **cursor_color
  }

  # update clock for cursor animation
  args.state.clock += 1
  # if args.state.clock > 60
  #   args.state.clock = 0
  # end
end
