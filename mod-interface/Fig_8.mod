// Figure 8 (Fig_8_PaperVersion.m): discretion with the ZLB and terms of office of 1, 6 and 10
// quarters, and commitment.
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

copps_simulate(name = Fig_8_a, planner_discount = betta, past_periods = 50,
               attention_dampening_alpha = 1, objective_periods = 60, policy_horizon = 60,
               policy = discretion, commitment_horizon = 1);

copps_simulate(name = Fig_8_b, planner_discount = betta, past_periods = 50,
               attention_dampening_alpha = 1, objective_periods = 60, policy_horizon = 60,
               policy = discretion, commitment_horizon = 6);

copps_simulate(name = Fig_8_c, planner_discount = betta, past_periods = 50,
               attention_dampening_alpha = 1, objective_periods = 60, policy_horizon = 60,
               policy = discretion, commitment_horizon = 10);

// Commitment (the script does not give policy_type, whose default is commitment).
copps_simulate(name = Fig_8_d, planner_discount = betta, past_periods = 50,
               attention_dampening_alpha = 1, objective_periods = 60, policy_horizon = 60);

// As in the figure of the paper: the projections against their common baseline.
plot_copps(graph, name = (Fig_8_a, Fig_8_b, Fig_8_c, Fig_8_d), labels = ['Discretion (D = 1)', 'D = 6', 'D = 10', 'Commitment'],
           past_periods = 4, periods = 17) pi_ann og r_ann;
