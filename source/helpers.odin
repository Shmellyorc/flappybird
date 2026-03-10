package game

import rl "vendor:raylib"

accept_key :: proc() -> bool {
	return rl.IsKeyPressed(.SPACE) || rl.IsMouseButtonPressed(.LEFT)
}

center_rect :: proc(rect: rl.Rectangle) -> rl.Vector2 {
	return rl.Vector2{center_rect_width(rect), center_rect_height(rect)}
}

center_rect_width :: proc(rect: rl.Rectangle) -> f32 {
	return (VIEWPORT_WIDTH - rect.width) / 2
}

center_rect_height :: proc(rect: rl.Rectangle) -> f32 {
	return (VIEWPORT_HEIGHT - rect.height) / 2
}
