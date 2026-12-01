% Stats and figures for the urgent retinopathy project
% C. Hassall, 2026

% Other required software
% brewermap (for the colours)
% notboxplot

close all; clear all; clc;

% Figure settings
fontSize = 8;
smallFont = 6;
fontName = 'Arial';
lineWidth = 1;
myColormap = brewermap(256,'RdBu');
myColormap = flip(myColormap);
resultsFolder = './results';

% Load behavioural data
load(fullfile(resultsFolder,'retinopathy_beh_results.mat'));

% Load ERP/Laplacian data
doLaplacian = 0; % 1 = Repeat the analysis with the Laplacian
if doLaplacian
    load(fullfile(resultsFolder,'retinopathy_laplacian_results.mat'),'respByDiagnosis', 'artifactProp','allRespArtifacts','respByStrenAndUrg','respByStrenAndUrgCount','stimByStrenAndUrg','respTimes','stimTimes','chanlocs');
    theseUnits = '\muV/cm^2';
else
    load(fullfile(resultsFolder,'retinopathy_results.mat'),'respByDiagnosis', 'artifactProp','allRespArtifacts','respByStrenAndUrg','respByStrenAndUrgCount','stimByStrenAndUrg','respTimes','stimTimes','chanlocs');
    theseUnits = '\muV';
end
load('neighbours.mat');

% Exclude subj-04 and subj-14 due to having too many noisy channels
toInclude = [1:3 5:13 15:40];

disp('Artifact Prop.');
disp(['Mean: ' num2str(mean(artifactProp(toInclude))) ', SD: ' num2str(std(artifactProp(toInclude)))]);

%% Fig 1b: Median RT
% Goal: A manipulation check

rtMeans = squeeze(mean(meanRTByCond(toInclude,:,:),1));
rtSDs = squeeze(std(meanRTByCond(toInclude,:,:),1));
tVal = abs(tinv(0.025,length(toInclude)));
rtCIs = tVal * rtSDs ./ sqrt(length(toInclude));

makefigure(9,7);
bg = bar(rtMeans); hold on;
% Add error bars
for i = 1:size(rtMeans, 2)
    xPos = bg(i).XEndPoints;
    errorbar(xPos, rtMeans(:,i), rtCIs(:,i), 'k', 'linestyle', 'none', 'CapSize', 10,'LineWidth',1);
end
xticklabels({'healthy retina','mild retinopathy','proliferative retinopathy'});
ylabel('Diagnosis time (s)');
legend('non-urgent','urgent','Box','off');
set(gca,'Box','off');
set(gca,'FontSize',fontSize);
set(gca,'FontName',fontName);
print('../figures/retinopathy_diagnosistime.tiff','-dtiff','-r400');

% Stats
dataTable = array2table([squeeze(meanRTByCond(toInclude,1,:)) squeeze(meanRTByCond(toInclude,2,:)) squeeze(meanRTByCond(toInclude,3,:))]);

condNames = {'healthy, non-urgent', 'healthy, urgent', 'weak, non-urgent', 'weak, urgent', 'strong, non-urgent', 'strong, urgent'};
figure();
[nbp, stats] = notBoxPlot(table2array(dataTable));
formatNBP(nbp);
display('Median RT Stats');
for i = 1:length(condNames)
    disp([condNames{i} ' ' num2str(stats(i).mu) ', 95% CI [' num2str(stats(i).mu - stats(i).interval) ', '  num2str(stats(i).mu + stats(i).interval) ']']);
end
close(gcf);

retina = categorical({'healthy'; 'healthy'; 'mild'; 'mild'; 'severe'; 'severe'});
urgency = categorical({'non-urgent'; 'urgent';'non-urgent';'urgent';'non-urgent';'urgent'});
withinDesignTable = table(retina, urgency);
rm = fitrm(dataTable, 'Var1-Var6 ~ 1', 'WithinDesign', withinDesignTable);
ranovaTable = ranova(rm, 'WithinModel', 'retina * urgency');
display(ranovaTable);

