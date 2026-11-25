  _______   _______   _______   _______   
 |  ___  | |  ___  | |  ___  | |  ___  |  ______ 
 | |   |_| | |   | | | |   | | | |   | | |  ____|
 | |       | |   | | | |___| | | |___| | | |____ 
 | |    _  | |   | | |  _____| |  _____| |____  |
 | |___| | | |___| | | |       | |        ____| |
 |_______| |_______| |_|       |_|       |______|

A Toolkit for Computing Constrained Optimal Policy Projections
Version 1.1

de Groot, Mazelis, Motto, Ristiniemi
ECB Working Paper 2021 No. 2555
https://ideas.repec.org/p/ecb/ecbwps/20212555.html

Copyright (C) de Groot, Mazelis, Motto, Ristiniemi

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation,  version 3 of the License.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program.  If not, see <https://www.gnu.org/licenses/>.

--------------------------------------------------------------

For further information, visit https://github.com/COPPsToolkit/COPPs

--------------------------------------------------------------

Requirements:

This version requires a version of Dynare (https://www.dynare.org/download/) that
includes the copps package: the toolkit is part of Dynare, and the scripts call the
MATLAB functions copps.solve and copps.plot. A version compatible with Dynare 5.x
(with the toolkit in the Toolkit folder) is kept in the dynare-5.x branch.

Constrained optimal policy projections are computed in two steps:

  1. Run Dynare on the model, with the smoother (calib_smoother), e.g.

       dynare GaliNK3 -DSMOOTHER nograph noclearall

  2. Call copps.solve, which stores the results in oo_.copps.<name>, e.g.

       oo_ = copps.solve(M_, oo_, 'name', 'commitment', ...
                         'planner_discount_factor', 'beta', ...
                         'loss_function_variables', {'pinf';'og'}, ...
                         'policy_instruments_and_shocks', {'r','er'}, ...
                         'past_periods', 50);
       copps.plot(oo_.copps.commitment, oo_.copps.commitment.params);

The options of copps.solve are the parameters of the toolkit described in the manual
(params.<Field>), written in lower case with underscores:

  PastPeriods                 past_periods
  PolicyInstrumentsAndShocks  policy_instruments_and_shocks
  LossFunctionVariables       loss_function_variables
  PlannerDiscountFactor       planner_discount_factor
  LossFunctionWeights         loss_function_weights
  PolicyType                  policy_type
  T_loss, H_policy, T_full    t_loss, h_policy, t_full
  D_term                      d_term
  TYPE                        type
  alpha                       alpha
  N_planning                  n_planning
  beta1, beta2                beta1, beta2
  MaxIter, Update, Crit       max_iter, update, crit
  plotting                    plotting

PlotConstraints and Smoothing (not used) are removed. New options:

  bounds                      Bounds on any instrument, given by name, as a cell array with one row
                              per bound: {instrument, kind, value; ...}, where kind is 'lower' or
                              'upper' (bounds on the level of the instrument, in deviation from its
                              steady state, in model units), 'dev_min' or 'dev_max' (maximum decrease
                              or increase relative to the baseline). An instrument, or a kind of
                              bound, that is not listed is not bounded.
  noprint                     Do not print anything.

The bounds of the toolkit (Constraint, RateMin, PolicyRateStSt, RateDevMin, RateDevMax, QeMin,
QeMax, QeDevMin, QeDevMax) are removed: they are given with option bounds. With the policy rate r
(first instrument) and the QE instrument qe (second instrument), constraint='ON' and the options
on the left are replaced by the rows of option bounds on the right (the steady state of the policy
rate is annual, the bound is in model units, quarterly):

  rate_min, policy_rate_steady_state   {'r', 'lower', (rate_min-policy_rate_steady_state)/4}
  rate_dev_min, rate_dev_max           {'r', 'dev_min', rate_dev_min; 'r', 'dev_max', rate_dev_max}
  qe_min, qe_max                       {'qe', 'lower', qe_min; 'qe', 'upper', qe_max}
  qe_dev_min, qe_dev_max               {'qe', 'dev_min', qe_dev_min; 'qe', 'dev_max', qe_dev_max}

With constraint='ON', the toolkit bounded the QE instrument by its default values qe_min=0 and
qe_max=100: they must now be given explicitly (as in Figures 11 and 13).

Any number of policy instruments can be used. The plotting options also accept NoDisplay (do not
display the figures), FileName (save the figures) and GraphFormat (formats of the saved figures).

ModelDirectory, ModelFilename and DynareOptions are not needed anymore: Dynare is run
before calling copps.solve. The meaning and the default values of the options are
unchanged.

Differences with the results of the toolkit (the state reproducing the toolkit is tagged
copps-toolkit-results, in this repository and in Dynare):

  - Under discretion, each policymaker imposes the bounds on the instruments in the periods
    of its term (the last one also after the policy horizon), instead of all the following
    periods with the bounds already violated set to 0, which could lead to paths violating
    the bounds (e.g. the policy rate below the ELB in Figure 13b).
  - Under discretion, the bounds on the second instrument (QE) are built as those on the
    policy rate (the toolkit used the distances of the baseline to the bounds as levels).
  - Without a lower bound, the policy rate is not bounded below (with constraint='ON' and
    without rate_min, the toolkit imposed that the policy rate remains above its steady state).

  - The quadratic problems are solved with tight tolerances (1e-14, quadprog's defaults gave
    an accuracy of about 1e-5 only, amplified by the fixed point under discretion).
  - Under discretion, the default convergence criterion (crit) is 1e-6 instead of 1e-3. The
    fixed point converges slowly, and stopping at 1e-3 left errors much larger than the
    criterion: up to 1e-3 on the paths of the Galí model and 1e-2 in Figure 13a, and the QE
    instrument of Figure 13b violated its lower bound by 1.3e-4. Computing time is multiplied
    by 1.3 to 3 (Figure 13: from 2.5 to 7 minutes). Without bounds, the equilibrium under
    discretion is now computed directly (it is the solution of a linear system), without
    iterating, so crit is not used.

Among the projections of the paper, only Figure 13b changes significantly (the optimal loss
falls from 38% to 25% of the baseline loss). The other discretionary projections change by
1e-4 (Figures 2b, 4b, 6d, 8a to 8c; the loss of Figures 4b, 6d and 8a from 0.229553 to
0.229530), 1e-3 (Figures 6e and 6f) and 1e-2 (Figure 13a, the loss from 0.977763 to 0.977605),
Figures 3b and C1b by less than 2e-5; these changes come mostly from the convergence criterion.
The projections under commitment change by less than 2e-6 (relative differences of the paths).

Run_COPPs.m and Figure 11b now use the forecast horizon of 78 periods that they set (the
toolkit ignored it because of misspelt structure names, and used 100 periods); the first 78
periods of the projections are unchanged.

--------------------------------------------------------------

Content:


A. Files

1: 	License agreement, see LICENSE.txt

2: 	A manual that describes how to produce COPPs with new models and additional options, see COPPs_Manual_v1p1.pdf. 

3:	Run_COPPs.m can be copied to be used as a template. It provides a simple example that runs optimal policy projections for the Smets and Wouters model without constraints. 

4: 	Replication files for all figures in the working paper. 
	Open the script Fig_XY_PaperVersion.m related to chart XY and execute. The Matlab paths to the optimization toolbox and Dynare need to be set manually. 

5: 	Replication file for Table D.1 in the working paper on computational times. 
	Open the script Tab_1.m and execute.

6: 	Change log, see CHANGELOG.txt


B. Folders

1:	Models contains several folders with dynare mod-files and related datafiles, which are drawn on in the computation of COPPs. 

2:	MiscReplication provides the mod-files that compute optimal policy via the Lagrangian approach.

3:	mod-interface contains the replication files written with the interface of the Dynare preprocessor
	(copps_instruments, copps_constraints, optim_weights, copps_simulate and plot_copps), one mod-file
	per figure, including the model files of the Models folder. run_all.m runs them; ISSUES.md lists
	the problems found with this interface.

The individual projections, formerly in the IndividualProjections folder, are now computed directly in the replication scripts (each one is named after the former script, e.g. oo_.copps.Fig_2_a). 

