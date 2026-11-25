# Issues found with the interface of the preprocessor

The examples of this folder are the replication scripts of the parent folder, written with the
interface of the preprocessor (`copps_instruments`, `copps_constraints`, `optim_weights`,
`copps_simulate`, `plot_copps`). Each call to `copps.solve` of the scripts is translated literally:
only the options given by the script are given to `copps_simulate`.

Status (Dynare `copps` branch a4939b95c, preprocessor `copps-fixes` 89ecf802): all the mod files
run. The 38 projections are those of the MATLAB scripts (relative difference below 3e-13, also
for the examples with the observed policy rate as instrument, see issue 3, which differed by 3e-7
with the default tolerances of quadprog and the former default `tolx` of 1e-3). Run `run_all.m`
to reproduce. (With Dynare a72275ca4, Fig_8_d differed, see issue 1.)

## 1. Options persist from one command to the next (preprocessor) — fixed

Fixed in preprocessor a6ca1cf8 (`copps-fixes`) and Dynare e4172d18c (`copps`): as for
`identification` or `method_of_moments`, each command writes its options into a local structure
(`options_copps_`, `options_plot_copps_`), recreated at each call, and the options that are not given
take their default values. `commitment_horizon` is rejected unless `policy = discretion`.
`plot_copps` accepts `nograph` (or `graph`), `nodisplay` and `graph_format`, which override the
global options; when nothing is plotted because of `options_.nograph`, a message says so. The New
Keynesian examples use `plot_copps(graph, ...)`. Fig_8_d now matches the MATLAB script.

The options of `copps_simulate` and `plot_copps` are written into `options_.copps`, which is not
reset between commands: an option given to one command applies to the following ones.

- `Fig_8.mod`: Fig_8_d (commitment, the default) follows three projections under discretion. It is
  computed under discretion with `commitment_horizon = 10`, the options of Fig_8_c: same loss as
  Fig_8_c (0.025361 instead of 0.025273), paths differing by 0.11.
- The same holds for `name`, `objective_periods`, `attention_dampening_alpha`... A projection
  gets the options of the previous one unless all of them are repeated.
- `plot_copps` without `name` plots the projection named in the previous `plot_copps`.
- `options_.nograph`, set by `stoch_simul(nograph)` in the model files, disables every `plot_copps`
  of the New Keynesian examples, silently (no figure for Fig_2 to Fig_8, Fig_C1 to Fig_C3).

Proposed fix: each command gets its own option structure, initialised with the defaults (as for
other Dynare commands with local options, e.g. a copy of `options_.copps` made in the generated
code). `plot_copps` should have its own `nograph` (or ignore the one set by `stoch_simul`), or at
least warn when nothing is plotted.

## 2. Instruments and constraints can only be added (preprocessor) — fixed

Fixed in preprocessor 89ecf802 (`copps-fixes`) and Dynare d6e75f2b0 (`copps`): as for the `shocks` or
`estimated_params` blocks, the blocks are cumulative, and `copps_instruments(overwrite)` or
`copps_constraints(overwrite)` replaces all the previous blocks (an empty block with `overwrite`
removes them). `Fig_11.mod` now computes the projections in the order of the script (a, b, c).

Original report:

Each `copps_instruments` and `copps_constraints` block appends to `M_.copps.instruments` and
`M_.copps.constraints`; an instrument cannot be declared twice. There is no way to remove an
instrument or a bound, so several projections with different instruments or bounds can be written
in one mod file only if each one adds to the previous one.

- `Fig_11.mod`: the projections are computed in the order a, c, b (the script's order a, b, c is
  not possible: b keeps the policy rate at its baseline, c does not).
- `Fig_13.mod`: 13a (policy rate only) must come before 13b (policy rate and QE).
- A second `lower_bound r` in a later block adds a second lower bound instead of replacing the
  first one.

By contrast, a new `optim_weights` block replaces the previous one (`Fig_10.mod`, Fig_10_c).

Proposed fix: a new block replaces the previous one (as `optim_weights`), or the blocks take an
option to reset (e.g. `copps_constraints(overwrite);`), or named sets of instruments and
constraints selected by an option of `copps_simulate`.

## 3. Bounds in level need the steady state of the instrument (spec) — cancelled

Not an issue. The steady state of the instrument is subtracted by `copps_simulate`: the user only
has to express the bound in terms of the instrument, through the measurement equations (in SWu20,
`obs_r_ann = 4*(r + robss)`, hence `lower_bound r 0.1/4-robss`; the statement below that this relies
on the steady state of `r` was wrong). Better, the variable on which the bound is naturally stated
can be chosen as instrument, when it is a static affine function of the policy rate: with
`obs_r_ann` as instrument, the ELB is `lower_bound obs_r_ann 0.1`, and the projection is the same as
with `r` (`Fig_10.mod`, `Fig_11.mod`, `Fig_13.mod` and `Fig_D2.mod` now do so, with explanations in
comments). This also avoids the model-local variable `conster` of SW07. To document in the manual.