disp('RT Partial eta-squared');
disp(ranovaTable.SumSq(3)/(ranovaTable.SumSq(3) + ranovaTable.SumSq(4)));
disp(ranovaTable.SumSq(5)/(ranovaTable.SumSq(5) + ranovaTable.SumSq(6)));
disp(ranovaTable.SumSq(7)/(ranovaTable.SumSq(7) + ranovaTable.SumSq(8)));
disp('RT Generalized eta-squared');
disp(ranovaTable.SumSq(3)/(ranovaTable.SumSq(2) + ranovaTable.SumSq(3) + ranovaTable.SumSq(4)));
disp(ranovaTable.SumSq(5)/(ranovaTable.SumSq(2) + ranovaTable.SumSq(5) + ranovaTable.SumSq(6)));
disp(ranovaTable.SumSq(7)/(ranovaTable.SumSq(2) + ranovaTable.SumSq(7) + ranovaTable.SumSq(8)));

%% Fig 1c: Performance
% Goal: to show that participants did the task reasonably well

thisData = [squeeze(mean(meanFalseAlarmByCond(toInclude,:),1)); squeeze(mean(meanHitRateByCondHard(toInclude,:),1)); squeeze(mean(meanHitRateByCondEasy(toInclude,:),1))]; 
thisSD = [squeeze(std(meanFalseAlarmByCond(toInclude,:),[],1)); squeeze(std(meanHitRateByCondHard(toInclude,:),[],1)); squeeze(std(meanHitRateByCondEasy(toInclude,:),[],1))]; 
thisCS = tVal * thisSD ./ sqrt(length(toInclude));

makefigure(9,7);
bg = bar(thisData); hold on;
% Add error bars
for i = 1:size(thisData, 2)
    xPos = bg(i).XEndPoints;
    errorbar(xPos, thisData(:,i), thisCS(:,i), 'k', 'linestyle', 'none', 'CapSize', 10,'LineWidth',1);
end
yline(0.5,'LineStyle','--','LineWidth',lineWidth);
xticklabels({'healthy retina','mild retinopathy','proliferative retinopathy'});
ylabel('Diagnosis likelihood');
legend('non-urgent','urgent','Box','off','Location','NorthWest');

text(-0.15,-0.07,'"Healthy"','FontSize',fontSize,'Units','normalized');
text(-0.15,1.07,'"Unhealthy"','FontSize',fontSize,'Units','normalized');

set(gca,'Box','off');
set(gca,'FontSize',fontSize);
set(gca,'FontName',fontName);

print('../figures/retinopathy_diagnossislikelihood.tiff','-dtiff','-r400');

% Stats
dataTable = array2table([meanFalseAlarmByCond(toInclude,:) meanHitRateByCondHard(toInclude,:) meanHitRateByCondEasy(toInclude,:)]);

condNames = {'healthy, non-urgent', 'healthy, urgent', 'weak, non-urgent', 'weak, urgent', 'strong, non-urgent', 'strong, urgent'};
figure();
[nbp, stats] = notBoxPlot(table2array(dataTable));
formatNBP(nbp);
display('Diagnosis Likelihood Stats');
for i = 1:length(condNames)
    disp([condNames{i} ' ' num2str(stats(i).mu) ', 95% CI [' num2str(stats(i).mu - stats(i).interval) ', '  num2str(stats(i).mu + stats(i).interval) ']']);
end
close(gcf);

retina = categorical({'healthy'; 'healthy'; 'mild'; 'mild'; 'severe'; 'severe'});
urgency = categorical({'non-urgent'; 'urgent';'non-urgent';'urgent';'non-urgent';'urgent'});
withinDesignTable = table(retina, urgency);

rm = fitrm(dataTable, 'Var1-Var6 ~ 1', 'WithinDesign', withinDesignTable);
ranovaTable = ranova(rm, 'WithinModel', 'retina * urgency');
display(ranovaTable);

disp('Diagnosis Partial eta-squared');
disp(ranovaTable.SumSq(3)/(ranovaTable.SumSq(3) + ranovaTable.SumSq(4)));
disp(ranovaTable.SumSq(5)/(ranovaTable.SumSq(5) + ranovaTable.SumSq(6)));
disp(ranovaTable.SumSq(7)/(ranovaTable.SumSq(7) + ranovaTable.SumSq(8)));
disp('Diagnosis Generalized eta-squared');
disp(ranovaTable.SumSq(3)/(ranovaTable.SumSq(2) + ranovaTable.SumSq(3) + ranovaTable.SumSq(4)));
disp(ranovaTable.SumSq(5)/(ranovaTable.SumSq(2) + ranovaTable.SumSq(5) + ranovaTable.SumSq(6)));
disp(ranovaTable.SumSq(7)/(ranovaTable.SumSq(2) + ranovaTable.SumSq(7) + ranovaTable.SumSq(8)));

