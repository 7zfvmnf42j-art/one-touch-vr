extends RefCounted
## Centralised, Quest-friendly football tuning for One Touch.
## Kept separate from the XR rig so ball behaviour can be tested and tuned
## without changing the controller-to-foot tracking system.

const BALL_MASS := 0.43
const BALL_RADIUS := 0.11
const BALL_LINEAR_DAMP := 0.18
const BALL_ANGULAR_DAMP := 0.42
const BALL_BOUNCE := 0.36
const BALL_FRICTION := 0.78
const MIN_KICK_SPEED := 0.45
const KICK_FORCE_SCALE := 2.2
const TRIGGER_POWER_MULTIPLIER := 1.3
const MIN_KICK_IMPULSE := 0.8
const MAX_KICK_IMPULSE := 7.5
const MAX_BALL_SPIN := 38.0

static func configure_ball(body: RigidBody3D) -> void:
	if body == null:
		return
	body.mass = BALL_MASS
	body.linear_damp = BALL_LINEAR_DAMP
	body.angular_damp = BALL_ANGULAR_DAMP
	body.gravity_scale = 1.0
	body.continuous_cd = true
	var surface := PhysicsMaterial.new()
	surface.bounce = BALL_BOUNCE
	surface.friction = BALL_FRICTION
	body.physics_material_override = surface

static func calculate_kick_impulse(foot_velocity: Vector3, body_mass: float, trigger_boost: bool) -> Vector3:
	var speed := foot_velocity.length()
	if speed < MIN_KICK_SPEED or body_mass <= 0.0:
		return Vector3.ZERO
	var multiplier := TRIGGER_POWER_MULTIPLIER if trigger_boost else 1.0
	var strength := clampf(speed * body_mass * KICK_FORCE_SCALE * multiplier, MIN_KICK_IMPULSE, MAX_KICK_IMPULSE)
	return foot_velocity.normalized() * strength

static func apply_kick(body: RigidBody3D, impulse: Vector3, world_contact_offset: Vector3) -> void:
	if body == null or impulse.length_squared() <= 0.000001:
		return
	# apply_impulse expects the contact offset in the body's local coordinates.
	var local_contact_offset := body.global_basis.inverse() * world_contact_offset
	body.sleeping = false
	body.apply_impulse(impulse, local_contact_offset)
	body.angular_velocity = body.angular_velocity.limit_length(MAX_BALL_SPIN)
