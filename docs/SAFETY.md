# Mandatory Safety Guide — Diode Laser & PCB CNC Operation

> **READ THIS BEFORE POWERING ON THE MACHINE.** A `5W–10W` optical `450 nm` diode laser is a **Class 4 Laser Device** — instantaneous, permanent retinal damage occurs even from **scattered reflections** off bare aluminum, brass, or copper!

---

## 1. Class 4 Diode Laser Eye Protection
- **Wear certified OD6+ @ 190–540 nm laser safety goggles** (EN207 / ANSI Z136 certified) **at all times** when the laser is powered.
- **Never** trust unrated €3 green/orange plastic glasses bundled with cheap diode kits.
- Put an opaque **orange laser-shield enclosure or curtain** around the machine if anyone else (or pets) can enter the room.

## 2. Fire Prevention (Especially on an MDF Baseboard!)
- **NEVER fire the laser directly above bare MDF!** Even an unfocused pass or cutting flare can ignite wood fibers and smolder inside MDF.
- **ALWAYS use the `400 × 400 × 20 mm` metal honeycomb bed** with an **aluminum or galvanized steel reflector sheet underneath it**, sitting on top of the MDF baseboard.
- **Never leave a running laser unattended**, even for 30 seconds. Keep a small **CO2 or ABC dry-powder extinguisher** within arm's reach.
- Use **air assist** (`>= 30 L/min`) to blow away flare-ups and protect the lens from smoke residue.

## 3. Toxic Materials Blacklist (NEVER Laser Cut These!)
| Material | Toxic Byproduct | Risk |
| :--- | :--- | :--- |
| **PVC / Vinyl / Faux Leather / Electrical Tape** | **Hydrochloric Acid (`HCl`) + Chlorine Gas** | Destroys lungs & corrodes steel MGN12H rails overnight |
| **FR4 Fiberglass PCB Substrate** | **Bromine / Epoxy Cyanide Fumes + Silica** | **NEVER cut/etch PCBs with a diode laser!** Use **Phase 2 Milling** (or laser-etch *resist paint* only at low power) |
| **Polycarbonate (`Lexan`) / ABS** | Cyanide / Styrene fumes + heavy charring | Severe respiratory hazard & fire risk |
| **PTFE / Teflon** | Perfluoroisobutylene | Lethal toxic gas |

**Safe Materials for Diode Laser:** Basswood/birch plywood, cardboard, kraft paper, black acrylic, anodized aluminum (marking), leather (real), dark Slate/stone, Sharpie/paint-coated copper PCB (for chemical etching!).

## 4. Phase 2 PCB Milling Dust Safety
- Milling **FR4 fiberglass PCB** generates fine glass-fiber & copper dust.
- **Always** use a vacuum nozzle near the spindle bit or apply a **thin film of light machine oil / dish-soap water** on the PCB surface to trap fiberglass dust locally, and wear an **FFP2/N95 respirator** while cleaning up.

## 5. Electrical & E-Stop Check
- Before every session, test the front-left **E-Stop mushroom button**: jogging should halt instantly and `24V` power to the controller & laser must drop to `0V`.