%% Exploratory analysis: RT by decision type and outcome

thisData = squeeze(mean(rtByDecisionAndRetina(toInclude,:,:),1));

thisSD = squeeze(std(rtByDecisionAndRetina(toInclude,:,:),[],1));
thisCS = tVal * thisSD ./ sqrt(length(toInclude));

makefigure(9,7);
bg = bar(thisData); hold on;
% Add error bars
for i = 1:size(thisData, 2)
    xPos = bg(i).XEndPoints;
    errorbar(xPos, thisData(:,i), thisCS(:,i), 'k', 'linestyle', 'none', 'CapSize', 10,'LineWidth',1);
end
xticklabels({'healthy retina','mild retinopathy','proliferative retinopathy'});
ylabel('Median response time (s)');
legend('negative diagnosis','positive diagnosis','Box','off','Location','NorthWest');

set(gca,'Box','off');
set(gca,'FontSize',fontSize);
set(gca,'FontName',fontName);

print('../figures/retinopathy_rtbydiagnosis.tiff','-dtiff','-r400');

dataTable = array2table([squeeze(rtByDecisionAndRetina(toInclude,1,:)) squeeze(rtByDecisionAndRetina(toInclude,2,:)) squeeze(rtByDecisionAndRetina(toInclude,3,:))]);

condNames = {'healthy, negative', 'healthy, positive', 'weak, negative', 'weak, positive', 'strong, negative', 'strong, positive'};
figure();
[nbp, stats] = notBoxPlot(table2array(dataTable));
formatNBP(nbp);
display('Diagnosis Likelihood Stats');
for i = 1:length(condNames)
    disp([condNames{i} ' ' num2str(stats(i).mu) ', 95% CI [' num2str(stats(i).mu - stats(i).interval) ', '  num2str(stats(i).mu + stats(i).interval) ']']);
end
close(gcf);

retina = categorical({'healthy'; 'healthy'; 'mild'; 'mild'; 'severe'; 'severe'});
diagnosis = categorical({'negative'; 'positive';'negative';'positive';'negative';'positive'});
withinDesignTable = table(retina, diagnosis);

rm = fitrm(dataTable, 'Var1-Var6 ~ 1', 'WithinDesign', withinDesignTable);
ranovaTable = ranova(rm, 'WithinModel', 'retina * diagnosis');
display(ranovaTable);

disp('Diagnosis Partial eta-squared');
disp(ranovaTable.SumSq(3)/(ranovaTable.SumSq(3) + ranovaTable.SumSq(4)));
disp(ranovaTable.SumSq(5)/(ranovaTable.SumSq(5) + ranovaTable.SumSq(6)));
disp(ranovaTable.SumSq(7)/(ranovaTable.SumSq(7) + ranovaTable.SumSq(8)));
disp('Diagnosis Generalized eta-squared');
disp(ranovaTable.SumSq(3)/(ranovaTable.SumSq(2) + ranovaTable.SumSq(3) + ranovaTable.SumSq(4)));
disp(ranovaTable.SumSq(5)/(ranovaTable.SumSq(2) + ranovaTable.SumSq(5) + ranovaTable.SumSq(6)));
disp(ranovaTable.SumSq(7)/(ranovaTable.SumSq(2) + ranovaTable.SumSq(7) + ranovaTable.SumSq(8)));

%% Fig 2: ERPs for each diagnosis (negative, positive)
% Goal: to show that a positive diagnosis elicits a clear CPP and to
% determine a good time window and location for the other analyses

