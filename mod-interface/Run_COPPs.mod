// Run_COPPs.m: optimal commitment in the Smets-Wouters model, without constraints.
// With the interface of the preprocessor.

@#define SMOOTHER
@#define DATADIR = "../Models/SW07/"
@#include "../Models/SW07/Smets_Wouters_2007_GB09.mod"

copps_instruments;
    r em;
end;

// The script does not give weights (default: 1).
optim_weights;
    obs_pinf_4q 1;
    ygap 1;
    dr 1;
end;

copps_simulate(name = projection, planner_discount = beta_ss, past_periods = 219, // 2009 March
               attention_dampening_alpha = 0.7, periods = 78);

plot_copps(name = projection);
