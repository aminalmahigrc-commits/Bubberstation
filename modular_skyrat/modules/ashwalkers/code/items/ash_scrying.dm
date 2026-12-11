/obj/item/ashen_scrying_orb
	name = "Ashen Scrying Orb"
	desc = "A peculiar glass orb that seems to stare back at you. It can be used on somebody to bind them to it, allowing its wielder to scry on them from afar and track them. Storms may interfere with its sight."
	icon = 'modular_skyrat/modules/primitive_production/icons/prim_fun.dmi'
	icon_state = "glass_globe"
	slot_flags = ITEM_SLOT_BELT
	w_class = WEIGHT_CLASS_SMALL
	lefthand_file = 'icons/mob/inhands/items/devices_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/items/devices_righthand.dmi'
	throw_speed = 3
	throw_range = 7



	var/list/bound_minds = list()
	var/datum/mind/selected_mind
	var/datum/mind/pending_delete_mind
/obj/item/ashen_scrying_orb/afterattack(atom/target, mob/user, list/modifiers, list/attack_modifiers)
	. = ..()


	if(!isliving(target))
		return


	var/mob/living/target_mob = target
	var/datum/mind/target_mind = target_mob.mind

	if(!target_mind)
		to_chat(user, span_warning("The orb remains silent. This being has no soul to bind."))
		return


	to_chat(user, span_notice("You focus the scrying orb on [target_mob]. You sense a soul within."))
	var/consent = tgui_alert(
		target_mob,
		"The Scrying Orb will bind your soul to it. Its authorized wielder will be able to track you and observe you from afar. Do you consent?",
		"Soul Binding",
		list("Accept", "Decline"),
		30 SECONDS
	)
	if(consent != "Accept")
		to_chat(user, span_notice("The ritual was declined."))
		return

	if(QDELETED(src) || QDELETED(target_mob) || QDELETED(target_mind))
		return

	if(target_mob.mind != target_mind || target_mind.current != target_mob)
		to_chat(user, span_warning("The target's soul is no longer present."))
		return



	if(target_mind in bound_minds)
		to_chat(user, span_warning("This soul is already bound to the orb."))
		return

	bound_minds += target_mind

	to_chat(user, span_notice("You feel the orb resonate as the soul becomes bound to it."))
	to_chat(target_mob, span_notice("You feel your soul become bound to the Scrying Orb."))

/obj/item/ashen_scrying_orb/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)

	if(!ui)
		ui = new(user, src, "ScryingOrb")
		ui.open()

/obj/item/ashen_scrying_orb/ui_data(mob/user)
	var/list/data = list()
	data["targets"] = list()

	for(var/datum/mind/M in bound_minds)
		if(QDELETED(M))
			continue

		var/list/target_data = list()
		target_data["ref"] = REF(M)
		target_data["name"] = M.name
		target_data["selected"] = (M == selected_mind)
		target_data["pending_delete"] = (M == pending_delete_mind)

		data["targets"] += list(target_data)

	return data
/obj/item/ashen_scrying_orb/proc/find_bound_mind(target_ref)
	if(!target_ref)
		return null

	for(var/datum/mind/M in bound_minds)
		if(QDELETED(M))
			continue

		if(REF(M) == target_ref)
			return M

	return null
/obj/item/ashen_scrying_orb/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()

	if(.)
		return

	switch(action)

		if("select")
			var/datum/mind/M = find_bound_mind(params["target_ref"])

			if(!M)
				return

			selected_mind = M
			pending_delete_mind = null
			. = TRUE

		if("request_delete")
			var/datum/mind/M = find_bound_mind(params["target_ref"])

			if(!M)
				return

			pending_delete_mind = M
			. = TRUE

		if("confirm_delete")
			var/datum/mind/M = find_bound_mind(params["target_ref"])

			if(!M || pending_delete_mind != M)
				return

			bound_minds -= M

			if(selected_mind == M)
				selected_mind = null

			pending_delete_mind = null
			. = TRUE

		if("cancel_delete")
			pending_delete_mind = null
			. = TRUE

		if("close")
			ui.close()
			. = TRUE