% Step1: Cluster-based permutation testing on the grand average to
% determine the analysis window for the main analysis (uncomment to run)
%
% ERPs
% cpp = squeeze(respByDiagnosis(toInclude,2,:,:));
% load('neighbours.mat','neighbours');
% clusterInfo = doPermTest2(cpp,0.05,neighbours,chanlocs);
% Cluster results:
% Cluster 1: [-944 to -4] at P8, p < .001, d = 1.32
% Cluster 2: [-872 12] at F8, p < .001, d = 1.01 (not used)
%
% Laplacians
% cpp = squeeze(respByDiagnosis(toInclude,2,:,:));
% load('neighbours.mat','neighbours');
% clusterInfo = doPermTest2(cpp,0.05,neighbours,chanlocs);
% Cluster results:
% Cluster 1: [-576 to -12] at P8, p < .001, d = 0.9743
% Cluster 2: [-88 8] at FC1, p < .001, d = -1.5405 (not used)


if doLaplacian
    channelS = 'P8';
    topoMS = [-576 -12]; % In ms
else
    channelS = 'P8';
    topoMS = [-944 -4]; % In ms
end

topoPnts = dsearchn(respTimes',topoMS'); % Index
% Get indices for target channel and its cluster neighbours
channelI = eeg_decodechan(chanlocs,channelS);
neighbI = find(strcmp(channelS,{neighbours.label}));
channelIs = [channelI eeg_chaninds(chanlocs,neighbours(neighbI).neighblabel)];

% Make means for plotting
theseMeans = squeeze(mean(respByDiagnosis(toInclude,:,:,:),1));
diagnosisERPScores = mean(mean(respByDiagnosis(toInclude,:,channelIs,topoPnts(1):topoPnts(2)),4),3);
meanTopos = mean(theseMeans(:,:,topoPnts(1):topoPnts(2)),3); % DR diagnoses only

makefigure(18,7);
subplot(2,4,1:4);
erpPlot = plot(respTimes,squeeze(mean(theseMeans(:,channelIs,:),2)),'LineWidth',lineWidth); hold on;
erpPlot(1).Color = 'black';
erpPlot(2).Color = 'black';
erpPlot(1).LineStyle = ':';
xlabel('Time (ms)');
if doLaplacian
    ylabel('CSD \muV/cm^2');
else
    ylabel('Voltage (\muV)');
end
xlim([-1200 0]);
areaAlpha = 0.4;
plot(topoMS,(gca().YLim(1)+0.02*diff(gca().YLim))*[1 1],'Color',[0,0,0,areaAlpha],'LineWidth',3)
legend(erpPlot,{'negative diagnosis','positive diagnosis'},'Location','NorthWest','Box','off');
text(gca().XLim(1),gca().YLim(2),'   P8, CP6','FontSize',8);
%text(-0.1,1,'(a)','Units','normalized','FontSize',12);
set(gca,'Box','off');
set(gca,'FontSize',fontSize);
set(gca,'FontName',fontName);
set(gca,'LineWidth',lineWidth);

% Topo plots
subplot(2,4,5:6);

if doLaplacian
    mapLimit = 8;
else
    mapLimit = 2;
end
tp = topoplot(meanTopos(1,:),chanlocs,'electrodes','off','maplimits',[-mapLimit,mapLimit],'headrad','rim','shading','interp','whitebk','on','style','fill');
tp.Parent.XLim = [-0.6 0.6];
tp.Parent.YLim = [-0.6 0.6];
colormap(myColormap);
c = colorbar();
if doLaplacian
    c.Label.String = 'CSD \muV/cm^2';
else
    c.Label.String = 'Voltage (\muV)';
end

title('negative','FontWeight','normal');
%text(-0.1,1,'(b)','Units','normalized','FontSize',12);
set(gca,'Box','off');
set(gca,'FontSize',fontSize);
set(gca,'FontName',fontName);
set(gca,'LineWidth',lineWidth);

subplot(2,4,7:8);
tp = topoplot(meanTopos(2,:),chanlocs,'electrodes','off','maplimits',[-mapLimit,mapLimit],'headrad','rim','shading','interp','whitebk','on','style','fill');
tp.Parent.XLim = [-0.6 0.6];
tp.Parent.YLim = [-0.6 0.6];
colormap(myColormap);
c = colorbar();
if doLaplacian
    c.Label.String = 'CSD \muV/cm^2';
else
    c.Label.String = 'Voltage (\muV)';
end
title('positive','FontWeight','normal');
%text(-0.1,1,'(c)','Units','normalized','FontSize',12);
set(gca,'Box','off');
set(gca,'FontSize',fontSize);
set(gca,'FontName',fontName);
set(gca,'LineWidth',lineWidth);

