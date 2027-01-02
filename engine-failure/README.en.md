# Engine failure during landing and trajectory tracking

[Türkçe](README.md) | **English**

![One of three engines shuts down at 6 s](output/en/engine_failure.gif)

*Both ships follow the same plan and start 50 m to the side. One of the three engines shuts down at 6 s. The ship with a maximum thrust acceleration of 2g hits the ground at 19.3 m/s; the one with 2.5g lands at 0.6 m/s.*

In the [vertical landing](../vertical-landing) and [engine response](../engine-response) studies, all engines run until touchdown and the ship moves only vertically. Here one engine fails, the ship arrives with a lateral offset, and it follows a trajectory planned in advance. Three questions are addressed. How much thrust margin does the ship need? How late can a standby engine be started? When several errors act together, why does a landing fail?

**Results** (400 m, 60 m/s, $g = 9.81$ m/s², three engines, burn planned at 1.5g)

- **2g is not enough with three engines.** To stay on the plan after losing one engine at any height, the ship needs a maximum thrust acceleration of 2.25g in a vertical landing and 2.27g with a 50 m lateral offset, provided the engines respond instantly. With a time constant of 0.1 s these values no longer suffice: in simulation, touching down at no more than 2 m/s already takes 2.30g and 2.31g (rounded up). At 2g, a ship that loses an engine at the start of a vertical burn hits the ground at 35.7 m/s even if the engines respond instantly.
- **A standby engine has little time.** At 2g and with engines that respond instantly, the ship can still come to a full stop only if the standby engine starts within 5.5 s of a failure at the start of the burn, or within 0.78 s of a failure at a height of 7.8 m. Engine lag shortens these times (Section 2).
- **In the randomized landings, most of the loss comes from the plan.** At 2.5g, 46.9% of the landings with a failure meet all four touchdown criteria. The rate is 76.0% if the lateral plan is drawn from the measured position and velocity instead of a fixed 50 m.
- **2.5g does not cover every failure.** Of the 151 landings in which the engine fails within the first second, 35 touch down faster than 2 m/s.

The rates depend on example error distributions. They do not describe a real vehicle.

## 1. Model

$x$ is horizontal, $y$ is upward, $\theta$ is the tilt from the vertical and $u = T/m$ is the thrust acceleration. There is no drag and the mass is constant.

```math
\ddot x = k\,u\sin\theta + a_r,\qquad \ddot y = k\,u\cos\theta - g,\qquad \tau_\theta\dot\theta + \theta = \theta_{cmd}
```

$k$ is a thrust multiplier and $a_r$ is a constant lateral acceleration that stands in roughly for wind. The tilt command is limited to 15°, and $\tau_\theta = 0.5$ s. $N$ identical engines give at most $A$ together and $A/N$ each, and follow their command with time constant $\tau$. At a failure the thrust of one engine drops to zero at once and the command is shared equally among the others.

The burn is planned at $\alpha g$. With $E_0 = 60^2 + 2g\cdot 400 = 11448$ m²/s², it starts at the height $h_a = E_0/(2\alpha g)$, which is 388.99 m for $\alpha = 1.5$. Time is measured from this point: at $t = 0$ the ship is at $h_a$, moves down at $v_a = \sqrt{60^2 + 2g(400 - h_a)} = 61.77$ m/s, is upright, and has its engines off. The initial position $x_0$ and the lateral velocity also refer to this moment.

**Plan.** Vertically, the ship decelerates at a constant rate to 0.5 m/s at a height of 0.5 m and then descends at that speed. The deceleration is $a_d = (v_a^2 - 0.5^2)/(2(h_a - 0.5)) = 4.911$ m/s² and lasts $t_p = (v_a - 0.5)/a_d = 12.48$ s. Laterally, with $s = t/t_p$, the plan is the fifth-degree polynomial that starts from the measured position $x_b$ and velocity $v_b$ and ends with zero position, velocity and acceleration:

```math
x_{plan} = x_b(1-10s^3+15s^4-6s^5) + v_b t_p(s-6s^3+8s^4-3s^5)
```

**Controller.** With the error $e = r_{measured} - r_{plan}$, the requested acceleration uses the same gains on both axes:

```math
a = \ddot r_{plan} - K_p e - K_d \dot e - K_i\!\int\! e\,dt,\qquad K_p = w^2,\quad K_d = \sqrt2\,w
```

This is a PID law with feedforward; without the integral it is a PD law. $K_p$ and $K_d$ are the LQR solution for a double integrator. The code and the MATLAB reports label the two laws PI and P, after the integral and the state feedback. Unless stated otherwise, $w = 1.5$ 1/s and $K_i = 0.2$ 1/s³. The tilt is chosen first, then the thrust that meets the vertical request:

```math
\theta_{cmd} = \mathrm{atan2}\big(a_x,\ \max(a_y+g,\,0)\big)\ \ (|\theta_{cmd}|\le 15^\circ),\qquad u_{cmd} = \frac{\max(a_y+g,\,0)}{\cos\theta_{cmd}}
```

The order matters. If the magnitude of the requested vector is applied at the limited tilt, a large lateral request pushes the ship upward, and 1.6–4.5% of the randomized landings do not reach the ground within 40 s.

**Details.** Ignition occurs one ignition delay after the ship passes the true $h_a$, not the measured one; until then the thrust and tilt commands are zero. Unless stated otherwise, the delay is 0, $\tau = 0.1$ s, $k = 1$ and $a_r = 0$. The thrust command does not exceed the total limit of the running engines. The integrals of both axes stop together when the thrust or tilt command is at its limit, when $a_y + g$ is negative, and before ignition; they start from zero. In the lateral plan $x_b = x_0 + b_x$, and $v_b$ is the initial lateral velocity. The controller measures position with a constant bias $(b_x, b_y)$ and knows velocity without error. The vertical plan holds the 0.5 m/s descent, and the lateral plan holds $x = 0$, until touchdown. $k$ is applied after the command is limited. The standby engine is identical to the others ($A/N$, same $\tau$) and starts from zero thrust. A landing that has not reached the ground after 40 s is counted as not landed.

## 2. Engine failure

This section covers a vertical landing with engines that respond instantly ($\tau = 0$), without the final 0.5 m/s phase of Section 1. The controller recomputes at every instant the thrust that would stop the ship at the ground: $u = \min(v^2/(2y) + g, \text{limit})$. On this trajectory $v^2 = 2(\alpha - 1)g\cdot y$ and $u = \alpha g$. After a failure at height $h_f$, the maximum thrust acceleration is $A' = A(N - 1)/N$.

- If $A' \ge \alpha g$, the trajectory does not change and the ship stops.
- If $A' \lt \alpha g$, the ship decelerates at no more than $A' - g$ and reaches the ground at

```math
v_{ground} = \sqrt{2(\alpha g - A')h_f}
```

This speed is not zero for any $h_f \gt 0$, however low the failure occurs. The smallest $\alpha$ that can be planned is 1.4587, for a burn that starts at 400 m. The smallest $A$ required:

| Number of engines | $\alpha = 1.4587$ | $\alpha = 1.5$ |
|---|---|---|
| 2 | 2.917g | 3.000g |
| 3 | 2.188g | 2.250g |
| 4 | 1.945g | 2.000g |
| 6 | 1.750g | 1.800g |

For $A = 2g$ and three engines, the table gives the touchdown speed without a standby engine, and the latest time after the failure at which one can start and still bring the ship to a full stop:

| Failure height | Touchdown speed, $\alpha = 1.5$ (m/s) | Touchdown speed, $\alpha = 1.7$ (m/s) | Standby start, $\alpha = 1.5$ (s) | Standby start, $\alpha = 1.7$ (s) |
|---|---|---|---|---|
| $h_a$ | 35.67 | 49.69 | 5.53 | 2.39 |
| $0.5 h_a$ | 25.22 | 35.14 | 3.91 | 1.69 |
| $0.1 h_a$ | 11.28 | 15.71 | 1.75 | 0.75 |
| $0.02 h_a$ | 5.04 | 7.03 | 0.78 | 0.34 |

An early, gentle burn (small $\alpha$) lowers the impact speed and gives the standby engine more time.

With a time constant of 0.2 s a full stop at the ground is not possible, so the time is found from the criterion of touching down at no more than 2 m/s ($A = 2g$, three engines, $\alpha = 1.5$). The first two columns give the touchdown speed without a standby engine, and the last two give its latest start:

| Failure height | Speed, $\tau = 0$ (m/s) | Speed, $\tau = 0.2$ s (m/s) | Time, $\tau = 0$ (s) | Time, $\tau = 0.2$ s (s) |
|---|---|---|---|---|
| $h_a$ | 35.67 | 39.98 | 5.54 | 4.51 |
| $0.75 h_a$ | 30.89 | 36.24 | 4.80 | 3.58 |
| $0.5 h_a$ | 25.22 | 29.76 | 3.92 | 2.86 |
| $0.25 h_a$ | 17.83 | 21.30 | 2.78 | 1.92 |
| $0.1 h_a$ | 11.28 | 13.79 | 1.77 | 1.09 |
| $0.02 h_a$ | 5.04 | 6.60 | 0.83 | 0.33 |

