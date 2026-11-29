# Motorizovaná žaluzie horkovzdušného rozvodu

Automatické ovládání žaluzie na výdechu horkovzdušného rozvodu od krbu. Mechanickou žaluzii ve stropní mřížce otáčí kontinuální servo přes táhlo a koncové spínače hlídají její krajní polohy. Řídí ji ESP32 s firmwarem [ESPHome](https://esphome.io) podle teploty v místnosti: když je zima, žaluzii otevře, když je teplo, zavře. Mezi oběma prahy je hystereze. Dvěma tlačítky na stěnové jednotce lze žaluzii kdykoli otevřít nebo zavřít ručně.

> [!WARNING]
> Horkovzdušný rozvod potřebuje odvod tepla. Pokud by se zavřely všechny vyústky, může se krbová vložka nebo potrubí přehřát. Ponechte alespoň jednu vyústku neregulovanou nebo zajistěte obtok podle požadavků výrobce vložky.

Zařízení pracuje samostatně. Home Assistant ani Wi-Fi k regulaci nepotřebuje, slouží jen k nastavení a sledování.

Sestava má dvě 3D tištěné krabičky propojené kabelem UTP:

- **Stěnová jednotka:** napájení, ESP32, čidlo teploty a ovládací tlačítka.
- **Stropní jednotka:** servo, koncové spínače a svorky napájení, připevněná na sádrokartonový strop vedle mřížky.

| Stěnová jednotka | Stropní jednotka |
| :---: | :---: |
| ![Stěnová jednotka](docs/img/stenova-jednotka.png) | ![Stropní jednotka](docs/img/stropni-jednotka.png) |

## Fotografie realizace

| | |
| :---: | :---: |
| ![Fotografie 1](docs/foto/foto-1.jpg) | ![Fotografie 2](docs/foto/foto-2.jpg) |
| *Vnitřek stěnové jednotky, na DPS vlevo napájecí část, vpravo teplotní čidlo s pull-upem* | *Zavíčkovaná stěnová jednotka* |
| ![Fotografie 3](docs/foto/foto-3.jpg) | ![Fotografie 4](docs/foto/foto-4.jpg) |
| *Detail stropní jednotky, na DPS vpravo napájení serva a odvod ovládacího PWM pinu, vlevo svorky koncáků, odvod ovládání serva, pod nimi uprostřed svorkovnice signální země* | *Kompletní stropní jednotka* |

* Poznámka: Bohužel jsem si na DPS zkratoval svorkovnici pro bílozelený kabel od koncáku se zemí (nechtěný cínový můstek), takže jsem svorkovnici obešel čokoládou. *

## Funkce

- **Automatická regulace podle teploty v místnosti** s hysterezí. Pod teplotou T1 se žaluzie otevře, nad teplotou T2 zavře, mezi nimi se nic neděje. Výchozí prahy jsou 21 a 23 °C.
- **Jízda na koncové spínače.** Servo se točí nastavitelnou rychlostí, dokud nesepne koncový spínač dané krajní polohy. Pak se zastaví a signál PWM se odpojí, takže servo netlačí proti dorazu a nebzučí. Polohu drží tření mechanismu žaluzie.
- **Časová pojistka.** Když koncový spínač nesepne do 20 s, servo se zastaví a zařízení ohlásí chybu.
- **Ruční ovládání tlačítky.** Zelené tlačítko žaluzii otevře, červené zavře. Automatika se tím pozastaví na nastavitelnou dobu (výchozí 60 minut) a pak se sama obnoví.
- **Bezpečný stav.** Když čidlo teploty přestane měřit, žaluzie se otevře, aby krb neztratil odvod tepla.
- **Nastavení bez programování.** Prahy T1 a T2, doba ručního režimu, rychlost serva a korekce jeho neutrálu se mění v Home Assistantu nebo ve webovém rozhraní a pamatují se i po výpadku napájení.
- **Integrace do Home Assistantu** přes šifrované nativní API ESPHome a vestavěný webový server na portu 80.
- **Aktualizace firmwaru přes Wi-Fi (OTA).**

## Součástky

| Ks | Součástka | Poznámka |
| --- | --- | --- |
| 1 | [Servo MG995 kontinuální (360°) s kovovými převody](https://dratek.cz/arduino-platforma/122949-servo-mg995-kontinualni-360-s-kovovymi-prevody-12kg.html) | ve stropní jednotce |
| 1 | [Teplotní senzor digitální Dallas DS18B20](https://dratek.cz/arduino-platforma/1187-teplotni-senzor-digitalni-dallas-ds18b20.html) | pouzdro TO-92, ve stěnové jednotce |
| 1 | [Vývojová deska ESP32-DevKitC 38pin](https://dratek.cz/arduino-platforma/51547-esp32-devkitc-development-board-38pin.html) | ve stěnové jednotce |
| 1 | [Terminál shield pro ESP32-DevKitC 38pin](https://dratek.cz/arduino-platforma/232550-terminal-shield-pro-esp32-devkitc-38pin.html) | ve stěnové jednotce (zjednodušuje propojení svorkami) |
| 1 | [Metalizovaný rezistor 4k7](https://dratek.cz/arduino-platforma/174921-metalizovany-rezistor-4k7-5w-1.html) | R1, pull-up sběrnice 1-Wire; stačí libovolný rezistor 4k7 |
| 2 | [Kondenzátor 470 µF / 50 V](https://dratek.cz/arduino-platforma/7826-kondenzator-470uf-50v.html) | C1 u serva, C3 u ESP32 |
| 1 | [Kondenzátor 100 nF / 50 V](https://dratek.cz/arduino-platforma/7829-kondenzator-100nf-50v.html) | C2 u serva, keramický |
| 1 bal. | [Mini koncový spínač s kladkou WK625, 5 ks](https://botland.cz/koncove-spinace/919-mini-koncovy-spinac-s-kladkou-wk625-5-ks-5904422372958.html) | použijí se 2 ks (kontakty COM, NO, NC) |
| 2 | Tlačítko bez aretace do otvoru Ø 11 mm | zelené (otevřít) a červené (zavřít) |
| 1 | Napájecí zdroj USB-C PD 5 V / 3 A a napájecí modul s konektorem USB-C | modul se dvěma páry vývodů VBUS/GND |
| – | Kabeláž | kabel UTP (do 4 m) mezi jednotkami, propojovací vodiče, smršťovací bužírka |
| – | Konektory | šroubovací svorkovnice do DPS, kolíkové a dutinkové lišty, Dupont konektory, patice pro ESP32 |
| 2 | Univerzální DPS (pájivé pole) | svorky X1 ve stěnové jednotce, svorky X2 s kondenzátory ve stropní jednotce |
| 1 | Krabičky, víčka a spona (3D tisk) | [`hardware`](hardware) |
| – | Vruty a další materiál | různé vruty pro připojení jednotek, šroubování víček a uložení DPS v obou jednotkách |
| 1 | Páka a táhla | spojení hřídele knoflíku žaluzie s pákou serva, z hliníkových profilů |


## Blokové schéma

```mermaid
flowchart LR
    PSU["Zdroj USB-C PD<br/>5 V / 3 A"]
    USB["Napájecí modul USB-C<br/>2× VBUS/GND"]
    ESP["ESP32-DevKitC<br/>ESPHome"]
    DS["DS18B20<br/>teplota místnosti"]
    BTN["Tlačítka<br/>otevřít / zavřít"]
    SERVO["Servo MG995<br/>kontinuální"]
    SW["Koncové spínače<br/>otevřeno / zavřeno"]
    ZAL["Žaluzie<br/>stropní mřížky"]
    HA["Home Assistant<br/>webový prohlížeč"]

    PSU --> USB
    USB -- "větev 2: 5 V" --> ESP
    USB -- "větev 1: 5 V po UTP" --> SERVO
    DS -- "1-Wire" --> ESP
    BTN --> ESP
    ESP -- "PWM po UTP" --> SERVO
    SW -- "NC po UTP" --> ESP
    SERVO -- "páka a táhlo" --> ZAL
    ZAL -. "krajní polohy" .-> SW
    ESP -. "Wi-Fi" .-> HA
```

## Schéma zapojení

![Schéma zapojení](docs/img/schema-zapojeni.svg)

### ESP32

| ESP32 | Připojeno | Funkce |
| --- | --- | --- |
| V5, GND | napájecí modul USB-C, větev 2 (+ C3 470 µF) | napájení desky |
| GPIO25 | UTP modrý → signál serva | PWM 50 Hz |
| GND | UTP bílo-modrý → GND stropní jednotky | zem signálu serva a koncových spínačů |
| GPIO32 | UTP zelený → koncový spínač „otevřeno“, kontakt NC | vstup s pull-upem |
| GPIO33 | UTP bílo-zelený → koncový spínač „zavřeno“, kontakt NC | vstup s pull-upem |
| GPIO4 | DS18B20 DQ | sběrnice 1-Wire |
| 3V3 | DS18B20 VDD | napájení čidla |
| GND | DS18B20 GND | zem čidla |
| GPIO26 | zelené tlačítko (druhý kontakt na GND) | otevřít |
| GPIO27 | červené tlačítko (druhý kontakt na GND) | zavřít |

**Rezistor R1 (4k7)** je zapojený mezi vývody VDD a DQ čidla DS18B20. Bez něj sběrnice 1-Wire nefunguje a čidlo se nenajde.

Pouzdro TO-92 při pohledu na plochou stranu s popisem, nožičkami dolů, má zleva vývody GND, DQ, VDD. Znak „+“ v potisku čidla je součást označení DS18B20+ (bezolovnaté provedení), ne polarita.

### Kabel UTP mezi jednotkami

| Pár | Vodič | Stěnová jednotka | Stropní jednotka |
| --- | --- | --- | --- |
| oranžový | oranžový | X1 +5 V | X2 +5 V |
| | bílo-oranžový | X1 GND | X2 GND |
| hnědý | hnědý | X1 +5 V | X2 +5 V |
| | bílo-hnědý | X1 GND | X2 GND |
| modrý | modrý | ESP32 GPIO25 | servo, signál (oranžový vodič) |
| | bílo-modrý | ESP32 GND | X2 GND |
| zelený | zelený | ESP32 GPIO32 | koncový spínač „otevřeno“, NC |
| | bílo-zelený | ESP32 GPIO33 | koncový spínač „zavřeno“, NC |

Každý napájecí pár nese +5 V i GND, takže přívod a zpětný vodič jsou zkroucené spolu. To snižuje rušení i úbytek napětí. Kontakty COM obou koncových spínačů jsou ve stropní jednotce připojené na GND svorek X2.

### Napájení

Zdroj napájí napájecí adaptér s USB výstupem (5 V, 3 A, i když 2 A to vše zvládne také), ze kterého vedou dvě oddělené větve:

- **Větev 1 (servo):** přes svorky X1 a dva napájecí páry UTP do stropní jednotky. Proudové špičky serva (až 2 A při rozběhu) se tak uzavírají mezi zdrojem a servem a neprocházejí deskou ESP32.
- **Větev 2 (ESP32):** přímo na piny V5 a GND desky.

Kondenzátory:

- **C1 470 µF a C2 100 nF** jsou paralelně u svorek serva ve stropní jednotce. Elektrolyt pokrývá poklesy napětí při rozběhu, keramický kondenzátor potlačuje vysokofrekvenční rušení kartáčového motoru.
- **C3 470 µF** je u pinů V5 a GND desky ESP32 a pokrývá odběrové špičky Wi-Fi.


## Firmware (ESPHome)

Konfigurace je v [`firmware/zaluzie-krb.yaml`](firmware/zaluzie-krb.yaml). Přístupové údaje k Wi-Fi a šifrovací klíč API se načítají ze souboru `secrets.yaml`, který v repozitáři není.

```bash
cd firmware
cp secrets.yaml.example secrets.yaml   # doplňte SSID, heslo a klíč API
esphome run zaluzie-krb.yaml           # první nahrání přes USB, další už přes Wi-Fi
```

Konfigurace je ověřená příkazem `esphome config` ve verzi ESPHome 2026.11.0.

> [!NOTE]
> Před nahráváním přes USB odpojte napájecí zdroj stěnové jednotky. Pin V5 desky ESP32 bývá propojený s napájením z USB.

Po připojení k síti Home Assistant zařízení sám nabídne v *Nastavení → Zařízení a služby*. Při přidání zadejte klíč `api_key` ze souboru `secrets.yaml`. Webové rozhraní je dostupné na `http://zaluzie-krb.local/`.

* Poznámka: Čidlo mi měří teplotu cca o 1 °C vyšší než kalibrovaný teploměr. Ve firmware v sekci "sensors" jsem do "platform: dallas_temp" do "filters" přidal "offset: -1.0" hned po "filter_out: 85.0" *

### Entity

| Entita | Typ | Popis |
| --- | --- | --- |
| Teplota místnosti | senzor | DS18B20, klouzavý průměr 4 měření po 15 s |
| Stav žaluzie | text | Otevřeno / Zavřeno / V pohybu / Chyba – koncák nedosažen, v ručním režimu s příznakem „(ručně)“ |
| Koncák otevřeno, Koncák zavřeno | binární senzor | stav koncových spínačů |
| Tlačítko zelené (otevřít), Tlačítko červené (zavřít) | binární senzor | stav fyzických tlačítek |
| Ruční režim aktivní, Ruční režim – zbývá | binární senzor, senzor | pozastavení automatiky a zbývající minuty |
| T1 – pod touto teplotou otevřít | číslo | výchozí 21 °C |
| T2 – nad touto teplotou zavřít | číslo | výchozí 23 °C |
| Doba ručního režimu | číslo | 5–720 min, výchozí 60 min |
| Režim | výběr | Automaticky / Ručně otevřeno / Ručně zavřeno (trvale) |
| Otevřít (dočasně), Zavřít (dočasně) | tlačítko | totéž jako fyzická tlačítka |
| Zrušit ruční režim | tlačítko | okamžitý návrat k automatice |
| Reset chyby | tlačítko | zrušení stavu Chyba |
| Rychlost serva | číslo (konfigurace) | 2–100 %, výchozí 15 % |
| Korekce neutrálu serva | číslo (konfigurace) | doladění klidové polohy serva |
| Test neutrálu serva | tlačítko (konfigurace) | na 5 s pošle servu povel „stát“ |

### Uvedení do provozu

1. Nahrajte firmware. Táhlo zatím nechte od páky serva odpojené.
2. Stiskněte **Test neutrálu serva**. Pokud se servo během 5 s točí, upravujte **Korekci neutrálu serva** po 0,005, dokud se točit nepřestane.
3. Zeleným tlačítkem ověřte směr otáčení. Pokud se servo točí ve směru zavírání, změňte v konfiguraci `open_dir` na `"-1"`.
4. Během jízdy ručně sepněte koncový spínač pro daný směr. Servo se musí okamžitě zastavit.
5. Připojte táhlo, nastavte **Rychlost serva** (obvykle stačí 8–15 %) a změřte, jak dlouho trvá přejezd mezi koncovými spínači.
6. Nastavte `max_run_time` zhruba na dvojnásobek změřené doby.
7. Nastavte prahy T1 a T2 podle potřeby.

Kontinuální servo má při nízké rychlosti i menší sílu. Pokud se na tužším knoflíku žaluzie zastaví, zvyšte rychlost.

## Mechanika

Na hřídeli otočného knoflíku žaluzie je páka, která je dvěna táhly spojená s pákou serva ve stropní jednotce. Mezi krajními polohami se knoflík otočí asi o 80°, koncové spínače spínají s určitou rezervou, takže mechanika operuje v rozsahuje asi 70°. Táhla prochází otvorem v levém čele stropní jednotky, nad jeho nižší částí. Koncové spínače s kladkou jsou ve stropní jednotce umístěné tak, aby je mechanismus sepnul ještě těsně před dosažením krajních poloh žaluzie, koncáky tedy určitě při pohybu serve sepnou. Táhla mají Z-tvar, protože úroveň páky serva je pod stropem hlouběji než úroveň páky ovládacího knoflíku mřížky. 

Elektronika není s kovovou mřížkou vodivě spojená, protože páka serva je plastová, ostatní díly (páka žaluzie, táhla, prodloužení páky serva) jsou z hliníkových profilů. Stropní jednotka je od mřížky vzdálená cca 3 cm a je umístěna rovnoběžně se žaluziemi, aby ji neohříval proud horkého vzduchu.

![Hrubý výkres mechaniky žaluzie](docs/img/mechanika-zaluzie.png)

## Krabičky

Všechny díly jsou navržené v [OpenSCADu](https://openscad.org), první nástřel byl nakreslen v [TinkerCADu](https://www.tinkercad.com). Soubory `.scad` obsahují parametry na začátku, STL jsou připravené k tisku. Doporučený materiál je **PETG nebo ASA**, vrstva 0,2 mm, 3 perimetry. Žádný díl nepotřebuje podpěry.

### Stěnová jednotka

Krabička na výšku 90 × 140 × 45 mm s vkládaným víčkem, které leží na šesti sloupcích.

| Soubor | Obsah | Tisk |
| --- | --- | --- |
| [`stenova-krabicka.stl`](hardware/stenova-jednotka/stenova-krabicka.stl) | spodní díl | dnem na podložku |
| [`stenova-vicko.stl`](hardware/stenova-jednotka/stenova-vicko.stl) | víčko | pohledovou plochou na podložku |
| [`stenova-krabicka.scad`](hardware/stenova-jednotka/stenova-krabicka.scad) | zdroj obou dílů | `part = "base"`, `"lid"` nebo `"assembly"` |

- **Spodní díl:**
  - sloupky pro patici s ESP32 (rozteč 57 × 71 mm) a pro desku s pájivým polem (rozteč 36 mm);
  - dvě drážky v levé stěně pro napájecí kabel a UTP, uzavírané výstupky víčka;
  - dva zápustné otvory pro montáž na zeď.
- **Víčko:**
  - dva otvory Ø 11 mm pro tlačítka;
  - kruhová větrací mřížka Ø 35 mm nad čipem ESP32;
  - šest otvorů Ø 2 mm pro vruty, dovrtávají se podle použitých šroubů.
- **Čidlo DS18B20** se upevňuje mimo krabičku. Vodiče vedou otvory vyvrtanými v boční stěně podle potřeby a uvnitř je zajistí svorkovnice. Čidlo by mělo být co nejdál od zdroje a desky ESP32, aby měřilo teplotu místnosti, ne elektroniky.

### Stropní jednotka

Půdorys 154 × 162 mm, výška 70 mm. Zkosení vlevo nahoře a otevřené strany s lemem víčka omezují nasávání horkého vzduchu od mřížky.

| Soubor | Obsah | Tisk |
| --- | --- | --- |
| [`stropni-krabicka.stl`](hardware/stropni-jednotka/stropni-krabicka.stl) | spodní díl | dnem na podložku |
| [`stropni-vicko.stl`](hardware/stropni-jednotka/stropni-vicko.stl) | víčko | pohledovou plochou na podložku, lemem nahoru |
| [`spona-utp.stl`](hardware/stropni-jednotka/spona-utp.stl) | spona proti vytržení UTP | horní plochou na podložku, žebry nahoru |
| [`stropni-krabicka.scad`](hardware/stropni-jednotka/stropni-krabicka.scad) | zdroj spodního dílu | vychází ze základního tvaru v [`zdroj/`](hardware/stropni-jednotka/zdroj) |
| [`stropni-vicko.scad`](hardware/stropni-jednotka/stropni-vicko.scad) | zdroj víčka | `part = "print"` nebo `"assembly"` |
| [`spona-utp.scad`](hardware/stropni-jednotka/spona-utp.scad) | zdroj spony | |

- **Spodní díl:**
  - lůžko serva s úchyty pro šrouby uší (rozteč přibližně 50 × 10 mm);
  - dva sloupky pro DPS se svorkami X2 a kondenzátory (rozteč 10 mm, otvory Ø 2 × 5 mm);
  - tři sloupky víka s otvory Ø 2 × 40 mm;
  - dva zápustné otvory pro vruty 4 mm do stropu se sloupkem 2 mm.
- **Kabel UTP** vstupuje drážkou shora v dolní polovině pravého čela a přitiskne ho víko. Uvnitř prochází zdola nahoru sponou na dvou sloupcích u stěny. Spona se přišroubuje dvěma vruty 2,5–2,9 × 6 mm a její žebra se zatlačí do pláště kabelu.
- **Víčko:**
  - po obvodu otevřených stran má souvislý lem vysoký 5 mm, který na zkosení kopíruje šikmou hranu čela;
  - oblast od spojnice levého horního a pravého dolního sloupku k levému dolnímu rohu je žebrovaná pro větrání, s plným okrajem širokým 10 mm.

### Montáž

1. Stropní jednotku přišroubujte na strop dvěma vruty 4 mm do hmoždinek pro sádrokarton. Nasaďte servo do lůžka a přišroubujte jeho uši.
2. DPS se svorkami X2 a kondenzátory C1, C2 přišroubujte na dva sloupky. Připojte servo a kontakty COM koncových spínačů na GND.
3. Kabel UTP vložte do drážky v pravém čele, protáhněte sponou a sponu přišroubujte. Vodiče připojte podle tabulky.
4. Ve stěnové jednotce přišroubujte patici s ESP32 a desku se svorkami X1. Kabely vložte do drážek v levé stěně.
5. Po uvedení do provozu přišroubujte víčka.

## Struktura repozitáře

```
horkovzdusna_zaluzie/
├── README.md
├── LICENSE                          # CC BY-SA 4.0 (3D modely, dokumentace, obrázky)
├── LICENSE-CODE                     # MIT (firmware)
├── docs/
│   ├── img/                         # schéma zapojení a rendery krabiček
│   └── foto/                        # fotografie realizace (foto-1.jpg … foto-4.jpg)
├── firmware/
│   ├── zaluzie-krb.yaml             # konfigurace ESPHome
│   └── secrets.yaml.example
└── hardware/
    ├── stenova-jednotka/
    │   ├── stenova-krabicka.scad
    │   ├── stenova-krabicka.stl
    │   └── stenova-vicko.stl
    └── stropni-jednotka/
        ├── stropni-krabicka.scad
        ├── stropni-krabicka.stl
        ├── stropni-vicko.scad
        ├── stropni-vicko.stl
        ├── spona-utp.scad
        ├── spona-utp.stl
        └── zdroj/
            └── stropni-krabicka-zaklad.stl   # základní tvar pro stropni-krabicka.scad
```

## Licence

- **3D modely (STL i zdrojové soubory SCAD), dokumentace a obrázky** jsou pod licencí [Creative Commons Uveďte původ-Zachovejte licenci 4.0 Mezinárodní (CC BY-SA 4.0)](https://creativecommons.org/licenses/by-sa/4.0/). Úplné znění je v [`LICENSE`](LICENSE).
- **Firmware (konfigurace ESPHome)** je pod licencí [MIT](LICENSE-CODE).

Projekt nemá žádnou vazbu na výrobce ani prodejce použitých součástek. Repozitář byl vytvořen s pomocí Claude.ai. 
