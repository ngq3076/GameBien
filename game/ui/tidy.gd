class_name Tidy
## Dọn những node đã tạo mà chưa kịp gắn vào màn. Godot chỉ tự dọn node đã gắn,
## nên rời màn sớm (như bấm Chơi lại ở màn chia điểm) thì phần chưa gắn sẽ nằm lại trong máy mãi.


static func sweep(keeper: Object) -> void:
	for one in keeper.get_property_list():
		if not int(one.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			continue
		var held: Variant = keeper.get(one.name)
		var things: Array = held if held is Array else (held.values() if held is Dictionary else [held])
		for thing: Variant in things:
			if is_instance_valid(thing) and thing is Node and thing != keeper and thing.get_parent() == null:
				sweep(thing)
				thing.free()
