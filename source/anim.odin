package game

import "core:math"
import rl "vendor:raylib"

Anim :: struct {
	id:     int,
	frames: [dynamic]rl.Rectangle,
	speed:  f32,
	looped: bool,
}

AnimManager :: struct {
	anims:         map[i8]Anim, // -128 to 127
	current_id:    i8,
	current:       Anim,
	bounds:        rl.Rectangle,
	frame:         int,
	framedelta:    f32,
	is_playing:    bool,
	anim_finished: proc(m: ^AnimManager),
	texture:       rl.Texture2D,
}


anim_manager_create :: proc(texture: rl.Texture2D) -> AnimManager {
	return AnimManager{anims = make(map[i8]Anim), current_id = -1, texture = texture}
}

anim_manager_destory :: proc(this: ^AnimManager) {
	for _, &value in this.anims {
		if len(value.frames) == 0 {
			continue
		}

		delete(value.frames)
	}
	delete(this.anims)

	rl.UnloadTexture(this.texture)
}

anim_manager_update :: proc(this: ^AnimManager) {
	if this.current_id == -1 || !this.is_playing {
		return
	}

	this.framedelta += rl.GetFrameTime()

	if this.framedelta >= (1 / this.current.speed) {
		this.framedelta -= (1 / this.current.speed)
		this.frame += 1

		if this.frame > len(this.current.frames) - 1 {
			if this.current.looped {
				this.frame = 0
			} else {
				this.frame = len(this.current.frames) - 1
				this.is_playing = false

				if this.anim_finished != nil {
					this.anim_finished(this)
				}
			}
		}
	}
}

anim_manager_draw :: proc(this: ^AnimManager, pos: rl.Vector2, rotation: f32) {
	if this.current_id == -1 {
		return
	}

	frame := math.clamp(this.frame, 0, len(this.current.frames) - 1)
	src := this.current.frames[frame]
	dst := rl.Rectangle{pos.x, pos.y, src.width, src.height}
	origin := rl.Vector2{dst.width / 2, dst.height / 2}

	this.bounds = dst

	rl.DrawTexturePro(this.texture, src, dst, origin, rotation, rl.WHITE)
}


anim_maanger_add :: proc(
	this: ^AnimManager,
	id: i8,
	cell: rl.Vector2,
	frames: []int,
	speed: f32,
	looped: bool,
) {
	if len(frames) == 0 {
		return
	}

	anim := Anim {
		speed  = speed,
		looped = looped,
		frames = make([dynamic]rl.Rectangle),
	}

	tex_w := int(this.texture.width) / int(cell.x) //100x100 / c = 6

	for value in frames {
		loc_x := value % tex_w
		loc_y := value / tex_w

		source := rl.Rectangle{cell.x * f32(loc_x), cell.y * f32(loc_y), cell.x, cell.y}

		append(&anim.frames, source)
	}

	this.anims[id] = anim
}

anim_manager_play :: proc(this: ^AnimManager, id: i8, reset: bool) {
	if id < 0 {
		return
	}

	value, ok := this.anims[id]
	if !ok {
		return
	}

	if reset {
		this.frame = 0
		this.framedelta = 0
	}

	this.current = value
	this.is_playing = true

	this.current_id = id
}

anim_manager_stop :: proc(this: ^AnimManager) {
	if this.current_id == -1 {
		return
	}

	this.is_playing = false
}
