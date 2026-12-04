# Star Conflict heal numbers: green floating numbers over allies you heal.
#   heal-numbers.ps1               install (or repair after a Steam update / file check)
#   heal-numbers.ps1 -Uninstall    restore the original game.exe and remove the Lua blocks
#   -GamePath "D:\Games\star conflict"   if the game is not found in the Steam libraries
# Changes: win64\game.exe (3 places, original kept as game.exe.orig) and 3 UI Lua files (marked blocks).
# Windows PowerShell 5.1, no admin rights needed for a normal Steam library.
param([switch]$Uninstall, [string]$GamePath = "")
$ErrorActionPreference = "Stop"

$StockSha   = "3B017338E334EC1F3F4C21F53BA7E34A444D8B5B528299781650BAB54B3FD938"   # game.exe 1.99.0.167303 (win64)
$PatchedSha = "E6E6CB8F8BA0BBDDEFB4D91504BD8A519FF43CCFE3280D4F13CFA0D7C5D6B021"
# file offset, stock bytes, new bytes
$ExePatches = @(
    # heal handler: call the Lua hook when the heal target OR the healer is the local player (stock: target only)
    @(0x1c1755, "837e14ff4c89a424f00100000f84b2010000488b05025ce100488d0dfb5be10033d2ff50483946140f8596010000",
                "4c89a424f0010000488b050c5ce100488d0d055ce10033d2ff5048394614740e3946040f859b0100009090909090"),
    # 3rd Lua argument: the target's entity id instead of the healer's player index
    @(0x1c18b8, "04", "10"),
    # hook name OnPlayerGotHeal -> OnPlayerHealEvt (same length), so the stock UI function never gets the new arguments
    @(0xaf6b08, "476f744865616c", "4865616c457674")
)

