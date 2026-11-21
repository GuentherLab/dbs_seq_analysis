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
 if strcmp(compname, 'NSSBML01') || isdir('Y:\DBS')  % if working on TURBO (BML server computer) or accessing via mapped Y drive
      PATH_DATA='Y:\DBS';
     
     PATH_RESULTS = [PATH_DATA filesep 'groupanalyses\task-smsl\gotrials'];
     PATH_AVERAGE_MNI = 'Z:/DBS/DBS_subject_lists/MNI_ICBM_2009b_NLIN_ASYM/cortex/CortexLowRes_15000V.mat';
     PATH_SUBCORT_ATLAS_VIM = 'C:\Program Files\LeadDBS_Classic\leaddbs\templates\space\MNI_ICBM_2009b_NLIN_ASYM\atlases\DISTAL (Ewert 2017)/atlas_index.mat';
     PATH_STN_ATLAS = 'Z:\Resources\STN-Atlas\atlas_index.mat';
 elseif any(strcmp(compname, {'MSI','677-GUE-WL-0010','AMSMEIER'})) % if working with local data - not stored on server
     PATH_DATA = 'D:\DBS_MGH'; %%% may not have a copy on all machines.... use the SSD for faster load times
     PATH_RESULTS = [PATH_DATA filesep 'groupanalyses\task-smsl\gotrials'];
     PATH_AVERAGE_MNI = [PATH_RESULTS filesep 'atlases' filesep 'CortexLowRes_15000V_MNI_ICBM_2009b_NLIN_ASYM.mat']; 
     PATH_SUBCORT_ATLAS_VIM = [PATH_RESULTS filesep 'atlases' filesep 'atlas_index_DISTAL_Ewert2017.mat']; % too large to keep in github; put atlases in Results
     PATH_STN_ATLAS = [PATH_RESULTS filesep 'atlases' filesep 'atlas_index_subcort_Ewert_v2.1.7.mat']; 
     
 else 
     error('computer name not recognized; please add computer to setpaths_dbs_seq.m')
 end



 % common paths
  PATH_DER = [PATH_DATA filesep 'derivatives'];
 PATH_SRC = [PATH_DATA filesep 'sourcedata'];
 PATH_RESULTS_STOP = strrep(PATH_RESULTS, 'gotrials','stoptrials'); 
 PATH_RESULTS_FIGS = [PATH_RESULTS filesep 'figs']; 
 PATH_SUB_MASTER_TABLE = [PATH_DBSSEQ_CODE filesep 'dbs_seq_subjects_master.tsv']; 
 PATH_STIM_INFO_TABLE = [PATH_DBSSEQ_CODE, filesep, 'stim', filesep, 'stim_info_master_dbs_seq.xlsx']; 
 PATH_FIELDTRIP_CODE = [PATH_IEEG_FT_FUNCS_AM, filesep, 'preprocessing', filesep, 'fieldtrip-master-rd'];  % modified version for optimized filter functions for preprocessing      
 

paths_to_add = {PATH_DATA;... % derivatives and (if on server) sourcedata
                PATH_RESULTS;... % outputs of post-derivatives analyses by AM
                PATH_DBSSEQ_CODE;... % code by AM for triplet analysis
                    [PATH_DBSSEQ_CODE filesep 'preprocessing'];...
                        [PATH_DBSSEQ_CODE filesep 'preprocessing' filesep 'fieldtrip-master-rd']; % use fieldtrip functions modified by RD
                    [PATH_DBSSEQ_CODE filesep 'plotting'];  ...
                    [PATH_DBSSEQ_CODE filesep 'coherence'];...
                    [PATH_DBSSEQ_CODE filesep 'mPraat-master'];  ...
                    [PATH_DBSSEQ_CODE filesep 'behavior_scoring'];.... 
                PATH_IEEG_FT_FUNCS_AM;.... 
                    [PATH_IEEG_FT_FUNCS_AM, filesep, 'util'];...
                    [PATH_IEEG_FT_FUNCS_AM, filesep, 'preprocessing'];...
                PATH_BML;... % Brain Modulation Lab repo
                PATH_FIELDTRIP_CODE;...
                PATH_SPM;... 
                PATH_LEADDBS;...
                PATH_ECOG_LOCALIZATION;... 
    };


addpath(paths_to_add{:});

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

% if bml_defaults hasn't been run in this session or needs to be rurn, run it
if ~contains(path,[PATH_BML, filesep, 'anat'])
    bml_defaults()
end

addpath(fileparts(which('anova1'))); % make sure Matlab stats toolbox is on top, so that it's not superseded by fieldtrip/external/stats

set(0, 'DefaultTextInterpreter', 'none')
set(0, 'DefaultLegendInterpreter', 'none')
set(0, 'DefaultAxesTickLabelInterpreter', 'none')

format long

vardefault('op',struct);
field_default('op','art_crit','G'); % E = high gamma, F = beta

%%%%% probably need to change or delete this for artifact G
% PATH_ARTIFACT = [PATH_DBSSEQ_CODE filesep 'P08_artifact_criteria_', op.art_crit]; % keep in repo to sync across devices


 clearvars compname paths_to_add PATH_CODE PATH_BML