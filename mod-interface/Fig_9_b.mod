// Figure 9b (Fig_9_PaperVersion.m): optimal commitment in the Smets-Wouters model, flat Phillips curve.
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

copps_simulate(name = Fig_9_b, planner_discount = beta_ss, past_periods = 219, // 2009 March
               attention_dampening_alpha = 0.7, periods = 78);

// As in the figure of the paper: the projections against their common baseline.
plot_copps(name = Fig_9_b, labels = ['SW07: flat PC'],
           past_periods = 20, periods = 36) obs_pinf_4q ygap obs_r_ann qeobs;
