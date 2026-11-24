// Figure 13 (Fig_13_PaperVersion.m): Sims-Wu model with the ELB, discretion: policy rate only (a),
// policy rate and QE (b).
// With the interface of the preprocessor.

@#define SMOOTHER
@#define LOAD_ESTIMATED_PARAMS
@#define DATADIR = "../Models/SimsWu/"
@#include "../Models/SimsWu/SWu20.mod"

copps_instruments;
    r er;
end;

optim_weights;
    obs_pinf_4q 1;
    ygap 0.25;
    dr 4;
end;

// Effective lower bound of 0.1% (annual) on the policy rate, in level.
copps_constraints;
    lower_bound r 0.1/4-robss;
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
