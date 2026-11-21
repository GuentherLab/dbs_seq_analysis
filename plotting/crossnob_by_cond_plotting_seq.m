%%%%% in dbbseq, plot crossnobis analysis comparing how tuned electrodes are to stim information across the learning conditions

% clear; setpaths_dbs_seq(); load([PATH_RESULTS, filesep, 'resp_all_subjects_beta.mat'])
% clear; setpaths_dbs_seq(); load([PATH_RESULTS, filesep, 'resp_all_subjects_hg.mat'])
% close all



op.analyze_responsive_elcs_only = 1;
op.analyze_tuned_elcs_only = 0;

% op.tuning_param = 'p_stim';
% op.tuning_param = 'p_prep';
% op.tuning_param = 'p_prod';

% op.tuning_param = 'p_stim_learn';
% op.tuning_param = 'p_prep_learn';
% op.tuning_param = 'p_prod_learn';

% op.tuning_param = 'p_stim_nn_v_nat';
% op.tuning_param = 'p_prep_nn_v_nat'; 
% op.tuning_param = 'p_prod_nn_v_nat';

% op.tuning_param = 'p_stim_novel_vs_trained';
% op.tuning_param = 'p_prep_novel_vs_trained';
% op.tuning_param = 'p_prod_novel_vs_trained';

% op.tuning_param = 'p_stim_novel_vs_nat';
% op.tuning_param = 'p_prep_novel_vs_nat';
% op.tuning_param = 'p_prod_novel_vs_nat';

% op.tuning_param = 'p_stim_syl';
% op.tuning_param = 'p_prep_syl';
% op.tuning_param = 'p_prod_syl';

% op.tuning_param = 'p_stim_rime';
% op.tuning_param = 'p_prep_rime';
% op.tuning_param = 'p_prod_rime';

% op.tuning_param = {'p_stim_cons',1};
% op.tuning_param = {'p_prep_cons',1};
% op.tuning_param = {'p_prod_cons',1};

% op.tuning_param = {'p_stim_cons',2};
% op.tuning_param = {'p_prep_cons',2};
% op.tuning_param = {'p_prod_cons',2};

% op.tuning_param = {'p_stim_cons',3};
% op.tuning_param = {'p_prep_cons',3};
% op.tuning_param = {'p_prod_cons',3};

% op.tuning_param = 'p_stim_vow';
% op.tuning_param = 'p_prep_vow';
% op.tuning_param = 'p_prod_vow';

% op.tuning_param = 'p_min_stim_prep_prod'; 
op.tuning_param = 'p_min_learn';  



% op.var_to_plot = 'mean_dist'; % mean_dist, snr
op.var_to_plot = 'snr'; % mean_dist, snr


op.sort_cond_vals = {'nat', 'nn_train', 'nn_nov'};
op.epochs_to_analyze = {'vis_audio_stim', 'prep', 'speech'};

op_out = crossnob_by_cond_plotting(resp,subs, op);