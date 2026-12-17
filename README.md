# Modular CoreXY Desktop Tool Machine — Από 2-Axis Laser Cutter σε 3-Axis PCB CNC

[![Interactive 3D Simulator](https://img.shields.io/badge/3D%20Simulator-Three.js%20Interactive-38bdf8?style=for-the-badge&logo=three.js&logoColor=white)](docs/index.html)
[![OpenSCAD](https://img.shields.io/badge/CAD-OpenSCAD%20Parametric-f97316?style=for-the-badge)](cad/machine_showcase.scad)
[![3D Printable](https://img.shields.io/badge/3D%20Print-Ender%203%20V2%20PETG-22c55e?style=for-the-badge)](stl/printed_parts)
[![Firmware](https://img.shields.io/badge/Firmware-FluidNC%20%7C%20grblHAL%20STM32-a855f7?style=for-the-badge)](firmware)
[![License: MIT](https://img.shields.io/badge/License-MIT-94a3b8?style=for-the-badge)](LICENSE)

![Modular CoreXY Desktop Tool Machine Showcase](media/renders/showcase_banner.png)

> **Ζωντανός 3D Προσομοιωτής (Three.js — Orbit / Scroll / Live Belts):**
> Όπως και στο project του τηλεσκοπίου, έχω φτιάξει έναν πλήρη **διαδραστικό 3D προσομοιωτή** ([`docs/index.html`](docs/index.html)) όπου περιστρέφεις το μηχάνημα σε 3D plane, αλλάζεις κεφαλές (Laser / Pen Plotter / 3-Axis PCB CNC), κινείς live τους άξονες `X / Y / Z`, βλέπεις τους δύο CoreXY ιμάντες & τα μοτέρ να γυρίζουν σε πραγματικό χρόνο και χαράζεις δοκιμαστικά ίχνη πάνω στο board.
> - **Άνοιγμα με 1 κλικ στα Windows:** Διπλό κλικ στο [`launch_3d_viewer.bat`](launch_3d_viewer.bat) (ή `python scripts/serve_viewer.py`) — ανοίγει αυτόματα στον browser!
> - **Άμεση προβολή 3D μέσα στο GitHub:** Κάνε κλικ στα έτοιμα [`stl/showcase/*.stl`](stl/showcase) παρακάτω για να τα γυρίσεις απευθείας στον ενσωματωμένο 3D viewer του GitHub.

---

## Η Ιδέα & Το Πλάνο μας

Χρήστο, αυτό είναι το πλήρες σχέδιο για να χτίσεις **από το μηδέν** ένα δισδιάστατο **Modular Tool Machine** — ξεκινώντας με **Diode Laser Cutter / Engraver** (και ένα ακίνδυνο **Pen / PCB Marker Plotter** για δοκιμές), αλλά χτισμένο εξαρχής με την ακαμψία και την αρχιτεκτονική ώστε αργότερα να κουμπώσεις πάνω του έναν **3ο άξονα Z + ER11 Spindle** και να φτιάχνεις **δικές σου πλακέτες PCB**!

Αντί να «θυσιάσεις» τον Ender 3 V2 σου ή να προσπαθήσεις να κόψεις και να τρυπήσεις αλουμίνια με το χέρι, το πλάνο βασίζεται σε τέσσερις έξυπνες επιλογές:

1. **Μεγάλη βάση `600 × 600 × 18 mm` MDF:** Σου δίνει ένα βαρύ, απολύτως επίπεδο τραπέζι εργασίας. Όλες οι γωνίες και οι βάσεις των μοτέρ βιδώνουν κατευθείαν πάνω του, κρατώντας τη γεωμετρία «κλειδωμένη» χωρίς να γλιστράει.
2. **Μηδέν κοπές αλουμινίου ή ραγών (Off-the-shelf):** Χρησιμοποιούμε **5× ολόιδια προφίλ `2040 V-Slot` των `500 mm`** και **3× ολόιδιες ράγες `MGN12H` των `450 mm`**. Τα παραγγέλνεις έτοιμα, τα βιδώνεις και έχεις καθαρή ωφέλιμη επιφάνεια **`360 × 330 mm`**.
3. **Αξιοποιείς τα δικά σου 2× NEMA 17 μοτέρ σε Dual-Plane CoreXY:** Τα 2 μοτέρ μένουν **ακίνητα πίσω πάνω στο MDF** (μηδέν περιττό βάρος πάνω στον κινούμενο άξονα X!). Οι ιμάντες είναι **`10 mm` GT2 με υαλόνημα** (όχι οι λεπτοί 6 mm των απλών εκτυπωτών) σε δύο ξεχωριστά επίπεδα (`Z = 138 mm` και `Z = 120 mm`), ώστε να μην τέμνονται και να μην τρίβονται πουθενά.
4. **Universal Quick-Change Κεφαλή (`45°` Dovetail + `GX16-4`):** Αλλάζεις κεφαλή σε λιγότερο από 1 λεπτό ξεσφίγγοντας τις βίδες της dovetail βάσης και βγάζοντας το 4-πινο αεροπορικό βύσμα `GX16-4`.

---

## Αρχιτεκτονική Συστήματος & Roadmap (Φάση 1 → Φάση 2)

```mermaid
flowchart TB
    BASE["Βάση: 600x600x18 mm MDF + 5x 500mm 2040 V-Slot + 3x 450mm MGN12H"] --> COREXY["Dual-Plane CoreXY: 2x NEMA 17 (Σταθερά πίσω) + 10 mm GT2 Belts"]
    COREXY --> CAR["Universal X-Carriage (45° Dovetail + 40x40 M5 Grid + GX16-4 Plug)"]
    CAR --> T1["Phase 1A: 5W/10W Diode Laser (Manual Z-Focus + Air Assist + 400x400 Honeycomb)"]
    CAR --> T2["Phase 1B: Spring Pen / PCB Marker Plotter (Ακίνδυνο calibration & resist PCB!)"]
    CAR --> T3["Phase 2: 3-Axis Z-Actuator (3rd NEMA 17 + T8 + ER11 Spindle + Copper Z-Probe)"]
    T1 --> CTRL["Εγκέφαλος: MKS DLC32 v2.1 (ESP32 FluidNC) Ή STM32F446/F411 (grblHAL)"]
    T3 --> CTRL
```

---

## 3D Showcase, Renders & Διαδραστικά Μοντέλα

Όλα τα 3D εξαρτήματα έχουν σχεδιαστεί παραμετρικά σε OpenSCAD ([`cad/params.scad`](cad/params.scad), [`cad/printed_parts.scad`](cad/printed_parts.scad), [`cad/machine_showcase.scad`](cad/machine_showcase.scad)) — κάθε εκτυπώσιμο κομμάτι χωράει άνετα στο κρεβάτι του **Ender 3 V2 (`≤ 180 mm`)**.

| Phase 1: CoreXY Diode Laser (`360 × 330 mm`) | Phase 1: Safe Pen & PCB Marker Plotter |
| :---: | :---: |
| ![Phase 1 Diode Laser](media/renders/hero_laser_iso.png) | ![Phase 1 Pen Plotter](media/renders/hero_plotter_iso.png) |

| Phase 2: 3-Axis PCB Isolation CNC (`360 × 290 × 50 mm`) | Dual-Plane CoreXY Rear Motors (`Z=138 / Z=120 mm`) |
| :---: | :---: |
| ![Phase 2 3-Axis PCB CNC](media/renders/hero_pcb_cnc_3axis_iso.png) | ![Rear CoreXY Motors](media/renders/detail_corexy_rear_motors.png) |

| Quick-Change Dovetail X-Carriage Close-Up | Κάτοψη Διπλού Επιπέδου Ιμάντων |
| :---: | :---: |
| ![Quick-Change Toolhead](media/renders/detail_modular_toolhead_closeup.png) | ![Top Belt Overview](media/renders/overview_top_belts.png) |

### Άμεση 3D Προβολή μέσα από το GitHub (`.stl`)
Κάνε κλικ σε οποιοδήποτε αρχείο παρακάτω για να το δεις σε 3D κατευθείαν στον browser του GitHub:
- [`stl/showcase/corexy_machine_laser.stl`](stl/showcase/corexy_machine_laser.stl) — Πλήρες σύστημα σε διάταξη **Diode Laser Cutter**
- [`stl/showcase/corexy_machine_pen_plotter.stl`](stl/showcase/corexy_machine_pen_plotter.stl) — Πλήρες σύστημα σε διάταξη **Pen / PCB Plotter**
- [`stl/showcase/corexy_machine_3axis_pcb_cnc.stl`](stl/showcase/corexy_machine_3axis_pcb_cnc.stl) — Πλήρες σύστημα αναβαθμισμένο σε **3-Axis PCB CNC**

---

## Μηχανική Σχεδίαση: Γιατί Dual-Plane CoreXY & `10 mm` GT2;

Μου είπες *"θα είναι belt driven, εκτός αν έχεις να προτείνεις κάτι καλύτερο"*. Εδώ είναι η ειλικρινής μηχανική σύγκριση:

| Κριτήριο | **CoreXY + `10 mm` GT2 + `MGN12H`** *(Η Επιλογή μας)* | Κλασικό Cartesian (V-Wheels) | Full Leadscrew CNC (Βίδες SFU/T8) |
| :--- | :--- | :--- | :--- |
| **Ταχύτητα Laser / Engraving** | **Άριστη (`9000 mm/min`)** | Μέτρια (βαρύ X-μοτέρ) | Αργή (`1500 mm/min`) |
| **Ακαμψία & Racking** | **Πολύ υψηλή** (οδηγούνται και οι 2 πλευρές Y μαζί) | Κίνδυνος στραβώματος με 1 Y-μοτέρ | Κορυφαία |
| **Ελαφρύ PCB Milling (Χαλκός `0.05 mm`)** | **Επαρκής** (χάρη σε `MGN12H` + φαρδύ `10 mm` GT2) | Ανεπαρκής | Ιδανική |
| **Βαριά κοπή αλουμινίου / σκληρού ξύλου** | **Όχι** (οι ιμάντες ελαστικοποιούνται σε μεγάλα φορτία) | Όχι | Ναι |
| **Χρήση των 2× NEMA 17 σου** | **Ναι (100%)** | Θέλει συχνά 3 μοτέρ XY | Θέλει 3–4 μεγάλα μοτέρ |

![Dual-Plane CoreXY Belt Routing Blueprint](media/diagrams/corexy_belt_routing_diagram.png)

> **Συμπέρασμα:** Για **Laser Cutter + Pen Plotter + μελλοντικό PCB isolation milling**, το **Dual-Plane CoreXY με 10 mm ιμάντα και MGN12H ράγες** είναι το sweet spot σε κόστος, ταχύτητα και αξιοποίηση των υλικών σου.

---

## Εγκέφαλος (Controller): MKS DLC32 (ESP32) vs STM32 (`grblHAL`)

Ρώτησες αν μπορείς να πάρεις ένα **STM** για εγκέφαλο. **Ναι, γίνεται άνετα** — και έχω βάλει ολόκληρο schematic + pinout στο repo ([`firmware/grblhal_stm32/README.md`](firmware/grblhal_stm32/README.md)). Παρ' όλα αυτά, δες τις διαφορές για να διαλέξεις συνειδητά:

| Χαρακτηριστικό | **Επιλογή Α: `MKS DLC32 v2.1` (ESP32 + FluidNC)** *(Προτείνεται)* | **Επιλογή Β: `STM32F446RE Nucleo` / `F411 Black Pill` + `grblHAL`** |
| :--- | :--- | :--- |
| **Δυσκολία Σύνδεσης** | **Plug-and-Play:** Έχει έτοιμο `24V→5V` regulator, έτοιμες 3 θέσεις drivers & native `5V` Laser PWM. | **DIY Ηλεκτρονικά:** Χρειάζεται modded CNC Shield v3 (`3.3V` VDD) + εξωτερικό `24V→5V` buck + **Level Shifter `3.3V→5V` για το laser**. |
| **Firmware / Ρύθμιση** | Απλό αρχείο YAML ([`config_phase1_corexy_laser.yaml`](firmware/fluidnc/config_phase1_corexy_laser.yaml)) + Wi-Fi WebUI. | Flash `.bin` μέσω [grblHAL Web Builder](https://svn.io-engineering.com:8443/) + εντολές `$$`. |
| **Software PC** | LightBurn, LaserGRBL, Candle, bCNC | LightBurn, LaserGRBL, Candle, bCNC |
| **Γιατί να το διαλέξεις** | Για να τρέξει η μηχανή το ίδιο απόγευμα χωρίς να ψάχνεις ηλεκτρονικά bugs. | Αν θέλεις να εξασκηθείς σε STM32 ή να προσθέσεις δικό σου OLED DRO / encoders / custom IO. |

| Wiring Επιλογή Α: MKS DLC32 v2.1 (ESP32 + FluidNC) | Wiring Επιλογή Β: STM32F446RE / F411 (`grblHAL`) |
| :---: | :---: |
| ![MKS DLC32 Wiring](media/diagrams/wiring_schematic_mks_dlc32.png) | ![STM32 grblHAL Wiring](media/diagrams/wiring_schematic_stm32_grblhal.png) |

---

## Πλήρες Part List (BOM) & Προϋπολογισμός

*(Αναλυτικές προδιαγραφές & εναλλακτικές στο [`docs/BOM.md`](docs/BOM.md))*

### Τι έχεις ήδη
- **2× NEMA 17 Stepper Motors** (1.8°, άξονας `Ø5 mm`, μήκος σώματος `40–48 mm`)
- **1× Ender 3 V2 3D Printer** (τυπώνει και τα 17 δομικά κομμάτια)

### Φάση 1 — Μηχανικά & Πλαίσιο (~€115 – €145)
| Ποσ. | Υλικό | Ακριβής Προδιαγραφή | Εκτ. Κόστος |
| :---: | :--- | :--- | :---: |
| **1** | **Πλάκα MDF** | **`600 × 600 × 18 mm`** + 4 λαστιχένια ποδαράκια | €15 |
| **5** | **Προφίλ 2040 V-Slot** | **`500 mm`** μήκος (όλα ίδια — **0 κοπές**) | €35 |
| **3** | **Ράγες MGN12H + Βαγονάκια** | **`450 mm`** μήκος (όλες ίδιες — **0 κοπές**) | €42 |
| **6 m** | **Ιμάντας GT2 `10 mm`** | Με υαλόνημα (**10 mm φάρδος**, όχι 6 mm!) | €13 |
| **2 + 12** | **Τροχαλίες 20T (5 mm bore)** | `2×` Drive + `8×` Toothed Idlers + `4×` Smooth Idlers (`10 mm` φάρδος) | €23 |
| **Σετ** | **Βίδες, T-Nuts & Drag Chain** | M3×8/10, M5×10/25/30, M3/M5 T-nuts, ξυλόβιδες 4.5×25, drag chain `10×20` | €21 |

### Φάση 1 — Ηλεκτρονικά, Laser & Υποχρεωτική Ασφάλεια (~€165 – €240)
| Ποσ. | Υλικό | Σημείωση | Εκτ. Κόστος |
| :---: | :--- | :--- | :---: |
| **1** | **MKS DLC32 v2.1 + 3× TMC2209** | *(Ή STM32F446RE Nucleo + CNC Shield v3 modded + 3× TMC2209)* | €34 |
| **1** | **Τροφοδοτικό 24V 10A (240W)** | + Latching **E-Stop Mushroom Switch (NC)** + `3×` Endstops `KW12-3` + `GX16-4` plug | €35 |
| **1** | **5W ή 10W Diode Laser Module** | `24V` προτιμητέο (40×40 ή 33×33 mm σώμα + ενσωματωμένο air-assist nozzle) | €85–135 |
| **1** | **Honeycomb Bed `400 × 400 × 20 mm`** | Μεταλλικό κρεβάτι + αλουμινένια πλάκα βάσης (**προστατεύει το MDF από φωτιά!**) | €28 |
| **1** | **Γυαλιά Laser OD6+ @ 450 nm** | **Πιστοποιημένα OD6+** (ΟΧΙ τα φθηνά πλαστικά του κιτ!) + αντλία Air Assist | €43 |

### Φάση 2 — Μελλοντικό Upgrade σε 3-Axis PCB CNC (~€70 – €90)
- **3ο NEMA 17 μοτέρ**, **`T8×2` ή `T8×8` βίδα (`150 mm`)** + anti-backlash nut, **2× λείοι άξονες `Ø8 × 150 mm`** + **2× `LM8UU`**, `608ZZ` ρουλεμάν, **775 / 300W ER11 Spindle (`Ø44 mm`)**, carbide V-bits (`20°/30° 0.1 mm`) & **Z-Probe κροκοδειλάκι**.

---

## Εργαλεία & Πού Χρειάζεται ο 3D Printer σου (Ender 3 V2)

*(Πλήρης πίνακας & slicer checklist στο [`docs/TOOLS_AND_PRINTING.md`](docs/TOOLS_AND_PRINTING.md))*

- **Εργαλεία που θα χρειαστείς:** Σετ Άλεν (`2.0–4.0 mm`), δραπανοκατσάβιδο + τρυπάνια ξύλου `3/5 mm`, γωνιά μαραγκού & μέτρο (για διαγώνιους πλαισίου `≤ 0.5 mm`), παχύμετρο, **πολύμετρο** (πηνία μοτέρ & ρύθμιση `Vref`), απογυμνωτής/πρέσα ακροδεκτών JST, κολλητήρι (για το `GX16-4`), γράσο PTFE (για τα `MGN12H`).
- **Τι τυπώνει ο Ender 3 V2:** Και τα **17 STL** στον φάκελο [`stl/printed_parts/`](stl/printed_parts) (`~800 g` νήμα σύνολο, όλα `≤ 180 mm`!):
  - **Υλικό:** **PETG** για τις βάσεις μοτέρ (`06`, `07`) & τις βάσεις laser/Z (`11`, `12`, `14`, `15`) γιατί τα μοτέρ φτάνουν `55–65°C` και μαλακώνουν το απλό PLA. Τα υπόλοιπα τυπώνονται είτε σε PETG είτε σε PLA+.
  - **Slicer Settings:** `0.20 mm` layer height, **`4–5 walls`** (τα τοιχώματα δίνουν ακαμψία!), **`35–45%` Gyroid infill**.

---

## Καλωδίωση & Προστασία Ηλεκτρονικών (Σύνοψη)

*(Αναλυτικά pinouts & βήματα στο [`docs/WIRING.md`](docs/WIRING.md))*

1. **Εντοπισμός πηνίων NEMA 17:** Βραχυκύκλωσε ανά δύο τα 4 καλώδια του μοτέρ (εκτός ρεύματος) και γύρνα τον άξονα με το χέρι — όταν «κλωτσάει» μαγνητικά, βρήκες το ζευγάρι (`1A/1B`).
2. **ΧΡΥΣΟΣ ΚΑΝΟΝΑΣ:** **Ποτέ** μην βγάζεις ή βάζεις φις μοτέρ με ανοιχτό το `24V` — καίγεται αμέσως ο `TMC2209`.
3. **Ρύθμιση `Vref` στους TMC2209:** Για `~0.9 A RMS` (δροσερά μοτέρ, ασφαλή για PETG), ρύθμισε το ποτενσιόμετρο στα **`0.85 V – 0.95 V`**.
4. **Quick-Change `GX16-4` Βύσμα Κεφαλής:** `Pin 1: +24V (ή +12V μέσω Buck)`, `Pin 2: GND`, `Pin 3: TTL PWM (5V)`, `Pin 4: Z-Probe (Phase 2 PCB)` + ξεχωριστό 4-πινο JST για το 3ο μοτέρ Z.
5. **Normally Closed (NC) Endstops & E-Stop:** Όλα τα τερματικά καλωδιώνονται `COM + NC` (fail-safe: αν κοπεί καλώδιο, σταματάει μόνο του), και το E-Stop κόβει την παροχή `+24V` ακαριαία.

---

## Πλάνο Κατασκευής Βήμα-Βήμα

*(Πλήρης οδηγός συναρμολόγησης & PCB auto-leveling στο [`docs/ASSEMBLY_AND_CALIBRATION.md`](docs/ASSEMBLY_AND_CALIBRATION.md))*

1. **Προετοιμασία MDF & Πλαίσιο:** Βάλε τα λαστιχένια ποδαράκια, βίδωσε χαλαρά τα `4× 500 mm` `2040` στα corner risers, μέτρα τις **δύο διαγωνίους** μέχρι διαφορά `≤ 0.5 mm` και σφίξε πάνω στο MDF.
2. **Ράγες `MGN12H`:** Μην βγάλεις ποτέ το βαγονάκι από τη ράγα χωρίς το πλαστικό οδηγό! Λίπανε με PTFE, βίδωσε χαλαρά, πέρασε το gantry 2–3 φορές να ευθυγραμμιστεί μόνο του και σφίξε.
3. **CoreXY Ιμάντες:** Πέρασε τους 2 ιμάντες (`Z=138` & `Z=120`) και τέντωσε **ισόποσα** από τους εμπρός εντατήρες ώστε το X-gantry να κάθεται απολύτως κάθετα στις ράγες Y.
4. **Dry-Run με Pen Plotter (Χωρίς Laser!):** Φόρτωσε το Firmware, δοκίμασε `+X/-X/+Y/-Y` και τρέξε ένα τετράγωνο `100 × 100 mm` με μαρκαδόρο πάνω σε χαρτί για να μετρήσεις ακρίβεια με παχύμετρο.
5. **Laser Cutting / Engraving:** Κούμπωσε το Laser module + honeycomb bed, φόρα **OD6+ γυαλιά**, ρύθμισε εστίαση με το manual dovetail slider και τρέξε από LightBurn / LaserGRBL.
6. **Μελλοντικά — Phase 2 PCB Milling:** Κούμπωσε τον Z-άξονα, φτιάξε Gerber → G-code (`0.05 mm` βάθος) στο **FlatCAM** και τρέξε **Height-Map Auto-Leveling** στο **Candle** με το Z-probe κροκοδειλάκι πάνω στον χαλκό.

---

## Ευκολίες vs Δυσκολίες (Ειλικρινής Αποτίμηση)

| Τι είναι Εύκολο | Τι Θέλει Προσοχή (Δυσκολίες) |
| :--- | :--- |
| **Κόψιμο/Συναρμολόγηση Πλαισίου:** 0 κοπές αλουμινίου, όλα βιδώνουν έτοιμα πάνω στο MDF. | **Ίση Τάση στους 2 Ιμάντες CoreXY:** Αν ο ένας είναι πιο χαλαρός, τα τετράγωνα βγαίνουν ελαφρώς ρόμβοι. |
| **Εναλλαγή Κεφαλών:** Ίδιο dovetail + 4× M5 + `GX16-4` για Laser, Plotter και CNC. | **Φροντίδα `MGN12H`:** Αν πέσουν οι μπίλιες από το βαγονάκι, η επανατοποθέτηση θέλει υπομονή. |
| **Συνδεσμολογία MKS DLC32:** Έτοιμα φις, εύκολο YAML, Wi-Fi upload. | **Ακρίβεια Z στο PCB Milling:** Χωρίς Z-probe height-map, οι διακυμάνσεις πάχους της πλακέτας αφήνουν άκοπο χαλκό. |

---

## Υποχρεωτικά Μέτρα Ασφαλείας

> [!CAUTION]
> **Κίνδυνος Τύφλωσης (Class 4 450 nm Laser) & Πυρκαγιάς σε MDF!**
> - **ΠΑΝΤΑ** πιστοποιημένα γυαλιά **OD6+ @ 190–540 nm** (ποτέ τα απλά πλαστικά των κιτ).
> - **ΠΟΤΕ** laser κατευθείαν πάνω σε γυμνό MDF — **υποχρεωτικά** μεταλλικό `400 × 400 mm` honeycomb bed + μεταλλικό φύλλο προστασίας από κάτω, και **ποτέ** χωρίς επίβλεψη.

> [!WARNING]
> **Τοξικά Αέρια & Σκόνη!**
> - **ΑΠΑΓΟΡΕΥΕΤΑΙ** η κοπή **PVC / βινυλίου / δερματίνης / πολυκαρβονικού / FR4 PCB** με laser (παράγουν υδροχλωρικό οξύ & κυανιούχες αναθυμιάσεις που καταστρέφουν πνεύμονες και οξειδώνουν τις ατσάλινες ράγες!).
> - Για **πλακέτες PCB**, χρησιμοποίησε είτε **Phase 1 Pen Plotter** (μαρκαδόρος etch-resist + αποχάλκωση) είτε **Phase 2 Milling** (με ηλεκτρική σκούπα ή σταγόνα λαδιού/σαπουνόνερου για να μη σηκώνεται σκόνη υαλοβάμβακα FR4).

Δες αναλυτικά το [`docs/SAFETY.md`](docs/SAFETY.md) πριν την πρώτη δοκιμή.
