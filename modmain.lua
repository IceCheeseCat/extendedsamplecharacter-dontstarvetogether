PrefabFiles = {
	"atago",
	"atago_none",
    "bucket"
}

Assets = {
    Asset( "IMAGE", "images/saveslot_portraits/atago.tex" ),
    Asset( "ATLAS", "images/saveslot_portraits/atago.xml" ),

    Asset( "IMAGE", "images/selectscreen_portraits/atago.tex" ),
    Asset( "ATLAS", "images/selectscreen_portraits/atago.xml" ),
	
    Asset( "IMAGE", "images/selectscreen_portraits/atago_silho.tex" ),
    Asset( "ATLAS", "images/selectscreen_portraits/atago_silho.xml" ),

    Asset( "IMAGE", "bigportraits/atago.tex" ),
    Asset( "ATLAS", "bigportraits/atago.xml" ),
	
	Asset( "IMAGE", "images/map_icons/atago.tex" ),
	Asset( "ATLAS", "images/map_icons/atago.xml" ),
	
	Asset( "IMAGE", "images/avatars/avatar_atago.tex" ),
    Asset( "ATLAS", "images/avatars/avatar_atago.xml" ),
	
	Asset( "IMAGE", "images/avatars/avatar_ghost_atago.tex" ),
    Asset( "ATLAS", "images/avatars/avatar_ghost_atago.xml" ),
	
	Asset( "IMAGE", "images/avatars/self_inspect_atago.tex" ),
    Asset( "ATLAS", "images/avatars/self_inspect_atago.xml" ),
	
	Asset( "IMAGE", "images/names_atago.tex" ),
    Asset( "ATLAS", "images/names_atago.xml" ),
	
	Asset( "IMAGE", "images/names_gold_atago.tex" ),
    Asset( "ATLAS", "images/names_gold_atago.xml" ),
    Asset( "ATLAS", "images/names_atago.xml" ),
	
	Asset( "IMAGE", "images/bucket.tex" ),
    Asset( "ATLAS", "images/bucket.xml" ),

	Asset( "IMAGE", "images/bucket_x2.tex" ),
    Asset( "ATLAS", "images/bucket_x2.xml" ),
    
	Asset( "IMAGE", "images/bucket_x4.tex" ),
    Asset( "ATLAS", "images/bucket_x4.xml" ),

}

AddMinimapAtlas("images/map_icons/atago.xml")

local require = GLOBAL.require
local STRINGS = GLOBAL.STRINGS

-- The character select screen lines
STRINGS.CHARACTER_TITLES.atago = "The Heavy Cruiser final boss."
STRINGS.CHARACTER_NAMES.atago = "Atago"
STRINGS.CHARACTER_DESCRIPTIONS.atago = "*Perk 1\n*Perk 2\n*Perk 3"
STRINGS.CHARACTER_QUOTES.atago = "\"Quote\""
STRINGS.CHARACTER_SURVIVABILITY.atago = "Slim"

-- Custom speech strings
STRINGS.CHARACTERS.ATAGO = require "speech_atago"

-- The character's name as appears in-game 
STRINGS.NAMES.ATAGO = "Atago"
STRINGS.SKIN_NAMES.atago_none = "Atago"

-- The skins shown in the cycle view window on the character select screen.
-- A good place to see what you can put in here is in skinutils.lua, in the function GetSkinModes
local skin_modes = {
    { 
        type = "ghost_skin",
        anim_bank = "ghost",
        idle_anim = "idle", 
        scale = 0.75, 
        offset = { 0, -25 } 
    },
}

-- Add mod character to mod character list. Also specify a gender. Possible genders are MALE, FEMALE, ROBOT, NEUTRAL, and PLURAL.
AddModCharacter("atago", "FEMALE", skin_modes)
