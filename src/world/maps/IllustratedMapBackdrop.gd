extends Node2D
class_name IllustratedMapBackdrop

## Outdoor backdrop for Village / Forest / Beach.
## Stage C: Kenney Tiny Town (+ Roguelike water on the farm atlas) stamped at 64px.
## Mine keeps a light vector fill. House inner floor uses wood_floor.png.

@export_enum("village", "forest", "beach", "mine", "house") var map_style: String = "village"

const OUTER_RECT := Rect2(-1400, -900, 4200, 3000)
const CELL := 64.0
# Beach bush row along the north edge; the exit gap skips top-left x -104, -8, 88 (centers -72, 24, 120).
const BEACH_BUSH_X_START := -200
const BEACH_BUSH_X_END := 900
const BEACH_BUSH_X_STEP := 96
const BEACH_BUSH_Y := -80.0
const BEACH_BUSH_SKIP_X := [-104, -8, 88]

const TEX_GRASS := preload("res://assets/tiles/kenney/decor/grass_64.png")
const TEX_GRASS2 := preload("res://assets/tiles/kenney/decor/grass2_64.png")
const TEX_DIRT := preload("res://assets/tiles/kenney/decor/dirt_64.png")
const TEX_STONE := preload("res://assets/tiles/kenney/decor/path_stone_64.png")
const TEX_TREE := preload("res://assets/tiles/kenney/decor/tree_64x192.png")
const TEX_TREE_ROUND := preload("res://assets/tiles/kenney/decor/tree_round_192.png")
const TEX_BUSH := preload("res://assets/tiles/kenney/decor/bush_64.png")
const TEX_WELL := preload("res://assets/tiles/kenney/decor/well_64.png")
const TEX_FENCE_H := preload("res://assets/tiles/kenney/decor/fence_h.png")
const TEX_FENCE_V := preload("res://assets/tiles/kenney/decor/fence_v.png")
const TEX_HOUSE_STONE := preload("res://assets/tiles/kenney/decor/house_stone_192.png")
const TEX_HOUSE_TAN := preload("res://assets/tiles/kenney/decor/house_tan_192.png")
const TEX_HOUSE_RED := preload("res://assets/tiles/kenney/decor/house_red_192.png")
const TEX_FLOWER := preload("res://assets/tiles/kenney/decor/flower_64.png")
const BEACH_SHEET := preload("res://assets/tiles/kenney/roguelikeSheet_transparent.png")
const BEACH_STRIDE := 17
const TEX_SAND_A := preload("res://assets/tiles/kenney/beach_x4/shore_sand_a.png")
const TEX_SAND_B := preload("res://assets/tiles/kenney/beach_x4/shore_sand_b.png")
const TEX_SEA_A := preload("res://assets/tiles/kenney/beach_x4/shore_sea_a.png")
const TEX_SEA_B := preload("res://assets/tiles/kenney/beach_x4/shore_sea_b.png")
const TEX_WOOD_FLOOR := preload("res://assets/sprites/tiles/wood_floor.png")

var _sheet_cache: Dictionary = {}
var _wood_floor_main: AtlasTexture
var _wood_floor_alt: AtlasTexture


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Keep the scene node name (IllustratedBackdrop); tests and maps look it up.
	z_index = -100
	queue_redraw()


func setup(style: String) -> void:
	map_style = style
	z_index = -100
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()


func _draw() -> void:
	match map_style:
		"forest":
			_draw_forest()
		"beach":
			_draw_beach()
		"mine":
			_draw_mine_fallback()
		"house":
			_draw_house_fallback()
		_:
			_draw_village()


func _stamp(tex: Texture2D, pos: Vector2, size: Vector2 = Vector2.ZERO) -> void:
	if tex == null:
		return
	var s := size if size != Vector2.ZERO else Vector2(tex.get_width(), tex.get_height())
	draw_texture_rect(tex, Rect2(pos, s), false)


