# Bézier Card Hand

![Seven cards on a fan curve with a raised center card and a gold target arc](docs/preview.png)

**Godot 4.3 · GDScript · [MIT](LICENSE) · Micky**  ·  [简体中文](README.zh-CN.md)

Lay out a row of cards, lift the one under the pointer and draw a curved targeting guide. The helper returns geometry, so you can keep your own card scenes and input rules.

## Try the demo

1. Clone this repository and import its `project.godot`, or copy [`addons/bezier_card_hand/`](addons/bezier_card_hand/) into an existing project's `addons/` directory.
2. Open [`addons/bezier_card_hand/demo.tscn`](addons/bezier_card_hand/demo.tscn) and press **F6**. The demo draws everything in code.

Use **− / +** to switch between 1 and 11 cards. Hover to lift a card. Hold the left mouse button on it and drag to steer the gold arc. Release to reset the target.

The [core script](addons/bezier_card_hand/card_fan.gd) works on its own. To add an **Open Demo** shortcut to **Project → Tools**, enable **Bézier Card Hand** under **Project → Project Settings → Plugins**.

## Draw a five-card hand

Attach this script to a new **Node2D**. Move the pointer near the center card to lift it.

```gdscript
extends Node2D

const Fan := preload("res://addons/bezier_card_hand/card_fan.gd")
var lift := 0.0


func _process(delta: float) -> void:
	var center := Vector2(340, 300)
	var offset := get_local_mouse_position() - center
	var desired := 42.0 if offset.length() < 80.0 else 0.0
	lift = Fan.smooth_lift(lift, desired, delta)
	queue_redraw()


func _draw() -> void:
	var center := Vector2(340, 300)
	for i in range(5):
		var amount := lift if i == 2 else 0.0
		var pose := Fan.pose(i, 5, center, 90.0, 32.0, 0.24, amount)
		draw_set_transform(pose.origin, pose.get_rotation())
		draw_rect(Rect2(-36, -52, 72, 104), Color("c2a1ff"))
	draw_set_transform(Vector2.ZERO)
	var start := center - Vector2(0, 52 + lift)
	var arc := Fan.arc(start, Vector2(410, 30), get_local_mouse_position())
	draw_polyline(arc, Color("ffca70"), 3.0)
```

Pass a zero-based card index to `pose()`. Spacing, drop and lift are in pixels. Tilt is the outer card angle in radians. The returned transform uses a center pivot, so a single card stays level.

Keep one lift value per card and pass frame time in seconds to `smooth_lift()`. For rotated hit testing, transform the pointer with `pose.inverse() * point`. The endpoints of `arc()` are included, so 32 segments give you 33 vertices.

## Starter vs Full Pro Starter Kit

| | Starter · MIT | [DeckForge · Full Pro Starter Kit](https://lsk12345.itch.io/deckforge-godot4-card-battler-kit) |
| --- | --- | --- |
| Scope | Fan geometry, hover lift and an arc | Playable roguelike card battles |
| Included | One geometric hand demo | Card battler project with combat VFX |
| Price | Free | **[$9.99 on itch.io](https://lsk12345.itch.io/deckforge-godot4-card-battler-kit)** |

Use this helper for a custom hand. For a playable card battle with visual effects, start with **[DeckForge — Godot 4 Roguelike Card Battler & Juicy VFX Starter Kit](https://lsk12345.itch.io/deckforge-godot4-card-battler-kit)**.

The MIT license covers the files in this repository. The separate kit has its own terms on itch.io.

[More from Micky](https://lsk12345.itch.io)
