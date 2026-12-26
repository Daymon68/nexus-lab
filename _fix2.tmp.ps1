$p = Join-Path $PSScriptRoot 'script.js'
$CR = [string][char]13 + [string][char]10
$t = [System.IO.File]::ReadAllText($p)

$oldA = '    u.lang = "ru-RU";'
if (-not $t.Contains($oldA)) { throw 'anchorA missing' }
$newA = $oldA + $CR + '    u.onerror = function (err) { nexusCoreAddMsg("[!] Ошибка речевого модуля: " + (err && err.error ? err.error : "unknown"), "sys"); };'
$t = $t.Replace($oldA, $newA)

$oldB = '  nexusCoreSetStatus("idle");' + $CR + '}'
if (-not $t.Contains($oldB)) { throw 'anchorB missing' }
$diag = '' +
'  setTimeout(function () {' + $CR +
'    nexusCorePickVoice();' + $CR +
'    var synthOk = !!window.speechSynthesis;' + $CR +
'    var ruCount = 0;' + $CR +
'    if (synthOk) { ruCount = window.speechSynthesis.getVoices().filter(function (v) { return v.lang && v.lang.toLowerCase().indexOf("ru") === 0; }).length; }' + $CR +
'    nexusCoreAddMsg("⚙️ Сборка колонки v2.1 // TTS: " + (synthOk ? "доступен" : "НЕДОСТУПЕН В ЭТОМ БРАУЗЕРЕ") + ", русских голосов: " + ruCount + (nexusCore.voice ? ", выбран: " + nexusCore.voice.name : "") + ".", "sys");' + $CR +
'  }, 300);' + $CR +
'}'
$newB = '  nexusCoreSetStatus("idle");' + $CR + $diag
$t = $t.Replace($oldB, $newB)

[System.IO.File]::WriteAllText($p, $t, (New-Object System.Text.UTF8Encoding($false)))
Write-Output 'PATCH OK'