# Sticka 1: MiTV-AFMU1

Google TV på Android 14, avläst och rensad 2026-12-29. Troligen Xiaomi TV Stick 4K, andra generationen.

## Avstängda paket

| Omgång | Paket | Vad det är |
|---|---|---|
| 1 | `com.miui.tv.analytics` | Xiaomis användningsstatistik |
| 1 | `com.xiaomi.statistic` | Xiaomis statistik |
| 1 | `com.google.android.feedback` | Felrapporter till Google |
| 1 | `com.google.android.play.games` | Google Play Spel |
| 1 | `com.android.printspooler` | Utskrift |
| 1 | `com.google.android.syncadapters.calendar` | Kalendersynk |
| 2 | `com.mitv.tvhome.atv` | Xiaomis egen hemvy |
| 2 | `com.mitv.tvhome.michannel` | Troligen Xiaomis kanalrad |
| 2 | `com.mitv.tvhome.mitvplus` | Xiaomis rekommendationer/TV+ |
| 2 | `com.mitv.tvhome.oemtab` | Troligen Xiaomis flik på startskärmen |

Alla tio var fortfarande avstängda efter omstart. Inga appkrascher fanns i loggen. Två `init`-fel vid uppstart fanns även när inget var avstängt.

## Minne cirka 85 sekunder efter start

| Läge | Ledigt | Använt | Växlingsminne |
|---|---|---|---|
| Inget avstängt | 414 MB | 1 595 MB | 183 MB |
| Omgång 1 (Netflix öppet) | 505 MB | 1 526 MB | 388 MB |
| Omgång 1 och 2 (hemskärmen) | 599 MB | 1 419 MB | 201 MB |

Det är en mätning per läge, så se siffrorna som en fingervisning.

## Medvetet orört

- **Googles startskärm och installationsguiden** (`launcherx`, `setupwraith`): på en annan modell gav en avstängd startskärm [upprepade systemkrascher](https://github.com/Gathin23/cleanyourtv/issues/90), och på en Google-box [slutade castning fungera](https://github.com/Gathin23/cleanyourtv/issues/500) när installationsguiden stängdes av.
- Play-tjänster, Chromecast, fjärrkontroll, Bluetooth, tangentbord, inställningar och systemuppdatering.
- Animationer och processgräns.

## Filer

- `modell.txt`, `paket-system.txt`, `paket-egna.txt`, `startskarmar-alla.txt`: läget före rensningen.
- `paket-avstangda.txt`: de tio avstängda paketen med versionskod.
