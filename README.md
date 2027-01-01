# N5065 BLDC Motor: FEMM Back-EMF Simulation

Finite element model of an N5065 brushless DC motor in [FEMM](https://www.femm.info/), with a Lua script for three-phase back-EMF simulation.

## Files

| File | Description |
|---|---|
| `Motor Rotor.dxf` | Rotor geometry (CAD drawing) |
| `Motor stator.dxf` | Stator geometry (CAD drawing) |
| `Motor.fem` | FEMM model of the motor |
| `Motor.ans` | FEMM solution for the model |
| `back_emf_3phase_simulation.lua` | Three-phase back-EMF simulation script |
| `femm_back_emf_lua.csv` | Back-EMF simulation data |
| `back_emf_3phase.png` | Plot of the three-phase back-EMF |

## Requirements

- FEMM 4.2 (Windows)

## How to run

1. Clone or download this repository.
2. Open `Motor.fem` in FEMM.
3. Choose **File > Open Lua Script** and select `back_emf_3phase_simulation.lua`.
4. Wait for the simulation to finish, then check the CSV output.

Back up `femm_back_emf_lua.csv` first, because running the script may overwrite it. If the script contains absolute file paths, change them to match your computer.

## Result

![Three-phase back-EMF](back_emf_3phase.png)
