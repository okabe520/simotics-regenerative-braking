# Siemens SIMOTICS drive | Regenerative overvoltage

In a switching-level Simulink model of a Siemens SIMOTICS 2.2 kW induction motor, a high-inertia load was still spinning at about 1,224 rpm when the drive tripped on DC-link overvoltage. Voltage feedback kept the drive online through a controlled stop and cut nominal stopping time from **2.49 s to 1.90 s** against a tuned fixed ramp on the same brake hardware.

![Speed, DC-link voltage, stator current and brake power during the three stop tests](results/stopping_trace.png)

## Project lineage\n\nThe model extends my April–June 2025 undergraduate induction-motor drive coursework in FOC and SVPWM. The later SIMOTICS study adds a dynamic DC link, brake chopper, protection, and a published Siemens motor parameter set.\n\n## Motor data and engineering assumptions

- **Physical motor** — Siemens SIMOTICS 1LE1001-1AB42-2AA4, three-phase squirrel-cage, 2.2 kW, 400 V Y, 50 Hz, 4.65 A RMS, 1455 rpm, 14.0 N·m nominal shaft torque, 0.0086 kg·m² bare rotor inertia. Base ordering code and inertia come from a Siemens data sheet archived by a distributor. [Siemens model data sheet](https://www.solucionesyservicios.biz/WebRoot/StoreES2/Shops/64466233/58ED/1F04/E2CD/2958/E637/C0A8/2BBA/C12A/1LE1001-1AB42-2AA4_datasheet_en.pdf)
- **Electrical parameters** — Table 7 of the published automatic motor adaptation (AMA) test on the Siemens motor with that base ordering code plus the `-Z` option suffix. Rs 2.785 Ω, referred Rr 1.885 Ω, Xls = Xlr = 3.349 Ω and Xm = 98.5796 Ω at 50 Hz. Divide by 2π50 to convert reactance to inductance. At 400 V Y and 3% rated slip this loss-simplified equivalent circuit gives 13.83 N·m and 4.12 A RMS, against the catalog's 14.0 N·m and 4.65 A. The inherited plant incorporates stator and rotor copper loss, with ideal bridge and omitted core-loss branch. The validation below is a braking application of the published parameters. [Motor parameter test, Tables 6–8](https://doi.org/10.3390/en18081952)
- **Applied test setup** — One-way 565 V source approximating the peak-rectified 400 V AC supply, 1,050 µF nominal capacitor and 200 Ω resistor, 650 W nominal PWM-average brake setting (360 W reduced-capacity case), 780 V design ceiling and 840 V hard trip. These are software test-bench settings, not a named Siemens inverter configuration. External load inertia is specified separately from the motor inertia: 0.1114 kg·m² in the nominal high-inertia case, yielding total 0.12 kg·m². A 0.17 kg·m² total inertia case stresses the same control. The shared test limits use 4.65√2 A and 14 N·m; these are conservative model limits based on ratings, not overload or hardware-protection specifications.
- **Control and measurement** — Actual switching-waveform model, 50 µs tick, 1 ms nominal voltage filtering, shared chopper and drive limits across every control. The controller variants carry over the Phase 3 fixed ramp, voltage-triggered pausing, power-budget cap and continuous Vdc-based deceleration. The additional two-tick delay case adds 100 µs. In code, Mode 4 applies the original power-budget routine; Mode 5 applies continuous slope modulation. No control firmware from Siemens is loaded.

The industrial overvoltage mechanism and job-to-experiment mapping are documented in [Jobs and field cases](JOBS_AND_FIELD_CASES.md). The three engineering comparisons are fast fixed ramp, tuned fixed ramp, and selected control. The tuned fixed ramp uses a coarse then fine feasible search. Selection uses nominal coverage plus loaded, reduced-capacitance and derated-brake points; the bare rotor, lower-speed and extra execution-delay cases do not participate in tuning. Four-way integration subdivision at the nominal point is a numerical check and does not count as an additional operating case.

## Results and operational meaning

At 1,455 rpm with 0.12 kg·m² total inertia and a 650 W brake, the fast fixed ramp triggered hard overvoltage at **840.01 V**, 235 ms after the stop command. The shaft still turned at about **1,224 rpm** when the drive model tripped, ending the controlled stop. The brake had already reached 650 W. The tuned fixed ramp stopped in **2.48685 s at 779.95 V**. Voltage-triggered pause/resume stopped in **1.90175 s at 767.72 V**, a **23.5%** time reduction on the same brake hardware and protection limits. Peak current increased from **4.62 A to 6.48 A** of alpha-beta amplitude, within the common **6.58 A** limit. Peak torque increased from 8.89 to 13.81 N·m under the same 14 N·m limit. The case links the lower bus peak to keeping the drive online long enough to stop the load.

The locked pause/resume settings completed all **7 distinct simulated operating cases**, including three held out from tuning. The nominally tuned fixed ramp completed **3 of 7** and tripped on the increased inertia, half-capacitance, reduced brake power and extra delay cases. This is a tuning-transfer test. The fixed ramp could be set longer for specific alternative cases. At nominal conditions the best tested continuous ramp and power-budget settings completed the stop in **1.913 s** and **1.930 s**, respectively. The power-budget mode peaked at **760.91 V**, useful when more bus margin matters more than about 28 ms of stop time. The bare rotor case can already stop on the fast fixed setting, so the strongest reason to use the voltage supervisor is inertia or component variation.

Four-way integration refinement changed the selected nominal result by **0.35 ms** and **0.004 V**. The evidence uses an industrial motor's published electrical test data and ratings with a configured brake bench and synthetic inertial load. It represents a simulated reproduction of the fault mechanism.

## Reproduce

Run `simotics_verify(pwd)` in MATLAB R2025b from this directory. It regenerates the motor MAT file, result tables, waveforms and the Simulink model. To inspect just the default result, open `SIMOTICS_Regenerative_Braking.slx` and click **Run**. Open the Scope or inspect `out.drive_trace` to view the signals. The script cross-checks the saved Simulink model against the MATLAB switching routines at the sample level.

- [Tuning points](results/tuning.csv)
- [Controller selection](results/selection.csv)
- [Cases and stopping metrics](results/results.csv)
- [Nominal fault and stopping waveforms](results/stopping_trace.png)
- [Simulink replay](results/simulink_check.csv)