$Begin = "-- SC heal numbers mod begin`r`n"
$End   = "-- SC heal numbers mod end`r`n"
$Lua = @(
    @{ File = "data\ui\scripts\public\uipublic.lua"
       Anchor = "function UI:OnPlayerGotHeal( healVal, healerEntityId, healerPlayerIdx )`r`n`r`n`tif UI.HudWnd then`t`r`n`t`tUI.HudWnd:OnPlayerGotHeal( healVal, healerEntityId, healerPlayerIdx )`r`n`tend`r`n`r`nend`r`n"
       Body = @'
-- patched game.exe: every heal where the local player is the target OR the healer
function UI:OnPlayerHealEvt( healVal, healerEntityId, targetEntityId )
	if UI.HudWnd and UI.HudWnd.OnPlayerHealEvt then
		UI.HudWnd:OnPlayerHealEvt( healVal, healerEntityId, targetEntityId )
	end
end
'@ },
    @{ File = "data\ui\scripts\windows\hudwnd.lua"
       Anchor = "function UI.HudWnd:OnPlayerGotHeal( healVal, healerEntityId, healerPlayerIdx )`r`n`r`n`tUI.HudIncomingStates:OnPlayerGotHeal( healVal, healerEntityId, healerPlayerIdx )`r`n`r`nend`r`n"
       Body = @'
-- heals received keep going to the incoming states (as in stock); own heals on others go to the ally marks
function UI.HudWnd:OnPlayerHealEvt( healVal, healerEntityId, targetEntityId )
	local myShip = _G.CL_GetLocalPlayerShip()
	local myId = myShip and myShip:GetId() or -1
	if targetEntityId == myId then
		UI.HudIncomingStates:OnPlayerGotHeal( healVal, healerEntityId, -1 )
	elseif UI.HudObjectsMarksWnd.OnPlayerDidHeal then
		UI.HudObjectsMarksWnd:OnPlayerDidHeal( healVal, targetEntityId )
	end
end
'@ },
    @{ File = "data\ui\scripts\windows\hudobjectsmarkswnd.lua"
       Anchor = "`tself:AddDamageRecord( mark, damageVal, damageFlags )`r`n`r`nend`r`n"
       Body = @'
-- green numbers for your own heals; ticks within 0.5 s are summed into one number
UI.HudObjectsMarksWnd.scHealColor = 0xff3cff5a
UI.HudObjectsMarksWnd.scHealSumTime = 0.5
function UI.HudObjectsMarksWnd:OnPlayerDidHeal( healVal, targetEntityId )
	if not self:IsOnScreen() then return end
	if UI.HudWnd:IsWorldLookMode( UI.HudWnd:GetMode() ) then return end
	local mark = self.marks[ targetEntityId ]
	if not mark or mark.bDead or mark.bHideDamageRecords then return end
	local curTime = _G.TimerGetGameTime()
	local acc = mark.scHealAcc
	if acc and curTime - acc.time < self.scHealSumTime and mark.damageRecords and mark.damageRecords[ acc.idx ] == acc.record then
		acc.val = acc.val + healVal
		acc.record.metaText:SetText( "+" .. tostring( UI:RoundClampOne( acc.val ) ), true )
		return
	end
	self:AddDamageRecord( mark, healVal, 0 )
	local idx = mark.lastDamageRecordIdx
	local record = mark.damageRecords and mark.damageRecords[ idx ]
	if not record then return end
	record.metaText:SetColor( UI:SetAlpha( self.scHealColor, record.alpha ) )
	record.metaText:SetText( "+" .. tostring( UI:RoundClampOne( healVal ) ), true )
	mark.scHealAcc = { time = curTime, val = healVal, idx = idx, record = record }
end
'@ }
)

$Latin1 = [Text.Encoding]::GetEncoding(28591)   # byte-exact round trip for any file encoding

function Get-Sha([byte[]]$b) {
    $s = [Security.Cryptography.SHA256]::Create()
    try { return (($s.ComputeHash($b) | ForEach-Object { $_.ToString("X2") }) -join "") } finally { $s.Dispose() }
}
function Get-Bytes([string]$hex) {
    $r = New-Object byte[] ($hex.Length / 2)
    for ($i = 0; $i -lt $r.Length; $i++) { $r[$i] = [Convert]::ToByte($hex.Substring($i * 2, 2), 16) }
    return ,$r
}

function Find-Game {
    $roots = @()
    foreach ($key in "HKCU:\Software\Valve\Steam", "HKLM:\SOFTWARE\WOW6432Node\Valve\Steam") {
        try { $p = (Get-ItemProperty $key -ErrorAction Stop); if ($p.SteamPath) { $roots += $p.SteamPath }; if ($p.InstallPath) { $roots += $p.InstallPath } } catch {}
    }
    $libs = @()
    foreach ($r in $roots | Select-Object -Unique) {
        $libs += $r
        $vdf = Join-Path $r "steamapps\libraryfolders.vdf"
        if (Test-Path $vdf) { $libs += ([regex]::Matches((Get-Content $vdf -Raw), '"path"\s+"([^"]+)"') | ForEach-Object { $_.Groups[1].Value -replace '\\\\', '\' }) }
    }
    foreach ($l in $libs | Select-Object -Unique) {
        $g = Join-Path $l "steamapps\common\star conflict"
        if (Test-Path (Join-Path $g "win64\game.exe")) { return $g }
    }
    return $null
}

function Set-LuaBlock($file, $anchor, $body, [bool]$on) {
    if (-not (Test-Path $file)) { throw "File not found: $file" }
    $text = $Latin1.GetString([IO.File]::ReadAllBytes($file))
    $pattern = "`r`n" + [regex]::Escape($Begin) + "(?s).*?" + [regex]::Escape($End)
    $clean = [regex]::Replace($text, $pattern, "")
    $desired = $clean
    if ($on) {
        $i = $clean.IndexOf($anchor, [StringComparison]::Ordinal)
        if ($i -lt 0 -or $clean.IndexOf($anchor, $i + 1, [StringComparison]::Ordinal) -ge 0) { throw "Unknown version of $file (a mod or a game update changed it)" }
        $at = $i + $anchor.Length
        $b = ($body.Trim() -replace "`r?`n", "`r`n") + "`r`n"
        $desired = $clean.Substring(0, $at) + "`r`n" + $Begin + $b + $End + $clean.Substring($at)
    }
    if ($desired -ne $text) { [IO.File]::WriteAllBytes($file, $Latin1.GetBytes($desired)) }
}

if (-not $GamePath) { $GamePath = Find-Game }
if (-not $GamePath -or -not (Test-Path (Join-Path $GamePath "win64\game.exe"))) {
    throw "Star Conflict not found. Run again with -GamePath ""<game folder>"" (the folder that contains win64 and data)."
}
$exe = Join-Path $GamePath "win64\game.exe"
$orig = "$exe.orig"
Write-Host "Game: $GamePath"
if (Get-Process game -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $exe }) { throw "Close the game first." }

$cur = Get-Sha ([IO.File]::ReadAllBytes($exe))
if ($Uninstall) {
    if ($cur -eq $PatchedSha) {
        if (-not (Test-Path $orig) -or (Get-Sha ([IO.File]::ReadAllBytes($orig))) -ne $StockSha) { throw "game.exe.orig is missing or not original: use Steam 'Verify integrity of game files' instead." }
        Copy-Item $orig $exe -Force
    }
    foreach ($l in $Lua) { Set-LuaBlock (Join-Path $GamePath $l.File) $l.Anchor $l.Body $false }
    if (Test-Path $orig) { Remove-Item $orig -Force }
    Write-Host "Removed: original game.exe and UI files restored." -ForegroundColor Green
    exit 0
}

if ($cur -eq $StockSha) {
    $b = [IO.File]::ReadAllBytes($exe)
    foreach ($p in $ExePatches) {
        $from = Get-Bytes $p[1]; $to = Get-Bytes $p[2]
        for ($k = 0; $k -lt $from.Length; $k++) { if ($b[$p[0] + $k] -ne $from[$k]) { throw ("game.exe bytes differ at 0x{0:x}" -f $p[0]) } }
        [Array]::Copy($to, 0, $b, $p[0], $to.Length)
    }
    if ((Get-Sha $b) -ne $PatchedSha) { throw "Patched hash mismatch, nothing changed." }
    Copy-Item $exe $orig -Force
    [IO.File]::WriteAllBytes($exe, $b)
    Write-Host "game.exe patched (original saved as game.exe.orig)."
} elseif ($cur -eq $PatchedSha) {
    Write-Host "game.exe already patched."
} else {
    throw "Unknown game.exe version ($($cur.Substring(0,16))...). Nothing changed. Run Steam 'Verify integrity of game files' and try again."
}
foreach ($l in $Lua) { Set-LuaBlock (Join-Path $GamePath $l.File) $l.Anchor $l.Body $true }
Write-Host "Installed. Start the game as usual: green numbers appear over allies you heal." -ForegroundColor Green
