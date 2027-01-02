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

require 'app/font_rendering.rb'

UI_FONT = "fonts/Poppins-Bold.ttf"
UI_SIZE = 10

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
    menu_options = UI.filter do | ui_element | ui_element.id end
	  controls = resolve_controls(args, menu_options)

    next_element = get_next_selected_element(args, controls, menu_options)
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
        args.state.readout = "You have selected #{args.state.selected.label}, #{args.state.selected.label} is now enabled"
      else
        args.state.readout = "You have selected #{args.state.selected.label}, #{args.state.selected.label} is now disabled"
      end
    end

    # draw menu controls (elements with ids)
    menu_options.each do | ui_element |
      option_background = { r: 255, g: 255, b: 255 }
      option_color = { r: 0, b: 0, g: 0 }
      if args.state.enabled_options[ui_element.id]
        option_background = { r: 10, g: 10, b: 10 }
        option_color = { r: 255, b: 255, g: 255 }
      end

      args.outputs.labels << {
        x: ui_element.x + ui_element.w/2,
        y: ui_element.y + ui_element.h/2,
        w: ui_element.w,
        h: ui_element.h,
        text: ui_element.label,
        anchor_x: 0.5, anchor_y: 0.5,
        size_enum: UI_SIZE,
        **option_color,
        font: UI_FONT
      }
      args.outputs.sprites << {
        path: :solid,
        x: ui_element.x,
        y: ui_element.y,
        w: ui_element.w,
        h: ui_element.h,
        **option_background
      }
    end

    # draw current cursor
    draw_cursor(args)

    # draw readout
    UI.filter do | ui_element | ui_element.label == 'readout' end
      .each do | ui_element |
        split_readout = split_and_scale_lines_for_box(args.state.readout, ui_element.w, ui_element.h, UI_FONT)
        split_readout.lines.each_with_index do |line, index|
          args.outputs.labels << {
            x: ui_element.x,
            y: ui_element.y + ui_element.h,
            text: line,
            anchor_y: index + 1,
            r: 0, g: 0, b: 0,
            size_px: split_readout.font_size_px,
            font: UI_FONT
          }
        end

        args.outputs.sprites << {
          path: :solid,
          x: ui_element.x,
          y: ui_element.y,
          w: ui_element.w,
          h: ui_element.h,
          r: 255, g: 255, b: 255,
        }
      end

    # if we have a new message, read it out!
    if args.state.readout != args.state.lastReadout
      FFI::Eclair.speak(args.state.readout)

      args.state.lastReadout = args.state.readout
    end
  end
end
