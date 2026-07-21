local MakePlayerCharacter = require "prefabs/player_common"

local assets = {
    Asset("SCRIPT", "scripts/prefabs/player_common.lua"),
}

-- Your character's stats
TUNING.ATAGO_HEALTH = 200
TUNING.ATAGO_HUNGER = 200
TUNING.ATAGO_SANITY = 200

-- Custom starting inventory
TUNING.GAMEMODE_STARTING_ITEMS.DEFAULT.ATAGO = {
}

local start_inv = {}
for k, v in pairs(TUNING.GAMEMODE_STARTING_ITEMS) do
    start_inv[string.lower(k)] = v.ATAGO
end
local prefabs = FlattenTree({ start_inv, { "splash_green" } }, true)

-- Woodie style walk on water
local function SetupWalkOnWater(inst)
	if inst.components.drownable ~= nil and not TheWorld:HasTag("cave") then
		if inst.components.drownable.enabled == false then
			return
		end
		inst.components.drownable.enabled = false
		inst.Physics:SetCollisionMask(
			COLLISION.GROUND,
			COLLISION.OBSTACLES,
			COLLISION.SMALLOBSTACLES,
			COLLISION.CHARACTERS,
			COLLISION.GIANTS
		)
		inst.Physics:Teleport(inst.Transform:GetWorldPosition())
	end
end

-- When the character is revived from human
local function onbecamehuman(inst)
	-- Set speed when not a ghost (optional)
	inst.components.locomotor:SetExternalSpeedMultiplier(inst, "atago_speed_mod", 1)
	SetupWalkOnWater(inst)
	if inst.components.walktransitionwatcher ~= nil then
		inst.components.walktransitionwatcher:Start()
	end
end

local function RevertWalkOnWater(inst)
	if inst.components.drownable ~= nil and inst.components.drownable.enabled == false then
		inst.components.drownable.enabled = true
		if inst:HasTag("playerghost") then
			return
		end
		inst.Physics:SetCollisionMask(
			COLLISION.WORLD,
			COLLISION.OBSTACLES,
			COLLISION.SMALLOBSTACLES,
			COLLISION.CHARACTERS,
			COLLISION.GIANTS
		)
		inst.Physics:Teleport(inst.Transform:GetWorldPosition())
	end
end

local function onbecameghost(inst)
	-- Remove speed modifier when becoming a ghost
   	inst.components.locomotor:RemoveExternalSpeedMultiplier(inst, "atago_speed_mod")
	if inst.components.walktransitionwatcher ~= nil then
		inst.components.walktransitionwatcher:Stop()
	end
	RevertWalkOnWater(inst)
end

-- When loading or spawning the character
local function onload(inst)
    inst:ListenForEvent("ms_respawnedfromghost", onbecamehuman)
    inst:ListenForEvent("ms_becameghost", onbecameghost)

    if inst:HasTag("playerghost") then
        onbecameghost(inst)
    else
        onbecamehuman(inst)
    end
end

local function ConfigureAtagoLocomotor(inst)
	if inst.components.locomotor == nil then
		return
	end
	local caps = inst.components.locomotor.pathcaps or {}
	caps.allowocean = true
	inst.components.locomotor.pathcaps = caps
end

-- This initializes for both the server and client. Tags can be added here.
local common_postinit = function(inst) 
	-- Minimap icon
	inst.MiniMapEntity:SetIcon( "atago.tex" )
	inst.ExtraConfigurePlayerLocomotor = ConfigureAtagoLocomotor
end

-- This initializes for the server only. Components are added here.
local master_postinit = function(inst)
				-- Set starting inventory
    inst.starting_inventory = start_inv[TheNet:GetServerGameMode()] or start_inv.default
	-- choose which sounds this character will play
	inst.soundsname = "willow"

	-- Uncomment if "wathgrithr"(Wigfrid) or "webber" voice is used
	--inst.talker_path_override = "dontstarve_DLC001/characters/"

	-- Stats	
	inst.components.health:SetMaxHealth(TUNING.ATAGO_HEALTH)
	inst.components.hunger:SetMax(TUNING.ATAGO_HUNGER)
	inst.components.sanity:SetMax(TUNING.ATAGO_SANITY)

	-- Damage multiplier (optional)
    inst.components.combat.damagemultiplier = 1
	-- Hunger rate (optional)
	inst.components.hunger.hungerrate = 1 * TUNING.WILSON_HUNGER_RATE

	inst.OnLoad = onload
    inst.OnNewSpawn = onload

	-- Damage Aura	Component
	inst:AddComponent("damageaura")
	inst.components.damageaura:Start()
	inst:AddComponent("walktransitionwatcher")
	inst.components.walktransitionwatcher.play_hop_anim = true
	inst.components.walktransitionwatcher.splash_prefab = "splash_green"
	inst:AddComponent("oceanhopwrapper")
	inst.components.walktransitionwatcher.enable_hop_on_ocean_entry = true
	inst.components.walktransitionwatcher.enable_hop_back_to_land = true

	-- Walk on water and keep it after locomotor reconfiguration.
	inst.ExtraConfigurePlayerLocomotor = ConfigureAtagoLocomotor
	ConfigureAtagoLocomotor(inst)
	
end

return MakePlayerCharacter("atago", prefabs, assets, common_postinit, master_postinit, prefabs)