Original report:

`lower_bound` and `upper_bound` are bounds on the level of the instrument, from which
`copps.simulate` subtracts the steady state. The user must therefore know the steady state of the
instrument in model units:

- SW07: `r` is in deviation from its steady state (0), the ELB of 0.1% (annual) is
  `lower_bound r (0.1-ss_r_ann)/4`.
- SWu20: `lower_bound r 0.1/4-robss` (as in COPPs_SWu20.mod) relies on the steady state of `r`
  being `demeaned_policy_stst`, which is not visible in the mod file.

The toolkit gave the ELB in annual terms with the steady state of the policy rate
(`rate_min`, `policy_rate_steady_state`). Proposal: also accept bounds in deviation from the steady
state (e.g. `lower_bound_deviation`), or document clearly that bounds are in level, in model units.

## 4. `plot_copps` cannot reproduce the figures of the paper (plot_copps, copps.plot) — partly fixed

Fixed in preprocessor ddf4caf4 (`copps-fixes`) and Dynare 06cdf6b9c (`copps`):
`plot_copps(name = (a, b), labels = ['...', '...'])` plots several projections against their common
baseline, with legend labels; all the examples use it, with the legends of the paper. Titles are
the long names of the variables (`long_name` in the declarations). Still open: fixed y-limits per
variable (automatic, or `copps.plot(projections, params)` in MATLAB), projections of different
models (Figure 9). The legend, placed by `'Location', 'Best'` in the last subplot, hid the lines
when there were many projections: fixed in Dynare ce5deedb6, it is in a free slot of the grid.

Original report:

- One projection per figure: the figures of the paper compare the baseline with several
  projections (e.g. commitment and discretion in Figure 2). `copps.plot` can do it
  (`params.plotting.Data`), but `plot_copps` has no syntax for it; the only way is to call
  `copps.plot(projections, params)` in a `verbatim` block.
- No y-limits nor titles per variable (`VarsToPlot` columns 2 and 3), no legend labels.
- Projections of different models (Figure 9: with and without a flat Phillips curve) are in two
  mod files (`Fig_9_a.mod`, `Fig_9_b.mod`) and cannot be compared in one figure.

Proposal: `plot_copps(name = (Fig_2_a, Fig_2_b))`-like syntax for several projections, with
labels; options or a block for the limits and titles of the variables.

## 5. `copps.plot` fails on a constant variable (copps.plot, bug) — fixed

Fixed in Dynare 845ee859e (branch `copps`): an empty range is widened by 1 on each side.

Without y-limits, `copps.plot` uses the range of the plotted lines; for a constant variable the
range is empty and `ylim` fails: "Limits must be a 2-element vector of increasing numeric values".

- `Fig_D2.mod`: `qeobs` is constant in the SW07 model (`plot_copps(name = Fig_D2) ... qeobs;`).

Fix: widen an empty range (e.g. ±1, or ±10% of the level), as MATLAB's automatic limits do.

## 6. Ranges of values in `copps_constraints` (preprocessor) — cancelled

`values 3:3:60;` is a syntax error: a vector of values must be put in a variable first
(`qe_max_dev = 3:3:60;` in `Fig_11.mod` and `Fig_13.mod`).

Not an issue: this is the standard behaviour of Dynare, as in the `shocks` block (`values (xx);`
with `xx` defined before, see the manual), and `copps_constraints` behaves the same.

## 7. Smaller points

- `commitment_horizon` is accepted with `policy = commitment` and ignored by `copps.simulate`; the
  preprocessor should reject it (with issue 1 fixed, the check is meaningful). Done with issue 1.
- The `nograph` and `nodisplay` options of `copps_simulate` have no effect (`copps_simulate` does
  not plot). Removed (preprocessor e54fffb5, Dynare e4172d18c).
- `optim_weights` cannot use the model-local variables (`#kappa` in NK3ZLB.mod): the weight of the
  output gap is written with the parameters (`Fig_4.mod` and the other NK3ZLB examples).
  Cancelled: not specific to COPPs, model-local variables are scoped to the `model` block in all
  of Dynare (the preprocessor rejects them in any expression outside the model).
- COPPs.md: `policy_horizon` must be at most `objective_periods` (the spec says greater).
- With the dates of the dataset, `plot_copps` uses them under MATLAB only (`datetime`). They were
  not used at all after `calib_smoother` (the dataset is local to `evaluate_smoother`): fixed in
  Dynare 06cdf6b9c, the dataset is rebuilt with `makedataset`. Under Octave too since Dynare
  6c64433e8: the horizontal axis is numeric, labelled with Dynare `dates` instead of `datetime`.
- The QE bounds of the toolkit (`qe_min = 0`, `qe_max = 100`) are no longer implicit: they are given
  in `copps_constraints` (`Fig_11.mod`, `Fig_13.mod`).
