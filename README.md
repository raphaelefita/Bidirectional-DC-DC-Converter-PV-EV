# Bidirectional DC–DC converter for PV microgrids and EV powertrains

Efita Raphael Ebubechi · Federal University of Technology, Minna

How well can a 29.88 kWh lithium-ion pack regulate a 400 V bus when power reverses? The experiments use a common battery and converter design in separate MATLAB, Simulink and Simscape Electrical models. [Read the six-page engineering report](docs/Converter_Report.pdf) for architecture, equations and results.

| Experiment | Simulation result | Evidence |
|---|---|---|
| Islanded microgrid | 395.47–406.37 V across 18 stages. Load shedding occurs near minimum SOC. | [Stages](evidence/Stages.csv) |
| PV tracking | Both trackers exceeded 99.96% of available MPP energy over the final 100 ms of each uniform-irradiance stage. | [MPPT](evidence/MPPT_metrics.csv) |
| Repeated synthetic day | The 20 kWp system served 96.02 of 186.50 kWh. With six packs and 40 kWp, all four design cases had zero shortfall. | [Design sweep](evidence/Design_grid.csv) |
| WLTP Class 3b replay | One channel stored 0.91768 kWh of 0.96339 kWh regenerated at the motor terminals. | [Cycle energy](model/Drive12.csv) |
| Switched EV tests | Nine cases stayed within 392–408 V and −100 to +180 A. The 60 A injection left just 0.41 V and 0.32 A of margin. | [Switching trials](model/Switch12.csv) |

![DC-link voltage and battery charging current during three injected pulses](figures/disturbance.png)

## Reproduce the results

Use MATLAB R2024b with Simulink, Simscape and Simscape Electrical. Optimization Toolbox provides an optional cross-check for the exhaustive sizing search. Extract to a writable folder and start MATLAB in the directory containing this README. Work on a copy because regeneration replaces local results.

```matlab
cd model
run12                      % Check the saved results
open_system('EV_Protected')
run12('all')               % Repeat the drive, grid reference and switching studies
cd Grid
run_grid                   % Separate Simulink microgrid
cd ../..
figures13                  % Rebuild three figure pairs from saved traces
```

For the separate PV and sizing experiments, start again at the repository root.

```matlab
cd pv
fit_module
array_study
out = sim('PV_Boost');
boost_report(out)
compare_mppt
check_trackers
energy_split
cd ../sizing
sizing
margin_check
figures
cd ..
```

The evidence directory holds frozen reference CSVs. The microgrid figure reads evidence/Normal_trace.csv. The other plots read the motor log and switching cases in model. Compare regenerated outputs against the references before updating any published figure. See [EV](model/README.txt), [grid](model/Grid/README.txt), [PV](pv/README.txt) and [sizing](sizing/README.txt) for individual assumptions and build instructions.

## Interpretation

- Positive battery current means discharge. The voltage loop requests current and the inner loop adjusts duty. During braking, the supervisor reduces regeneration as the link rises. A controlled shunt dissipates excess energy. Shunt heat is excluded from stored energy.
- The 1,800 s replay uses a motor-terminal electrical power log from an IPMSM field-oriented control project and assumes 97% inverter efficiency. The 95.25% recovery ratio uses electrical regeneration as its denominator. Wheel energy, stopping distance and vehicle feedback remain outside the test.
- Short voltage tests cannot establish daily energy adequacy. At 110% demand, reducing PV availability from 80% to 79% caused a 2.54 kWh deficit for the 40 kWp, 179.28 kWh design. Site weather and consecutive days require further study.
- At 50 kW discharge the loss calculation estimates 96.71% efficiency at 25 °C but predicts 186.99 A peak against a 180 A limit. The study establishes no hardware rating. Thermal testing, switching measurements and sensor uncertainty remain open.

## Component references

[Canadian Solar CS6R-400MS](https://static.csisolar.com/wp-content/uploads/2024/07/23145731/CS-Datasheet-HiKu6_CS6R-MS_v2.4C25_EN.pdf) · [Molicel INR-21700-P50B](https://www.molicel.com/wp-content/uploads/Product-Data-Sheet-of-INR-21700-P50B-80122.pdf) · [Wolfspeed CAB006A12GM4](https://assets.wolfspeed.com/uploads/2025/12/Wolfspeed_CAB006A12GM4_data_sheet.pdf)

The pack open-circuit voltage curve is illustrative. The separate semiconductor calculation uses scaled typical data. All findings are simulation results.
