[README.md](https://github.com/user-attachments/files/28762524/README.md)
# Smart Infrastructure Digital Twin Simulation System

An interactive MATLAB-based Digital Twin simulation framework designed for structural and fluid infrastructure monitoring. This system integrates real-time physical behavior models with control systems and predictive algorithms to evaluate infrastructure health, regulate internal operations, and warn of potential hazards before they occur.

---

## 🗺️ System Architecture Overview

The framework models structural and fluid processes across four integrated layers:

```
                  ┌──────────────────────────────────────────┐
                  │        Interactive Main Menu             │
                  │         (digital_twin_main.m)            │
                  └────────────────────┬─────────────────────┘
                                       │
         ┌─────────────────────────────┼─────────────────────────────┐
         ▼                             ▼                             ▼
┌─────────────────┐           ┌─────────────────┐           ┌─────────────────┐
│  Beam Analysis  │           │ Fluid Mechanics │           │   PID Control   │
│ (beam_analysis) │           │(flow_simulation)│           │  (pid_control)  │
└────────┬────────┘           └────────┬────────┘           └────────┬────────┘
         │                             │                             │
         └─────────────────────────────┼─────────────────────────────┘
                                       │
                                       ▼
                      ┌─────────────────────────────────┐
                      │    Predictive Health Model      │
                      │       (prediction_model)        │
                      └─────────────────────────────────┘
```

1. **Structural Layer (`beam_analysis.m`):** Implements Euler-Bernoulli beam theory to evaluate bending stress, center-point displacement deflection, and safety margins under mechanical loads.
2. **Hydraulic Layer (`flow_simulation.m`):** Classifies flow conditions via Reynolds number calculations and computes hydraulic pressure drops using the Hagen-Poiseuille and Darcy-Weisbach formulations.
3. **Control Layer (`pid_control.m`):** Implements a multi-variant closed-loop Proportional-Integral-Derivative (PID) controller to regulate fluid flow and suppress unexpected load variations or process disturbances.
4. **Predictive Analytics Layer (`prediction_model.m`):** Processes combined outputs across layers through a rule-based risk matrix to determine localized stress/pressure risks, overall system health indices, and action plans.

---

## 🛠️ Module Specifications & Mathematical Framework

### 1. Beam Structural Analysis
Evaluates a structural member under a central point load using standard flexural formulations.
* **Governing Formulations:**
  $$\text{Bending Moment at Center: } M_{\text{max}} = \frac{W \cdot L}{4}$$
  $$\text{Bending Stress: } \sigma_{\text{max}} = \frac{M_{\text{max}} \cdot (h / 2)}{I}$$
  $$\text{Maximum Center Deflection: } \delta_{\text{max}} = \frac{W \cdot L^3}{48 \cdot E \cdot I}$$
* **Safety Evaluation:** Assesses structural state by checking if $\sigma_{\text{max}} < \sigma_{\text{allowable}}$.
* **Dynamic Scope:** Evaluates stresses across changing load profiles up to $20\text{,000 N}$ and tracks the continuous deflection curve across the beam axis.

### 2. Fluid Flow Simulation
Models continuous fluid transport within enclosed pipelines and dynamically switches friction parameters based on flow characteristics.
* **Flow Characterization:** Computes Reynolds Number ($Re$) to classify structural regime boundaries:
  $$Re = \frac{\rho \cdot V \cdot D}{\mu}$$
  * $Re < 2000$: Laminar flow regimen (parabolic profile velocity matching $2V \cdot (1 - (2r/D)^2)$).
  * $2000 \le Re < 4000$: Transitional flow region.
  * $Re \ge 4000$: Turbulent flow regimen (Power-law velocity distribution profile).
* **Pressure Drop Estimations:**
  * **Laminar ($Re < 2000$):** Derived via the Hagen-Poiseuille law:
    $$\Delta P = \frac{128 \cdot \mu \cdot L \cdot V \cdot A}{\pi \cdot D^4}$$
  * **Turbulent ($Re \ge 4000$):** Derived via Darcy-Weisbach using the Blasius friction factor approximation ($f = 0.316 / Re^{0.25}$):
    $$\Delta P = f \cdot \left(\frac{L}{D}\right) \cdot \left(\frac{\rho \cdot V^2}{2}\right)$$

### 3. PID Control System
Simulates closed-loop automation performance against severe operational step disruptions.
* **System Characteristics:** Formulated around a first-order continuous plant layout:
  $$G(s) = \frac{K}{\tau s + 1} \quad \text{where } K=1.5, \, \tau=2.0\text{s}$$
* **Controller Layouts Evaluated:** Proportional (P), Proportional-Integral (PI), and full Proportional-Integral-Derivative (PID).
* **Disturbance Rejection Testing:** Subjected to a sudden operational structural demand step change ($-0.4\text{ m}^3/\text{s}$) at $t = 15\text{s}$ to evaluate system response stabilization.

### 4. Predictive Risk Model
Synthesizes the mechanical and hydraulic telemetry matrices to produce a single, unified health status score.
* **Risk Score Matrix:** Normalizes values into independent $0-100\%$ operational risk brackets:
  * **Stress Risk:** Map curves utilizing an $80\%$ high flag boundary ($200\text{ MPa}$) and a $90\%$ critical flag indicator ($225\text{ MPa}$).
  * **Pressure Risk:** Scaled against a standardized upper normal barrier threshold ($5\text{,000 Pa}$).
  * **Stability Risk:** Jointly weighs the maximum transient overshoot percentage along with the system settling time metrics.
* **Operational Status Classifications:**
  * **LOW ($<30\%$ Risk):** Normal Operation.
  * **MEDIUM ($30\% - 60\%$ Risk):** Guarded Condition.
  * **HIGH ($60\% - 85\%$ Risk):** Marginal Hazard Warning.
  * **CRITICAL ($\ge 85\%$ Risk):** Emergency System Alert.

---

## 📂 Repository Structure

```
├── digital_twin_main.m   # Main interactive wrapper script & execution menu
├── beam_analysis.m       # Isolated beam structural deflection module
├── flow_simulation.m     # Isolated hydraulic flow profile simulation
├── pid_control.m         # Automated flow loop controller simulation
├── prediction_model.m    # Analytics engine and diagnostic calculator
└── data.mat              # Persisted simulation results binary array
```

---

## ⚙️ Execution and Requirements

### System Requirements
* MATLAB R2020a or later
* Control System Toolbox (Optional but recommended for extended system characterization)

### How to Run
1. Clone this repository or copy the scripts to your active MATLAB working path.
2. Launch the interactive framework from the MATLAB Command Window by executing:
   ```matlab
   digital_twin_main
   ```
3. Use the terminal prompts to select an execution option:
   * **Option 1 (Complete Simulation):** Steps through full parametric definitions for the beam, hydraulic, and automation properties, processes the analytics prediction chain, outputs consolidated runtime visualization charts, and saves state metrics to `data.mat`.
   * **Options 2–4:** Run isolated diagnostics for individual physical components or control sub-loops.
   * **Option 5 (Load Saved Data):** Recalls historical binary metrics from the local file storage array (`data.mat`) and redisplays the text report overview without re-running computations.

---

## 📊 Sample Output Data Reports

Below is an example of the output diagnostics report generated on a complete run using standard default parameters (Steel structure under $10\text{,000 N}$ load; Water at $2.0\text{ m/s}$ fluid speed inside a $100\text{mm}$ pipe):

```text
========================================
SYSTEM SUMMARY
========================================

BEAM ANALYSIS:
  Material: Steel
  Max Stress: 112.55 MPa
  Max Deflection: 1.56 mm
  Status: Stress = 112.55 MPa (Allowable: 250 MPa) - SAFE

FLOW ANALYSIS:
  Fluid: Water
  Flow Type: Turbulent
  Pressure Drop: 24981.25 Pa

PID CONTROL:
  Gains: Kp=2.20, Ki=0.80, Kd=0.40
  Overshoot: 12.45%
  Settling Time: 4.82 s

PREDICTION:
  Risk Level: HIGH
  Status: WARNING - Unsafe conditions detected!
  
RECOMMENDATIONS:
  • ✓ Check for pipe blockages or reduce flow rate
========================================
```
