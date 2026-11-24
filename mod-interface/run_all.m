% Runs the examples written with the interface of the preprocessor (copps_instruments,
% copps_constraints, optim_weights, copps_simulate and plot_copps), saves the projections of each
% mod file (oo_.copps) in results/<mod file>.mat and prints a summary of the projections.
%
% Dynare (with the copps package) must be in the MATLAB path. The mod files are run in console
% mode: the figures are saved in <mod file>/graphs, without being displayed.

run_all_mods = {'Run_COPPs', 'Fig_2', 'Fig_3', 'Fig_4', 'Fig_5', 'Fig_6A', 'Fig_6B', 'Fig_7', ...
                'Fig_8', 'Fig_9_a', 'Fig_9_b', 'Fig_10', 'Fig_11', 'Fig_13', 'Fig_C1', 'Fig_C2', ...
                'Fig_C3', 'Fig_D2'};
if exist('run_only', 'var')
    run_all_mods = run_only;
end
run_all_dir = fileparts(mfilename('fullpath'));
if isempty(run_all_dir)
    run_all_dir = pwd;
end
run_all_cwd = pwd;
cd(run_all_dir)
if ~exist('results', 'dir')
    mkdir('results');
end
run_all_summary = {};
for run_all_i = 1:numel(run_all_mods)
    run_all_mod = run_all_mods{run_all_i};
    clear -global % the results of the previous mod file (noclearall)
    try
        dynare(run_all_mod, 'console', 'noclearall');
    catch run_all_error
        run_all_summary(end+1,:) = {run_all_mod, '', ['FAILED: ' strrep(run_all_error.message, newline, ' ')]};
    end
    % The projections computed before a failure (e.g. of plot_copps) are kept.
    global oo_
    if isstruct(oo_) && isfield(oo_, 'copps')
        results = oo_.copps;
        save(fullfile(run_all_dir, 'results', [run_all_mod '.mat']), 'results');
        for run_all_name = transpose(fieldnames(results))
            r = results.(run_all_name{1});
            run_all_summary(end+1,:) = {run_all_mod, run_all_name{1}, sprintf('%10.6f %8d %10.2e', r.Lopt, r.exitflag, r.bounds_violation)};
        end
    end
    cd(run_all_dir)
end
cd(run_all_cwd)

fprintf('\n%-10s %-12s %10s %8s %10s\n', 'mod file', 'projection', 'Lopt', 'exitflag', 'violation');
for run_all_i = 1:rows(run_all_summary)
    fprintf('%-10s %-12s %s\n', run_all_summary{run_all_i,:});
end