if doLaplacian
print('../figures/retinopathy_lapbydiagnosis.tiff','-dtiff','-r400');
else
print('../figures/retinopathy_erpsbydiagnosis.tiff','-dtiff','-r400');
end

%% Fig 3 - Correlation between RT and CPP
% Goal: Conceptual replication of Yau et al. (2021)

theseColours = brewermap(2,'Dark2');

makefigure(9,7);
s1 = scatter(meanRTByDiagnosis(toInclude,1),diagnosisERPScores(:,1),8,theseColours(1,:),'filled');
xlabel('Median RT (s)');
if doLaplacian
ylabel('CPP amplitude (\muV/cm^2)');
else
ylabel('CPP amplitude (\muV)');
end
% r1 = refline();
% r1.Color = s1.CData;
hold on;
s2 = scatter(meanRTByDiagnosis(toInclude,2),diagnosisERPScores(:,2),8,theseColours(2,:),'filled');
r = refline();
% r.Color = 'r';
r(1).Color = s1.CData;
r(2).Color = s2.CData;
r(1).LineWidth = lineWidth;
r(2).LineWidth = lineWidth;
legend(r,{'negative diagnosis','positive diagnosis'},'Box','off');
set(gca,'Box','off');
set(gca,'FontSize',fontSize);
set(gca,'FontName',fontName);
set(gca,'LineWidth',lineWidth);
if doLaplacian
    print('../figures/retinopathy_laprtcorrelation.tiff','-dtiff','-r400');
else
    print('../figures/retinopathy_cpprtcorrelation.tiff','-dtiff','-r400');
end

% Stats
disp('Correlation: Negative diagnoses')
[r,p] = corr(meanRTByDiagnosis(toInclude,1),diagnosisERPScores(:,1))
disp('Correlation: Positive diagnoses')
[r,p] = corr(meanRTByDiagnosis(toInclude,2),diagnosisERPScores(:,2))

%% Fig 4: ERPs Split by evidence strength + urgency

topoTitles = {'weak, non-urgent','weak, urgent'; 'strong, non-urgent', 'strong, urgent'};
disp('Trial Count for ERPs');
for i = 1:2
    for j = 1:2
        disp([topoTitles{i,j} ', M=' num2str(mean(respByStrenAndUrgCount(:,i,j),1)) ', SD= ' num2str(std(respByStrenAndUrgCount(:,i,j),[],1)) ]);
    end
end

if doLaplacian
    channelS = 'P8';
    topoMS = [-576 -12]; % In ms
else
    channelS = 'P8';
    topoMS = [-944 -4]; % In ms
end

channelI = eeg_decodechan(chanlocs,channelS);
neighbI = find(strcmp(channelS,{neighbours.label}));
channelIs = [channelI eeg_chaninds(chanlocs,neighbours(neighbI).neighblabel)];

if doLaplacian
    mapLimit = 12;
else
mapLimit = 4;
end
theseMeans = squeeze(mean(respByStrenAndUrg(toInclude,:,:,:,:),1));
topoPnts = dsearchn(respTimes',topoMS');

meanTopos = mean(theseMeans(:,:,:,topoPnts(1):topoPnts(2)),4);

topoOrder = [5 6; 7 8];

myLineColours = flip(brewermap(2,'Set1'),1);
lineStyles = {':','-'};

