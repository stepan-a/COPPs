// Figure C.2 (Fig_C2_PaperVersion.m): optimal commitment in the New Keynesian model with sticky wages
// (Galí, 2015, chapter 6).
// With the interface of the preprocessor.

@#define SMOOTHER
@#define DATADIR = "../Models/GaliNKStickW/"
@#include "../Models/GaliNKStickW/GaliNKStickW.mod"

copps_instruments;
    r er;
end;

// Weights of the welfare-based loss function (with lambda_p = 0.0215 and lambda_w = 0.0037).
optim_weights;
    pi_p epsilon_p/0.0215;
    pi_w epsilon_w*(1-alppha)/0.0037;
    y_gap siggma+(varphi+alppha)/(1-alppha);
end;

copps_simulate(name = Fig_C2_a, planner_discount = betta, past_periods = 50,
               attention_dampening_alpha = 1, objective_periods = 60, policy_horizon = 60);

// As in the figure of the paper: the projections against their common baseline.
plot_copps(graph, name = Fig_C2_a, labels = ['Optimal policy projection'],
           past_periods = 4, periods = 28) pi_p_ann y_gap r;
