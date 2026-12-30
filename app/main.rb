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
require 'app/controls.rb'
require 'app/cursor.rb'

module Main

  def tick args
    # app state
    args.state.selected ||= UI.first
    args.state.textValue ||= "the brown fox"
    args.state.mode = :game # :game, remapping, ...

    args.state.lastReadout ||= ""
    args.state.readout ||= ""

    args.state.routines ||= []
    args.state.routines.each { |r| r.resume }
		args.state.routines.select! { |r| r.alive? }

    # mock state for testing confirm
    args.state.enabled_options ||= {}

	  # handle input
	  controls = resolve_controls(args, UI)

    next_element = get_next_selected_element(args, controls, UI)
    should_toggle = nil

    # if next_element is not the currently selected element, navigate to it
    if next_element && next_element != args.state.selected
      # if we aren't actively moving the mouse, animate the cursor movement
      args.state.cursor_should_animate = !controls.exploring
      puts args.state.cursor_should_animate

      args.state.selected = next_element
      args.state.readout = next_element.label
    end

    if controls.confirm
      should_toggle = true
    end

    if should_toggle
      args.state.enabled_options[args.state.selected.id] = !args.state.enabled_options[args.state.selected.id]
      puts args.state.enabled_options
      if args.state.enabled_options[args.state.selected.id]
        args.state.readout = "#{args.state.selected.label} enabled"
      else
        args.state.readout = "#{args.state.selected.label} disabled"
      end
    end

    # draw menu controls
    UI.each do | ui_element |
      if args.state.enabled_options[ui_element.id]
        args.outputs.labels << {
          x: ui_element.x + ui_element.w/2,
          y: ui_element.y + ui_element.h/2,
          w: ui_element.w,
          h: ui_element.h,
          text: ui_element.label,
          anchor_x: 0.5, anchor_y: 0.5,
          size_enum: 6,
          r: 255,
          g: 255,
          b: 255
        }
        args.outputs.sprites << {
          path: :solid,
          x: ui_element.x,
          y: ui_element.y,
          w: ui_element.w,
          h: ui_element.h,
          r: 10,
          g: 10,
          b: 10
        }
      else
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
    end

    # draw current cursor
    draw_cursor(args)

    # if we have a new message, read it out!
    if args.state.readout != args.state.lastReadout
      FFI::Eclair.speak(args.state.readout)

      args.state.lastReadout = args.state.readout
    end
  end
end
