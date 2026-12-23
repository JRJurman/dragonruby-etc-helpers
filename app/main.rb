if GTK.platform?(:web)
  DR.dlopen "boot"
  DR.dlopen "canvas"
end
if GTK.platform?(:android)
  DR.dlopen "android_context"
end
DR.dlopen "eclair"

# build hook for bundling eclair in iOS
require 'tools/ios_eclair_hook.rb' if GTK.platform?(:macos) && !GTK.production?

require 'app/ui.rb'
require 'app/navigation.rb'
require 'app/gestures.rb'

module Main

  def tick args
    # app state
    args.state.selected ||= UI.first
    args.state.textValue ||= "the brown fox"

    args.state.lastReadout ||= ""
    args.state.readout ||= ""

    gesture = resolve_gesture(args)

    # handle input
		if !gesture.empty?
			puts gesture
		end

    pressed_select = args.inputs.keyboard.key_up.enter || args.inputs.controller_one.key_up.a || gesture.double_tap

		should_read = pressed_select

    if should_read
      args.state.readout = args.state.textValue
    end

    # args.inputs handles both controller and keyboard
		pressed_up = args.inputs.key_up.up || gesture.up
		pressed_down = args.inputs.key_up.down || gesture.down
		pressed_left = args.inputs.key_up.left || gesture.left
		pressed_right = args.inputs.key_up.right || gesture.right

    next_element = nil
    if pressed_up
      next_element = find_element_in_direction(UI, args.state.selected, :up)
    end
    if pressed_down
      next_element = find_element_in_direction(UI, args.state.selected, :down)
    end
    if pressed_left
      next_element = find_element_in_direction(UI, args.state.selected, :left)
    end
    if pressed_right
      next_element = find_element_in_direction(UI, args.state.selected, :right)
    end

    # if we aren't holding a mouse button down, but we are moving, then this is a hover
    # also check that we aren't in the middle of a gesture
    is_hovering = args.inputs.mouse.moved && !args.inputs.mouse.key_held.left && gesture.empty?

    exploring = gesture.explore || is_hovering

    if exploring
      next_element = get_element_at_point(UI, args.inputs.mouse)
    end

    if next_element
      args.state.selected = next_element
      args.state.readout = next_element.label
    end

    # draw menu controls
    UI.each do | ui_element |
      args.outputs.labels << {
        x: ui_element.x + ui_element.w/2,
        y: ui_element.y + ui_element.h/2,
        w: ui_element.w,
        h: ui_element.h,
        text: ui_element.label,
        anchor_x: 0.5, anchor_y: 0.5,
        size_enum: 6,
      }
      args.outputs.borders << {
        x: ui_element.x,
        y: ui_element.y,
        w: ui_element.w,
        h: ui_element.h,
      }
    end

    # draw current cursor
    args.outputs.borders << {
      x: args.state.selected.x,
      y: args.state.selected.y,
      w: 50,
      h: 50,
      # anchor_x: 0.5, anchor_y: 0.5,
      r: 200, g: 0, b: 0,
    }

    # if we have a new message, read it out!
    if args.state.readout != args.state.lastReadout
      FFI::Eclair.speak(args.state.readout)

      args.state.lastReadout = args.state.readout
    end
  end
end
