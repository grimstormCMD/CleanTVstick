# CleanTVstick

Rensar Xiaomi TV-stickor från onödiga appar med ADB över wifi från Windows, utan root. Paketen stängs av med `pm disable-user` och avinstalleras inte, så allt går att slå på igen.

## Resultat

- [Sticka 1: MiTV-AFMU1, Google TV 14](sticka-1-MiTV-AFMU1/RESULTAT.md): tio paket avstängda.
- [Sticka 2: MiTV-AFMU1, Google TV 14](sticka-2-MiTV-AFMU1/RESULTAT.md): samma tio paket avstängda.

## Så här gör du

1. **Slå på felsökning på stickan.** Gå till Inställningar > System > Om, tryck sju gånger på build-raden och slå på USB-felsökning under Utvecklaralternativ.
2. **Installera ADB på datorn:** `winget install Google.PlatformTools`
3. **Läs av stickan** (ändrar inget):
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\1-las-av-stickan.ps1 -Ip 192.168.1.50
   ```
4. **Välj paket utifrån avläsningen.** Listan för en modell passar inte säkert en annan.
5. **Stäng av i små omgångar:**
   ```powershell
   adb connect 192.168.1.50:5555
   adb -s 192.168.1.50:5555 shell pm disable-user --user 0 com.miui.tv.analytics
   ```
6. **Vänta minst 30 sekunder** och starta sedan om. Vid en omstart efter bara några sekunder försvann avstängningarna.
7. **Testa** hemknappen, apparna, röstsökning och castning efter varje omgång.
8. **Slå av USB-felsökningen** när allt är klart.

## Ångra

`angra.ps1` slår på de tio paketen som stängdes av på båda stickorna. Det är testat mot en simulerad ADB, men inte kört mot en riktig sticka.

```powershell
powershell -ExecutionPolicy Bypass -File .\angra.ps1 -Ip 192.168.1.50
```

Lägg till `-Paket` med kommaseparerade namn för att slå på bara vissa. Vänta minst 30 sekunder och starta sedan om stickan.

## Innan du delar en avläsning

Avläsningar kan innehålla uppgifter om din enhet. Mapparna `avlasning-*` och `omgang*` ignoreras därför av git.