## 3. Lateral offset

The tilt limit also bounds the lateral offset that can be planned. For $v_b = 0$ the largest lateral acceleration in the plan is $(10/\sqrt{3})x_0/t_p^2$, which gives the largest offset that can be met at 15°:

```math
x_{0,max} = \frac{\sqrt3}{10}\,t_p^2\,(a_d+g)\tan 15^\circ = 106.4\ \text{m}
```

$a_d$ is the vertical deceleration of the plan. Because of the attitude lag, the command starts to touch the limit beyond 76 m. From 100 m the ship reaches the target; from 125 m it misses by 36 m.

A 50 m offset raises the required thrust by only 0.79%, from 2.251g to 2.269g for three engines. These values assume that engines with instant response follow the plan exactly. In simulation with engine lag (PID), more thrust is needed to touch down at no more than 2 m/s for every failure time:

| Time constant $\tau$ (s) | No offset | 50 m offset |
|---|---|---|
| 0, formula | 2.251g | 2.269g |
| 0.1 | 2.292g | 2.303g |
| 0.2 | 2.336g | 2.348g |

The thresholds were found in steps of 0.001g and rounded up. The failure time was scanned every 0.01 s in the first second and every 0.1 s after that. The margin above the formula is set mainly by engine lag, not by the lateral offset. The worst failure time is not exactly the start of the burn: it is near 0.12 s for $\tau = 0.1$ s and near 10.5 s for $\tau = 0.2$ s. In the first case, when an engine fails at the start of the burn, the other two are commanded to full thrust immediately. When it fails at 0.12 s, the command has been split among three engines until then, so the remaining two have built up less thrust and must ramp up from there. In the late failure that dominates for $\tau = 0.2$ s, the slower engines have little time to recover the lost thrust before touchdown. The difference is large when the margin is small: a 2.300g ship lands at 0.7 m/s if the engine fails at the start of the burn and at 4.3 m/s if it fails at 0.12 s.

## 4. Randomized (Monte Carlo) landings

![Same 200 landings, two lateral plans](output/en/two_plans.gif)

*A = 2.5g; one engine fails at a random time in each landing. On the left the plan always starts from 50 m, on the right from the measured position and velocity.*

| Quantity | Distribution |
|---|---|
| Ignition delay | 0–0.5 s, uniform |
| $\tau$ and $\tau_\theta$ | 0.05–0.3 s and 0.3–0.7 s, uniform |
| Thrust multiplier $k$ | normal, mean 1, standard deviation 0.02 |
| Lateral acceleration $a_r$ | normal, mean 0, standard deviation 0.3 m/s² |
| Initial position and lateral velocity | normal, 50 ± 10 m and 0 ± 1 m/s |
| Constant bias in measured position, $x$ and $y$ | normal, standard deviation 0.5 m and 0.2 m |
| Failure time | 0–12.48 s, uniform |

The distributions are examples. A landing is **successful** if the vertical speed is at most 2 m/s, the distance to the target at most 5 m, the lateral speed at most 1 m/s and the tilt at most 3°. Every row uses the same 2000 inputs (PID, % and 95% confidence interval):

| Case | Plan from a fixed 50 m | Plan from the measured state |
|---|---|---|
| 2g, no failure | 48.6 [46.4, 50.8] | 78.3 [76.4, 80.1] |
| 2g, failure | 2.5 [1.9, 3.3] | 4.0 [3.2, 5.0] |
| 2g, failure, standby engine starts after 1 s | 38.2 [36.1, 40.4] | 60.9 [58.7, 63.0] |
| 2.5g, no failure | 47.9 [45.7, 50.1] | 77.9 [76.0, 79.7] |
| 2.5g, failure | 46.9 [44.7, 49.1] | 76.0 [74.0, 77.8] |

With the fixed plan, success falls as the initial position moves away from 50 m. With the plan drawn from the measured state this dependence disappears:

![Success against the initial position error](output/en/success_vs_offset.png)

**Where does the remaining loss come from?** 2.5g, no failure, plan from the measured state; one factor is switched off at a time:

| Factor switched off | Success (%) | Change (percentage points, 95%) |
|---|---|---|
| None | 77.9 | |
| Lateral acceleration $a_r$ | 96.0 | +18.1 ± 1.8 |
| Time constants, set to their minimum ($\tau = 0.05$ s, $\tau_\theta = 0.3$ s) | 85.6 | +7.7 ± 1.5 |
| Measurement bias | 82.2 | +4.3 ± 1.4 |
| Thrust error | 78.1 | +0.2 ± 0.6 |
| Ignition delay | 77.0 | −1.0 ± 0.9 |
| All | 100.0 | +22.1 ± 1.8 |

