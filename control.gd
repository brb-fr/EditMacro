extends Control

var started := false
var binding := false
var keybind := Key.KEY_G

func _process(delta: float) -> void:
	if started:
		if $HBox3/Type.selected == 0:
			if GlobalInput.is_global_key_just_pressed(keybind):
				await get_tree().create_timer($HBox/Delay.value / 1000.0).timeout
				$Macro.pressMouse(0x0002)
			if GlobalInput.is_global_key_just_released(keybind):
				$Macro.pressMouse(0x0004)


func _physics_process(delta: float) -> void:
	$HBox2/Bind.disabled = binding or started
	if binding:
		$HBox2/Bind.text = "Listening for input"
		DisplayServer.mouse_set_mode(DisplayServer.MOUSE_MODE_CAPTURED)

func _on_button_pressed() -> void:
	var file = FileAccess.open("user://macro_data.bin", FileAccess.WRITE)
	file.store_var({
		"keybind": keybind,
		"delay": $HBox/Delay.value,
		"type": $HBox3/Type.selected,
	})
	file.close()
	started = !started
	if started:
		$Button.text = "STOP"
		$Tray/TrayMenu.set_item_text(0, "Stop")
	else:
		$Button.text = "START"
		$Tray/TrayMenu.set_item_text(0, "Start")
		

func _on_bind_pressed() -> void:
	binding = true

func _input(event: InputEvent) -> void:
	if event is InputEventKey and binding:
		if not event.echo:
			binding = false
			keybind = event.keycode
			$HBox2/Bind.text = "%s - Press to bind"%OS.get_keycode_string(event.keycode)
			DisplayServer.mouse_set_mode(DisplayServer.MOUSE_MODE_VISIBLE)

func _ready() -> void:
	if FileAccess.file_exists("user://macro_data.bin"):
		var file = FileAccess.open("user://macro_data.bin", FileAccess.READ)
		var data = file.get_var()
		if data.has("type"):
			$HBox3/Type.selected = data.type
		keybind = data.keybind
		$HBox/Delay.value = data.delay
		$HBox2/Bind.text = "%s - Press to bind"%OS.get_keycode_string(data.keybind)
		file.close()
	while true:
		await get_tree().create_timer(($HBox/Delay.value / 1000.0) / 2.0).timeout
		if $HBox3/Type.selected == 1 and started:
			if GlobalInput.is_global_key_pressed(keybind):
				$Macro.pressKey(godot_key_to_win32_int(keybind), 0)
				$Macro.pressKey(godot_key_to_win32_int(keybind), 2)
				await get_tree().create_timer(($HBox/Delay.value / 1000.0)).timeout
				$Macro.pressMouse(0x0002)
				await get_tree().create_timer(($HBox/Delay.value / 1000.0)).timeout
				$Macro.pressMouse(0x0004)

func _on_tray_menu_id_pressed(id: int) -> void:
	if id == 2:
		_on_button_pressed()
	if id == 1:
		get_tree().quit()

func godot_key_to_win32_int(godot_key: int) -> int:
	if (godot_key >= KEY_A and godot_key <= KEY_Z) or (godot_key >= KEY_0 and godot_key <= KEY_9):
		return godot_key
	match godot_key:
		KEY_BACKSPACE: return 0x08  # VK_BACK
		KEY_TAB:       return 0x09  # VK_TAB
		KEY_ENTER:     return 0x0D  # VK_RETURN
		KEY_SHIFT:     return 0x10  # VK_SHIFT
		KEY_CTRL:      return 0x11  # VK_CONTROL
		KEY_ALT:       return 0x12  # VK_MENU
		KEY_PAUSE:     return 0x13  # VK_PAUSE
		KEY_CAPSLOCK:  return 0x14  # VK_CAPITAL
		KEY_ESCAPE:    return 0x1B  # VK_ESCAPE
		KEY_SPACE:     return 0x20  # VK_SPACE
		KEY_LEFT:      return 0x25  # VK_LEFT
		KEY_UP:        return 0x26  # VK_UP
		KEY_RIGHT:     return 0x27  # VK_RIGHT
		KEY_DOWN:      return 0x28  # VK_DOWN
		KEY_F1:        return 0x70  
		KEY_F2:        return 0x71
		KEY_F3:        return 0x72
		KEY_F4:        return 0x73
		KEY_F5:        return 0x74
		KEY_F6:        return 0x75
		KEY_F7:        return 0x76
		KEY_F8:        return 0x77
		KEY_F9:        return 0x78
		KEY_F10:       return 0x79
		KEY_F11:       return 0x7A
		KEY_F12:       return 0x7B  
		_: return 0 