func _fill_tiles(tex: Texture2D, rect: Rect2, alt: Texture2D = null) -> void:
	var x0 := int(floor(rect.position.x / CELL)) * int(CELL)
	var y0 := int(floor(rect.position.y / CELL)) * int(CELL)
	var x1 := int(ceil((rect.position.x + rect.size.x) / CELL)) * int(CELL)
	var y1 := int(ceil((rect.position.y + rect.size.y) / CELL)) * int(CELL)
	var gy := y0
	while gy < y1:
		var gx := x0
		while gx < x1:
			var use_alt := alt != null and ((gx + gy) / int(CELL)) % 5 == 0
			_stamp(alt if use_alt else tex, Vector2(gx, gy), Vector2(CELL, CELL))
			gx += int(CELL)
		gy += int(CELL)


func _path_h(y: float, x0: float, x1: float, tex: Texture2D = TEX_DIRT) -> void:
	var x := x0
	while x < x1:
		_stamp(tex, Vector2(x, y), Vector2(CELL, CELL))
		x += CELL


func _path_v(x: float, y0: float, y1: float, tex: Texture2D = TEX_DIRT) -> void:
	var y := y0
	while y < y1:
		_stamp(tex, Vector2(x, y), Vector2(CELL, CELL))
		y += CELL


func _draw_village() -> void:
	_fill_tiles(TEX_GRASS, OUTER_RECT, TEX_GRASS2)
	# Roads through the square.
	_path_h(256.0, -320.0, 1200.0)
	_path_h(512.0, 64.0, 1024.0)
	_path_v(384.0, -256.0, 960.0)
	# Plaza (centered on well at ~420,320)
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			_stamp(TEX_STONE, Vector2(388 + dx * CELL, 288 + dy * CELL), Vector2(CELL, CELL))
	# Center matches authored VillageWell global (420, 320).
	_stamp(TEX_WELL, Vector2(388, 288), Vector2(CELL, CELL))
	# Houses
	_stamp(TEX_HOUSE_STONE, Vector2(32, -32), Vector2(192, 192))
	_stamp(TEX_HOUSE_TAN, Vector2(520, -48), Vector2(192, 192))
	_stamp(TEX_HOUSE_RED, Vector2(760, 360), Vector2(192, 192))
	_stamp(TEX_HOUSE_STONE, Vector2(16, 600), Vector2(192, 192))
	# Short fence accents beside houses (not wrapping the well like benches).
	for i in range(3):
		_stamp(TEX_FENCE_H, Vector2(96 + i * CELL, 160), Vector2(CELL, CELL))
		_stamp(TEX_FENCE_H, Vector2(700 + i * CELL, 160), Vector2(CELL, CELL))
	# Trees around the edge
	for pos in [
		Vector2(-48, 0), Vector2(-32, 220), Vector2(-40, 500), Vector2(-48, 780),
		Vector2(1080, 20), Vector2(1100, 240), Vector2(1090, 500), Vector2(1110, 780),
		Vector2(160, -96), Vector2(880, -80), Vector2(608, 640), Vector2(740, 820)
	]:
		_stamp(TEX_TREE, pos)
	for pos in [Vector2(320, 200), Vector2(480, 200), Vector2(240, 560), Vector2(560, 560)]:
		_stamp(TEX_FLOWER, pos, Vector2(CELL, CELL))


func _draw_forest() -> void:
	_fill_tiles(TEX_GRASS2, OUTER_RECT, TEX_GRASS)
	_path_h(320.0, -256.0, 1120.0)
	_path_v(384.0, -160.0, 960.0)
	# Dense trees
	for x in range(-100, 1150, 120):
		_stamp(TEX_TREE, Vector2(x, 0))
		_stamp(TEX_TREE_ROUND, Vector2(x + 40, 720), Vector2(128, 128))
	for y in range(100, 780, 130):
		_stamp(TEX_TREE, Vector2(0, y))
		_stamp(TEX_TREE, Vector2(1040, y))
	for pos in [Vector2(220, 220), Vector2(600, 240), Vector2(280, 540), Vector2(640, 580)]:
		_stamp(TEX_BUSH, pos, Vector2(CELL, CELL))
		_stamp(TEX_FLOWER, pos + Vector2(48, 16), Vector2(CELL, CELL))


