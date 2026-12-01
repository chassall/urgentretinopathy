% Analyze ERP data for the urgent retinopathy project
% C. Hassall, 2026

% Trigger values
% 3 -> Left button press (healthy)
% 4 -> Right button press (not healthy)
% trialTypeModifier = [0 10 20]; % healthy, DR (mild), DR (severe)
% blockTypeModifier = [0 100]; % non-urgent, urgent

close all; clear all; clc;

doLaplacian = 0;

% Participant strings
subjStrs = {'sub-01','sub-02','sub-03','sub-04','sub-05','sub-06','sub-07','sub-08','sub-09','sub-10',...
    'sub-11','sub-12','sub-13','sub-14','sub-15','sub-16','sub-17','sub-18','sub-19','sub-20',...
    'sub-21','sub-22','sub-23','sub-24','sub-25','sub-26','sub-27','sub-28','sub-29','sub-30',...
    'sub-31','sub-32','sub-33','sub-34','sub-35','sub-36','sub-37','sub-38','sub-39','sub-40'};


% Set data folders - change as needed
dataFolder = '/Volumes/Samsung USB/2026_EEG_Retinopathy_Trivino/bids';

% Artifact settings
artifactSettings.maxMin = 100;
artifactSettings.level = 100;
artifactSettings.step = 40;
artifactSettings.lowest = 0.1;

% Variables
respByDiagnosis = []; % All responses, split by diagnosis (negative, positive)
allRespArtifacts = []; % Keep track of artifacts for each channel (pos. diagnosis only)
artifactProp = []; % Overall proportion of rejected trials for each participant (pos. diagnosis only)
respByStrenAndUrg = []; % All responses, split by evidence strength (weak, strong) and urgency (low, high)
respByStrenAndUrgCount = [];
stimByStrengthAndUrg = [];

