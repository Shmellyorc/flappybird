package game

import "core:math"
import rl "vendor:raylib"


Bird :: struct {
	pos:      rl.Vector2,
	radius:   f32,
	rot:      f32,
	bounds:   rl.Rectangle,
	start:    bool,
	velocity: f32,
	pipe:     PipeManager,
	anim:     AnimManager,
}

BirdState :: enum {
	Start,
	Game,
}

bird_create :: proc(pipe: PipeManager) -> Bird {
	texture := rl.LoadTexture("assets/bird.png")

	bird := Bird {
		pos    = BIRD_POS,
		radius = 6,
		pipe   = pipe,
		anim   = anim_manager_create(texture),
	}

	anim_maanger_add(&bird.anim, i8(BirdState.Start), rl.Vector2{17, 12}, {0, 1, 2}, 8, true)
	anim_maanger_add(&bird.anim, i8(BirdState.Game), rl.Vector2{17, 12}, {0, 1, 2}, 12, false)
	anim_manager_play(&bird.anim, i8(BirdState.Start), true)

	return bird
}

bird_destroy :: proc(this: ^Bird) {anim_manager_destory(&this.anim)}

bird_update :: proc(this: ^Bird) {
	anim_manager_update(&this.anim)

	if !this.start {
		return
	}

	this.velocity += BIRD_GRAVITY * rl.GetFrameTime()

	if this.velocity > BIRD_MAX_VELOCITY {
		this.velocity = BIRD_MAX_VELOCITY
	}

	if rl.IsKeyPressed(.SPACE) || rl.IsMouseButtonPressed(.LEFT) {
		this.velocity = BIRD_JUMP_FORCE

		anim_manager_play(&this.anim, i8(BirdState.Game), true)
	}

	this.pos.y += this.velocity

	target_rot := this.velocity * 20.5
	target_rot = clamp(target_rot, -40, 60)

	this.rot = math.lerp(this.rot, target_rot, 8.0 * rl.GetFrameTime())
}

bird_draw :: proc(this: ^Bird) {
	anim_manager_draw(&this.anim, this.pos, this.rot)

	if DEBUG_DRAW {
		rl.DrawCircleLinesV(this.pos, this.radius, rl.RED)
	}
}

bird_start :: proc(this: ^Bird) {this.start = true}
bird_stop :: proc(this: ^Bird) {this.start = false}


