% THINGS_prod task
% First two runs are passive
% Other runs, subjs name picture
%
% Inputs:
%   -subjID:  string of subject ID (eg. 'subj01')
%   -run:     for image selection+
%   -passive: 1 for first two runs, 0 for others
% 
% Outputs: 
%   -structure containing subject and run information (data/THINGS_prod_subjID_run_passive_data.mat)
%
% 2014-12-17: updated to use new PTBhelper function (Walid - wbendris@mit.edu)

function EXPT_THINGS_prod(subjID,runID,passive)

%Set up screen preferences
Screen('Preference', 'SkipSyncTests', 1); %so it works
Screen('Preference', 'SuppressAllWarnings',1); %these messages are so annoying
Screen('Preference', 'Verbosity',0); %see above
Screen('Preference', 'VisualDebugLevel',0); %no scary flashing exclamation mark


%% Some checks to perform
DATA_DIR = fullfile(pwd, 'data');
filename = ['THINGS_prod_' subjID '_run' num2str(runID) '_passive' num2str(passive) '_data.mat'];

% Error message if data file already exists.
if exist([DATA_DIR filesep filename '.mat'],'file')
    str = input('The data file already exists for this subject! Overwrite? (y/n)','s');
    if ~isequal(str,'y')
        error('myfuns:ArticLoc:DataFileAlreadyExists', ...
            'The data file already exists for this subject!');
    end
end

%Set up screen prefs
Screen('Preference', 'SkipSyncTests', 1); %so it works
Screen('Preference', 'SuppressAllWarnings',1); %these messages are so annoying
Screen('Preference', 'Verbosity',0); %see above
Screen('Preference', 'VisualDebugLevel',0); %no scary flashing exclamation mark


%% set up screen
screenNum = max(Screen('Screens'));  %Highest screen number is most likely correct display
output = PTBhelper('initialize',screenNum);
wPtr = output{1}; rect = output{2}; ifi = output{3}; oldEnableFlag = output{4};
output = PTBhelper('getKeyboardIndex');
kbIdx = output{1}; escapeKey = output{2};

% Stuff to change
screenNum = 1; % Which screen you want to use.
suppress_warnings = 1; % suppress PsychToolbox warning screen

%% Initialize other stuff
DATA_DIR = fullfile(pwd, 'data');
FIX_DUR = 12;
TRIAL_DUR = 2;  % 2 second trial
ISI_DUR = 4;
num_of_trial = 48;
num_of_fix = 3;

trial_times = 0;
trial_times(1,1) = 0;
trial_times(2,1) = FIX_DUR;
for tnum = 1:24
    trial_times(end+1,1) = trial_times(end,1) + TRIAL_DUR + ISI_DUR;
end
trial_times(end+1,1) = trial_times(end,1) + FIX_DUR;
for tnum = 1:24
    trial_times(end+1,1) = trial_times(end,1) + TRIAL_DUR + ISI_DUR;
end

%load images
IMG_DIR = fullfile(pwd, 'subj_imgs');
if ~exist([IMG_DIR filesep subjID '_images.mat'],'file')
    fprintf('Making subj stim order...')
    make_subj_order(subjID);
end
imgs_all = load([IMG_DIR filesep subjID '_images.mat']);
imgs_data = imgs_all.subj_stims.imgs;
imgs_names = imgs_all.subj_stims.names;

runid = runID;
if passive == 0
    runid = runid + 2;
end
imgs_data_run = imgs_data(:,runid);
imgs_names_run = imgs_names(:,runid);
for iid = 1:48
    textureptr(iid,1) = Screen('MakeTexture', wPtr, imgs_data_run{iid,1});
end


%% Start experiment

% Initialize variables
clear subj_data;
subj_data.id = subjID;
subj_data.run = runID;
subj_data.passive = passive;
subj_data.onsets = zeros(num_of_trial+num_of_fix,1);
subj_data.offsets = zeros(num_of_trial+num_of_fix,1);
subj_data.lens = zeros(num_of_trial+num_of_fix,1);
subj_data.resultsHdr ={'trial','condition','onset time'};
subj_data.results={};

% Save all data to current folder.
save([DATA_DIR filesep filename], 'subj_data');

% Wait indefinitely until trigger
PTBhelper('stimImage',wPtr,'WHITE');
HideCursor;
PTBhelper('stimText',wPtr,'Waiting for trigger...',40);
PTBhelper('waitFor','TRIGGER',kbIdx,escapeKey);