% Subject loop
for i = 1:40

    subjStr = subjStrs{i};
    prepFile = [subjStr '_task-retinopathy_eegprep.mat'];
    load(fullfile(dataFolder,'derivatives/eegprep/',subjStr,prepFile));
    % EEG = pop_reref(EEG,[]);

    chanlocs = EEG.chanlocs;

    interval = [-1.2 0.2];
    baseline = [-1200 -1000];

    % H1: Is there a CPP?
    triggers = {'S  3','S 13','S 23','S103','S123','S113'}; % All negative diagnoses
    [erp,artifactProportion, times, data, isArtifactsCT] = make_erp(EEG,triggers,interval,baseline,artifactSettings);
    if doLaplacian
        isArtifact = any(isArtifactsCT,1);
        [csdData,G,H] = laplacian_perrinX(data,[EEG.chanlocs.X],[EEG.chanlocs.Y],[EEG.chanlocs.Z]);
        erp = mean(csdData(:,:,~isArtifact),3);
    end
    respByDiagnosis(i,1,:,:) = erp;

    triggers = {'S  4','S 14','S 24','S104','S114','S124'}; % All positive diagnoses
    [erp,artifactProportion, times, data, isArtifactsCT] = make_erp(EEG,triggers,interval,baseline,artifactSettings);
    isArtifact = any(isArtifactsCT,1);
    if doLaplacian
        [csdData,G,H] = laplacian_perrinX(data,[EEG.chanlocs.X],[EEG.chanlocs.Y],[EEG.chanlocs.Z]);
        erp = mean(csdData(:,:,~isArtifact),3);
    end
    respByDiagnosis(i,2,:,:) = erp;
    allRespArtifacts(i,:) = artifactProportion; 
    artifactProp(i) = mean(isArtifact);

    % H2: CPP affected by strength of evidence
    % triggers = {'S  4','S104','S 14','S114'}; % Healthy and mild cases
    % [erp,artifactProportion, times, data, isArtifactsCT] = make_erp(EEG,triggers,interval,baseline,artifactSettings);
    % 
    % if doLaplacian
    % isArtifact = any(isArtifactsCT,1);
    % [csdData,G,H] = laplacian_perrinX(data,[EEG.chanlocs.X],[EEG.chanlocs.Y],[EEG.chanlocs.Z]);
    % erp = mean(csdData(:,:,~isArtifact),3);
    % end
    % 
    % respERPsByDiff(i,1,:,:) = erp;
   
    % triggers = {'S 24','S124'}; % Severe cases
    % [erp,artifactProportion, times, data, isArtifactsCT] = make_erp(EEG,triggers,interval,baseline,artifactSettings);
    % 
    % if doLaplacian
    % isArtifact = any(isArtifactsCT,1);
    % [csdData,G,H] = laplacian_perrinX(data,[EEG.chanlocs.X],[EEG.chanlocs.Y],[EEG.chanlocs.Z]);
    % erp = mean(csdData(:,:,~isArtifact),3);
    % end
    % respERPsByDiff(i,2,:,:) = erp;   

    % Non-urgent, Weak evidence (Healthy + Mild)
    triggers = {'S  4','S 14'};
    [erp,artifactProportion, times, data, isArtifactsCT] = make_erp(EEG,triggers,interval,baseline,artifactSettings);
    if doLaplacian
    isArtifact = any(isArtifactsCT,1);
    [csdData,G,H] = laplacian_perrinX(data,[EEG.chanlocs.X],[EEG.chanlocs.Y],[EEG.chanlocs.Z]);
    erp = mean(csdData(:,:,~isArtifact),3);
    end
    respByStrenAndUrg(i,1,1,:,:) = erp;
    respByStrenAndUrgCount(i,1,1) = size(data,3);

    % Urgent, Weak evidence (Healthy + Mild)
    triggers = {'S104','S114'};
    [erp,artifactProportion, times, data, isArtifactsCT] = make_erp(EEG,triggers,interval,baseline,artifactSettings);
    if doLaplacian
    isArtifact = any(isArtifactsCT,1);
    [csdData,G,H] = laplacian_perrinX(data,[EEG.chanlocs.X],[EEG.chanlocs.Y],[EEG.chanlocs.Z]);
    erp = mean(csdData(:,:,~isArtifact),3);
    end
    respByStrenAndUrg(i,1,2,:,:) = erp;
    respByStrenAndUrgCount(i,1,2) = size(data,3);

    % Non-urgent, Strong evidence (Severe)
    triggers = {'S 24'};
    [erp,artifactProportion, times, data, isArtifactsCT] = make_erp(EEG,triggers,interval,baseline,artifactSettings);
    if doLaplacian
    isArtifact = any(isArtifactsCT,1);
    [csdData,G,H] = laplacian_perrinX(data,[EEG.chanlocs.X],[EEG.chanlocs.Y],[EEG.chanlocs.Z]);
    erp = mean(csdData(:,:,~isArtifact),3);
    end
    respByStrenAndUrg(i,2,1,:,:) = erp;
    respByStrenAndUrgCount(i,2,1) = size(data,3);

    % Urgent, Strong evidence (Severe)
    triggers = {'S124'};
    [erp,artifactProportion, respTimes, data, isArtifactsCT] = make_erp(EEG,triggers,interval,baseline,artifactSettings);
    if doLaplacian
    isArtifact = any(isArtifactsCT,1);
    [csdData,G,H] = laplacian_perrinX(data,[EEG.chanlocs.X],[EEG.chanlocs.Y],[EEG.chanlocs.Z]);
    erp = mean(csdData(:,:,~isArtifact),3);
    end
    respByStrenAndUrg(i,2,2,:,:) = erp;
    respByStrenAndUrgCount(i,2,2) = size(data,3);

    % For stim-locked signals, only use trials that were followed by a
    % positive diagnosis
    for j = 1:length(EEG.event)
        if ismember(EEG.event(j).type,{'S104','S114'})
            EEG.event(j-1).type = 'NUWStim';
        elseif ismember(EEG.event(j).type,{'S  4','S 14'})
            EEG.event(j-1).type = 'UWStim';
        elseif ismember(EEG.event(j).type,{'S 24'})
            EEG.event(j-1).type = 'NUSStim';
        elseif ismember(EEG.event(j).type,{'S124'})
            EEG.event(j-1).type = 'USStim';
        end
    end

    interval = [-0.2 1.8];
    baseline = [-0.2 0];

    % Non-urgent, Weak evidence (Healthy + Mild)
    triggers = {'NUWStim'};
    [erp,artifactProportion, stimTimes, data, isArtifactsCT] = make_erp(EEG,triggers,interval,baseline,artifactSettings);
    if doLaplacian
    isArtifact = any(isArtifactsCT,1);
    [csdData,G,H] = laplacian_perrinX(data,[EEG.chanlocs.X],[EEG.chanlocs.Y],[EEG.chanlocs.Z]);
    erp = mean(csdData(:,:,~isArtifact),3);
    end
    stimByStrenAndUrg(i,1,1,:,:) = erp;

    % Urgent, Weak evidence (Healthy + Mild)
    triggers = {'UWStim'};
    [erp,artifactProportion, times, data, isArtifactsCT] = make_erp(EEG,triggers,interval,baseline,artifactSettings);
    if doLaplacian
    isArtifact = any(isArtifactsCT,1);
    [csdData,G,H] = laplacian_perrinX(data,[EEG.chanlocs.X],[EEG.chanlocs.Y],[EEG.chanlocs.Z]);
    erp = mean(csdData(:,:,~isArtifact),3);
    end
    stimByStrenAndUrg(i,1,2,:,:) = erp;

    % Non-urgent, Strong evidence (Severe)
    triggers = {'NUSStim'};
    [erp,artifactProportion, times, data, isArtifactsCT] = make_erp(EEG,triggers,interval,baseline,artifactSettings);
    if doLaplacian
    isArtifact = any(isArtifactsCT,1);
    [csdData,G,H] = laplacian_perrinX(data,[EEG.chanlocs.X],[EEG.chanlocs.Y],[EEG.chanlocs.Z]);
    erp = mean(csdData(:,:,~isArtifact),3);
    end
    stimByStrenAndUrg(i,2,1,:,:) = erp;

    % Urgent, Strong evidence (Severe)
    triggers = {'USStim'};
    [erp,artifactProportion, times, data, isArtifactsCT] = make_erp(EEG,triggers,interval,baseline,artifactSettings);
    if doLaplacian
    isArtifact = any(isArtifactsCT,1);
    [csdData,G,H] = laplacian_perrinX(data,[EEG.chanlocs.X],[EEG.chanlocs.Y],[EEG.chanlocs.Z]);
    erp = mean(csdData(:,:,~isArtifact),3);
    end
    stimByStrenAndUrg(i,2,2,:,:) = erp;

end

resultsFolder = './results';
if ~exist(resultsFolder)
    mkdir(resultsFolder)
end

if doLaplacian
    save(fullfile(resultsFolder,'retinopathy_laplacian_results.mat'),'respByDiagnosis', 'artifactProp','allRespArtifacts','respByStrenAndUrg','respByStrenAndUrgCount','stimByStrenAndUrg','respTimes','stimTimes','chanlocs')
else
    save(fullfile(resultsFolder,'retinopathy_results.mat'),'respByDiagnosis', 'artifactProp','allRespArtifacts','respByStrenAndUrg','respByStrenAndUrgCount','stimByStrenAndUrg','respTimes','stimTimes','chanlocs')
end

%% Artifact check
isBad = allRespArtifacts > 0.1;
badList = {};
for i = 1:40
    find(isBad(i,:))
    badList{i} = {chanlocs(find(isBad(i,:))).labels};
end