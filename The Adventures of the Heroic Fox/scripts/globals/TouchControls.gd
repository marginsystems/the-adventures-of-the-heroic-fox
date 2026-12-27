extends Node

# The web controls sit in the letterbox margins. Godot remains in charge of
# turns, costs and eligibility, including during swaps and scene transitions.
var enabled := false
var panel
var previous := ""
var refresh_in := 0.0

func _ready() -> void:
	if OS.get_name() == "HTML5" and JavaScript.get_interface("window").hasOwnProperty("FoxTouch"):
		panel = JavaScript.get_interface("FoxTouch")
	enabled = panel != null
	set_process(enabled)
	if enabled:
		pause_mode = Node.PAUSE_MODE_PROCESS
		CursorManager.sprite.hide()
		# Keep a hardware mouse usable on touch-capable laptops.
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		TextBox.get_node("SkipText").hide()


func _process(delta: float) -> void:
	var scene = get_tree().current_scene
	if not is_instance_valid(scene):
		return
	var command = panel.take()
	refresh_in -= delta
	if command == "" and refresh_in > 0.0:
		return
	refresh_in = 0.05
	var state = _state(scene)
	if command != "":
		_press(scene, state, command)
		state = _state(scene)
	var encoded = JSON.print(state)
	if encoded != previous:
		panel.render(encoded)
		previous = encoded


func _state(scene: Node) -> Dictionary:
	if Transition.is_transitioning:
		return { "view": "transition" }
	if OptionsLayer.visible:
		return {
			"view": "settings", "title": OptionsLayer.label.text,
			"retry": OptionsLayer.retry_btn.visible, "menu": OptionsLayer.main_menu_btn.visible,
			"tutorial": OptionsLayer.tutorial_btn.visible, "on": not TutorialManager.skip_tutorial,
			"speed": SpeedManager.speed,
		}
	if TextBox.visible and TextBox.name_label.text != "":
		return {
			"view": "dialogue", "title": TextBox.name_label.text,
			"text": TextBox.body.text, "pause": OptionsLayer.can_pause
		}
	if scene.name == "MainMenu" and scene.button_container.visible:
		return { "view": "menu" }
	if scene.name == "IntermissionScreen" and scene.fsm.state_curr == scene.fsm.states.Choice:
		var choices := []
		# The web buttons send their array index back as the left/right choice ID.
		for index in [0, 1]:
			var item = scene.choices.get(index)
			if not is_instance_valid(item) or item.is_queued_for_deletion():
				return { "view": "transition" }
			var title = item.data.action_name if item.has_meta("id") else item.data.passive_name
			choices.append([title, item.data.on_hover_text])
		return { "view": "choice", "choices": choices }
	if scene.name != "Battle":
		return { "view": "transition" }
	var result := {
		"view": "battle", "pause": OptionsLayer.can_pause,
		"hero": PlayerStats.health, "ego": PlayerStats.ego,
		"enemy": EnemyStats.character_name, "health": EnemyStats.health
	}
	if scene.fsm.state_curr in [scene.fsm.states.Planning, scene.fsm.states.ActionPairExecution, scene.fsm.states.AfterExecution]:
		result.foes = _actions(scene.enemy_seq)
		result.moves = _actions(scene.player_seq)
		result.columns = scene.player_seq.action_num_for_pos
	if scene.fsm.state_curr == scene.fsm.states.Planning:
		result.view = "plan"
		result.ready = scene.player_seq.selectable
		result.undo = scene.player_seq.did_swap()
		var passive = scene.player_passive_effect_container.get_passive_by_type(Enums.PASSIVE_EFFECT_TYPE.NEW_PLAN)
		result.reroll = passive != null and not passive.is_used
	return result


func _actions(seq: Node) -> Array:
	var moves := []
	for action in seq.actions:
		moves.append({
			"name": action.final_action.action_name, "shape": action.data.shape,
			"selected": action.selected, "locked": action.is_locked, "double": action.is_doubled
		})
	return moves


func _press(scene: Node, state: Dictionary, command: String) -> void:
	if command == "pause" and state.get("pause", false):
		Keyboard.toggle_pause()
	elif state.view == "menu":
		if command == "start":
			scene.start_journey_button.emit_signal("pressed")
		elif command == "settings":
			scene.options_button.emit_signal("pressed")
	elif state.view == "settings":
		match command:
			"resume":
				if not state.retry:
					OptionsLayer.resume_btn.emit_signal("pressed")
			"retry":
				if state.retry:
					OptionsLayer.retry_btn.emit_signal("pressed")
			"title":
				if state.menu:
					OptionsLayer.main_menu_btn.emit_signal("pressed")
			"tutorial":
				if state.tutorial:
					OptionsLayer.tutorial_btn.pressed = not OptionsLayer.tutorial_btn.pressed
					OptionsLayer.tutorial_btn.emit_signal("pressed")
			"slower", "faster":
				OptionsLayer.speed_slider.set_value(state.speed + (0.5 if command == "faster" else -0.5))
	elif state.view == "dialogue" and TextBox.is_active:
		if command == "skip":
			Keyboard.emit_signal("pressed_skip")
		elif command == "next":
			TextBox.fsm.states.Finished.advance()
	elif state.view == "choice" and command in ["0", "1"]:
		var item = scene.choices.get(int(command))
		if is_instance_valid(item):
			Mouse.emit_signal("clicked_action" if item.has_meta("id") else "clicked_passive", item)
	elif state.view == "plan" and state.ready:
		if command == "undo" and state.undo:
			Keyboard.emit_signal("pressed_undo")
		elif command == "fight":
			Mouse.emit_signal("clicked_bubble")
		elif command == "reroll" and state.reroll:
			Mouse.emit_signal("clicked_passive", scene.player_passive_effect_container.get_passive_by_type(Enums.PASSIVE_EFFECT_TYPE.NEW_PLAN))
		elif command.is_valid_integer() and int(command) >= 0 and int(command) < scene.player_seq.actions.size():
			Mouse.emit_signal("clicked_action", scene.player_seq.actions[int(command)])
