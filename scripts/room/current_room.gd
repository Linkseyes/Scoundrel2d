class_name CurrentRoom
extends Node2D

@export var card_slot_scene: PackedScene
var selected_card_pointer: int = -1
var slots: Array[CardSlot]

signal x_card_selected(card: PlayingCard)
signal x_card_canceled(card: PlayingCard)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(get_child_count()):
		var new_slot = card_slot_scene.instantiate()
		#new_slot.card_used.connect(use_card)
		get_child(i).add_child(new_slot)
		new_slot.start(i)
		new_slot.add_to_group("Slots")
		new_slot.x_card_selected.connect(select_card)
		new_slot.x_card_canceled.connect(cancel_x_card)
		slots.append(new_slot)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("a_key_left_card"):
		move_selected_card(-1)
	elif Input.is_action_just_pressed("d_key_left_card"):
		move_selected_card(1)

# uses increments to move the selected card
func move_selected_card(increment: int):
	# cancels selection on the current card if possible
	if !in_empty_slot():
		slots[selected_card_pointer].card.cancel_card()
	
	# gets next card to select
	selected_card_pointer += increment
	while pointer_in_room() and in_empty_slot():
		selected_card_pointer += increment
	while !pointer_in_room() or in_empty_slot():
		selected_card_pointer -= increment
	
	# highlight the new card
	highlight_x_slot(selected_card_pointer)
	
	# only selects the card if the card is still selected after 0.1 seconds
	# this prevents player card health prediction from jittering when the user stiches between cards too quickly
	var card_still_selected = selected_card_pointer
	await get_tree().create_timer(0.1).timeout
	if card_still_selected == selected_card_pointer:
		slots[selected_card_pointer].select_card()

func pointer_in_room():
	return selected_card_pointer < slots.size() and selected_card_pointer > -1

func in_empty_slot():
	return slots[selected_card_pointer].is_empty()

func n_of_cards_in_room() -> int:
	var count = 0
	for slot in slots:
		if !slot.is_empty():
			count +=1
	return count

func add_card_to_room(new_card: PlayingCard):
	for slot in slots:
		if slot.is_empty():
			slot.set_card(new_card)
			break

func select_card(card_data: PlayingCard, slot_number: int):
	highlight_x_slot(slot_number)
	emit_signal("x_card_selected", card_data)

func cancel_x_card(card_data: PlayingCard):
	turn_off_room_highlights()
	emit_signal("x_card_canceled", card_data)

# Pushes cards to the right in the room
func organize_room():
	selected_card_pointer = -1
	if n_of_cards_in_room() <= 0:
		return
	var last_empty_slot = 0
	for slot in slots:
		if last_empty_slot == slot.slot_number and !slots[last_empty_slot].is_empty():
			last_empty_slot += 1
		elif !slot.is_empty():
			slots[last_empty_slot].set_card(slot.remove_card())
			last_empty_slot += 1

func clear_room() -> Array[PlayingCard]:
	var room_cards: Array[PlayingCard]
	for slot in slots:
		room_cards.append(slot.remove_card())
	return room_cards

func remove_card(card: PlayingCard):
	for slot in slots:
		if !slot.is_empty() and slot.card.equals(card):
			slot.remove_card()

func deactivate_room():
	for slot in slots:
		if !slot.is_empty():
			slot.card.deactivate_card()

func highlight_x_slot(slot_number: int):
	turn_off_room_highlights()
	if !slots[slot_number].is_empty():
		slots[slot_number].card.highlight_on()

func turn_off_room_highlights():
	for slot in slots:
		if !slot.is_empty():
			slot.card.highlight_off()
