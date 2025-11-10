extends Control

const WORLD_ITEM = preload("res://addons/world_item.tscn")

func _can_drop_data(_at_position: Vector2, _data: Variant) -> bool:
	return true

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var item_to_drop = data.item # Get the ItemData from the dropped ItemSlot
	
	if not item_to_drop:
		return

	var node = WORLD_ITEM.instantiate()

	node.set_meta("item_data", item_to_drop)
	node.get_node("MeshInstance3D").mesh = item_to_drop.mesh

	get_tree().current_scene.add_child(node)
	data.item = null # Clear the item from the original slot
	data.update_ui() # Update the original slot's UI
	node.global_position = Vector3(randf(), 1, randf())

func _notification(what: int) -> void:
	if what == Node.NOTIFICATION_DRAG_BEGIN:
		mouse_filter = Control.MOUSE_FILTER_PASS
	if what == Node.NOTIFICATION_DRAG_END:
		mouse_filter = Control.MOUSE_FILTER_IGNORE


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed:
			print("Pressed")

			var cam = get_viewport().get_camera_3d()
			var space := cam.get_world_3d().direct_space_state

			var param = PhysicsRayQueryParameters3D.new()
			param.from = cam.project_ray_origin(event.position)
			param.to = param.from + cam.project_ray_normal(event.position) * 100

			var ray := space.intersect_ray(param)
			if ray and ray["collider"] is RigidBody3D:
				var world_item = ray["collider"]
				for slot in %InventoryGridContainer.get_children():
					if slot.item: continue

					# Gets first empty slot
					slot.item = ray["collider"].get_meta("item_data")
					slot.update_ui()
					world_item.queue_free()
					break
