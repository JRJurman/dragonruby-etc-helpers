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

module Main

  def tick args
    # app state
    args.state.selected ||= UI.first
    args.state.textValue ||= "the brown fox"

    args.state.lastReadout ||= ""
    args.state.readout ||= ""

	  # handle input
	  controls = resolve_controls(args)

		should_read = controls.confirm

    if should_read
      args.state.readout = args.state.textValue
    end

    next_element = get_next_selected_element(args, controls, UI)
    if next_element && next_element != args.state.selected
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
