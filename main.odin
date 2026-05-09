package main

import "core:math"
import rl "vendor:raylib"
import "core:fmt"
import "core:strings"

// Iceland-Regular
header_font_data :: #load("assets/fonts/Iceland-Regular.ttf", []u8)
body_font_data   :: #load("assets/fonts/FiraCode-Medium.ttf", []u8)

HEADER_FONT_BASE_SIZE :: 100
BODY_FONT_BASE_SIZE   :: 40

WINDOW_MINIMUM_WIDTH  :: 640
WINDOW_MINIMUM_HEIGHT :: 480

Game :: struct {
	window_width:  i32,
	window_height: i32,
	title:         cstring,
	header_font:   rl.Font,
	body_font:     rl.Font,
	key_bindings: struct {
		close_game: rl.KeyboardKey,
	},
	current_header_size: i32,
	target_header_size:  i32,
	current_body_size:   i32,
	target_body_size:    i32,
}

main :: proc() {
	game := Game {
		window_width        = 800,
		window_height       = 600,
		title               = "Resizable Fonts Demo - Hockey?! & Menu",
		key_bindings        = {close_game = .ESCAPE},
		current_header_size = HEADER_FONT_BASE_SIZE,
		target_header_size  = HEADER_FONT_BASE_SIZE,
		current_body_size   = BODY_FONT_BASE_SIZE,
		target_body_size    = BODY_FONT_BASE_SIZE,
	}

	rl.SetConfigFlags({.WINDOW_RESIZABLE})
	rl.InitWindow(game.window_width, game.window_height, game.title)
	defer rl.CloseWindow()
	rl.SetWindowMinSize(WINDOW_MINIMUM_WIDTH, WINDOW_MINIMUM_HEIGHT)
	rl.SetExitKey(game.key_bindings.close_game)
	rl.SetTargetFPS(rl.GetMonitorRefreshRate(rl.GetCurrentMonitor()))

	load_fonts(&game)

	for !rl.WindowShouldClose() {
		// Header: UP / DOWN
		if rl.IsKeyPressed(.UP) {
			game.target_header_size += 10
		}
		if rl.IsKeyPressed(.DOWN) {
			game.target_header_size -= 10
		}
		game.target_header_size = max(20, min(400, game.target_header_size))

		// Body: LEFT / RIGHT
		if rl.IsKeyPressed(.LEFT) {
			game.target_body_size -= 10
		}
		if rl.IsKeyPressed(.RIGHT) {
			game.target_body_size += 10
		}
		game.target_body_size = max(12, min(200, game.target_body_size))

		// Regenerate fonts when size changes
		if game.target_header_size != game.current_header_size {
			game.current_header_size = game.target_header_size
			reload_header_font(&game, game.current_header_size)
		}
		if game.target_body_size != game.current_body_size {
			game.current_body_size = game.target_body_size
			reload_body_font(&game, game.current_body_size)
		}

		// Drawing
		rl.BeginDrawing()
		rl.ClearBackground({30, 30, 40, 255})

		// Header "Hockey?!" – centered, point‑filtered
		header_text := "Hoickey?!"
		header_size := rl.MeasureTextEx(game.header_font, strings.unsafe_string_to_cstring(header_text), f32(game.current_header_size), 0)
		header_x := math.floor(f32(rl.GetScreenWidth())/2 - header_size.x/2)
		header_y := f32(50)
		rl.DrawTextEx(game.header_font, strings.unsafe_string_to_cstring(header_text), {header_x, header_y}, f32(game.current_header_size), 0, {255, 215, 0, 255})

		// Body menu – centered, point‑filtered
		menu_items := []string{"Play", "Settings", "About", "Quit"}
		line_spacing := f32(game.current_body_size) * 1.5
		total_menu_height := line_spacing * f32(len(menu_items))

		max_width: f32 = 0
		for item in menu_items {
			measure := rl.MeasureTextEx(game.body_font, strings.unsafe_string_to_cstring(item), f32(game.current_body_size), 0)
			if measure.x > max_width {
				max_width = measure.x
			}
		}
		menu_x := f32(rl.GetScreenWidth())/2 - max_width/2
		menu_y := f32(rl.GetScreenHeight())/2 - total_menu_height/2

		for item, i  in menu_items {
			y_pos := menu_y + line_spacing * f32(i)
			color := rl.WHITE
			if i == 0 do color = {100, 255, 100, 255}
			rl.DrawTextEx(game.body_font, strings.unsafe_string_to_cstring(item), {menu_x, y_pos}, f32(game.current_body_size), 0, color)
		}

		// Info panel
		info := fmt.tprintf("Header size: %d  (↑/↓)    Body size: %d  (←/→)", game.current_body_size, game.current_body_size)
		info_y := f32(rl.GetScreenHeight()) - 30
		rl.DrawTextEx(game.body_font, strings.unsafe_string_to_cstring(info), {10, info_y}, 20, 0, {200, 200, 200, 255})

		rl.DrawFPS(5, 5)
		rl.EndDrawing()
	}
}

load_fonts :: proc(game: ^Game) {
	game.header_font = load_font(header_font_data, HEADER_FONT_BASE_SIZE)
	assert(rl.IsFontValid(game.header_font), "Header font is not valid")
	// rl.SetTextureFilter(game.header_font.texture, .BILINEAR)
	game.body_font = load_font(body_font_data, BODY_FONT_BASE_SIZE)
	assert(rl.IsFontValid(game.body_font), "Body font is not valid")
	// rl.SetTextureFilter(game.header_font.texture, .BILINEAR)
}

reload_header_font :: proc(game: ^Game, new_size: i32) {
	if rl.IsFontValid(game.header_font) {
		rl.UnloadFont(game.header_font)
	}
	game.header_font = load_font(header_font_data, int(new_size))
	// rl.SetTextureFilter(game.header_font.texture, .BILINEAR)
	assert(rl.IsFontValid(game.header_font), "Failed to reload header font")
	assert(game.header_font.baseSize == new_size, "Font reload size mismatch")
}

reload_body_font :: proc(game: ^Game, new_size: i32) {
	if rl.IsFontValid(game.body_font) {
		rl.UnloadFont(game.body_font)
	}
	game.body_font = load_font(body_font_data, int(new_size))
	// rl.SetTextureFilter(game.header_font.texture, .BILINEAR)
	assert(rl.IsFontValid(game.body_font), "Failed to reload body font")
}

load_font :: proc(
	file_data: []u8,
	font_size: int,
	codepoints: [^]rune = nil,
	codepoint_count: int = 0,
) -> rl.Font {
	return rl.LoadFontFromMemory(
		fileType = ".ttf",
		fileData = &file_data[0],
		dataSize = i32(len(file_data)),
		fontSize = i32(font_size),
		codepoints = codepoints,
		codepointCount = i32(codepoint_count),
	)
}