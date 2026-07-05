function Remove-AllTexAndXml {
    Write-Host "Removing all .tex and .xml files from the current directory and its subdirectories..."

    Get-ChildItem -Path . -Recurse -File -Filter "*.tex" | Remove-Item
    Get-ChildItem -Path . -Recurse -File -Filter "*.xml" | Remove-Item

    Write-Host "All .tex and .xml files have been removed."

    
}

function Rename-FolderAndFiles {
    param (
        [string]$character,
        [string]$new_character
    )

    Write-Host ""
    Get-ChildItem -Path . -Recurse |
    Sort-Object FullName -Descending |
    ForEach-Object {
        try {
            $newName = $_.Name -replace [regex]::Escape($character), $new_character

            if ($newName -ne $_.Name) {
                Write-Host "Renaming:"
                Write-Host "  $($_.FullName)"
                Write-Host "  -> $newName"
                Rename-Item -LiteralPath $_.FullName -NewName $newName
            }
        }
        catch {
            Write-Host "Error renaming '$($_.FullName)': $($_.Exception.Message)"
        }
    }

    Write-Host "Renaming of folders and files complete."
}

function Rename-modmain {
    param (
        [string]$character,
        [string]$upper_character = $character.ToUpper(),
        [string]$new_character,
        [string]$upper_new_character = $new_character.ToUpper(),
        [string]$character_ingame,
        [string]$new_character_ingame
    )

    $file = ".\modmain.lua"
    $content = Get-Content -LiteralPath $file -Raw
    $newContent = $content.Replace($character, $new_character)
    if ($content -eq $newContent) {
        Write-Host "No occurrences of '$character' were found."
        exit 1
    }
    $newContent = $newContent.Replace($upper_character, $upper_new_character)
    if ($content -eq $newContent) {
        Write-Host "No occurrences of '$upper_character' were found."
        exit 1
    }
    $newContent = $newContent.Replace($character_ingame, $new_character_ingame)
    if ($content -eq $newContent) {
        Write-Host "No occurrences of '$character_ingame' were found."
        exit 1
    }

    # All replacements were successful, write the new content back to the file
    Set-Content -LiteralPath $file -Value $newContent -NoNewline
    Write-Host "Replacement in 'modmain.lua' complete."
}

function Rename-Prefab {
    param (
        [string]$character,
        [string]$upper_character = $character.ToUpper(),
        [string]$new_character,
        [string]$upper_new_character = $new_character.ToUpper(),
        [string]$character_ingame,
        [string]$new_character_ingame
    )

    $file = ".\scripts\prefabs\$new_character.lua"
    $file_none = ".\scripts\prefabs\$new_character`_none.lua"
    if (-not (Test-Path $file)) {
        Write-Host "Error: prefab file '$file' not found in the current directory."
        exit 1
    }
    if (-not (Test-Path $file_none)) {
        Write-Host "Error: prefab file '$file_none' not found in the current directory."
        exit 1
    }

    $content = Get-Content -LiteralPath $file -Raw
    $newContent = $content.Replace($character, $new_character)
    if ($content -eq $newContent) {
        Write-Host "No occurrences of '$character' were found in prefab '$file'."
        exit 1
    }
    $newContent = $newContent.Replace($upper_character, $upper_new_character)
    if ($content -eq $newContent) {
        Write-Host "No occurrences of '$upper_character' were found in prefab '$file'."
        exit 1
    }
    $newContent = $newContent.Replace($character_ingame, $new_character_ingame)
    if ($content -eq $newContent) {
        Write-Host "No occurrences of '$character_ingame' were found in prefab '$file'."
        exit 1
    }

    $content_none = Get-Content -LiteralPath $file_none -Raw
    $newContent_none = $content_none.Replace($character, $new_character)
    if ($content_none -eq $newContent_none) {
        Write-Host "No occurrences of '$character' were found in prefab '$file_none'."
        exit 1
    }
    $newContent_none = $newContent_none.Replace($upper_character, $upper_new_character)
    if ($content_none -eq $newContent_none) {
        Write-Host "No occurrences of '$upper_character' were found in prefab '$file_none'."
        exit 1
    }
    $newContent_none = $newContent_none.Replace($character_ingame, $new_character_ingame)
    if ($content_none -eq $newContent_none) {
        Write-Host "No occurrences of '$character_ingame' were found in prefab '$file_none'."
        exit 1
    }

    # All replacements were successful, write the new content back to the file
    Set-Content -LiteralPath $file -Value $newContent -NoNewline
    Set-Content -LiteralPath $file_none -Value $newContent_none -NoNewline
    Write-Host "Replacement in prefabs complete."
}

$character = Read-Host "Enter the character text to replace (default: esctemplate)"
$new_character = Read-Host "Enter the replacement character text"
$character_ingame = Read-Host "Enter the in-game character text to replace (default: Esc)"
$new_character_ingame = Read-Host "Enter the replacement in-game character text"
# Set to defaults if any of the parameters are empty
if (-not $character) {
    $character = "esctemplate"
}
if (-not $new_character) {
    Write-Host "Error: Replacement character text cannot be empty."
    exit 1
}
if (-not $character_ingame) {
    $character_ingame = "Esc"
}
if (-not $new_character_ingame) {
    Write-Host "Error: Replacement in-game character text cannot be empty."
    exit 1
}

Remove-AllTexAndXml
Rename-FolderAndFiles -character $character -new_character $new_character
Rename-modmain -character $character -new_character $new_character -character_ingame $character_ingame -new_character_ingame $new_character_ingame
Rename-Prefab -character $character -new_character $new_character -character_ingame $character_ingame -new_character_ingame $new_character_ingame
