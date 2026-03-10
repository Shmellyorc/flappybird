package game

import rl "vendor:raylib"

BirbState :: enum {
	MENU,
	GAME,
	GAMEOVER,
}

GameState :: struct {
	mode:       BirbState,
	game:       Game,
	texture:    rl.Texture2D,
	font_small: rl.Font,
	font_large: rl.Font,
	score:      i32,
	best_score: i32,
	new_score:  bool,

	// game over:
	button_mm:  rl.Rectangle,
}


state_create :: proc() -> GameState {
	fm_image := rl.LoadImage("assets/font_small.png")
	defer rl.UnloadImage(fm_image)

	fl_image := rl.LoadImage("assets/font_big.png")
	defer rl.UnloadImage(fl_image)

	return GameState {
		mode = .MENU,
		texture = rl.LoadTexture("assets/sheet.png"),
		game = create_game(),
		font_small = rl.LoadFontFromImage(fm_image, rl.MAGENTA, '0'),
		font_large = rl.LoadFontFromImage(fl_image, rl.MAGENTA, '0'),
	}
}

state_destroy :: proc(this: ^GameState) {game_destroy(&this.game)}

state_draw :: proc(this: ^GameState) {
	game_draw(&this.game)

	switch this.mode {
	case .MENU:
		p0 := rl.Vector2{center_rect_width(FLAPPYBIRD_RECT), 50}
		p1 := rl.Vector2 {
			center_rect_width(GETREADY_RECT),
			VIEWPORT_HEIGHT - (GETREADY_RECT.height + 60),
		}
		p2 := center_rect(TAP_RECT)
		rl.DrawTextureRec(this.texture, FLAPPYBIRD_RECT, p0, rl.WHITE)
		rl.DrawTextureRec(this.texture, GETREADY_RECT, p1, rl.WHITE)
		rl.DrawTextureRec(this.texture, TAP_RECT, p2, rl.WHITE)

		rl.DrawTextureRec(
			this.texture,
			COPYRIGHT_RECT,
			{(VIEWPORT_WIDTH - COPYRIGHT_RECT.width) / 2, VIEWPORT_HEIGHT - 25},
			rl.WHITE,
		)

	case .GAME:
		score_text := rl.TextFormat("%v", this.score)
		score_size := rl.MeasureTextEx(this.font_large, score_text, 10, 1)
		score_pos := rl.Vector2{(f32(VIEWPORT_WIDTH) - score_size.x) / 2, 20}
		rl.DrawTextEx(this.font_large, score_text, score_pos, 10, 1, rl.WHITE)

	case .GAMEOVER:
		p0 := rl.Vector2{center_rect_width(GAMEOVER_TITLE_RECT), 50}
		p1 := center_rect(GAMEOVER_WINDOW_RECT)
		coin_pos := p1 + rl.Vector2{13, 21}
		score_pos := p1 + rl.Vector2{81, 17}
		score_best_pos := p1 + rl.Vector2{81, 38}

		rl.DrawTextureRec(this.texture, GAMEOVER_TITLE_RECT, p0, rl.WHITE)
		rl.DrawTextureRec(this.texture, GAMEOVER_WINDOW_RECT, p1, rl.WHITE)

		ok, src := update_coin(this)
		if ok {
			rl.DrawTextureRec(this.texture, src, coin_pos, rl.WHITE)
		}

		if this.new_score {
			p2 := rl.Vector2{score_best_pos.x - 20, score_best_pos.y}
			rl.DrawTextureRec(this.texture, NEW_SCORE_RECT, p2, rl.WHITE)
		}

		rl.DrawTextEx(
			this.font_small,
			rl.TextFormat("%4i", this.score),
			score_pos,
			7,
			-1,
			rl.WHITE,
		)
		rl.DrawTextEx(
			this.font_small,
			rl.TextFormat("%4i", this.best_score),
			score_best_pos,
			7,
			-1,
			rl.WHITE,
		)
		rl.DrawTexturePro(this.texture, GAMEOVER_BUTTON, this.button_mm, {0, 0}, 0, rl.WHITE)
	}
}

state_update :: proc(this: ^GameState) {
	game_update(&this.game)

	#partial switch this.mode {

	case .GAME:
		update_score(&this.game.pipes, &this.game.bird, &this.score)

		if !this.game.start {
			this.new_score = false
			if this.score > this.best_score {
				this.best_score = this.score
				this.new_score = true
			}

			this.mode = .GAMEOVER
		}

	case .GAMEOVER:
		button_pos := rl.Vector2 {
			center_rect_width(GAMEOVER_BUTTON),
			VIEWPORT_HEIGHT - (GAMEOVER_BUTTON.height + 60),
		}
		this.button_mm = rl.Rectangle {
			button_pos.x,
			button_pos.y,
			GAMEOVER_BUTTON.width,
			GAMEOVER_BUTTON.height,
		}
	}
}

state_input :: proc(this: ^GameState, camera: rl.Camera2D) {
	#partial switch this.mode {

	case .MENU:
		if accept_key() {
			bird_start(&this.game.bird)
			pipe_manager_start(&this.game.pipes)
			this.mode = .GAME
			this.score = 0
		}

	case .GAMEOVER:
		mouse_world := rl.GetScreenToWorld2D(rl.GetMousePosition(), camera)

		if rl.IsMouseButtonPressed(.LEFT) &&
		   rl.CheckCollisionPointRec(mouse_world, this.button_mm) {
			game_reset(&this.game)

			this.mode = .MENU
		}
	}
}

update_score :: proc(this: ^PipeManager, bird: ^Bird, score: ^i32) {
	if !this.started {
		return
	}

	for &pipe in this.pipes {
		if pipe.scored {
			continue
		}

		bird_passed := bird.pos.x > pipe.hit.x + pipe.hit.width

		if bird_passed {
			score^ += 1
			pipe.scored = true
		}
	}
}

update_coin :: proc(this: ^GameState) -> (exists: bool, src: rl.Rectangle) {
	switch this.best_score {
	case 1 ..< 5:
		return true, COIN_COPPER_RECT
	case 6 ..< 10:
		return true, COIN_SILVER_RECT
	case 11 ..< 20:
		return true, COIN_PLAT_RECT
	case 21 ..< 9999:
		return true, COIN_GOLD_RECT
	case:
		return false, {}
	}
}
