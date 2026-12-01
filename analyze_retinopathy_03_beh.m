% Analyze behavioural data from the urgent retinopathy project.
% C. Hassall, 2026

close all; clear all; clc;

% Participant strings
subjStrs = {'sub-01','sub-02','sub-03','sub-04','sub-05','sub-06','sub-07','sub-08','sub-09','sub-10',...
    'sub-11','sub-12','sub-13','sub-14','sub-15','sub-16','sub-17','sub-18','sub-19','sub-20',...
    'sub-21','sub-22','sub-23','sub-24','sub-25','sub-26','sub-27','sub-28','sub-29','sub-30',...
    'sub-31','sub-32','sub-33','sub-34','sub-35','sub-36','sub-37','sub-38','sub-39','sub-40'};

dataFolder = '/Volumes/Samsung USB/2026_EEG_Retinopathy_Trivino/bids';

% Variables
meanRTByCond = [];
meanRTByDiagnosis = [];
accByCond = [];
meanRTByDiff = [];
meanRTByUrg = [];
meanHitRateByCondEasy = [];
meanHitRateByCondHard = [];
meanFalseAlarmByCond = [];
accuracy = [];
accuracyByBlock = [];
accuracyByBlockAndCond = [];
rtByOutcome = [];
rtByOutcomeAndRetina = [];
rtByDecisionAndRetina = [];

for i = 1:length(subjStrs)

    % Load behavioural data
    thisPStr = subjStrs{i}
    thisFolder = fullfile(dataFolder,thisPStr,'beh');
    thisFile = [thisPStr '_task-retinopathy_beh.tsv'];
    opts = detectImportOptions(fullfile(thisFolder,thisFile), "FileType","text",'Delimiter', '\t');
    allTrialData = readtable(fullfile(thisFolder,thisFile),opts);

    thisAccuracy = allTrialData.outcome;
    thisAccuracy(thisAccuracy == 0) = NaN;
    thisAccuracy(thisAccuracy == 2) = 0;
    
    thisRT = allTrialData.rt;
    rtByOutcome(i,1) = median(thisRT(thisAccuracy == 0));
    rtByOutcome(i,2) = median(thisRT(thisAccuracy == 1));

    for j = 1:3

        rtByOutcomeAndRetina(i,j,1) = median(thisRT(allTrialData.retinaType == j & thisAccuracy == 0));
        rtByOutcomeAndRetina(i,j,2) = median(thisRT(allTrialData.retinaType == j & thisAccuracy == 1));

        rtByDecisionAndRetina(i,j,1) = median(thisRT(allTrialData.retinaType == j & allTrialData.response == 1));
        rtByDecisionAndRetina(i,j,2) = median(thisRT(allTrialData.retinaType == j & allTrialData.response == 2 ));

    end




    meanRTByDiagnosis(i,1) = median(allTrialData.rt(allTrialData.response == 1),'omitnan');
    meanRTByDiagnosis(i,2) = median(allTrialData.rt(allTrialData.response == 2),'omitnan');

    nuAcc = [];
    uAcc = [];
    for b = 1:10
        
        theseTrials = allTrialData.blockNum == b;
        thisData = allTrialData(theseTrials,:);
        thisCond = thisData.urgencyCondition(1);

        if thisCond == 1
            nuAcc = [nuAcc mean(thisAccuracy(theseTrials),'omitnan')];
        else
            uAcc = [uAcc mean(thisAccuracy(theseTrials),'omitnan')];
        end

        accuracyByBlock(i,b) = mean(thisAccuracy(allTrialData.blockNum == b),'omitnan');
    end
    accuracyByBlockAndCond(i,1,:) = nuAcc;
    accuracyByBlockAndCond(i,2,:) = uAcc;

    for d = 1:3
        
        thisData = allTrialData(allTrialData.retinaType == d,:);
        meanRTByDiff(i,d) = median(thisData.rt,'omitnan');

    end

    for u = 1:2

        thisData = allTrialData(allTrialData.urgencyCondition == u,:);
        meanRTByUrg(i,u) = median(thisData.rt,'omitnan');
    end

    for u = 1:2
        
        thisData = allTrialData(allTrialData.urgencyCondition == u,:);
        meanHitRateByCondEasy(i,u) = sum(thisData.retinaType == 3 & thisData.response == 2) / sum(thisData.retinaType == 3);
        meanHitRateByCondHard(i,u) = sum(thisData.retinaType == 2 & thisData.response == 2) / sum(thisData.retinaType == 2);
        meanFalseAlarmByCond(i,u) = sum(thisData.retinaType == 1 & thisData.response == 2) /  sum(thisData.retinaType == 1);
    end

    for u = 1:2
        for d = 1:3
            thisData = allTrialData(allTrialData.retinaType == d & allTrialData.urgencyCondition == u,:);
            meanRTByCond(i,d,u) = median(thisData.rt,'omitnan');
        end

    end

end

save('./results/retinopathy_beh_results.mat');