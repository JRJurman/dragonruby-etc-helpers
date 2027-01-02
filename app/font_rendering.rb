###############################################################################
# this file is for drawing text dynamically, namely inside a fixed box;
# this includes wrapping and scaling.
###############################################################################

# this controls how much extra width we can allow when breaking lines
WRAP_SLACK = 1.1

# since this function scales the text, any size can be used
FIXED_SIZE = 0

def split_and_scale_lines_for_box(text, box_w, box_h, font)
	# if we have no text, return early
	return { lines: [], font_size_px: 0 } if text.empty?

	# calculate the width / height for a space in this font
	space_width, space_height = DR.calcstringbox(" ", FIXED_SIZE, font)

	# calc each word width first
	words = text.split(" ")
	word_widths = words.map { |word| DR.calcstringbox(word, FIXED_SIZE, font)[0] }
	total_width, total_height = DR.calcstringbox(text, FIXED_SIZE, font)

	# calc the wrapped text ratio
	text_square_footage = total_width * total_height
	box_ratio = box_w / box_h

	# since the text_square_footage will equal wrap_w * wrap_h
	# and the box_ratio will equal wrap_w / wrap_h
	# then wrap_w squared = square_footage * ratio
	wrap_w = Math.sqrt(text_square_footage * box_ratio)

	# choose either the wrap_w or whatever the longest word was, whichever is higher
	# (also include some slack that can allow words to )
	wrap_w = [wrap_w * WRAP_SLACK, word_widths.max].max

	lines = []
	line_width = 0
	max_line_width = 0

	words.each_with_index do |word, word_index|
		word_width = word_widths[word_index]
		# if this is not our first word, and would go beyond the ratio, add to this line
		# otherwise make a new line
		if line_width > 0 && line_width + word_width + space_width <= wrap_w
			lines.last << " #{word}"
			line_width += word_width + space_width
		else
			lines << "#{word}"
			line_width = word_width
		end

		max_line_width = [line_width, max_line_width].max
	end

	calculated_size_px = 22 + (2 * FIXED_SIZE)

	size_scale = [box_w / max_line_width, box_h / (total_height * lines.length)].min
	size_px = (calculated_size_px * size_scale).floor

	return {
		lines: lines,
		font_size_px: size_px
	}
end
