extends Area2D
# The dice guy (Dice_zone). Runs the dice game, sells fake IDs, lends money.
# Menus have at most 4 options. Options ending in "!!!" are BIG MOVES: risky, huge, once a night.

const LOAN := 3
const MAX_DEBT := 9


func interact(_player) -> void:
	if Global.cash == 0:
		await _broke()
		return

	var options := ["sure"]
	if not Global.inventory.has_item(Global.ID):
		options.append("*buy a fake ID - $3*")
	elif Global.debt > 0 and Global.cash >= Global.debt:
		options.append("*pay back $%d*" % Global.debt)
	if Global.overcharged() and not Global.flags.get("arm_wrestle"):
		options.append("*challenge him to arm wrestling* !!!")
	elif Global.intoxication >= 6:
		options.append("*try to hug him*")
	options.append("not really")

	var question := "TrYna RolL?"
	if Global.debt > 0:
		question = "StIlL OwE me %d$ HuH?" % Global.debt

	var answer = await Dialogue.pick(question, options)
	match answer:
		"sure":
			get_tree().change_scene_to_file("res://Scenes/dice.tscn")
		"*buy a fake ID - $3*":
			if Global.buy(Global.ID, 3):
				await Dialogue.start(["he pulls an ID out of his sock", "the photo is clearly mclovin"])
			else:
				await Dialogue.start(["Oh wEll yOuR LosS"])
		"*try to hug him*":
			if randf() < 0.5:
				Global.update_stat("social", 1)
				await Dialogue.start(["MaN My MuM NeVeR huGGed mE"])
			else:
				Global.update_stat("social", -1)
				await Dialogue.start(["*steps away*", "ArE You Into That RaInBow StUff"])
		"*challenge him to arm wrestling* !!!":
			Global.flags.arm_wrestle = true
			if randf() < 0.4:
				Global.crank("social", 4)
				Global.update_stat("cash", 5)
				await Dialogue.start(["you slam his arm down, the crowd goes wild", "he pays you $5 out of respect"])
			else:
				Global.update_stat("social", -2)
				await Dialogue.start(["he wins without even looking at you"])
		"not really":
			pass
		_:
			Global.update_stat("cash", -Global.debt)
			Global.update_stat("debt", -Global.debt)
			Global.update_stat("social", 1)
			await Dialogue.start(["Aw MaN You PayEd me Back?", "NoBOdy doEs this..."])


func _broke() -> void:
	await Dialogue.start(["BLOODY hell ThaT is ROUGHHH"])
	if Global.debt >= MAX_DEBT:
		await Dialogue.start(["MaN PaY me bAcK, YoU still OWe$%d" % Global.debt])
		return
	if (await Dialogue.ask("YoU WaNt SoMe Cash???", ["yea", "no, i'll stay broke"])) == 0:
		Global.update_stat("cash", LOAN)
		Global.update_stat("debt", LOAN)
		await Dialogue.start(["JuSt DonT GAmble It AlL"])
	else:
		Global.update_stat("social", -1)
		await Dialogue.start(["AlRigHt BumMIe"])