makefigure(18,9);
for i = 1:2

    
    for j = 1:2

        whichColor = myLineColours(i,:);
        whichLineStyle = lineStyles{j};

        subplot(2,4,1:4);
        erpPlot(i,j) = plot(respTimes,squeeze(mean(theseMeans(i,j,channelIs,:),3)),'Color',whichColor,'LineStyle',whichLineStyle,'LineWidth',lineWidth); hold on;
        xlabel('Time (ms)');
        if doLaplacian
            ylabel('CSD (\muV/cm^2)');
        else
            ylabel('Voltage (\muV)');
        end
        xlim([-1200 0]);
        areaAlpha = 0.4;        
        if i==2 && j == 2
            plot(topoMS,(gca().YLim(1)+0.02*diff(gca().YLim))*[1 1],'Color',[0,0,0,areaAlpha],'LineWidth',3)
            legend(erpPlot',{'weak, non-urgent','weak, urgent','strong, non-urgent','strong, urgent'},'Location','NorthWest','Box','off');
            text(gca().XLim(1),gca().YLim(2),'   P8, CP6','FontSize',8);
            % text(-0.1,1,'(a)','Units','normalized','FontSize',12);
        end

        set(gca,'Box','off');
        set(gca,'FontSize',fontSize);
        set(gca,'FontName',fontName);
        set(gca,'LineWidth',lineWidth);

        subplot(2,4,topoOrder(i,j));
        tp = topoplot(squeeze(meanTopos(i,j,:)),chanlocs,'maplimits',[-mapLimit,mapLimit],'electrodes','off','headrad','rim','shading','interp','whitebk','on','style','fill');
        tp.Parent.XLim = [-0.6 0.6];
        tp.Parent.YLim = [-0.6 0.6];
        colormap(myColormap);
        title(topoTitles{i,j},'FontWeight','normal');
        c = colorbar();
        if doLaplacian
        c.Label.String = 'Voltage (\muV/cm^2)';
        else
        c.Label.String = 'Voltage (\muV)';
        end
        % text(-0.1,1,'(c)','Units','normalized','FontSize',12);
        set(gca,'Box','off');
        set(gca,'FontSize',fontSize);
        set(gca,'FontName',fontName);
        set(gca,'LineWidth',lineWidth);
    end

end

if doLaplacian
    print('../figures/retinopathy_lapbystrengthandurgency.tiff','-dtiff','-r400');
else
    print('../figures/retinopathy_erpsbystrengthandurgency.tiff','-dtiff','-r400');
end

% Stats

condNames = {'weak, non-urgent','weak, urgent', 'strong, non-urgent', 'strong, urgent'};

erpScores = mean(mean(respByStrenAndUrg(toInclude,:,:,channelIs,topoPnts(1):topoPnts(2)),5),4);
dataTable = array2table([squeeze(erpScores(:,1,1)) squeeze(erpScores(:,1,2)) squeeze(erpScores(:,2,1)) squeeze(erpScores(:,2,2))]);

makefigure(9,7);
[nbp, stats] = notBoxPlot(table2array(dataTable),'interval','tinterval');

display('CPP Stats');
for i = 1:4
disp([condNames{i} ' ' num2str(stats(i).mu) ', 95% CI [' num2str(stats(i).mu - stats(i).interval) ', '  num2str(stats(i).mu + stats(i).interval) ']']);
end

formatNBP(nbp);
xticklabels(condNames);
if doLaplacian
    ylabel('CPP amplitude (\muV/cm^2)');
else
    ylabel('CPP amplitude (\muV)');
end

urgency = categorical({'non-urgent'; 'urgent';' non-urgent'; 'urgent'});
strength = categorical({'weak'; 'weak'; 'strong'; 'strong'});
withinDesignTable = table(urgency, strength);
rm = fitrm(dataTable, 'Var1-Var4 ~ 1', 'WithinDesign', withinDesignTable);
ranovaTable = ranova(rm, 'WithinModel', 'urgency * strength');

disp(ranovaTable);

disp('CPP Partial eta-squared');
disp(ranovaTable.SumSq(3)/(ranovaTable.SumSq(3) + ranovaTable.SumSq(4)));
disp(ranovaTable.SumSq(5)/(ranovaTable.SumSq(5) + ranovaTable.SumSq(6)));
disp(ranovaTable.SumSq(7)/(ranovaTable.SumSq(7) + ranovaTable.SumSq(8)));
disp('CPP Generalized eta-squared');
disp(ranovaTable.SumSq(3)/(ranovaTable.SumSq(2) + ranovaTable.SumSq(3) + ranovaTable.SumSq(4)));
disp(ranovaTable.SumSq(5)/(ranovaTable.SumSq(2) + ranovaTable.SumSq(5) + ranovaTable.SumSq(6)));
disp(ranovaTable.SumSq(7)/(ranovaTable.SumSq(2) + ranovaTable.SumSq(7) + ranovaTable.SumSq(8)));

if doLaplacian
    print('../figures/retinopathy_lapscores.tiff','-dtiff','-r400');
else
    print('../figures/retinopathy_cppscores.tiff','-dtiff','-r400');
end