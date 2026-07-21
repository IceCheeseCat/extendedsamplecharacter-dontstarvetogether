-- This information tells other players more about the mod
name = "Atago, the Heavy Cruiser final boss"
description = "Atago is a character mod for Don't Starve Together. She is a character from the game Kantai Collection. This mod adds Atago as a playable character in the game, complete with her own unique abilities and stats. Enjoy playing as Atago and explore the world of Don't Starve Together with her!"
author = "IceCheeseCat"
version = "0.0.1" -- This is the version of the template. Change it to your own number.

-- This is the URL name of the mod's thread on the forum; the part after the ? and before the first & in the url
forumthread = ""

-- This lets other players know if your mod is out of date, update it to match the current version in the game
api_version = 10

-- Compatible with Don't Starve Together
dst_compatible = true

-- Not compatible with Don't Starve
dont_starve_compatible = false
reign_of_giants_compatible = false
shipwrecked_compatible = false

-- Character mods are required by all clients
all_clients_require_mod = true 

icon_atlas = "modicon.xml"
icon = "modicon.tex"

-- The mod's tags displayed on the server list
server_filter_tags = {
"character",
}

-- configuration_options = {
--     {
--         name    = "max_health",
--         label   = "Max Health",
--         options = {
--             {description = "150",    data = 150},
--             {description = "200", data = 200},
--             {description = "250",   data = 250},
--         },
--         default = 200,
--     }
-- }
