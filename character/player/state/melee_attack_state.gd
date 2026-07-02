extends State


func start() -> void:
	owner.animation_tree.set('parameters/MeleeAttack/blend_position', owner.face_attack_direction())
	owner.playback.start('MeleeAttack')
	owner.perform_punch_attack()

func run() -> void:
	owner.get_input_direction()
	if owner.is_moving():
		emit_signal('finished', 'Run')

func end() -> void:
	if owner.is_moving():
		emit_signal('finished', 'Run')
	else:
		emit_signal('finished', 'Idle')
