class_name XRToolsGrabPoint
extends Marker3D


## XR Tools Grab Point Base Script
##
## This script is the base for all grab points. Pickable object extending from
## [XRToolsPickable] can have numerous grab points to control where the object
## is grabbed from.


## Grab mode for this grab point
enum Mode {
	GENERAL,	## General grab point
	PRIMARY,	## Primary-hand grab point
	SECONDARY	## Secondary-hand grab point
}

# Signal emitted when the user presses a button while holding this grab point
signal action_pressed(pickable, grab_point, action_name)

# Signal emitted when the user releases a button while holding this grab point
signal action_released(pickable, grab_point, action_name)

## If it exists, the object will pivot around here
@export var palm_position: Node3D

## If true, the grab point is enabled for grabbing
@export var enabled : bool = true

## Hand grab mode
@export var mode : Mode = Mode.GENERAL

## How much this grab-point drives the position
@export var drive_position : float = 1.0

## How much this grab-point drives the angle
@export var drive_angle : float = 1.0

## How much this grab-point drives the aim
@export var drive_aim : float = 0.0

## Evaluate fitness of the proposed grab, with 0.0 for not allowed.
func can_grab(grabber : Node3D, _current : XRToolsGrabPoint) -> float:
	if not enabled:
		return 0.0

	# Get the distance-weighted fitness in the range (0.0 - 0.5], but boost
	# to [0.5 - 1.0] for valid "specific" grabs.
	var fitness := _weight(grabber, 0.5)
	if mode != Mode.GENERAL:
		fitness += 0.5

	# Return the distance-weighted fitness
	return fitness


# Return a distance-weighted fitness weight in the range (0.0 - max]
func _weight(grabber : Node3D, max : float = 1.0) -> float:
	var distance := global_position.distance_to(grabber.global_position)
	return max / (1.0 + distance)


# action is called when user presses a button while holding this grab point
func action(pickable : XRToolsPickable, p_button):
	# let interested parties know
	action_pressed.emit(pickable, self, p_button)


# action_release is called when user releases a button while holding this grab point
func action_release(pickable : XRToolsPickable, p_button):
	# let interested parties know
	action_released.emit(pickable, self, p_button)

# need this on all grab points
func get_palm_transform(global : bool = false) -> Transform3D:
	if palm_position:
		return palm_position.global_transform if global else palm_position.transform

	return global_transform if global else transform
