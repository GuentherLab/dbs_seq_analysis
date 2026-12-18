%%%% set paths for AM dbs-seq analysis depending on computer

compname = getenv('COMPUTERNAME'); 

%%%%% paths differentiated by matlab running locally vs. on server
  if strcmp(compname, 'NSSBML01') % if working on TURBO (BML server computer)
     PATH_BML = 'C:\Program Files\Brain-Modulation-Lab\bml'; 
     PATH_IEEG_FT_FUNCS_AM = 'Y:\Documents\Code\ieeg_ft_funcs_am'; % ieeg processing code shared across AM projects
     PATH_DBSSEQ_CODE = 'Y:\Documents\Code\dbs_seq_analysis'; 
     PATH_LEADDBS = 'C:\Program Files\LeadDBS_Classic'; % classic, not updated version, is used for preprocessing
     PATH_SPM = 'C:\Program Files\SPM\spm12'; 
     PATH_ECOG_LOCALIZATION = 'C:\Program Files\Brain-Modulation-Lab\ECoG_localization'; % scripts for registering ecog to DBS... probably Turbo only

%      PATH_FIELDTRIP_CODE = 'Y:\Users\lbullock\MATLAB_external_libs_Turbo20230907\fieldtrip'; 

 elseif any(strcmp(compname, {'MSI','677-GUE-WL-0010','AMSMEIER'})) % if working with files local on AM computers 
     PATH_CODE = 'C:\docs\code'; % AM laptop top directory for all code repos 
     PATH_BML = [PATH_CODE filesep 'bml']; 
     PATH_IEEG_FT_FUNCS_AM = [PATH_CODE filesep 'ieeg_ft_funcs_am']; % ieeg processing code shared across AM projects
     PATH_DBSSEQ_CODE = [PATH_CODE filesep 'dbs_seq_analysis'];; 
     PATH_LEADDBS = [PATH_CODE filesep ]; % ? have a copy on local computer ? 
     PATH_SPM = [PATH_CODE, filesep, 'spm12']; 
     PATH_ECOG_LOCALIZATION = ''; % scripts for registering ecog to DBS... probably Turbo only
  else 
     error('computer name not recognized; please add computer to setpaths_dbs_seq.m')
 end

 %%%% paths differentiated by whether or not Y drive on Turbo is available
 % sometimes running [ isdir('Y:\DBS') ] over a VPN will make matlab lag endlessly
 % ........ may help to restart local machine and reconnect to VPN
 vardefault('op',struct);
 field_default('op','task','smsl')
 if strcmp(compname, 'NSSBML01') || isdir('Y:\DBS')  % if working on TURBO (BML server computer) or accessing via mapped Y drive
      if isfield(op,'sub')
         if op.sub(1:2) =="EM" % emu
             op.cohort = 'emu';
             paths.data = 'Y:\EMU';
             PATH_SUB_MASTER_TABLE = [PATH_DBSSEQ_CODE filesep 'dbs_seq_subjects_master.tsv']; 
         elseif op.sub(1:2) =="DM" % intraop DBS
             op.cohort = 'dbs'; 
             paths.data='Y:\DBS';
         end
         PATH_DER = [paths.data filesep 'derivatives'];
         PATH_SRC = [paths.data filesep 'sourcedata'];
      end

     PATH_RESULTS = 'Y:\DBS\groupanalyses\task-smsl'; % put both dbs intraop and emu results here for convenience
     PATH_AVERAGE_MNI = 'Z:/DBS/DBS_subject_lists/MNI_ICBM_2009b_NLIN_ASYM/cortex/CortexLowRes_15000V.mat';
     PATH_SUBCORT_ATLAS_VIM = 'C:\Program Files\LeadDBS_Classic\leaddbs\templates\space\MNI_ICBM_2009b_NLIN_ASYM\atlases\DISTAL (Ewert 2017)/atlas_index.mat';
     PATH_STN_ATLAS = 'Z:\Resources\STN-Atlas\atlas_index.mat';
 elseif any(strcmp(compname, {'MSI','677-GUE-WL-0010','AMSMEIER'})) % if working with local data - not stored on server
     paths.data = 'D:\DBS_MGH'; %%% may not have a copy on all machines.... use the SSD for faster load times
     PATH_RESULTS = [paths.data filesep 'groupanalyses\task-smsl\gotrials'];
     PATH_AVERAGE_MNI = [PATH_RESULTS filesep 'atlases' filesep 'CortexLowRes_15000V_MNI_ICBM_2009b_NLIN_ASYM.mat']; 
     PATH_SUBCORT_ATLAS_VIM = [PATH_RESULTS filesep 'atlases' filesep 'atlas_index_DISTAL_Ewert2017.mat']; % too large to keep in github; put atlases in Results
     PATH_STN_ATLAS = [PATH_RESULTS filesep 'atlases' filesep 'atlas_index_subcort_Ewert_v2.1.7.mat']; 
     
 else 
     error('computer name not recognized; please add computer to setpaths_dbs_seq.m')
 end



 % common paths

 PATH_RESULTS_STOP = strrep(PATH_RESULTS, 'gotrials','stoptrials'); 
 PATH_RESULTS_FIGS = [PATH_RESULTS filesep 'figs']; 
 PATH_STIM_INFO_TABLE = [PATH_DBSSEQ_CODE, filesep, 'stim', filesep, 'stim_info_master_dbs_seq.xlsx']; 
 PATH_FIELDTRIP_CODE = [PATH_IEEG_FT_FUNCS_AM, filesep, 'preprocessing', filesep, 'fieldtrip-master-rd'];  % modified version for optimized filter functions for preprocessing      
 

