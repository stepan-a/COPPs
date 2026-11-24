// Figure 5 (Fig_5_PaperVersion.m): commitment with policy horizons of 1, 2 and 8 quarters, with the interface of the preprocessor.

@#define SMOOTHER
@#define DATADIR = "../Models/GaliNK3/"
@#include "../Models/GaliNK3/GaliNK3.mod"

copps_instruments;
    r er;
end;

optim_weights;
    pinf 1;
    og 0.1275/6;
end;

copps_simulate(name = Fig_5_a, planner_discount = beta, past_periods = 50,
               attention_dampening_alpha = 1, objective_periods = 60, policy_horizon = 1);

copps_simulate(name = Fig_5_b, planner_discount = beta, past_periods = 50,
               attention_dampening_alpha = 1, objective_periods = 60, policy_horizon = 2);

copps_simulate(name = Fig_5_c, planner_discount = beta, past_periods = 50,
               attention_dampening_alpha = 1, objective_periods = 60, policy_horizon = 8);

// As in the figure of the paper: the projections against their common baseline.
plot_copps(graph, name = (Fig_5_a, Fig_5_b, Fig_5_c), labels = ['H=1', 'H=2', 'H=8'],
           past_periods = 4, periods = 13) pinf_ann og r_ann;