Without a failure, almost all of the loss is in the tilt criterion. To balance the lateral acceleration the ship must stay tilted at $\tan \theta = -a_r /g$, and in 8.3% of the landings this angle alone exceeds 3°. In 302 of the 441 landings that miss the tilt criterion, the equilibrium angle is below 3°; there the limit is exceeded by the combined effect of $a_r$, the lags and the measurement bias at touchdown.

**The cost of the failure** at 2.5g is 1.95 ± 0.94 percentage points. In 35 of the 43 landings that touch down faster than 2 m/s the engine fails within the first second, and in the other 8 after 10 s. In the first second the engines have started late, the ship is behind the plan, and the margin of two engines cannot close the gap.

**Choice of gains.** With $w = 0.75$, and $K_i$ reduced with it to $0.2(w/1.5)^3 = 0.025$ 1/s³, success with a failure rises from 76.6% to 80.1% on 2000 new inputs that were not used in the selection. The share of landings faster than 2 m/s, however, rises from 1.8% to 4.4%. A hard landing is a worse fault than a few degrees of tilt, so $w = 1.5$ was kept for the main results. The integral term (PID) makes no practical difference to the success rate compared with the PD law (paired differences are at most 0.4 percentage points with the plan from the measured state).

## 5. Verification

- The same equations were solved in four ways: `ode45` in MATLAB, batch Runge–Kutta in MATLAB, Simulink, and `model.py` in this folder.
- `model.py` repeats the 40000 MATLAB landings (10 cases, two plans, 2000 inputs) with the same inputs. No landing changes between success and failure. The differences stay below the limits in `solve.py`, which are 0.02 m/s, 0.02 m and 0.1° (largest seen: 0.011 m/s, 0.009 m and 0.06°).
- `solve.py` checks the closed-form results, the MATLAB tables and the randomized landings. With `--tam` it also runs all 2000 inputs and the gain scan.
- The MATLAB side has 250 checks and all of them pass. Those that failed at first are listed in the reports with the reasons.

These checks show that the equations are solved correctly. They do not test the assumptions of the model.

Full derivations and tables, in Turkish: [Stages 1–4](matlab/RAPOR.md), [plan and remaining loss](matlab/asama5/RAPOR-5.md), [choices made](matlab/KARARLAR.md)

## 6. Limitations

- The rates depend on example distributions and are not the success rate of a real vehicle.
- **The failure produces no moment.** In reality, losing an off-center engine turns the ship. With three equally spaced engines on a ring around the axis, all thrusting parallel to it, throttling the other two cannot balance this moment, because the axis does not lie on the line between them. Without another source of torque, the engines have to be gimbaled. The effect of this on the 2.25–2.35g limits is not computed here, so the success rates with a failure are optimistic.
- The controller knows about the failure at once, and only one engine can fail.
- The motion stays in one vertical plane, with no out-of-plane drift and no roll. Tilt follows a single time constant; angular velocity, drag and mass loss are not modeled. Wind is a constant acceleration.
- Velocity is measured without error, position without noise, and the plan is not updated in flight. If the initial velocity is measured with an error, the benefit of the second plan may shrink. Noise is amplified by the derivative gain ($K_d$) and could change the choice of gains.
- The results hold for this size and these speeds. They cannot be carried over directly to a small-scale vehicle; the engine lag, minimum thrust and moment must be recomputed for it.
- **The engines have no minimum thrust.** While descending at 0.5 m/s, the 2.5g ship uses 1g in total, which is 40% of maximum thrust per engine. From $5\tau$ after ignition onward, thrust per engine (excluding $k$) falls below this value at some point in 99.5% of the 2000 landings without a failure; the median of the lowest values is 35% and the smallest is 23.5%. If the engines cannot be throttled this far, the final phase cannot be flown in this form, and engines must be shut down or the plan changed. As propellant is used the ship gets lighter and the minimum thrust gives a larger acceleration, so the constant mass makes this problem look smaller than it is. Extra thrust margin therefore has a cost.

## Running the code

```
python solve.py                      # checks, two to three minutes
python solve.py --tam                # all 2000 inputs and the gain scan, under half an hour
python solve.py --inis 24000         # rates with new random inputs, takes a long time
python animation.py                  # animations, needs ffmpeg
python animation.py --en             # the same animations and one chart with English labels
cd matlab
matlab -batch "hepsini_kos"          # MATLAB R2026b, Simulink; about 30 minutes
```

The Simulink models (`.slx`) and the trajectory files sampled at 60 Hz are not in the repository; the scripts generate them. Code comments and reports are in Turkish.
