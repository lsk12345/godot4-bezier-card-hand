extends RefCounted
## All points are in the same local coordinate system. The card pivot is its center.


static func pose(index: int, count: int, center: Vector2, spacing: float,
		drop: float, tilt: float, lift: float = 0.0) -> Transform2D:
	var half := maxf(0.0, (count - 1) * 0.5)
	var x := float(index) - half
	var u := x / half if half > 0.0 else 0.0
	return Transform2D(u * tilt, center + Vector2(x * spacing, u * u * drop - lift))


## Return the next offset in pixels. Speed is an exponential response rate per second.
static func smooth_lift(offset: float, target: float, delta: float, speed := 15.0) -> float:
	var blend := 1.0 - exp(-maxf(speed, 0.0) * maxf(delta, 0.0))
	return lerpf(offset, target, blend)


## Sample a quadratic Bézier, including the origin and target.
static func arc(start: Vector2, control: Vector2, target: Vector2,
		segments := 32) -> PackedVector2Array:
	var steps := maxi(1, segments)
	var result := PackedVector2Array()
	result.resize(steps + 1)
	for i in range(steps + 1):
		var t := float(i) / steps
		var s := 1.0 - t
		result[i] = s * s * start + 2.0 * s * t * control + t * t * target
	return result
