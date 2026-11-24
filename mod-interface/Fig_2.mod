// Figure 2 (Fig_2_PaperVersion.m) with the interface of the preprocessor: optimal commitment and
// discretion in the basic New Keynesian model (Galí, 2015, chapter 3).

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

copps_simulate(name = Fig_2_a, planner_discount = beta, past_periods = 50,
               attention_dampening_alpha = 1, objective_periods = 60, policy_horizon = 60);

copps_simulate(name = Fig_2_b, planner_discount = beta, past_periods = 50,
               attention_dampening_alpha = 1, objective_periods = 60, policy_horizon = 60,
               policy = discretion);

// As in the figure of the paper: the projections against their common baseline.
plot_copps(graph, name = (Fig_2_a, Fig_2_b), labels = ['Commitment', 'Discretion'],
           past_periods = 4, periods = 41) pinf_ann og r_ann;
