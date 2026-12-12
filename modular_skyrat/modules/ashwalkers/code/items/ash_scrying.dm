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
	var/mob/scrying_user
	var/mob/living/scrying_target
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

	if(selected_mind && !QDELETED(selected_mind) && (selected_mind in bound_minds))
		data["selected_target_name"] = selected_mind.name
	else
		data["selected_target_name"] = null

	var/mob/living/current_target = get_selected_target()

	if(current_target)
		data["can_scry"] = TRUE
	else
		data["can_scry"] = FALSE

	data["is_scrying"] = (scrying_user == user)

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
		if("scry")
			. = start_scrying(usr)

		if("stop_scry")
			. = stop_scrying(usr)

		if("close")
			ui.close()
			. = TRUE
/obj/item/ashen_scrying_orb/proc/get_selected_target()
	if(!selected_mind || QDELETED(selected_mind))
		return null

	if(!(selected_mind in bound_minds))
		return null

	var/mob/living/target_body = selected_mind.current

	if(!target_body || QDELETED(target_body))
		return null

	if(!target_body.client || target_body.stat == DEAD)
		return null

		return target_body
/obj/item/ashen_scrying_orb/proc/start_scrying(mob/user)
	if(!user || QDELETED(user) || !user.client)
		return FALSE

	if(!user.is_holding(src))
		to_chat(user, span_warning("You need to hold the orb to use its sight."))
		return FALSE


	if(scrying_user && scrying_user != user && scrying_user.client)
		to_chat(user, span_warning("Someone else is already using the orb's sight."))
		return FALSE


	var/mob/living/target_body = get_selected_target()

	if(!target_body)
		to_chat(user, span_warning("The orb cannot establish a connection to that soul."))
		return FALSE

	if(target_body == user)
		to_chat(user, span_warning("You cannot scry upon yourself."))
		return FALSE


	scrying_user = user
	scrying_target = target_body


	user.reset_perspective(target_body)

	to_chat(user, span_notice("The surface of the orb clears, revealing the world beyond."))

	return TRUE


/obj/item/ashen_scrying_orb/proc/stop_scrying(mob/user)
	if(scrying_user != user)
		return FALSE

	if(user && user.client)
		if(QDELETED(scrying_target) || user.client.eye == scrying_target)
			user.reset_perspective()

	scrying_user = null
	scrying_target = null

	to_chat(user, span_notice("The vision fades from the orb."))

	return TRUE

/obj/item/ashen_scrying_orb/Destroy()
	if(scrying_user && scrying_user.client)
		if(QDELETED(scrying_target) || scrying_user.client.eye == scrying_target)
			scrying_user.reset_perspective()

	scrying_user = null
	scrying_target = null

	return ..()
