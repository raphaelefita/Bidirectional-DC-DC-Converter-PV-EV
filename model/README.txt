PHASE 12 | DC-link protection and braking allocation
MATLAB R2024b / Simulink / Simscape Electrical

Extract the archive and set the extracted directory as Current Folder.
Open Phase12.png and Switch12.csv first. The following commands overwrite
generated outputs in this folder. Default review uses saved results.
    run12
    run12('drive')    % repeat the two averaged WLTP energy runs
    run12('grid')     % three averaged microgrid reference scenarios
    run12('switch')   % repeat the nine Simscape switching trials
    run12('all')      % run all of these studies
    open_system('EV_Protected')
The common runner keeps separate plants and test time scales. For the
Simulink microgrid, enter Grid and use run_grid. Its README gives details.
Pulse2.slx is the baseline template. To rebuild after modifying controller
source, copy Pulse2.slx and the .m files to a fresh folder without the
derived EV_Protected.slx and run build12. The saved model embeds its code.

What changed
The controller preserves the 20 kHz power ramp, SOC limits, 406-414 V
regen cutback and ripple estimate. It applies the ripple-adjusted charge
limit to the PI controller as well as the power request. A separate
averaged DC-link sink takes min(V/8,10*max(V-402.5,0)) amperes at each
sample. This approximates an 8 ohm resistor under duty control. Its power
is dissipated, not stored. No resistor thermal model, switching detail
for the shunt, device stress qualification or fault isolation is included.
Thresholds and pulse levels are simulation design choices.

Switching tests
Mode 1 uses the original 903.37 s braking window. Mode 2 uses the 1567 s
traction peak. Mode 3 forces a reversal at 12 ms and records 103 ms more.
Each case starts at 400 V with a 5 ms current conditioning ramp. The
0.8 ms extra injections start at 15 ms. A 500 ns maximum solver step is
halved in PulseFine. All extrema cover the full run including conditioning.
MeanCommandedBus_kW averages supervised current times actual voltage over
18-22 ms, excluding the separate injection and sink. PeakBrakeEq_kW is an
instantaneous allocation signal. During the forced reversal it also
reflects intentional slew limiting. Do not use it as wheel power.
The accepted band is 392-408 V with battery current from -100 to +180 A.
Case order matches test12.m and case1.mat through case9.mat. In each file
t is seconds, v volts, i battery A, a supervised bus A, dump sink A and
brake rejected motor electrical power equivalent in W. Positive i discharges.
Comparison.csv and Cycle.csv preserve the earlier Phase 10C benchmarks.

Drive replay and braking
Drive12.csv uses the recorded 1800 s motor-terminal electrical power log
in drive.mat. The model linearly interpolates 10 ms samples, assumes 97%
inverter efficiency and starts at 60% SOC. Positive motor power demands
traction. Stored energy integrates negative OCV times charging current.
The two-channel estimate repeats half demand in one ideal symmetric
channel, then doubles energy. It doubles packs, converters and DC-link
capacitance. Unequal current sharing and coupled switching are untested.
The same speed trace is held despite the extra mass. Zero clipping still
leaves conversion losses. This is not an economic sizing recommendation.

BrakeIntervals.csv records only intervals with rejected regenerative power.
The motor electrical equivalent equals rejected DC power divided by 0.97.
WheelBlend.csv divides that by an assumed 0.90 wheel-to-motor electrical
efficiency and by midpoint vehicle speed to estimate complementary force.
BrakeSensitivity.csv varies this assumption from 0.85 to 0.95. This is
an algebraic allocation for the regenerative portion of braking only.
There is no friction actuator, tire slip model, axle split, stopping-distance
validation or closed-loop vehicle feedback. No physical brake sizing is implied.

Candidate semiconductor loss study
Losses12.csv is a separate steady calculation at 60% SOC, 400 V and 20 kHz.
Source: Wolfspeed CAB006A12GM4 data sheet, revision 2, June 2026, p. 2.
https://assets.wolfspeed.com/uploads/2025/12/Wolfspeed_CAB006A12GM4_data_sheet.pdf
Typical on resistance at 15 V gate bias and 180 A is 5.5 milliohm at
25 C and 8.4 milliohm at 150 C. A hard switching pair uses the published
2.1 mJ turn-on plus 1.3 mJ turn-off at 600 V and 200 A, scaled linearly
by voltage and current, then multiplied by 0.5, 1 or 2 for sensitivity.
These are modelling assumptions, including one hard pair per PWM period.
The current solver includes 49 milliohm winding resistance, 3 milliohm
capacitor ESR and triangular ripple. Efficiency excludes pack heat.
At 25 C and unit scaling, 50 kW gives 96.71% estimated efficiency but a
187 A peak. Mean feasibility is insufficient. PeakFeasible evaluates
the project bounds on instantaneous current. The candidate semiconductor
loss model does not modify the ideal-switch Simscape model. No measured
switching waveforms, core losses, cooling or hardware validation is claimed.

Verification scope
Individual switching, drive, grid reference and loss studies were run in
R2024b. run12 reviews existing outputs and verifies limits, convergence
and energy balance. Rerun from a fresh extraction to preserve the originals.
