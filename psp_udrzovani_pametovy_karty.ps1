cls

<#
udrzovani SD karty v konzoly PSP v dobrem ctecim stavu po delsi dobu
asi tak jednou za pul roku spustit tento program
tento scrpt nakopirovat do root adresare na SD karte PSP-cka a spustit ho, vytvori soubor run.bat
ten pak skontrolovat a spustit
#>

[string] $jednotka = $pwd
#echo $jednotka
$pismeno_jednotky = $jednotka.Substring(0,2)

#$pismeno_jednotky = "R:" # slouzilo pro testovani programu
#echo $pismeno_jednotky

$adresar_tmp = $pismeno_jednotky  + "\tmp"
$adresar_hry = $pismeno_jednotky  + "\PSP\GAME\"
$adresar_savedata = $pismeno_jednotky + "\PSP\SAVEDATA"
$soubor_bat = $pismeno_jednotky + "\run.bat"

$cekej = "1" # bude cekat vterin, mezi prikazama v davce "run.bat", pozor promenna type string (tedy v uvozovakach)
$pole_soubor_bat = @()
$pole_soubor_bat += "@echo off"

# smaze starej "run_bat" pro jistotu
Remove-Item -Path $soubor_bat -force -ErrorAction SilentlyContinue
sleep 1

# vytvori v adresari "tmp"
$test_exist_adresar_tmp = Test-Path $adresar_tmp
if ($test_exist_adresar_tmp -clike "False"){ 
$null = New-Item -Path $adresar_tmp -ItemType Directory -Force
}


# adesare na sd karte
$adresare_sd_karta = @()
$adresare_sd_karta += Get-ChildItem $adresar_hry -Directory -Name # zjisti jeno adresare v ceste "E:\PSP\GAME\*"
$d_adresare_sd_karta = $adresare_sd_karta.Length
$poc = 1

# mkdir E:\tmp
$cmd_1a = 'mkdir "' + $adresar_tmp + '"'
echo $cmd_1a
$pole_soubor_bat += $cmd_1a

$cmd_1b = "sleep " + $cekej # bude cakat vterin, mezi prikazama v "run.bat"
echo $cmd_1b
$pole_soubor_bat += $cmd_1b

for ( $aa = 0; $aa -le $d_adresare_sd_karta-1; $aa++ ) {

$adresar = $adresare_sd_karta[$aa]                    

$cmd_1c = "echo "
$cmd_1c += [string] $poc + "/" + [string] $d_adresare_sd_karta
echo $cmd_1c
$pole_soubor_bat += $cmd_1c

$cmd_1 = "xcopy /E /H /K /V /F /I /Y "
$cmd_1 += '"' + $adresar_hry + $adresar + '" "' + $adresar_tmp + "\" + $adresar + '\"'
echo $cmd_1
#Write-Host -ForegroundColor yellow $cmd_1 # barvy slouzili pro lepsi rozliseni pri odladovani programu, potom vypnuty
$pole_soubor_bat += $cmd_1
echo $cmd_1b
$pole_soubor_bat += $cmd_1b

$cmd_3 = "rmdir /S /Q "
$cmd_3 += '"' + $adresar_hry + $adresar + '"'
echo $cmd_3
#Write-Host -ForegroundColor cyan $cmd_3
$pole_soubor_bat += $cmd_3
echo $cmd_1b
$pole_soubor_bat += $cmd_1b

$cmd_4b = "move " + '"' + $adresar_tmp + "\" + $adresar + '" "' + $adresar_hry + '"'
echo $cmd_4b
#write-host -ForegroundColor Red $cmd_4b
$pole_soubor_bat += $cmd_4b

echo $cmd_1b
$pole_soubor_bat += $cmd_1b

$poc++
}


# nakonec taky jeste prida kopirovani adresare "SAVEDATA" ( ulozene herni pozice ) !!
$pole_soubor_bat += ""
echo ""

$cmd_6 = "xcopy /E /H /K /V /F /I /Y " + '"' + $adresar_savedata + '" "' + $adresar_tmp + "\" + "SAVEDATA" + '\"'
echo $cmd_6
#Write-Host -ForegroundColor Cyan $cmd_6
$pole_soubor_bat += $cmd_6
echo $cmd_1b
#Write-Host -ForegroundColor Cyan $cmd_1b
$pole_soubor_bat += $cmd_1b

$cmd_7 = "rmdir /S /Q " + '"' + $adresar_savedata + '"'
echo $cmd_7
#Write-Host -ForegroundColor Cyan $cmd_7
$pole_soubor_bat += $cmd_7
echo $cmd_1b
#Write-Host -ForegroundColor Cyan $cmd_1b
$pole_soubor_bat += $cmd_1b

$cmd_8b = "move " + '"' + $adresar_tmp + "\" + "SAVEDATA" + '" "' + $pismeno_jednotky + "\PSP\" + '"'
echo $cmd_8b
#Write-Host -ForegroundColor Cyan $cmd_8b
$pole_soubor_bat += $cmd_8b


# po spusteni "run.bat" a jeho spusteni jeste jako posledni operaci vytvori v root SD karty soubor "last_PowerShell_udate.txt"
# ve kterem bude datum posledniho spusteni/oziveni pameti SD karty
$cmd_9 = "date /t > " + '"' + $pismeno_jednotky + "\posledni_obnova_datum.txt" + '"'
echo ""
echo $cmd_9
$pole_soubor_bat += $cmd_9


$cmd_10 = "pause"
#echo $cmd_10
$pole_soubor_bat += $cmd_10

# zapis davkoveho souboru pro kopirovani
Set-Content -Path $soubor_bat -Encoding ASCII -Value $pole_soubor_bat
#sleep 1
echo ""
echo "spust soubor $soubor_bat"
#Write-Host -ForegroundColor Gray "spust soubor $soubor_bat"


# pause
Read-Host -Prompt "Press ENTER to exit"
#sleep 20