paths_to_add = {
                PATH_RESULTS;... % outputs of post-derivatives analyses by AM
                PATH_DBSSEQ_CODE;... % code by AM for triplet analysis
                    [PATH_DBSSEQ_CODE filesep 'preprocessing'];...
                        [PATH_DBSSEQ_CODE filesep 'preprocessing' filesep 'fieldtrip-master-rd']; % use fieldtrip functions modified by RD
                    [PATH_DBSSEQ_CODE filesep 'plotting'];  ...
                    [PATH_DBSSEQ_CODE filesep 'mPraat-master'];  ...
                    [PATH_DBSSEQ_CODE filesep 'behavior_scoring'];.... 
                PATH_IEEG_FT_FUNCS_AM;.... 
%                 PATH_FIELDTRIP_CODE;...
%                 PATH_SPM;... 
%                 PATH_LEADDBS;...
%                 PATH_ECOG_LOCALIZATION;... 
    };


addpath(paths_to_add{:});
if exist('ieeg_am_defaults.m','file'); ieeg_am_defaults(); end

%%%% make sure that we don't have any unintended fieldtrip folders in our path
if length(which('-all', 'ft_preprocessing')) > 1 % if there's an extra copy of fieldtrip on path, get rid of them all
    while ~isempty(which('-all', 'ft_preprocessing'))
        rmpath(genpath(fileparts(which('ft_defaults'))))
    end

    addpath(PATH_FIELDTRIP_CODE); % re-add correct path
end

% if ft_defaults hasn't been run in this session or needs to be rurn, run it
if ~contains(path,[PATH_FIELDTRIP_CODE, filesep, 'connectivity'])
    ft_defaults()
end

addpath(fileparts(which('anova1'))); % make sure Matlab stats toolbox is on top, so that it's not superseded by fieldtrip/external/stats

set(0, 'DefaultTextInterpreter', 'none')
set(0, 'DefaultLegendInterpreter', 'none')
set(0, 'DefaultAxesTickLabelInterpreter', 'none')

format long

field_default('op','art_crit','G'); % E = high gamma, F = beta

%%%%% probably need to change or delete this for artifact G
% PATH_ARTIFACT = [PATH_DBSSEQ_CODE filesep 'P08_artifact_criteria_', op.art_crit]; % keep in repo to sync across devices

