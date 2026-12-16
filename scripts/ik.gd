extends RefCounted
# Cinématique inverse à deux os (épaule -> coude -> main), partagée par les bras du personnage
# (vue des autres joueurs) et les bras vus à la première personne.

# Place `upper` et `fore` (os dont le maillage pend le long de -Y) pour que la main `hand` atteigne `target`.
# `pole` indique de quel côté le coude se plie. Tout est exprimé dans le repère du parent commun.
static func solve_arm(upper: Node3D, fore: Node3D, hand: Node3D, shoulder: Vector3, target: Vector3,
		pole: Vector3, upper_len: float, lower_len: float) -> void:
	var to_target := target - shoulder
	var reach := clampf(to_target.length(), 0.08, upper_len + lower_len - 0.002)
	var direction := to_target.normalized()
	var hand_pos := shoulder + direction * reach
	var cos_alpha := clampf((upper_len * upper_len + reach * reach - lower_len * lower_len) / (2.0 * upper_len * reach), -1.0, 1.0)
	var alpha := acos(cos_alpha)
	var axis := direction.cross(pole)
	if axis.length() < 0.001:
		axis = direction.cross(Vector3.RIGHT)
	axis = axis.normalized()
	var option_a := direction.rotated(axis, alpha)
	var option_b := direction.rotated(axis, -alpha)
	var elbow_dir := option_a if option_a.dot(pole) > option_b.dot(pole) else option_b
	var elbow := shoulder + elbow_dir * upper_len
	aim_limb(upper, shoulder, elbow)
	aim_limb(fore, elbow, hand_pos)
	hand.position = hand_pos

# Oriente un os dont le maillage pend le long de -Y pour qu'il aille de `from` à `to`.
static func aim_limb(limb: Node3D, from: Vector3, to: Vector3) -> void:
	var direction := (to - from).normalized()
	var up := Vector3.UP if absf(direction.y) < 0.98 else Vector3.FORWARD
	limb.position = from
	limb.basis = Basis.looking_at(direction, up) * Basis(Vector3.RIGHT, deg_to_rad(90.0))
