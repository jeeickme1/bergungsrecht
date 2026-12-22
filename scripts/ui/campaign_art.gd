class_name CampaignArt
extends RefCounted

## Ein gemeinsamer Bildatlas, von links nach rechts Hesper IV, Landung und Festung.
const PANELS := preload("res://assets/ui/campaign.png")


static func region(act: int, size: Vector2, focus := 0.5) -> Rect2:
	var width := PANELS.get_width() / 3.0
	# Etwas Abstand zur Schnittkante, damit beim Skalieren keine Nachbarpixel einblenden.
	var source := Rect2(width * (act - 1) + 2, 0, width - 4, PANELS.get_height())
	var ratio := minf(source.size.x / maxf(size.x, 1), source.size.y / maxf(size.y, 1))
	var crop := size * ratio
	var offset := source.size - crop
	return Rect2(source.position + Vector2(offset.x * 0.5, clampf(source.size.y * focus - crop.y * 0.5, 0, offset.y)), crop)


static func paint(canvas: Control, rect: Rect2, act: int, focus: float, opacity: float) -> void:
	canvas.draw_texture_rect_region(PANELS, rect, region(act, rect.size, focus), Color(1, 1, 1, opacity))
