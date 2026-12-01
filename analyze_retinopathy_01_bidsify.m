% Load source EEG data and convert to BIDS format
%
% Project: Urgent Retinopathy
% Other m-files required: EEGLAB with bids-matlab-tools extensions
% bids-matlab toolbox (https://github.com/bids-standard/bids-matlab)

% Author: Cameron Hassall, Department of Psychology, MacEwan University
% email address: hassallc@macewan.ca
% Website: http://www.cameronhassall.com
% June 2026

% Folders
% 1. rawFolder: raw EEG in BrainVision format
% 2. bidsFolder: the BIDS folder containing EEG, behavioural, and (eventually) derivatives (this will be uploaded to OpenNeuro)
% 3. rawBehFolder: behavioural data location

% Participants to include
ps = {'01','02','03','04','05','06','07','08','09','10','11','12','13','14','15','16','17','18','19','20','21','22','23','24','25','26','27','28','29','30','31','32','33','34','35','36','37','38','39','40'};

% Folder locations (change as needed)
rawFolder = '/Volumes/Samsung USB/2026_EEG_Retinopathy_Trivino/eeg';
bidsFolder = '/Volumes/Samsung USB/2026_EEG_Retinopathy_Trivino/bids';
rawBehFolder = '/Volumes/Samsung USB/2026_EEG_Retinopathy_Trivino/beh';

%% Make and save all necessary BIDS files using bids_export()

% Set data file names
for p = 1:40
    data(p).file = {fullfile(rawFolder, ['sub-' ps{p} '_task-retinopathy_eeg.vhdr'])};
end

% dataset_description.json
generalInfo.Name = 'Retinopathy';
generalInfo.Authors = {'Ela Trivino', 'Cameron D. Hassall'};
generalInfo.License = 'CC0';
generalInfo.DatasetType = 'raw';
generalInfo.DatasetDOI = '';

% participants.tsv
pInfo = {'participant_id', 'datetime', 'age', 'sex', 'handedness', 'cch';
'sub-01', '09-Mar-2026 10:50:06', '18', 'F', 'R', 'Y';
'sub-02', '09-Mar-2026 14:07:39', '18', 'F', 'L', 'N';
'sub-03', '11-Mar-2026 10:51:31', '21', 'F', 'R', 'N';
'sub-04', '11-Mar-2026 14:24:02', '21', 'M', 'R', 'N';
'sub-05', '18-Mar-2026 10:50:50', '18', 'F', 'R', 'N';
'sub-06', '18-Mar-2026 14:07:04', '21', 'M', 'LR', 'N';
'sub-07', '23-Mar-2026 14:05:05', '18', 'F', 'R', 'N';
'sub-08', '25-Mar-2026 13:48:43', '19', 'M', 'R', 'N';
'sub-09', '27-Mar-2026 11:18:15', '22', 'M', 'R', 'N';
'sub-10', '30-Mar-2026 09:50:23', '18', 'F', 'R', 'N';
'sub-11', '30-Mar-2026 12:40:38', '26', 'M', 'L', 'N';
'sub-12', '01-Apr-2026 10:48:52', '20', 'M', 'R', 'Y';
'sub-13', '01-Apr-2026 13:56:13', '18', 'M', 'R', 'N';
'sub-14', '08-Apr-2026 11:07:03', '18', 'M', 'L', 'N';
'sub-15', '08-Apr-2026 14:09:01', '19', 'F', 'R', 'N';
'sub-16', '15-May-2026 10:10:37', '35', 'F', 'R', 'N';
'sub-17', '19-May-2026 10:59:11', '19', 'F', 'R', 'N';
'sub-18', '20-May-2026 10:53:22', '29' , 'M', 'R', 'N';
'sub-19', '20-May-2026 13:37:32', '22', 'F', 'R', 'N';
'sub-20', '21-May-2026 13:48:03', '21', 'M', 'R', 'N';
'sub-21', '22-May-2026 11:14:52', '38', 'F', 'R', 'N';
'sub-22', '25-May-2026 10:58:50', '30', 'F', 'R', 'N';
'sub-23', '25-May-2026 13:55:05', '19', 'M', 'R', 'N';
'sub-24', '26-May-2026 10:59:58', '19', 'F', 'R', 'N';
'sub-25', '26-May-2026 14:18:54', '22', 'F', 'R', 'Y';
'sub-26', '27-May-2026 11:08:41', '20', 'M', 'R', 'Y';
'sub-27', '27-May-2026 13:33:30', '24', 'F', 'R', 'N';
'sub-28', '28-May-2026 11:04:18', '27', 'M', 'R', 'N';
'sub-29', '28-May-2026 13:49:42', '18', 'M', 'L', 'N';
'sub-30', '29-May-2026 11:02:55', '18', 'F', 'R', 'N';
'sub-31', '01-Jun-2026 11:03:31', '37', 'F', 'R', 'N';
'sub-32', '01-Jun-2026 13:51:21', '18', 'F', 'R', 'N';
'sub-33', '02-Jun-2026 10:47:02', '18', 'F', 'L', 'N';
'sub-34', '02-Jun-2026 13:50:35', '18', 'F', 'R', 'N';
'sub-35', '03-Jun-2026 13:51:28', '19', 'M', 'R', 'N';
'sub-36', '04-Jun-2026 13:48:07', '20' , 'F', 'R', 'N';
'sub-37', '05-Jun-2026 11:04:56', '19', 'F', 'R', 'Y';
'sub-38', '17-Jun-2026 11:18:13', '19', 'M', 'R', 'N';
'sub-39', '18-Jun-2026 10:56:01', '18' , 'F', 'R', 'N';
'sub-40', '18-Jun-2026 13:47:31', '21', 'M', 'R', 'Y';};

% participants.json
pInfoDesc.participant_id.Description = 'participant number';
pInfoDesc.datetime.Description = 'date and time at start of task';
pInfoDesc.age.Description = 'self-reported age of participant';
pInfoDesc.sex.Description = 'self-reported sex of participant';
pInfoDesc.cch.Description = 'coarse and curly hair type';
pInfoDesc.sex.Levels.M = 'male';
pInfoDesc.sex.Levels.F = 'female';
pInfoDesc.handedness.Description = 'self-reported handedness of participant';
pInfoDesc.handedness.Levels.L = 'left-handed';
pInfoDesc.handedness.Levels.R = 'right-handed';
pInfoDesc.handedness.Levels.LR = 'ambidextrous';

eInfoDesc.type.Description = 'Event value';
eInfoDesc.type.Levels.x1 = 'Healthy-Nonurgent: Fixation';
eInfoDesc.type.Levels.x2 = 'Healthy-Nonurgent: Stimulus';
eInfoDesc.type.Levels.x3 = 'Healthy-Nonurgent: Left response ("healthy")';
eInfoDesc.type.Levels.x4 = 'Healthy-Nonurgent: Right response ("unhealthy")';
eInfoDesc.type.Levels.x5 = 'Healthy-Nonurgent: Too Slow message';
eInfoDesc.type.Levels.x6 = 'Healthy-Nonurgent: Correct feedback';
eInfoDesc.type.Levels.x7 = 'Healthy-Nonurgent: Incorrect feedback';
eInfoDesc.type.Levels.x11 = 'Severe-Urgent: Fixation';
eInfoDesc.type.Levels.x12 = 'Severe-Urgent: Stimulus';
eInfoDesc.type.Levels.x13 = 'Severe-Urgent: Left response ("healthy")';
eInfoDesc.type.Levels.x14 = 'Severe-Urgent: Right response ("unhealthy")';
eInfoDesc.type.Levels.x15 = 'Severe-Urgent: Too Slow message';
eInfoDesc.type.Levels.x16 = 'Severe-Urgent: Correct feedback';
eInfoDesc.type.Levels.x17 = 'Severe-Urgent: Incorrect feedback';
eInfoDesc.type.Levels.x21 = 'Mild-Urgent: Fixation';
eInfoDesc.type.Levels.x22 = 'Mild-Urgent: Stimulus';
eInfoDesc.type.Levels.x23 = 'Mild-Urgent: Left response ("healthy")';
eInfoDesc.type.Levels.x24 = 'Mild-Urgent: Right response ("unhealthy")';
eInfoDesc.type.Levels.x25 = 'Mild-Urgent: Too Slow message';
eInfoDesc.type.Levels.x26 = 'Mild-Urgent: Correct feedback';
eInfoDesc.type.Levels.x27 = 'Mild-Urgent: Incorrect feedback';
eInfoDesc.type.Levels.x101 = 'Healthy-Urgent: Fixation';
eInfoDesc.type.Levels.x102 = 'Healthy-Urgent: Stimulus';
eInfoDesc.type.Levels.x103 = 'Healthy-Urgent: Left response ("healthy")';
eInfoDesc.type.Levels.x104 = 'Healthy-Urgent: Right response ("unhealthy")';
eInfoDesc.type.Levels.x105 = 'Healthy-Urgent: Too Slow message';
eInfoDesc.type.Levels.x106 = 'Healthy-Urgent: Correct feedback';
eInfoDesc.type.Levels.x107 = 'Healthy-Urgent: Incorrect feedback';
eInfoDesc.type.Levels.x111 = 'Severe-Urgent: Fixation';
eInfoDesc.type.Levels.x112 = 'Severe-Urgent: Stimulus';
eInfoDesc.type.Levels.x113 = 'Severe-Urgent: Left response ("healthy")';
eInfoDesc.type.Levels.x114 = 'Severe-Urgent: Right response ("unhealthy")';
eInfoDesc.type.Levels.x115 = 'Severe-Urgent: Too Slow message';
eInfoDesc.type.Levels.x116 = 'Severe-Urgent: Correct feedback';
eInfoDesc.type.Levels.x117 = 'Severe-Nonurgent: Incorrect feedback';
eInfoDesc.type.Levels.x121 = 'Mild-Urgent: Fixation';
eInfoDesc.type.Levels.x122 = 'Mild-Urgent: Stimulus';
eInfoDesc.type.Levels.x123 = 'Mild-Urgent: Left response ("healthy")';
eInfoDesc.type.Levels.x124 = 'Mild-Urgent: Right response ("unhealthy")';
eInfoDesc.type.Levels.x125 = 'Mild-Urgent: Too Slow message';
eInfoDesc.type.Levels.x126 = 'Mild-Urgent: Correct feedback';
eInfoDesc.type.Levels.x127 = 'Mild-Urgent: Incorrect feedback';
eInfoDesc.latency.Description = 'Event onset';
eInfoDesc.latency.Units = 'samples';
eInfoDesc.duration.Description = 'Event duration';
eInfoDesc.duration.Units = 'samples';
eInfoDesc.stim_file.Description = 'Stimulus file';

% README
README = sprintf('# Retinopathy\n\nForty participants viewed images of retinas taken from https://www.kaggle.com/c/diabetic-retinopathy-detection. Participants then made a diagnosis using a button press (healthy or unhealthy). Decisions were made under two time constraints: urgent (5-second limit) and non-urgent (no limit). Feedback indicating a correct or incorrect diagnosis was then shown. Participants completed 200 trials in total: 100 healthy, 50 mild cases, and 50 severe cases.');% We won't do a CHANGES file because this will be generated by OpenNeuro

tInfo.InstitutionAddress = '10700 104 Ave NW, Edmonton, AB';
tInfo.InstitutionName = 'MacEwan University';
tInfo.InstitutionalDepartmentName = 'Department of Psychology';
tInfo.PowerLineFrequency = 60;
tInfo.ManufacturersModelName = 'actiCHamp';

% Run bids_export
bids_export(data, 'taskName', 'retinopathy', 'targetdir', bidsFolder, 'gInfo', generalInfo, 'pInfo', pInfo, 'pInfoDesc', pInfoDesc, 'eInfoDesc',eInfoDesc,'README', README,'tInfo', tInfo,'exportformat','same');

%% Load the behavioural files and save as TSVs

clear beh;
for p = 1:length(ps)

    % Load behavioural data from rawFolder/beh
    pBIDSString = ['sub-' ps{p}];

    thisDir = dir(fullfile(rawBehFolder,['*' ps{p} '.mat']));
    load(fullfile(rawBehFolder,thisDir.name),'allTrialData');
    
    % Edit values to be bids-compliant
    allTrialData.response(isnan(allTrialData.response)) = 0;
    allTrialData.outcome(allTrialData.outcome == 0) = 2; % Incorrect
    allTrialData.outcome(isnan(allTrialData.outcome)) = 0; % No response
    allTrialData.outcome(allTrialData.outcome == 1) = 1; % Correct

    % Make a struct out of the behavioural data
    beh.blockNum = allTrialData.blockNum;
    beh.trialNum = allTrialData.trialNum;
    beh.retinaType = allTrialData.difficultyCondition;
    beh.urgencyCondition = allTrialData.urgencyCondition;
    beh.stimulus = cellstr(allTrialData.stimulus);
    beh.preStimulusDelay = allTrialData.preStimulusDelay;
    beh.response = allTrialData.response;
    beh.rt = allTrialData.rt;
    beh.preFeedbackDelay = allTrialData.preFeedbackDelay;
    beh.outcome = allTrialData.outcome;

    % Make /beh folder for this participant
    behFolder = fullfile(bidsFolder,pBIDSString,'beh');
    if ~exist(behFolder)
        mkdir(behFolder);
    end

    behFile = [pBIDSString '_task-retinopathy_beh.tsv'];
    bids.util.tsvwrite(fullfile(behFolder,behFile), beh);
end

%% write beh json for each participant

clear bInfoDesc;

bInfoDesc.blockNum.Description = 'Block number (integer)';
bInfoDesc.trialNum.Description = 'Trial number (integer)';
bInfoDesc.retinaType.Description = 'Retina type (integer)';
bInfoDesc.retinaType.Levels.x1 = 'Healthy';
bInfoDesc.retinaType.Levels.x2 = 'Mild retinopathy';
bInfoDesc.retinaType.Levels.x3 = 'Severe retinopathy';
bInfoDesc.urgencyCondition.Description = 'Urgency condition (integer)';
bInfoDesc.urgencyCondiction.Levels.x1 = 'Non-urgent';
bInfoDesc.urgencyCondiction.Levels.x2 = 'Urgent';
bInfoDesc.stimulus.Description = 'Stimulus name';
bInfoDesc.preStimulusDelay.Description = 'Pre-stimulus delay in seconds (float)';
bInfoDesc.response.Description = 'Response (integer)';
bInfoDesc.response.Levels.x0 = 'No response';
bInfoDesc.response.Levels.x1 = 'Left (healthy)';
bInfoDesc.response.Levels.x2 = 'Right (unhealthy)';
bInfoDesc.rt.Description = 'Response time in seconds (float)';
bInfoDesc.preFeedbackDelay = 'Pre-feedback delay in seconds (float)';
bInfoDesc.outcome.Desciption = 'Outcome (integer)';
bInfoDesc.outcome.Levels.x0 = 'Too slow';
bInfoDesc.outcome.Levels.x1 = 'Correct';
bInfoDesc.outcome.Levels.x2 = 'Incorrect';

for p = 1:length(ps)
    pString = ['sub-' ps{p}];
    behJSONFile = fullfile(bidsFolder, pString,'beh',[pString '_task-retinopathy_beh.json']);
    options.indent = '  '; % Adds white space, easier to read
    % bids.util.jsonwrite(behJSONFile,bInfoDesc,options);
    jsonwrite(behJSONFile,bInfoDesc,options);
    content = fileread(behJSONFile);
    clearContent = erase(content,'x');
    fid = fopen(behJSONFile, 'w');
    fprintf(fid, '%s', clearContent);
    fclose(fid);
end

%% Manual steps after running this script
% - move this script and task scipt into /bids/code
% - move survey data to /bids/derivatives/survey

% Delete *_channels.tsv
% Delete *_coordsystem.json
% Delete *_electrodes.tsv

chanDir = dir(fullfile(bidsFolder,'**','*_channels.tsv'));
for i = 1:length(chanDir)
    delete(fullfile(chanDir(i).folder,chanDir(i).name));
end

coordDir = dir(fullfile(bidsFolder,'**','*_coordsystem.json'));
for i = 1:length(coordDir)
    delete(fullfile(coordDir(i).folder,coordDir(i).name));
end

electrodesDir = dir(fullfile(bidsFolder,'**','*_electrodes.tsv'));
for i = 1:length(electrodesDir)
    delete(fullfile(electrodesDir(i).folder,electrodesDir(i).name));
end