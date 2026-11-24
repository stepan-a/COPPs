// Figure C.1 (Fig_C1_PaperVersion.m): commitment and discretion, i.i.d. cost-push shock, with the interface of the preprocessor.

@#define SMOOTHER
@#define DATADIR = "../Models/GaliNK3/"
@#include "../Models/GaliNK3/GaliNK3_costpush_iid.mod"

copps_instruments;
    r er;
end;

optim_weights;
    pinf 1;
    og 0.1275/6;
end;

copps_simulate(name = Fig_C1_a, planner_discount = beta, past_periods = 50,
               attention_dampening_alpha = 1, objective_periods = 60, policy_horizon = 60);

copps_simulate(name = Fig_C1_b, planner_discount = beta, past_periods = 50,
               attention_dampening_alpha = 1, objective_periods = 60, policy_horizon = 60,
               policy = discretion);

// As in the figure of the paper: the projections against their common baseline.
plot_copps(graph, name = (Fig_C1_a, Fig_C1_b), labels = ['Commitment', 'Discretion'],
           past_periods = 4, periods = 9) pinf_ann og r_ann;
