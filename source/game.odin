package game

import rl "vendor:raylib"


Game :: struct {
	bgs:      [dynamic]rl.Vector2,
	floors:   [dynamic]rl.Rectangle,
	texture:  rl.Texture2D,
	bird:     Bird,
	pipes:    PipeManager,
	start:    bool,
}

create_game :: proc() -> Game {
	pipe := pipe_manager_create()
	bird := bird_create(pipe)
	game := Game {
		texture = rl.LoadTexture("assets/sheet.png"),
		bgs     = make([dynamic]rl.Vector2),
		floors  = make([dynamic]rl.Rectangle),
		bird    = bird,
		pipes   = pipe,
		start   = true,
	}

	append(&game.bgs, rl.Vector2{BG_POS.x, BG_POS.y})
	append(&game.bgs, rl.Vector2{BG_POS.x + BG_RECT.width, BG_POS.y})

	append(
		&game.floors,
		rl.Rectangle{FLOOR_POS.x, FLOOR_POS.y, FLOOR_RECT.width, FLOOR_RECT.height},
	)
	append(
		&game.floors,
		rl.Rectangle {
			FLOOR_POS.x + FLOOR_RECT.width,
			FLOOR_POS.y,
			FLOOR_RECT.width,
			FLOOR_RECT.height,
		},
	)

	return game
}

game_update :: proc(this: ^Game) {
	if !this.start {
		return
	}

	if has_collided(this, &this.bird) || has_colllided_pipe(this.pipes, &this.bird) {
		bird_stop(&this.bird)
		this.start = false

		return
	}

	for &bg in this.bgs {
		if bg.x < -BG_RECT.width {
			bg.x += (BG_RECT.width * 2)
		}

		bg.x -= BG_SPEED * rl.GetFrameTime()
	}

	for &floor in this.floors {
		if floor.x < -FLOOR_RECT.width {
			floor.x += (FLOOR_RECT.width * 2)
		}

		floor.x -= FLOOR_SPEED * rl.GetFrameTime()
	}

	bird_update(&this.bird)
	pipe_manager_update(&this.pipes)
}

game_draw :: proc(this: ^Game) {
	for value, _ in this.bgs {
		rl.DrawTextureRec(this.texture, BG_RECT, value, rl.WHITE)
	}

	bird_draw(&this.bird)
	pipe_manager_draw(this.pipes)

	for value in this.floors {
		rl.DrawTexturePro(this.texture, FLOOR_RECT, value, {0, 0}, 0, rl.WHITE)

		if DEBUG_DRAW {
			rl.DrawRectangleLines(
				i32(value.x),
				i32(value.y),
				i32(value.width),
				i32(value.height),
				rl.RED,
			)
		}
	}

	
}

game_destroy :: proc(this: ^Game) {
	bird_destroy(&this.bird)

	delete(this.bgs)
	delete(this.floors)

	rl.UnloadTexture(this.texture)
}

has_collided :: proc(this: ^Game, bird: ^Bird) -> bool {
	for floor in this.floors {
		if (!rl.CheckCollisionCircleRec(bird.pos, bird.radius, floor)) {
			continue
		}

		return true
	}

	return false
}

game_reset :: proc(this: ^Game) {
	this.bird.pos = BIRD_POS
	this.bird.start = false
	this.bird.rot = 0

	anim_manager_play(&this.bird.anim, i8(BirdState.Start), true)
	pipe_manager_reset(&this.pipes)

	this.start = true
}
