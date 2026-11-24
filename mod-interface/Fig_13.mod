// Figure 13 (Fig_13_PaperVersion.m): Sims-Wu model with the ELB, discretion: policy rate only (a),
// policy rate and QE (b).
// With the interface of the preprocessor.

@#define SMOOTHER
@#define LOAD_ESTIMATED_PARAMS
@#define DATADIR = "../Models/SimsWu/"
@#include "../Models/SimsWu/SWu20.mod"

// Policy instrument: the observed policy rate in annual terms, obs_r_ann, with the monetary policy
// shock er. The policy rate of the model, r = 100*rtr, is in quarterly terms, and the measurement
// equations give obs_r_ann = 4*robs = 4*(r + robss). Since obs_r_ann is a static affine function of
// r, choosing it as instrument gives the same projection as choosing r, but the bounds are then given
// in the units of obs_r_ann (annual, in level): the effective lower bound of 0.1% is simply
// lower_bound obs_r_ann 0.1 (with r as instrument, it would be 0.1/4-robss). The steady state of the
// instrument is subtracted by copps_simulate.
copps_instruments;
    obs_r_ann er;
end;

optim_weights;
    obs_pinf_4q 1;
    ygap 0.25;
    dr 4;
end;

// Effective lower bound of 0.1% on the policy rate (annual terms).
copps_constraints;
    lower_bound obs_r_ann 0.1;
end;

copps_simulate(name = Fig_13_a, planner_discount = beta_ss, past_periods = 219, // 2009 March
               attention_dampening_alpha = 0.7, periods = 78, policy = discretion);

// QE: second instrument, in [0, 100] (the bounds that the toolkit imposed on its QE instrument),
// with a maximum increase relative to the baseline of 3 percentage points per quarter.
copps_instruments;
    qeobs eb;
end;

qe_max_dev = 3:3:60;

copps_constraints;
    lower_bound qeobs 0;
    upper_bound qeobs 100;
    max_deviation_above_baseline qeobs;
    periods 1:20;
    values qe_max_dev;
end;

optim_weights;
    obs_pinf_4q 1;
    ygap 0.25;
    dr 4;
    bcb 0.57;
    dbcb 4.58;
end;

copps_simulate(name = Fig_13_b, planner_discount = beta_ss, past_periods = 219,
               attention_dampening_alpha = 0.7, periods = 78, policy = discretion);

// As in the figure of the paper: the projections against their common baseline.
plot_copps(name = (Fig_13_a, Fig_13_b), labels = ['SWu20: rates only', 'SWu20: rates+qe'],
           past_periods = 20, periods = 36) obs_pinf_4q ygap obs_r_ann qeobs;