func _sheet_tile(cell: Vector2i) -> Texture2D:
	# The sheet's 1px separation is transparent. An AtlasTexture region shares that
	# edge with the next cell; past world x=512 the canvas sampler steps onto it and
	# the clear color shows up as a vertical seam. A clamped 64px texture does not.
	var key := cell.x + cell.y * BeachTilesetBuilder.COLUMNS
	if not _sheet_cache.has(key):
		var src := BEACH_SHEET.get_image()
		var tile := Image.create(16, 16, false, src.get_format())
		var origin := Vector2i(cell.x * BEACH_STRIDE, cell.y * BEACH_STRIDE)
		tile.blit_rect(src, Rect2i(origin, Vector2i(16, 16)), Vector2i.ZERO)
		tile.resize(64, 64, Image.INTERPOLATE_NEAREST)
		_sheet_cache[key] = ImageTexture.create_from_image(tile)
	return _sheet_cache[key]


func _draw_beach() -> void:
	# Water pixels start at y=80 (pool-top row at y=64: first 4 source px are sand).
	# Sand and sea are the pre-cut 64px tiles. Sheet cell (0,1) is not used (grass corner).
	# The 3x3 pool edge (cols 10-12, rows 7-9) sits on the row at y=64.
	const SHORE_Y := 64.0
	const SAND_TOP := -448.0
	_fill_tiles(TEX_SAND_A, Rect2(-1400, SAND_TOP, 4200, SHORE_Y + CELL - SAND_TOP), TEX_SAND_B)
	_fill_tiles(TEX_SEA_A, Rect2(-1400, SHORE_Y + CELL, 4200, OUTER_RECT.end.y - (SHORE_Y + CELL)), TEX_SEA_B)
	# Grass only farther inland (north), not the whole map.
	_fill_tiles(TEX_GRASS, Rect2(-1400, -900, 4200, 500), TEX_GRASS2)
	# Exit gap: skip bushes at top-left -104, -8, and 88 (centers -72, 24, and 120).
	for r in beach_bush_rects():
		_stamp(TEX_BUSH, r.position, r.size)
	_draw_shore_edge(SHORE_Y)



static func beach_bush_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for x in range(BEACH_BUSH_X_START, BEACH_BUSH_X_END, BEACH_BUSH_X_STEP):
		if x in BEACH_BUSH_SKIP_X:
			continue
		rects.append(Rect2(x, BEACH_BUSH_Y, CELL, CELL))
	return rects


func _draw_shore_edge(y: float) -> void:
	# 64px shore strips. Alternate a/b along the row; no corner cells.
	var edge_a := preload("res://assets/tiles/kenney/beach_x4/shore_edge_a.png")
	var edge_b := preload("res://assets/tiles/kenney/beach_x4/shore_edge_b.png")
	var x0 := int(floor(OUTER_RECT.position.x / CELL)) * int(CELL)
	var x1 := int(ceil(OUTER_RECT.end.x / CELL)) * int(CELL)
	var x := x0
	var index := 0
	while x < x1:
		_stamp(edge_a if index % 2 == 0 else edge_b, Vector2(x, y), Vector2(CELL, CELL))
		x += int(CELL)
		index += 1


func _draw_mine_fallback() -> void:
	draw_rect(OUTER_RECT, Color("#2b2f38"))
	draw_rect(Rect2(-200, -120, 1400, 900), Color("#3a414d"))


func _house_wood_tiles() -> Array:
	if _wood_floor_main == null:
		_wood_floor_main = AtlasTexture.new()
		_wood_floor_main.atlas = TEX_WOOD_FLOOR
		_wood_floor_main.region = Rect2(0, 0, 64, 64)
		_wood_floor_main.filter_clip = true
		_wood_floor_alt = AtlasTexture.new()
		_wood_floor_alt.atlas = TEX_WOOD_FLOOR
		_wood_floor_alt.region = Rect2(64, 0, 64, 64)
		_wood_floor_alt.filter_clip = true
	return [_wood_floor_main, _wood_floor_alt]


func _draw_house_fallback() -> void:
	# Outer ring stays the wall tone. Inner cells are the wood sheet (nearest on this node).
	draw_rect(OUTER_RECT, Color("#c4a882"))
	var tiles: Array = _house_wood_tiles()
	_fill_tiles(tiles[0], Rect2(80, 80, 960, 640), tiles[1])
