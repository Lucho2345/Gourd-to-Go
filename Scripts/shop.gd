extends Node2D

var slamStrengthMouseIn: bool = false
var bouncinessMouseIn: bool = false
var slingshotMouseIn: bool = false

func _ready() -> void:
	if Global.apples < Global.slamStrengthCost:
		$SlamStrength.modulate.a = 0.5
	if Global.apples < Global.bouncinessCost:
		$Bounciness.modulate.a = 0.5
	if Global.apples < Global.slingshotCost:
		$Slingshot.modulate.a = 0.5


func _process(delta: float) -> void:
	pass



func _on_slam_strength_mouse_entered() -> void:
	slamStrengthMouseIn = true
	$Hint.text = "Increase strength of slam"
	$Hint.show()
	$HintRect.show()
	$Cost.show()
	$Cost.global_position = $SlamStrength.global_position + Vector2(-20, 160)
	$Cost/Label.text = str(Global.slamStrengthCost)
func _on_slam_strength_mouse_exited() -> void:
	slamStrengthMouseIn = false
	$Hint.hide()
	$HintRect.hide()
	$Cost.hide()


func _on_bounciness_mouse_entered() -> void:
	bouncinessMouseIn = true
	$Hint.text = "Bouncier pumpkin"
	$Hint.show()
	$HintRect.show()
	$Cost.show()
	$Cost.global_position = $Bounciness.global_position + Vector2(-10, 160)
	$Cost/Label.text = str(Global.bouncinessCost)
func _on_bounciness_mouse_exited() -> void:
	bouncinessMouseIn = false
	$Hint.hide()
	$HintRect.hide()
	$Cost.hide()

func _on_slingshot_mouse_entered() -> void:
	slingshotMouseIn = true
	$Hint.text = "Stronger slingshot"
	$Hint.show()
	$HintRect.show()
	$Cost.show()
	$Cost.global_position = $Slingshot.global_position + Vector2(5, 160)
	$Cost/Label.text = str(Global.slingshotCost)
func _on_slingshot_mouse_exited() -> void:
	slingshotMouseIn = false
	$Hint.hide()
	$HintRect.hide()
	$Cost.hide()


func _on_slam_strength_pressed() -> void:
	if Global.apples >= Global.slamStrengthCost:
		Global.apples -= Global.slamStrengthCost
		Global.slamStrengthCost = ceil(Global.slamStrengthCost*1.5)
		Global.slam_strength += 0.1
		_ready()
		_on_slam_strength_mouse_entered()

func _on_bounciness_pressed() -> void:
	if Global.apples >= Global.bouncinessCost:
		Global.apples -= Global.bouncinessCost
		Global.bouncinessCost = ceil(Global.bouncinessCost*1.5)
		Global.bounce_strength += 0.1
		_ready()
		_on_bounciness_mouse_entered()

func _on_slingshot_pressed() -> void:
	if Global.apples >= Global.slingshotCost:
		Global.apples -= Global.slingshotCost
		Global.slingshotCost = ceil(Global.slingshotCost*1.5)
		Global.slingshot_strength += 5
		_ready()
		_on_slingshot_mouse_entered()
