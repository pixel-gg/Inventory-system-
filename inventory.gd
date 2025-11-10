extends Panel

var data_bk

func _process(_delta: float) -> void:
	if Input.get_current_cursor_shape() == DisplayServer.CURSOR_FORBIDDEN:
		DisplayServer.cursor_set_shape(DisplayServer.CURSOR_ARROW)

func _notification(what: int) -> void:
	if what == Node.NOTIFICATION_DRAG_BEGIN:
		data_bk = get_viewport().gui_get_drag_data()

	elif what == Node.NOTIFICATION_DRAG_END:
		if not is_drag_successful() and data_bk:
			if data_bk.icon:
				data_bk.icon.show()
			data_bk = null
