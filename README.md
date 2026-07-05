# Extended Sample Character for Don't Starve Together
A character mod template.

The full tutorial can be found on the Klei forums [here](https://forums.kleientertainment.com/forums/topic/46849-tutorial-using-extended-sample-character-template/)

Features:
- Basic coding for a character mod
- All sprites and symbols to build a character
- Extended drawing areas for custom art
- Updated for Don't Starve Together

This requires Don't Starve Mod Tools to autocompile .png files that are modified.
The .scml is built in a way that you can use Spriter (included with Don't Starve Mod Tools) to preview the changes you make. The .scml file is not intended to be changed itself, and changes may not correctly reflect how it appears in-game.
A folder of cleared sprites has been included to easily remove unwanted parts from your character.

## Renaming files, folder and modmain.lua
You can rename the character from esctemplate to your own character name by running the `rename_folder_and_files.ps1` and `rename_modmain.ps1` script in PowerShell.

`setup.ps1` will run both scripts in order to rename the folder, files and modmain.lua to your character name. It would also delete *.tex and *.xml files. You will be prompted to enter your character name when running the script.
