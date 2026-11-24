// Figure 10 (Fig_10_PaperVersion.m): Smets-Wouters model, flat Phillips curve, with the ELB:
// baseline (a), full attention (b), no weight on the output gap (c).
// With the interface of the preprocessor.

@#define SMOOTHER
@#define FlatPC
@#define DATADIR = "../Models/SW07/"
@#include "../Models/SW07/Smets_Wouters_2007_GB09.mod"

// Policy instrument: the observed policy rate in annual terms, obs_r_ann, with the monetary policy
// shock em. The policy rate of the model, r, is in quarterly terms and in deviation from its steady
// state, and obs_r_ann = 4*(r + conster) (measurement equation). Since obs_r_ann is a static affine
// function of r, choosing it as instrument gives the same projection as choosing r, but the bounds
// are then given in the units of obs_r_ann (annual, in level): the effective lower bound of 0.1% is
// simply lower_bound obs_r_ann 0.1 (with r as instrument, it would be (0.1-ss_r_ann)/4, where
// ss_r_ann = 4*conster is the steady state of obs_r_ann). The steady state of the instrument is
// subtracted by copps_simulate.
copps_instruments;
    obs_r_ann em;
end;

optim_weights;
    obs_pinf_4q 1;
    ygap 0.25;
    dr 4;
end;

// Effective lower bound of 0.1% on the policy rate (annual terms).
copps_constraints;
    lower_bound obs_r_ann 0.1;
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