% Calculate trial & fixation onsets:
run_onset = GetSecs;
subj_data.run_onset = run_onset;
subj_data.i_trial_onsets = subj_data.run_onset + trial_times;

% first fixation
trialIdx=1;
onset = GetSecs;
subj_data.onsets(trialIdx) = onset;
PTBhelper('stimText',wPtr,'+');
PTBhelper('waitFor',FIX_DUR+subj_data.i_trial_onsets(trialIdx),kbIdx,escapeKey);
offset = GetSecs;
subj_data.offsets(trialIdx) = offset;
subj_data.lens(trialIdx) = offset-onset;

results = {};
results{1,1} = trialIdx;
results{1,2} = 'fix';
results{1,3} = onset - run_onset;
subj_data.results = results;
trialIdx=trialIdx+1;

%first group of stims
for firststims=1:24

    onset = GetSecs;
    subj_data.onsets(trialIdx) = onset;

    tex = textureptr(firststims,1);
    Screen('DrawTexture', wPtr, tex);
	Screen('Flip', wPtr);
    PTBhelper('waitFor',TRIAL_DUR+subj_data.i_trial_onsets(trialIdx),kbIdx,escapeKey);
    PTBhelper('stimText',wPtr,'+');
    PTBhelper('waitFor',ISI_DUR+TRIAL_DUR+subj_data.i_trial_onsets(trialIdx),kbIdx,escapeKey);

    offset = GetSecs;
    subj_data.offsets(trialIdx) = offset;
    subj_data.lens(trialIdx) = offset-onset;
    results{trialIdx,1} = trialIdx;
    results{trialIdx,2} = imgs_names_run(firststims,1);
    results{trialIdx,3} = onset - run_onset;
    subj_data.results = results;

    % Save all data to current folder.
    save([DATA_DIR filesep filename], 'subj_data');
    trialIdx=trialIdx+1;
   
end

% second fixation

onset = GetSecs;
subj_data.onsets(trialIdx) = onset;
PTBhelper('stimText',wPtr,'+');
PTBhelper('waitFor',FIX_DUR+subj_data.i_trial_onsets(trialIdx),kbIdx,escapeKey);
offset = GetSecs;
subj_data.offsets(trialIdx) = offset;
subj_data.lens(trialIdx) = offset-onset;

results{trialIdx,1} = trialIdx;
results{trialIdx,2} = 'fix';
results{trialIdx,3} = onset - run_onset;
subj_data.results = results;
trialIdx=trialIdx+1;

%second group of stims
for secondstims=1:24

    onset = GetSecs;
    subj_data.onsets(trialIdx) = onset;

    tex = textureptr(firststims+secondstims,1);
    Screen('DrawTexture', wPtr, tex);
	Screen('Flip', wPtr);
    PTBhelper('waitFor',TRIAL_DUR+subj_data.i_trial_onsets(trialIdx),kbIdx,escapeKey);
    PTBhelper('stimText',wPtr,'+');
    PTBhelper('waitFor',ISI_DUR+TRIAL_DUR+subj_data.i_trial_onsets(trialIdx),kbIdx,escapeKey);

    offset = GetSecs;
    subj_data.offsets(trialIdx) = offset;
    subj_data.lens(trialIdx) = offset-onset;
    results{trialIdx,1} = trialIdx;
    results{trialIdx,2} = imgs_names_run(firststims+secondstims,1);
    results{trialIdx,3} = onset - run_onset;
    subj_data.results = results;

    % Save all data to current folder.
    save([DATA_DIR filesep filename], 'subj_data');
    trialIdx=trialIdx+1;
   
end

% final fixation

onset = GetSecs;
subj_data.onsets(trialIdx) = onset;
PTBhelper('stimText',wPtr,'+');
PTBhelper('waitFor',FIX_DUR+subj_data.i_trial_onsets(trialIdx),kbIdx,escapeKey);
offset = GetSecs;
subj_data.offsets(trialIdx) = offset;
subj_data.lens(trialIdx) = offset-onset;

results{trialIdx,1} = trialIdx;
results{trialIdx,2} = 'fix';
results{trialIdx,3} = onset - run_onset;
subj_data.results = results;

run_offset = offset;
subj_data.run_offset = run_offset;
subj_data.run_len = run_offset - run_onset;

% Save all data to current folder.
save([DATA_DIR filesep filename], 'subj_data');

% end
Screen('CloseAll');
ShowCursor;
% At the end of your code, it is a good idea to restore the old level.
Screen('Preference','SuppressAllWarnings',oldEnableFlag);

end