if isfield(op,'sub')
        PATH_DER_SUB = [PATH_DER filesep 'sub-' op.sub];  
        PATH_PREPROC = [PATH_DER_SUB filesep 'preproc'];
        PATH_ANNOT = [PATH_DER_SUB filesep 'annot'];
        PATH_FIELDTRIP = [PATH_DER_SUB filesep 'fieldtrip']; % fieldtrip data, not fieldtrip code
        PATH_SRC_SUB = [PATH_SRC filesep 'sub-' op.sub];  
        PATH_AEC = [PATH_DER_SUB filesep 'aec']; 
        PATH_SCORING = [PATH_DER_SUB filesep 'analysis' filesep 'task-', op.task, '_scoring'];
        PATH_ANALYSIS = [PATH_DER_SUB filesep 'analysis'];
        PATH_TRIAL_AUDIO = [PATH_ANALYSIS filesep 'task-', op.task, '_trial-audio'];

        if isfield(op,'ses')
            PATH_SRC_SESS = [PATH_SRC_SUB filesep 'ses-' op.ses]; 
            PATH_AUDIO = [PATH_SRC_SESS filesep 'audio']; 
            PATH_TASK = [PATH_SRC_SESS filesep 'task']; 

            switch op.cohort
                case 'dbs'
                                
                    FT_FILE_PREFIX = [PATH_FIELDTRIP, filesep, 'sub-', op.sub, '_ses-' op.ses '_task-' op.task, '_ft-']; % string (including filepath) at beginning of all fieldtrip filenames for this subj
                    PATH_TRIAL_AUDIO_INTRAOP_GO = [PATH_TRIAL_AUDIO filesep 'ses-', op.ses, '_go-trials'];
                    PATH_TRIAL_AUDIO_INTRAOP_STOP = [PATH_TRIAL_AUDIO filesep 'ses-', op.ses, '_stop-trials']; 
                    PATH_ARTIFACT_MANUAL = [PATH_ANNOT, filesep, 'sub-' op.sub '_ses-' op.ses, '_task-',op.task, '_artifact-manual.tsv']; 
                    session= readtable([PATH_ANNOT filesep 'sub-' op.sub '_sessions.tsv'],'FileType','text','delimiter','tab'); % no longer used? 
                case 'emu'
                    if isfield(op,'run')
                        op.runstr = num2str(op.run, '%02d'); 
                        FT_FILE_PREFIX = [PATH_FIELDTRIP, filesep, 'sub-', op.sub, '_ses-' op.ses '_task-' op.task, '_run', op.runstr, '_ft-']; % string (including filepath) at beginning of all fieldtrip filenames for this subj
                        PATH_TRIAL_AUDIO_INTRAOP_GO = [PATH_TRIAL_AUDIO filesep 'ses-', op.ses, '_go-trials'];
                        PATH_TRIAL_AUDIO_INTRAOP_STOP = [PATH_TRIAL_AUDIO filesep 'ses-', op.ses, '_stop-trials']; 
                        PATH_ARTIFACT_MANUAL = [PATH_ANNOT, filesep, 'sub-' op.sub '_ses-' op.ses, '_task-',op.task, '_run', op.runstr, '_artifact-manual.tsv']; 
                    end

            end

            FT_RAW_FILENAME = [FT_FILE_PREFIX 'raw.mat']; 
            
            
            %%% these paths may need to be edited or remove for criteria G
            % filepath and filename for saving artifact info into subject-specific annot folder
            ARTIFACT_FILENAME_SUB = [PATH_ANNOT filesep 'sub-' op.sub '_ses-' op.ses '_task-' op.task '_artifact-criteria-' op.art_crit, op.denoise_string, '.tsv'];

                % % % % %         load key tables        %%%%%%

            % merge electrode info into one table
            channels = readtable([PATH_ANNOT filesep 'sub-' op.sub '_ses-' op.ses '_channels.tsv'],'FileType','text','delimiter','tab'); %%%% for connector info
                channels.name = strrep(channels.name,'_Ll','_Lm'); % change name to match naming convention in electrodes table
            
            electrodes_table_filename = [PATH_ANNOT filesep 'sub-' op.sub '_electrodes.tsv'];
    
            if exist(electrodes_table_filename, 'file')
                electrodes = readtable(electrodes_table_filename,'FileType','text','delimiter','tab');
                [~, ch_ind] = intersect(channels.name, electrodes.name,'stable');
                electrodes = join(electrodes,channels(ch_ind,{'name','connector'}) ,'keys','name'); %%% add connector info
            else 
                electrodes = channels; 
            end
    
            %% define trial epochs for rereferencing .............. no longer using now that we have get_epoched_responses.m????
%             % for dbs-seq/smsl, we will use experimenter keypress for trial start/end times
%             %%%%% this means no trial overlap, but generally a large time buffer before cue onset and after speech offset
%             epoch = readtable([PATH_ANNOT filesep 'sub-' op.sub '_ses-' op.ses '_task-' op.task '_annot-trials.tsv'],'FileType','text','delimiter','tab');
%                 if ismember('onset', epoch.Properties.VariableNames) % Rename 'onset' to 'starts' if it exists in epoch
%                     epoch = renamevars(epoch, 'onset', 'starts');
%                 end
%                 if ~ismember('ends', epoch.Properties.VariableNames)
%                     epoch.ends = epoch.starts + epoch.duration;
%                 end
%     
%             % subject DM1047 (and maybe others) had NaN-duration trials in ../annot/...._annot-trials.tsv
%             %%% ... we can reconstruct where to cut boundaries for this trial from 
%             %%% ... do this rather than using next keyboard press, which sometimes occurs much later than a reasonable offset time
%             default_trial_duration = 8; % if end time is missing, make the trial last this long
%     
%             % loop for correcting trials w/ nan duration
%             for itrial = 2:height(epoch)
%                 if isnan(epoch.starts(itrial))
%                     epoch.starts(itrial) = epoch.keypress_time(itrial-1); 
%                 end
%                 if isnan(epoch.ends(itrial))
%                     epoch.ends(itrial) = epoch.starts(itrial) + default_trial_duration;
%                 end
%             end
%             epoch.duration = epoch.ends - epoch.starts; 
%             clear default_trial_duration
%%



        end




end


 clearvars compname paths_to_add PATH_CODE PATH_BML