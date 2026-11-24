// Figure 6B (Fig_6B_PaperVersion.m): discretion with the ZLB, attention 1, 0.6 and 0.
// With the interface of the preprocessor.

@#define SMOOTHER
@#define DATADIR = "../Models/GaliNK3_ZLB/"
@#include "../Models/GaliNK3_ZLB/NK3ZLB.mod"

copps_instruments;
    r er;
end;

// Weight of the output gap: kappa/epsilon (model-local variables of NK3ZLB.mod).
optim_weights;
    pinf 1;
    og (1-theta)*(1-betta*theta)/theta*(1-alppha)/(1-alppha+alppha*epsilon)*(siggma+(varphi+alppha)/(1-alppha))/epsilon;
end;

// Zero lower bound on the policy rate (in deviation from its steady state, which is 0).
copps_constraints;
    lower_bound r 0;
end;

copps_simulate(name = Fig_6_d, planner_discount = betta, past_periods = 50,
               attention_dampening_alpha = 1, objective_periods = 60, policy_horizon = 60,
               policy = discretion);

copps_simulate(name = Fig_6_e, planner_discount = betta, past_periods = 50,
               attention_dampening_alpha = 0.6, objective_periods = 60, policy_horizon = 60,
               policy = discretion);

copps_simulate(name = Fig_6_f, planner_discount = betta, past_periods = 50,
               attention_dampening_alpha = 0, objective_periods = 60, policy_horizon = 60,
               policy = discretion);

plot_copps(graph, name = Fig_6_d);
plot_copps(graph, name = Fig_6_e);
plot_copps(graph, name = Fig_6_f);
