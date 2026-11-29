% get response types from each dbs-seq subject then compile into a single table

clear
setpaths_dbs_seq()

% params
% subject_list_filename = [PATH_DATA filesep 'participants.tsv'];
subject_list_filename = [PATH_DBSSEQ_CODE, filesep, 'dbs_seq_subjects_master.tsv']; 


freq_bands_to_analyze = {'beta','hg'}; 
% freq_bands_to_analyze = {'beta'}; 
% freq_bands_to_analyze = {'hg'}; 

op.analyze_stop_trials = 0; % if true, analyze STOP trials only; if false, GO trials only... including stop trials may not be fully debugged

op.art_crit = 'G'; 
op.denoise_string = '_not_denoised'; %%% comment out??

op.keep_unwarped_timecourse = 0; % minimize file size

op.baseline_method = 'subtract_then_divide'; % options: 'divide_then_subtract','subtract'

op.do_crossnobis_analysis = 0; 

subnums = [...
    1005;...
    1007;...
    1008;...
    1024;...
    1025;...
    1037;...
    1044;...
    1045;... % problematic just for HG? 
    1046;...
    1047;...
    1048;...
    1049;... 
% % % %     1050;... % poor behavior and ecog localization - don't use
    1051;... % 
    1052;... % 
    1054;... % 
     ];

% subnums = 1024;




%% set up sub list
subnames = arrayfun(@(x)['DM',num2str(x)],subnums','UniformOutput',0);
subs = readtable(subject_list_filename,'FileType','text','delimiter','tab');
subs = subs(cellfun(@(x)ismember(x,subnames),subs.sub), :); 
nsubs = height(subs);

if op.analyze_stop_trials
    savedir = PATH_RESULTS_STOP; 
else
    savedir = PATH_RESULTS; 
end

nbands = length(freq_bands_to_analyze);
for iband = 1:nbands % run full analysis, compile subjects, save results for all signals of interest
    op.resp_signal = freq_bands_to_analyze{iband};
    compiled_responses_filepath = [savedir, filesep, 'resp_all_subjects_', op.resp_signal]; 

    % run response type analysis on each subject individually
    for isub = 1:nsubs    
        op.sub = subs.sub{isub}
        [resp, trials, op] = response_types_seq(op);
        subs.paths{isub} = op.paths; 
        subs.paths{isub}.resp =  [savedir, filesep, op.sub '_responses_' op.resp_signal, '.mat']; 
        save(subs.paths{isub}.resp, 'trials','resp','op'); clear resp trials; op = rmfield(op,{'sub','paths','trials_to_analyze'}); 
    end

    
    % combine responses from all subjects into one table
    fprintf(['Compiling response tables (good elcs only) in %s \n'], compiled_responses_filepath);
    resp_all = table; 
    for isub = 1:nsubs
        op.sub = subs.sub{isub};
        load(subs.paths{isub}.resp,'resp','trials','op')
        resp_all = [resp_all; resp(~resp.bad_elc,:)];
        subs.trials{isub} = trials; clear resp trials; op = rmfield(op,{'sub','paths','trials_to_analyze'}); 
    end

    resp = resp_all; clear resp_all; 
    save(compiled_responses_filepath,'resp','subs','op') % may need to use '-v7.3' if resp size is larger than 2gb
    fprintf(['Saved all-subject response table (good elcs only) in %s \n'], compiled_responses_filepath);

end

cd(savedir)


