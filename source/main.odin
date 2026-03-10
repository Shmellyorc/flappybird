package game

import rl "vendor:raylib"

GAME_NAME :: "Flappin Birb"
VIEWPORT_WIDTH :: 144
VIEWPORT_HEIGHT :: 256
WINDOW_WIDTH :: VIEWPORT_WIDTH * SCALE
WINDOW_HEIGHT :: VIEWPORT_HEIGHT * SCALE
DEBUG_DRAW :: false
SCALE :: 4.0

NEW_SCORE_RECT :: rl.Rectangle{146, 245, 16, 7}
COPYRIGHT_RECT :: rl.Rectangle{358, 0, 95, 7}

BG_RECT :: rl.Rectangle{0, 0, 144, 245}
BG_POS :: rl.Vector2{0, 0}
BG_SPEED :: 5.0

FLOOR_RECT :: rl.Rectangle{146, 0, 154, 56}
FLOOR_POS :: rl.Vector2{0, VIEWPORT_HEIGHT - (FLOOR_RECT.height / 2)}
FLOOR_SPEED :: 20.0

BIRD_POS :: rl.Vector2{25, 110}
BIRD_GRAVITY :: 10.0
BIRD_JUMP_FORCE :: -2.0
BIRD_MAX_VELOCITY :: 20.0

TAP_RECT :: rl.Rectangle{171, 122, 40, 49}
GETREADY_RECT :: rl.Rectangle{146, 221, 87, 22}
FLAPPYBIRD_RECT :: rl.Rectangle{146, 173, 96, 22}

GAMEOVER_TITLE_RECT :: rl.Rectangle{146, 199, 94, 19}
GAMEOVER_WINDOW_RECT :: rl.Rectangle{146, 58, 113, 58}
GAMEOVER_BUTTON :: rl.Rectangle{246, 118, 40, 14}

COIN_COPPER_RECT :: rl.Rectangle{298, 230, 22, 22}
COIN_SILVER_RECT :: rl.Rectangle{266, 229, 22, 22}
COIN_PLAT_RECT :: rl.Rectangle{220, 144, 22, 22}
COIN_GOLD_RECT :: rl.Rectangle{242, 229, 22, 22}

PIPE_TOP_RECT :: rl.Rectangle{302, 0, PIPE_WIDTH, 158}
PIPE_BOTTOM_RECT :: rl.Rectangle{330, 0, PIPE_WIDTH, 158}
PIPE_WIDTH :: 26
PIPE_SPEED :: 20.0
PIPE_GAP_HEIGHT :: 50

run: bool
texture: rl.Texture
state: GameState
camera: rl.Camera2D

init :: proc() {
	run = true
	rl.SetConfigFlags({.WINDOW_RESIZABLE, .VSYNC_HINT})
	rl.InitWindow(WINDOW_WIDTH, WINDOW_HEIGHT, GAME_NAME)

	texture = rl.LoadTexture("assets/sheet.png")
	camera = rl.Camera2D {
		zoom = SCALE,
	}

	rl.SetWindowMonitor(0)
	rl.SetTargetFPS(60)

	state = state_create()
}

update :: proc() {
	state_input(&state, camera)
	state_update(&state)

	rl.BeginDrawing()
	rl.ClearBackground(rl.SKYBLUE)

	rl.BeginMode2D(camera)
	state_draw(&state)
	rl.EndMode2D()

	rl.EndDrawing()

	// Anything allocated using temp allocator is invalid after this.
	free_all(context.temp_allocator)
}

shutdown :: proc() {
	state_destroy(&state)
	rl.UnloadTexture(texture)

	rl.CloseWindow()
}

should_run :: proc() -> bool {
	when ODIN_OS != .JS {
		// Never run this proc in browser. It contains a 16 ms sleep on web!
		if rl.WindowShouldClose() {
			run = false
		}
	}

	return run
}

// In a web build, this is called when browser changes size. Remove the
// `rl.SetWindowSize` call if you don't want a resizable game.
parent_window_size_changed :: proc(w, h: int) {
	// rl.SetWindowSize(c.int(w), c.int(h))
}
