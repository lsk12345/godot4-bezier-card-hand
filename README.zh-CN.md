# Bézier Card Hand

![七张手牌呈扇形排列，中央卡牌抬升并连接金色瞄准线](docs/preview.png)

**Godot 4.3 · GDScript · [MIT](LICENSE) · Micky**  ·  [English](README.md)

用一条对称扇形曲线排好手牌，悬停时平滑抬升，拖动时绘制二次贝塞尔瞄准线。脚本只返回几何数据，可以沿用自己的卡牌场景和交互规则。

## 运行演示

1. 克隆本仓库并导入 `project.godot`，或把 [`addons/bezier_card_hand/`](addons/bezier_card_hand/) 复制到已有项目的 `addons/` 目录。
2. 打开 [`addons/bezier_card_hand/demo.tscn`](addons/bezier_card_hand/demo.tscn)，按 **F6** 运行。所有画面均由代码绘制。

点击 **− / +** 在 1 到 11 张手牌间切换。悬停抬升卡牌，按住鼠标左键拖动可改变金色瞄准线的终点，松开后恢复默认目标。

[核心脚本](addons/bezier_card_hand/card_fan.gd) 可以独立使用。如需在「项目 → 工具」菜单增加 **Open Demo** 快捷入口，可在「项目 → 项目设置 → 插件」中启用 **Bézier Card Hand**。

## 绘制五张手牌

把脚本挂到新建的 **Node2D** 上。将指针移到中间的卡牌附近，观察它向上抬升。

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

`pose()` 的索引从 0 开始，间距、下沉和抬升量以像素计，倾角是最外侧卡牌旋转的弧度值。变换以牌面中心为轴，单张牌保持水平。

每张牌分别保存抬升量，把以秒计的帧间隔传给 `smooth_lift()`。旋转后的命中检测可用 `pose.inverse() * point` 将指针转换到牌面坐标。`arc()` 包含起点和终点，32 段对应 33 个顶点。

## Starter 与 Full Pro Starter Kit 对比

| | Starter · MIT | [DeckForge · Full Pro Starter Kit](https://lsk12345.itch.io/deckforge-godot4-card-battler-kit) |
| --- | --- | --- |
| 功能 | 扇形几何布局、悬停和瞄准线 | 可玩的 Roguelike 卡牌战斗 |
| 内容 | 单个几何手牌演示 | 含战斗视觉特效的卡牌游戏工程 |
| 价格 | 免费 | **[itch.io · $9.99](https://lsk12345.itch.io/deckforge-godot4-card-battler-kit)** |

自定义手牌界面可直接使用本插件。需要带战斗特效的可玩卡牌工程，可查看 **[DeckForge — Godot 4 Roguelike Card Battler & Juicy VFX Starter Kit](https://lsk12345.itch.io/deckforge-godot4-card-battler-kit)**。

本仓库中的文件按 MIT 许可发布。另售工程的许可条款以其 itch.io 页面为准。

[浏览 Micky 的其他作品](https://lsk12345.itch.io)
