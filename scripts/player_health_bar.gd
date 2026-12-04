extends CanvasLayer

@onready var hero_health_bar: TextureProgressBar = $HeroHealthBar
@onready var hero_blink_bar: TextureProgressBar = $HeroBlinkBar

var hero_health_tween: Tween
var blinking_health_tween: Tween

func set_health_ui(new_health: int):
	hero_blink_bar.value = new_health
	if hero_health_tween:
		hero_health_tween.kill()
	hero_health_tween = get_tree().create_tween()
	hero_health_tween.tween_property(hero_health_bar, "value", new_health, 1).set_trans(Tween.TRANS_SINE).set_delay(0)
	await hero_health_tween.finished
	hero_health_tween = null

func start_health_blink_preview(health_variance: int, current_health: int):
	if hero_health_tween:
		await hero_health_tween.finished
	
	if blinking_health_tween:
		blinking_health_tween.kill()
	
	hero_blink_bar.visible = true
	
	if health_variance < 0: # if monster card
		hero_blink_bar.value = current_health
		hero_health_bar.value = current_health + health_variance
	elif health_variance > 0: # if health card
		hero_blink_bar.value = current_health + health_variance
		hero_health_bar.value = current_health
	
	blinking_health_tween = get_tree().create_tween()
	blinking_health_tween.set_loops()
	blinking_health_tween.tween_property(hero_blink_bar, "tint_progress", Color(1,1,1,0), 0.5).set_delay(0)
	blinking_health_tween.tween_property(hero_blink_bar, "tint_progress", Color(1,1,1,1), 0.5).set_delay(0)

func stop_health_blink_preview(current_health: int):
	hero_health_bar.value = current_health
	
	if !blinking_health_tween:
		return
	blinking_health_tween.kill()
	blinking_health_tween = null
	hero_health_bar.tint_progress = Color(1,1,1,1)
	hero_blink_bar.tint_progress = Color(1,1,1,1)
	#var tween = get_tree().create_tween()
	#tween.tween_property(hero_health_bar, "tint_progress", Color(1,1,1,1), 0.2)
	#await tween.finished
	
	hero_blink_bar.value = 0
	hero_blink_bar.visible = false
