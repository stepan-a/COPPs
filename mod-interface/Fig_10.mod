// Figure 10 (Fig_10_PaperVersion.m): Smets-Wouters model, flat Phillips curve, with the ELB:
// baseline (a), full attention (b), no weight on the output gap (c).
// With the interface of the preprocessor.

@#define SMOOTHER
@#define FlatPC
@#define DATADIR = "../Models/SW07/"
@#include "../Models/SW07/Smets_Wouters_2007_GB09.mod"

copps_instruments;
    r em;
end;

optim_weights;
    obs_pinf_4q 1;
    ygap 0.25;
    dr 4;
end;

// Effective lower bound of 0.1% (annual) on the policy rate (r is in deviation from its steady state).
copps_constraints;
    lower_bound r (0.1-ss_r_ann)/4;
end;

copps_simulate(name = Fig_10_a, planner_discount = beta_ss, past_periods = 219, // 2009 March
               attention_dampening_alpha = 0.7, periods = 78);

copps_simulate(name = Fig_10_b, planner_discount = beta_ss, past_periods = 219,
               attention_dampening_alpha = 1, periods = 78);

optim_weights;
    obs_pinf_4q 1;
    ygap 0;
    dr 4;
end;

copps_simulate(name = Fig_10_c, planner_discount = beta_ss, past_periods = 219,
               attention_dampening_alpha = 0.7, periods = 78);

// As in the figure of the paper: the projections against their common baseline.
plot_copps(name = (Fig_10_a, Fig_10_b, Fig_10_c), labels = ['SW07', 'SW07: no inattention', 'SW07: no weight on output gap'],
           past_periods = 20, periods = 36) obs_pinf_4q ygap obs_r_ann qeobs;
