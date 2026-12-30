# Dynamic Modeling and Modern Control of a Continuous Bioethanol Bioreactor

**BIOPROCESSES · MODERN CONTROL**  
[Research portfolio](https://github.com/AmirHajibeygi) · [All projects](https://github.com/AmirHajibeygi?tab=repositories)

---

<div align="center">

<img src="figures/process-configurations.png" alt="Process configurations studied for the bioethanol bioreactor." width="680">

<sub>Process configurations studied for the bioethanol bioreactor.</sub>

</div>

## Project at a glance

| | |
| --- | --- |
| **Problem** | How can interacting variables in a bioethanol bioreactor be regulated? |
| **Method** | Develop a nonlinear model and compare multiloop, LQR and observer-based control in MATLAB/Simulink. |
| **Result and scope** | The repository includes scenario-specific sensitivity and controller responses; the findings are simulation-based. |

**Contents:** [Project overview](#project-overview) · [Process configurations](#process-configurations) · [Nonlinear process model](#nonlinear-process-model) · [Operating point and linearization](#operating-point-and-linearization) · [Open-loop sensitivity analysis](#open-loop-sensitivity-analysis) · [Multiloop control](#multiloop-control) · [LQR state-feedback control](#lqr-state-feedback-control) · [Observer-based control](#observer-based-control) · [Repository structure](#repository-structure) · [Running the project](#running-the-project) · [Limitations](#limitations)

**Related projects:** [photobioreactor nonlinear control](https://github.com/AmirHajibeygi/Photobioreactor-Nonlinear-Control)

---

## Project overview

This project studies the dynamic behavior and control of a continuous bioreactor producing bioethanol. A nonlinear mass- and energy-balance model is implemented in MATLAB/Simulink, analyzed around an operating point, and used to compare multiloop controllers with state-space control and estimation.

The work addresses a practical control challenge: feed, biological kinetics, heat transfer, and liquid inventory interact, while some process states may be difficult to measure. A controller that regulates one variable can affect the others, and biological responses can be slow or initially move in the opposite direction to their eventual change.

The supplied project follows this sequence:

1. Construct and linearize a seven-state nonlinear process model.
2. Compare open-loop responses to changes in process inputs and parameters.
3. Use a relative gain array (RGA) to examine multivariable loop pairing, then evaluate PI-based two-loop, feedforward–feedback, and three-loop designs.
4. Design and simulate a linear-quadratic regulator (LQR), then investigate state estimation with a Luenberger-type observer.

The results are simulations for the supplied models and settings; they do not represent experiments on a physical bioreactor.

## Process configurations

![Bioreactor process configurations](figures/process-configurations.png)

The project considers two arrangements. The right-hand configuration sends reactor effluent directly out of the system, while the left-hand arrangement includes a return stream and a product outlet. The reactor receives substrate-containing feed and air, and a jacket exchanges heat with the reactor contents. The return/effluent arrangement is represented by the flow parameter `alpha` in the supplied model files.

## Nonlinear process model

The model is formulated using mass and energy balances for a variable-volume bioreactor. Its seven states, in the order used in `Sys_eqs.m`, are:

| State | Description | Code unit |
| --- | --- | --- |
| `C_X` | Biomass concentration | g/L |
| `C_E` | Bioethanol concentration | g/L |
| `C_S` | Substrate concentration | g/L |
| `C_O2` | Dissolved oxygen concentration | g/L, as labeled in the code |
| `T_R` | Reactor temperature | °C |
| `T_j` | Jacket outlet temperature | °C |
| `V_R` | Active reactor volume | L |

`KineticRates.m` calculates biomass growth, ethanol production, oxygen saturation, and oxygen consumption. The growth and production terms depend on substrate availability and ethanol inhibition. The balance equations in `Sys_eqs.m` also include inlet/outlet flows, oxygen transfer, heat transfer between the reactor and jacket, and the change in reactor volume.

The reactor outflow depends on liquid height and an adjustable flow coefficient. The code defines 14 model inputs, including inlet substrate concentration, feed temperature and flow, `alpha`, jacket inlet temperature and flow, yield and oxygen-transfer parameters, heat capacity, density, and inhibition parameters. The exact implemented equations and numerical constants are in the MATLAB files; the balance equations should be reviewed before changing units or parameters.

`Sys_def.m` wraps the seven continuous states and the derivative function as a MATLAB S-function for use by the Simulink models.

## Operating point and linearization

The first study uses `trim` to seek an operating point and `linmod` to obtain a local state-space model. In deviation variables, its conceptual form is:

```text
Δẋ = A Δx + B Δu
Δy  = C Δx + D Δu
```

The matrices describe local behavior near the selected point. They are used for RGA, controllability/observability checks, and state-space controller design. A linearization at one point should not be assumed accurate for large changes throughout the nonlinear operating region.

## Open-loop sensitivity analysis

The sensitivity study applies positive and negative 10% changes to one input or parameter at a time and plots the seven state responses. The cases include feed substrate concentration, feed temperature and flow, jacket conditions, yield factors, oxygen-transfer parameters, and inhibition constants.

![Open-loop response to feed substrate changes](figures/feed-substrate-sensitivity.png)

The plotted example shows how the four concentration states respond to ±10% changes in inlet substrate concentration. The trajectories have different time scales and do not all initially move in the direction of their long-term change. The report discusses slow dynamics, nonlinear effects, and inverse responses for the scenarios studied. Sensitivity rankings apply to the operating point and perturbations used in these simulations.

## Multiloop control

### RGA and loop pairing

For the selected local model, the project computes the steady-state gain matrix and its relative gain array. RGA is used to assess interaction between candidate manipulated and controlled variables and guide decentralized pairings. Pairings and the resulting behavior depend on the selected inputs, outputs, and operating point.

### Two-loop PI control

The project first develops PI loops for the first process arrangement and tests setpoint changes and feed-substrate disturbances. PI action uses present error and accumulated error to adjust its manipulated variables. Interaction between loops, actuator limits, and slow process dynamics affect the resulting response.

![Two-loop Simulink control structure](figures/two-loop-control.png)

The figure shows the two-loop feedback implementation used in the report. The PI tuning and operating constraints are defined in the accompanying Simulink models.

### Feedforward–feedback and three-loop cases

The feedforward–feedback case adds a disturbance-dependent correction to the feedback structure, aiming to respond to inlet-substrate changes. The second process arrangement is also investigated using a three-loop PI structure. The report finds the conventional cases challenging for its selected tracking and disturbance scenarios; that is a comparison of the specific tunings and simulations, not proof that all PI or feedforward designs would perform poorly.

## LQR state-feedback control

The LQR study uses the local linear model and weighting matrices to obtain a state-feedback gain. Conceptually, a regulator minimizes a quadratic cost of state deviations and control effort:

```text
J = ∫ (Δxᵀ Q Δx + Δuᵀ R Δu) dt
```

The relative values in `Q` and `R` influence how strongly different state errors and actuator movements are penalized. The supplied scripts examine controllability and include an augmented integral-control design when the associated augmented controllability check passes; otherwise, the script falls back to a regulator without integral gain. The exact behavior therefore depends on the computed model and branch taken by the script.

![LQR state-feedback results](figures/lqr-response.png)

The displayed LQR plot shows different state responses over the simulated interval. For example, the ethanol trace settles above its dashed reference in this figure, so the plot should not be described as exact tracking of every state. The report discusses improved response in its comparison, but the plotted outcomes remain dependent on constraints, references, and model conditions.

## Observer-based control

Because all seven states may not be measurable in practice, the report also studies an LQR controller combined with a full-state Luenberger-type observer. An observer uses a process model and output error to update an estimate of the internal state; the controller can then use the estimate in its feedback law.

The supplied design script calculates an observer gain using the dual LQR formulation, discretizes the model, and saves controller and observer parameters. The report notes that the observer-based case converges more slowly than the full-state case in its comparison.

![Observer-based control results](figures/observer-response.png)

The displayed observer-case figure shows ethanol approaching its reference while biomass and substrate retain sizeable offsets from the dashed lines in this scenario. These results demonstrate the specific simulated behavior rather than successful tracking of every requested state.

**Measurement configuration matters:** the observer gain is designed from the `C` matrix returned by the linearized Simulink model. The report motivates an observer using only a subset of measurements, but the actual measured-output selection and resulting observability must be verified in the particular `.slx` model before claiming that a reduced sensor set is implemented.

## Repository structure

| Path | Contents |
| --- | --- |
| `SIM/1/` | Nonlinear process S-function, kinetics, Simulink model, and operating-point linearization. |
| `SIM/2/` | Open-loop simulation and response plotting. |
| `SIM/3/Interval/` | ±10% sensitivity analysis. |
| `SIM/4/RGA/` | Local linearization and steady-state RGA calculation. |
| `SIM/4/2 Control Loop/` | PI and feedforward–feedback cases. |
| `SIM/4/3 ControllerLoop/` | Three-loop control case. |
| `SIM/5/LQR Regulator/` | State-feedback design and simulation. |
| `SIM/5/LQR Regulator +  Full State Observer (best)/` | Observer-based design, parameter files, and simulation. |
| `figures/` | Selected project diagrams and simulation results. |

Both original Simulink models and files labeled `_2016b` are included as supplied. MATLAB-generated `slprj` cache files are omitted.

## Running the project

MATLAB and Simulink are required. The scripts use functions including `trim`, `linmod`, `ss`, `ctrb`, `obsv`, `lqr`, and `c2d`; relevant Control System Toolbox and Simulink capabilities must be available. The `_2016b` model variants are supplied, but compatibility with a specific MATLAB release has not been independently tested.

1. Set the current MATLAB folder to the desired study directory under `SIM/` so that its local versions of `Sys_def.m`, `Sys_eqs.m`, and `KineticRates.m` are on the path.
2. Open the corresponding Simulink model and review initial conditions, workspace variables, and solver settings.
3. Run the study's MATLAB script, such as `Linearization.m`, `Sensitivity.m`, `StaticRGA.m`, or `Sys_Response.m`.
4. The response scripts expect simulation output named `out`. Several scripts start Simulink with `set_param(..., 'SimulationCommand', 'start')` and then immediately access `out`, while direct `sim(...)` calls are commented out. Verify that the simulation has completed and that `out` exists, or adapt the execution and logging for your MATLAB version before relying on the plots.

Parameter-generation scripts may overwrite the included `.mat` files. Work on a copy if you need to preserve the supplied parameters.

## Limitations

- Model parameters, RGA pairings, LQR weights, observer outputs, input constraints, and operating points must be checked before interpreting or changing a study.
- Results are based on the supplied simulations; MATLAB/Simulink was not available to independently rerun them for this repository.
- Local linear controllability and observability do not by themselves establish robust nonlinear closed-loop stability or successful tracking across the entire operating range.

**Contributors:** Mobin Vandalvand and Amir Hajibeygi, Department of Chemical and Petroleum Engineering, Sharif University of Technology. Course instructor: Dr. Seyed Mahmoudreza Pishvaie.
