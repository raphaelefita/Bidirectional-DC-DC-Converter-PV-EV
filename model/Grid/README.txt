PHASE 9  |  Islanded PV and battery DC microgrid  |  R2024b

Extract the ZIP into a writable folder. Set MATLAB Current Folder there.
    open_system('Solar_Battery_Grid')
    run_grid
    daily_energy

The SLX includes the controller and plant equations. Simulink is needed
for run_grid. The two MATLAB-only studies are grid_reference(1) and
daily_energy. No file from an earlier package is needed. run_grid uses
simulation overrides to pair the Scenario constant with the right
initial SOC. Running the model directly selects normal operation.
build_grid is optional. To regenerate the SLX, close it and run the
builder in a clean directory with the .m sources but no existing SLX.
Embedded functions are snapshots. Rebuild after changing source files.

MODEL
The PV and battery converters exchange current through one 1 mF link.
The bus starts precharged at 400 V. There is no ideal bus voltage source.
Cbus*dV/dt = g*Ipv_inductor + d*Ibattery - Pserved/V.
Positive battery current means discharge. Negative battery power charges
the pack. g is the PV output conduction fraction. d is the upper switch
duty of the battery converter. The model uses continuous conduction
averages, with nonnegative PV inductor current, 50 us sampled controls
and RK4 integration. It omits switching ripple, dead time and sensor
latency. Use it for system dynamics, not device loss or hardware claims.

PV: Canadian Solar CS6R-400MS, 10 series x 5 parallel, 20 kWp.
Single diode model, uniform irradiance, effective thermal voltage at STC
assumed 1.50 V per module. PV capacitance and inductance are 470 uF and
470 uH. The inductor plus switch path is 16 milliohm. P&O perturbs the
reference by 2 V every 10 ms. In darkness the current decays to zero.
Battery: P50B-based 83s20p, 100 Ah, 298.8 V nominal. Assumed OCV table
from Phase 5, 53.12 milliohm pack, 50 milliohm converter path, 150 uH.
The battery PI loops use net bus current feedforward. Command bounds
are -100 to +180 A, not instantaneous protective trips.

HIGH AND LOW SOC
Controller limits start 0.00005 percentage points before the 20 and 90
percent boundaries to allow current to decay. The latch releases 0.0002
points inside the operating range. This narrow hysteresis serves a
short simulation, not a calibrated battery management specification.
At high SOC the PV current reference is limited according to demand and
bus voltage. At low SOC the served load is reduced to available power
with bus voltage feedback. The correction slope is 850 W/V. The load is
assumed continuously adjustable. With no PV and a depleted pack, all
load can be shed. Voltage on the unloaded capacitor does not mean power
is available. Real priority loads, losses at idle and black start are
outside this experiment.

TESTS AND OUTPUTS
Each run is 1.2 seconds with six 200 ms stages. Normal starts at 60%,
Upper at 89.999% and Lower at 20.001%. Near-boundary starts avoid
shrinking pack capacity. Stages.csv reports final 50 ms means, full
stage voltage extrema and time to stay within 392-408 V until the next
event. Zero means the whole stage remained in band. The near-balanced
19.937 kW load was chosen to approximate output after PV path losses.
Summary.csv uses all 24000 samples per case. BalanceResidual_J compares
left-sampled net bus energy with capacitor energy change. The reference
check reuses the equations outside Simulink and tests implementation
agreement, not independent experimental validation. Trace CSVs retain
one in ten samples. The plotted unused PV potential includes tracking
error. Curtailing_ms counts samples where the supervisor limits current.

SYNTHETIC DAY
The separate 1440-step study uses one-minute power balances.
Irradiance follows a half sine from 06:00 to 18:00 with a synthetic cloud
dip near 13:24. Cell temperature is 25 + 0.034 G degrees Celsius.
Demand is 5 kW base, 8 kW from 06:00, 7 kW from 09:00, 12 kW from
17:00, 25 kW from 18:00 to 18:30 and back to 5 kW at 22:00.
Assume ideal MPP operation and 98% PV conversion. Solve the battery
current from Pbus = (OCV - 0.10312 I) I. Enforce the current limits and
remaining charge budget each minute, then shed unmet load or curtail
excess PV. Day_totals.csv reports energy at the bus. Initial and final
SOC can differ. The day is not a forecast, weather record or switching
simulation. No grid, generator, degradation or thermal dynamics are used.

MODULE AND CELL INPUTS
https://static.csisolar.com/wp-content/uploads/2024/07/23145731/CS-Datasheet-HiKu6_CS6R-MS_v2.4C25_EN.pdf
https://www.molicel.com/wp-content/uploads/Product-Data-Sheet-of-INR-21700-P50B-80122.pdf

REPEATED DAY
Run repeat_day to regenerate Repeat_totals.csv. It applies the same
inputs starting at 20%, the previous end SOC, and checks that the day
ends at 20%. The difference from the first day is the contribution of
the extra initial battery energy. On the first day the load was partially
or fully shed from 02:20 until 07:44 and 18:26 until midnight. PV was
curtailed from 11:11 until 16:31. All times refer to synthetic inputs.
