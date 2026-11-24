// Figure D.2 (Fig_D2_PaperVersion.m): Smets-Wouters model, flat Phillips curve, steeper forward
// curve, with the ELB.
// With the interface of the preprocessor.

@#define SMOOTHER
@#define FlatPC
@#define SteepFwd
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

copps_simulate(name = Fig_D2, planner_discount = beta_ss, past_periods = 219, // 2009 March
               attention_dampening_alpha = 0.7, periods = 78);

// As in the figure of the paper: the projections against their common baseline.
plot_copps(name = Fig_D2, labels = ['Optimal policy projection'],
           past_periods = 20, periods = 36) obs_pinf_4q ygap obs_r_ann qeobs;
