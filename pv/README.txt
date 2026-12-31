PHASE 7    |    20 kWp PV source and boost stage    |    MATLAB R2024b

Extract to a writable folder and set it as MATLAB Current Folder. Run
    fit_module
    array_study
    open_system('PV_Boost')
    out = sim('PV_Boost');
    boost_report(out)
    compare_mppt

Simulink, Simscape and Simscape Electrical are needed for PV_Boost.
The curve study and tracking comparison use base MATLAB. The SLX embeds
pv_current.m. To regenerate it run build_pv in a clean folder with the
source files and no existing or loaded PV_Boost model.

MODULE DATA
Canadian Solar HiKu6 CS6R-MS v2.4C25 EN, CS6R-400MS column, p. 2.
https://static.csisolar.com/wp-content/uploads/2024/07/23145731/CS-Datasheet-HiKu6_CS6R-MS_v2.4C25_EN.pdf
STC: 1000 W/m^2, 25 C cell. Rated 400 W, 30.8 V, 12.99 A, Voc 36.8 V
and Isc 13.85 A. NMOT: 800 W/m^2, 20 C ambient and 1 m/s wind, using
41 C cell (nominal +/-3 C). Published 300 W, Vmp 28.9 V, Imp 10.39 A,
Voc 34.8 V, Isc 11.15 A. Ten modules per string, five parallel strings.
Uniform sunlight and temperature. No mismatch, wire losses, bypass diode
or thermal dynamics. STC agreement checks calibration. Only the NMOT row
was held out. No field validation. Rounded Vmp and Imp give 20.0046 kW.

MODEL
Module I = IL - I0*expm1((V+I*Rs)/a) - (V+I*Rs)/Rsh.
Assume effective thermal voltage a=1.50 V at STC and solve for the other
four parameters using short circuit, open circuit, the MPP and dP/dV=0.
Scale a with absolute cell temperature. Hold Rs fixed and scale shunt
conductance with irradiance. The Isc and Voc relative coefficients +0.05%
and -0.26% per degree C set light and saturation current at one sun.
Scale light current by G/1000. Solve by Newton iteration in the first
quadrant. pv_peak finds each maximum numerically. PV_points.csv lists
36 cases. Zero irradiance rows denote an inactive source.

DESIGN AND SWITCHING TEST
STC ideal duty 1-308/400=0.23. Ripple budget 20% of 64.95 A = 12.99 A pp.
Worst ideal V*(1-V/400) is 100 V. At 20 kHz, L >= 385 uH. Use 470 uH.
A preliminary 470 uF input capacitor gives triangular ripple estimate
deltaI/(8*f*C). Assume 15 milliohm winding and 1 milliohm switch resistance.
The battery converter is a separate branch. String Voc at STC is 368 V.
Linear temperature extrapolation gives about 406 V at -15 C. This study
covers 25-65 C cell temperatures only. It is not a hardware installation
rating. Cold and startup conditions require a separate voltage review.

PV_Boost is synchronous with ideal complementary gates, no dead time,
23.26% low-side duty (estimated drop compensation), initial 308 V and
61 A, 1 us PV feedback lag and a stiff 400 V source. At 20 ms irradiance
falls from 1000 to 600 W/m^2, cell temperature stays at 25 C. Boost.csv
uses the final 3 ms of each plateau. Utilization compares array power to
available MPP power. It does not measure converter efficiency. This model
does not track MPP, contain a battery or demonstrate bus regulation.

TRACKING EXPERIMENT
compare_mppt uses a separate averaged converter with the same L, C and
16 milliohm conduction path. Sampled PI loops regulate PV voltage and
inductor current at 20 kHz. Both trackers start at 280 V with the same
2 V perturbation and 10 ms update period. Four consecutive 0.5 s stages
use (W/m^2, cell C) of (1000,25), (600,25), (800,45) and (1000,65).
The temperature steps are stress tests. Only scoring uses pv_peak.
Dynamic tracking = integrated PV power / integrated available MPP power.
Stage scores cover the final 100 ms each. Energy is measured at PV
terminals before losses. MPPT_trace.csv is sampled every millisecond.
Uniform sunlight and ideal measurements limit generalization.

SIMULINK TRACKER CHECK
After compare_mppt, run
    open_system('PV_Trackers')
    check_trackers
    energy_split
The second SLX implements both independent averaged converters in
MATLAB Function blocks. Each logged vector is [PV voltage; PV power;
PV voltage reference]. check_trackers compares 2000 matched samples per
signal with MPPT_trace.csv and checks a 0.001 V or W tolerance. This is
an implementation consistency test, not independent physical validation.
To recreate it in a clean directory use build_trackers with tracker_step.m,
weather_profile.m and pv_current.m. Energy_split.csv aggregates the first
400 ms of each stage (including startup or a weather change) separately
from the last 100 ms of each stage.
