class_name Look
## Colours and button styles shared by every screen.

const INK := Color("3b2063")      # outlines, for art and text
const PANEL := Color("5a3fbf")    # top bar, cards, buttons
const STRIP := Color("4a32a6")    # bottom bar and the darker rows
const CARD := Color(0.23, 0.13, 0.5, 0.72)  # see-through, behind text on the sky
const DIM := Color(0.16, 0.09, 0.36, 0.92)  # behind full-screen panels


static func box(border: Color, bg := PANEL, radius := 24, width := 5) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(width)
	st.set_corner_radius_all(radius)
	return st
