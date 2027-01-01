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

## Motor parameters

Taken from `Motor.fem`. The model looks like a 12-slot, 14-pole outrunner.

| Parameter | Value |
|---|---|
| Problem type | 2D planar, magnetostatic (0 Hz) |
| Stack length (depth) | 30 mm |
| Solver precision | 1e-8 |
| Minimum mesh angle | 20° (smart mesh on) |
| Outer boundary | A = 0, with layered air rings |
| Phases | 3, series circuits |
| Winding | 4 coils per phase, 10 turns per coil |
| Wire | 8 strands × 0.34 mm, 58 MS/m |
| Magnets | 14 × N40 (Hc = 969,969 A/m, μr = 1.05) |
| Stator material | M-22, 0.356 mm laminations, stacking factor 0.955 |
| Rotor can and center region | 1018 hot-rolled steel |
| Phase current in saved model | 0 A |
| Rotor outer diameter | about 50 mm |
| Magnet inner diameter | about 42.5 mm |
| Stator outer diameter | about 40.6 mm |
| Air gap | about 0.9 mm |


## Requirements

- FEMM 4.2 (Windows)

## How to simulate the three-phase back-EMF

The script rotates the rotor in steps, solves the magnetostatic model with zero phase current, records the flux linkage of each phase, and calculates `e = -dψ/dθm × ωm`.

1. Make a copy of `Motor.fem` in the same folder and name it `new_test.fem`. The script opens this file name, and working on a copy protects the original from being changed.
2. Back up `femm_back_emf_lua.csv` if you want to keep it, because the script overwrites it.
3. Start FEMM and choose **File > Open Lua Script**.
4. Select `back_emf_3phase_simulation.lua`.
5. Wait for the completion message. The script solves 181 rotor positions.
6. Open `femm_back_emf_lua.csv` to view the results.

If FEMM cannot find the files, set `fem_file` and `out_csv` in the script to full paths, using `/` as the separator.

### Simulation settings

| Variable | Value | Meaning |
|---|---|---|
| `rpm` | 2000 | Mechanical speed |
| `pole_pairs` | 7 | 14 poles |
| `rotor_group` | 1 | Group that is rotated |
| `elec_start`, `elec_end` | 0°, 360° | One electrical period |
| `elec_step` | 2° | Electrical step (about 0.286° mechanical) |
| `sym_factor` | 1.0 | Full model |

At 2000 rpm, the electrical frequency is about 233.3 Hz.

### CSV columns

`theta_elec_deg`, `theta_mech_deg`, `psi_A_Wb`, `psi_B_Wb`, `psi_C_Wb`, `emf_A_V`, `emf_B_V`, `emf_C_V`

The script writes the data only. It does not create `back_emf_3phase.png`.

## Result

![Three-phase back-EMF](back_emf_3phase.png)
