###############################################################################
# this file is for drawing a fat border around whatever element is selected
###############################################################################

require 'app/animation.rb'

def draw_cursor(args)
  args.state.cursor ||= {
    id: args.state.selected.id,
    x: args.state.selected.x,
    y: args.state.selected.y,
    h: args.state.selected.h,
    w: args.state.selected.w
  }

	cursor_gap = 3
  cursor_width = 6

  # if we don't have a selection (e.g. on confirmation phases) draw nothing
  if args.state.selected.nil?
    return
  end

  # if the cursor is pointing to a different element id, update & animate it
  if args.state.selected.id != args.state.cursor.id
    animation_speed = 6
    if !args.state.cursor_should_animate
      animation_speed = 1
    end

    async(args) do animate(args.state.cursor, :x, args.state.selected.x, animation_speed, easing: :smooth_start, power: 5) end
    async(args) do animate(args.state.cursor, :y, args.state.selected.y, animation_speed, easing: :smooth_start, power: 5) end
    async(args) do animate(args.state.cursor, :w, args.state.selected.w, animation_speed, easing: :smooth_start, power: 5) end
    async(args) do animate(args.state.cursor, :h, args.state.selected.h, animation_speed, easing: :smooth_start, power: 5) end

    args.state.cursor.id = args.state.selected.id
  end

	# todo - make configurable
  cursor_color = { r: 84, g: 107, b: 207 }

  y = args.state.cursor.y
  x = args.state.cursor.x
  w = args.state.cursor.w
  h = args.state.cursor.h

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
end
