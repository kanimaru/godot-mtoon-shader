// UV Tile Discard, after Poiyomi's "UV Tile Discard" (also called UDIM Discard), with its
// property names, so an avatar set up for it elsewhere keeps its toggles:
// https://www.poiyomi.com/special-fx/uv-tile-discard
//
// The discard UV map is a grid of 4x4 tiles, U and V from 0 to 4, tile "col,row" covering
// U in [col, col + 1) and V in [row, row + 1), V counted up as in Blender and Unity. Every
// tile has a toggle, _UDIMDiscardRow{row}_{col}; a face on a tile whose toggle is on is not
// drawn. Tile 0,0 holds the normal UVs, so put the faces to hide on another tile, best on a
// UV map of their own: Godot gives a vertex shader UV and UV2 only, so _UDIMDiscardUV picks
// one of those two (glTF TEXCOORD_1, Blender's second UV map, arrives as UV2). A surface
// without the chosen map reads (0, 0) there, which is tile 0,1: its toggle hides that whole
// surface.
//
// Vertex mode collapses the face's vertices into one point, so nothing of it rasterises or
// casts a shadow; a face must then lie wholly inside its tile, vertices included (put the
// faces at the tile's centre). Pixel mode discards fragment by fragment, exact at any edge,
// at the cost of a discard in the fragment shader.
//
// Use (Godot lets only vertex() write a varying):
//   vertex(), before UV is changed: udim_discard_uv = udim_discard_pick(UV, UV2);
//   vertex(), at its end:           if (udim_discard_vertex(udim_discard_uv)) { VERTEX = vec3(0.0); }
//   fragment():                     if (udim_discard_pixel(udim_discard_uv)) { discard; }

group_uniforms UDIMDiscard;
uniform float _EnableUDIMDiscardOptions : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform int _UDIMDiscardUV : hint_enum("UV0", "UV1") = 0;
uniform int _UDIMDiscardMode : hint_enum("Vertex", "Pixel") = 0;
uniform float _UDIMDiscardRow3_0 : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform float _UDIMDiscardRow3_1 : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform float _UDIMDiscardRow3_2 : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform float _UDIMDiscardRow3_3 : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform float _UDIMDiscardRow2_0 : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform float _UDIMDiscardRow2_1 : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform float _UDIMDiscardRow2_2 : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform float _UDIMDiscardRow2_3 : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform float _UDIMDiscardRow1_0 : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform float _UDIMDiscardRow1_1 : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform float _UDIMDiscardRow1_2 : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform float _UDIMDiscardRow1_3 : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform float _UDIMDiscardRow0_0 : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform float _UDIMDiscardRow0_1 : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform float _UDIMDiscardRow0_2 : hint_range(0.0, 1.0, 1.0) = 0.0;
uniform float _UDIMDiscardRow0_3 : hint_range(0.0, 1.0, 1.0) = 0.0;
group_uniforms;

varying vec2 udim_discard_uv;

vec2 udim_discard_pick(vec2 uv, vec2 uv2) {
	return _UDIMDiscardUV == 1 ? uv2 : uv;
}

bool udim_discard_tile(vec2 uv) {
	if (_EnableUDIMDiscardOptions < 0.5) {
		return false;
	}
	// Godot's V runs down: Blender's v is 1 - y.
	ivec2 tile = ivec2(floor(vec2(uv.x, 1.0 - uv.y)));
	if (any(lessThan(tile, ivec2(0))) || any(greaterThan(tile, ivec2(3)))) {
		return false;
	}
	float toggles[16] = float[16](
		_UDIMDiscardRow0_0, _UDIMDiscardRow0_1, _UDIMDiscardRow0_2, _UDIMDiscardRow0_3,
		_UDIMDiscardRow1_0, _UDIMDiscardRow1_1, _UDIMDiscardRow1_2, _UDIMDiscardRow1_3,
		_UDIMDiscardRow2_0, _UDIMDiscardRow2_1, _UDIMDiscardRow2_2, _UDIMDiscardRow2_3,
		_UDIMDiscardRow3_0, _UDIMDiscardRow3_1, _UDIMDiscardRow3_2, _UDIMDiscardRow3_3);
	return toggles[tile.y * 4 + tile.x] > 0.5;
}

bool udim_discard_vertex(vec2 uv) {
	return _UDIMDiscardMode == 0 && udim_discard_tile(uv);
}

bool udim_discard_pixel(vec2 uv) {
	return _UDIMDiscardMode == 1 && udim_discard_tile(uv);
}
