package game

import rl "vendor:raylib"

Pipe :: struct {
	pos:    rl.Vector2,
	src:    [2]rl.Rectangle,
	bounds: [2]rl.Rectangle,
	hit:    rl.Rectangle,
	scored: bool,
}

PipeManager :: struct {
	pipes:   [dynamic]Pipe,
	texture: rl.Texture2D,
	started: bool,
	delay:   f32,
}

pipe_manager_create :: proc() -> PipeManager {
	p := PipeManager {
		pipes   = make([dynamic]Pipe),
		texture = rl.LoadTexture("assets/sheet.png"),
	}

	return p
}

pipe_manager_create_pipe :: proc(pos_x: f32) -> Pipe {
	gap_center_y := f32(
		rl.GetRandomValue(PIPE_GAP_HEIGHT / 2 + 50, VIEWPORT_HEIGHT - PIPE_GAP_HEIGHT / 2 - 50),
	)

	src_rects := [2]rl.Rectangle{PIPE_TOP_RECT, PIPE_BOTTOM_RECT}

	top_y := gap_center_y - PIPE_GAP_HEIGHT / 2 - PIPE_TOP_RECT.height
	bottom_y := gap_center_y + PIPE_GAP_HEIGHT / 2

	bounds_rects := [2]rl.Rectangle {
		{x = pos_x, y = top_y, width = PIPE_TOP_RECT.width, height = PIPE_TOP_RECT.height},
		{
			x = pos_x,
			y = bottom_y,
			width = PIPE_BOTTOM_RECT.width,
			height = PIPE_BOTTOM_RECT.height,
		},
	}

	hit_rect := rl.Rectangle {
		x      = pos_x,
		y      = gap_center_y - PIPE_GAP_HEIGHT / 2,
		width  = PIPE_WIDTH,
		height = PIPE_GAP_HEIGHT,
	}

	return Pipe {
		pos = {pos_x, gap_center_y},
		src = src_rects,
		bounds = bounds_rects,
		hit = hit_rect,
	}
}

pipe_manager_start :: proc(this: ^PipeManager) {
	new_pipe := pipe_manager_create_pipe(VIEWPORT_WIDTH)
	append(&this.pipes, new_pipe)

	this.started = true
}
pipe_manager_stop :: proc(this: ^PipeManager) {this.started = false}

pipe_manager_update :: proc(this: ^PipeManager) {
	if !this.started {
		return
	}

	for &pipe in this.pipes {
		pipe.pos.x -= FLOOR_SPEED * rl.GetFrameTime()

		pipe.bounds[0].x = pipe.pos.x
		pipe.bounds[1].x = pipe.pos.x
		pipe.hit.x = pipe.pos.x
	}

	if this.delay >= 5.0 {
		new_pipe := pipe_manager_create_pipe(VIEWPORT_WIDTH)
		append(&this.pipes, new_pipe)

		this.delay -= 5.0
	} else {
		this.delay += rl.GetFrameTime()
	}

	for index := len(this.pipes) - 1; index >= 0; index -= 1 {
		if this.pipes[index].pos.x + PIPE_WIDTH < 0 {
			unordered_remove(&this.pipes, index)
		}
	}
}

pipe_manager_draw :: proc(this: PipeManager) {
	for pipe in this.pipes {
		rl.DrawTextureRec(
			this.texture,
			pipe.src[0],
			{pipe.bounds[0].x, pipe.bounds[0].y},
			rl.WHITE,
		)
		rl.DrawTextureRec(
			this.texture,
			pipe.src[1],
			{pipe.bounds[1].x, pipe.bounds[1].y},
			rl.WHITE,
		)

		if DEBUG_DRAW {
			rl.DrawRectangleLines(
				i32(pipe.bounds[0].x),
				i32(pipe.bounds[0].y),
				i32(pipe.bounds[0].width),
				i32(pipe.bounds[0].height),
				rl.RED,
			)
			rl.DrawRectangleLines(
				i32(pipe.bounds[1].x),
				i32(pipe.bounds[1].y),
				i32(pipe.bounds[1].width),
				i32(pipe.bounds[1].height),
				rl.RED,
			)
			rl.DrawRectangleLines(
				i32(pipe.hit.x),
				i32(pipe.hit.y),
				i32(pipe.hit.width),
				i32(pipe.hit.height),
				rl.RED,
			)
		}
	}
}

pipe_manager_destroy :: proc(this: ^PipeManager) {
	this.started = false

	delete(this.pipes)
}

pipe_manager_reset :: proc(this: ^PipeManager) {
	if this.started {
		this.started = false
	}

	this.delay = 0
	clear(&this.pipes)
}

has_colllided_pipe :: proc(this: PipeManager, bird: ^Bird) -> bool {
	if !this.started {
		return false
	}

	for pipe in this.pipes {
		hit_top, hit_bottom :=
			rl.CheckCollisionCircleRec(bird.pos, bird.radius, pipe.bounds[0]),
			rl.CheckCollisionCircleRec(bird.pos, bird.radius, pipe.bounds[1])

		if hit_top || hit_bottom {
			return true
		}
	}

	return false
}
