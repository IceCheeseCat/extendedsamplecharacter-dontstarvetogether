local assets =
{
	Asset( "ANIM", "anim/atago.zip" ),
	Asset( "ANIM", "anim/ghost_atago_build.zip" ),
}

local skins =
{
	normal_skin = "atago",
	ghost_skin = "ghost_atago_build",
}

return CreatePrefabSkin("atago_none",
{
	base_prefab = "atago",
	type = "base",
	assets = assets,
	skins = skins, 
	skin_tags = {"ATAGO", "CHARACTER", "BASE"},
	build_name_override = "atago",
	rarity = "Character",
})