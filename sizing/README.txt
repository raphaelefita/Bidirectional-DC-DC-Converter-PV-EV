PHASE 9B | PV and battery sizing for an islanded DC microgrid
MATLAB R2024b

Extract into a writable directory and select it as MATLAB Current Folder.
Run these commands to regenerate the supplied outputs (overwrites results).

    sizing
    margin_check
    figures

The first command compares five reference designs and searches 80 whole-string
designs. Optimization Toolbox intlinprog checks the exhaustive ranking when
available. The second varies PV availability. The last plots results.mat.
Open Coverage.png for the design space and Dispatch.png for time traces.

Inputs and assumptions
Profile.csv contains 1440 one-minute intervals from the Phase 9 synthetic
day. Only the available PV bus power for 20 kWp, demand and hour are used.
Available power scales linearly with installed capacity and the PV factor.
Weather fields are contextual. The base demand is 186.5 kWh. Each scenario
is repeated independently with start and end SOC matched to within 1e-8
percentage points. No grid, backup, inter-day weather sequence or ageing.
Base uses unchanged profiles. LessSun reduces available PV power by 20%.
MoreLoad increases demand by 10%. Combined applies both changes.

PV supplies demand first. Battery current is positive on discharge.
Each parallel 83S20P branch adds 100 Ah at 298.8 V nominal (29.88 kWh).
SOC limits of 20 to 90 percent give 20.916 kWh nominal usable per branch.
The simplified equivalent uses a piecewise cell OCV curve, total series
resistance 0.050 + 0.05312 / branches ohm and aggregate current limits
of 180 A discharge and 100 A charge. No separate switching loss model.
Power balance and SOC checks run inside cycle_day.m.

Reading the results
Five_designs.csv compares A-E. B-D are scaled conceptual arrays.
Design_grid.csv covers 5-12 strings of ten 400 W modules, 1-10 branches
and four scenarios. Selections.csv reports base metrics plus worst served
percentage across scenarios. Base99 and All99 use an assumed 99 percent
energy threshold. NoShed requires less than 1e-8 kWh unserved. Rank feasible
designs by fewest strings first, then fewest branches. No prices are assumed.
All99 and AllNoShed selected the same design, so those traces coincide.
Served_pct measures energy self-sufficiency. EnergyShortfall_pct measures
unserved energy divided by demand. TimeShortfall_pct counts minutes above
1 W unmet divided by 1440 as a percentage. This is a daily time fraction,
not an annual loss-of-supply probability. PVuse_pct excludes curtailment
but includes energy used to cover losses.

Decision
32 kWp with five branches misses 0.741 kWh over 27 minutes on the base day.
Six branches eliminate that shortfall. For all four cases, 40 kWp with
six branches is the first feasible zero-shortfall choice. Margin_check.csv
shows a 2.539 kWh shortfall at 79 percent PV availability and 110 percent
load. Test 44 kWp with six branches if more margin is required. It covers
the 75 percent PV case at that load but curtails 96.14 kWh on the base day.
Check multi-day measured profiles, cost and PV boost stage ratings before
adopting a design. The larger arrays assume appropriately scaled PV hardware.
This MATLAB energy study leaves the Simulink model unchanged and cannot
validate switching efficiency, MPPT dynamics or DC bus transients.
