clc;clear;
[beh,head,beh_raw]=xlsread(study_path('Result/Behavior_result/SPSSdata/behavior_ allscale_61original.xlsx'));
Abondon_recent = cell2mat(beh_raw(2:end,36));
Abondon_remote = cell2mat(beh_raw(2:end,37));

SCL = cell2mat(beh_raw(2:end,32));

NT_recent = cell2mat(beh_raw(2:end,43));
NT_remote = cell2mat(beh_raw(2:end,45));

Recall_recent = cell2mat(beh_raw(2:end,42));
Recall_remote = cell2mat(beh_raw(2:end,44));


Sscore = cell2mat(beh_raw(2:end,35))-cell2mat(beh_raw(2:end,39));

Sscore_recent = cell2mat(beh_raw(2:end,47));
Sscore_remote = cell2mat(beh_raw(2:end,46));


Sscore_recent_s = Sscore_recent(1:40);
Sscore_remote_s = Sscore_remote(1:40);
Sscore_recent_c = Sscore_recent(41:61);
Sscore_remote_c = Sscore_remote(41:61);

LTD_baseline = cell2mat(beh_raw(2:end,56));
LTD_baseline_stress = LTD_baseline(1:40);
LTD_baseline_control = LTD_baseline(41:61);

LTD_NT = cell2mat(beh_raw(2:end,55));
LTD_NT_stress = LTD_NT(1:40);

[h,p1,ci,stats] = ttest2(LTD_baseline_stress,LTD_baseline_control);
[h,p2,ci,stats] = ttest2(LTD_baseline_control,LTD_NT_stress);


cd(study_path('GPPI'));
stress=importdata("sublist_stressgroup.txt");
control=importdata("sublist_controlgroup.txt");

%% ----------------------------------Bar graph--------------------------
meanData = [mean(Abondon_recent),mean(Abondon_remote);mean(NT_recent),mean(NT_remote)];
DataA = cat(1,Abondon_recent',Abondon_remote');
DataB = cat(1,NT_recent',NT_remote');


CList = [248, 188, 168; 178, 164, 201;]./255;
CList = CList([1,2],:);

% X-axis labels
NameList = {'Baseline','Suppresion'};

hold on
% Plot bars ---------------------------------------------------------------
barHdl = bar(meanData,'EdgeColor','none','FaceAlpha',.5,'BarWidth',.7);
% Set the color palette
barHdl(1).FaceColor = CList(1,:);
barHdl(2).FaceColor = CList(2,:);




XA = barHdl(1).XEndPoints.'*ones(1,size(DataA,2));
scatter(XA(:),DataA(:),20,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',CList(1,:),'YJitter','rand','YJitterWidth',0.05)

XB = barHdl(2).XEndPoints.'*ones(1,size(DataB,2));
scatter(XB(:),DataB(:),20,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',CList(2,:),'YJitter','rand','YJitterWidth',0.05)

errorbar(barHdl(1).XEndPoints,meanData(:,1),std(DataA,0,2)/sqrt(61),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')
errorbar(barHdl(2).XEndPoints,meanData(:,2),std(DataB,0,2)/sqrt(61),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')


ax = gca;
ax.XTick = 1:length(barHdl(1).XEndPoints);
ax.XTickLabel = NameList(:);
ax.FontName = 'Arial';
ax.FontWeight = 'bold';
ax.FontSize = 11;

ax.YLabel.String = 'Memory accuracy';
ax.YLabel.FontSize = 15;
ax.YLim = [0.6,1.00];
ax.YTickLabel = {'60%','65%','70%','75%','80%','85%','90%','95%','100%'};
% ax.LineWidth = 1.5;
% ax.TickDir = 'out';
%
% cd(study_path('pictures'));
% saveas(gca,'behavioral_NT_effect.jpg')

%% -------------------------------Bar graph2--------------------------
beh1 = Sscore;
meanData = [mean(beh1)];
disp(meanData)

Data = cell(2,1);
Data{1} = beh1;



CList = [190, 219, 237]./255;

% X-axis labels

hold on
% Plot bars ---------------------------------------------------------------
figure('visible','on','position',[350,200,800,550]);

hold on

for i = 1:length(meanData)
    b = bar(i,meanData(i),0.5,'stacked');
    set(b(1),'facecolor',CList(i,:))
    XA = b(1).XEndPoints.'*ones(1,size(Data{i},1));
    scatter(XA(:),Data{i},200,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',CList(i,:),'XJitter','rand','XJitterWidth',0.15)
    errorbar(b(1).XEndPoints,meanData(i),std(Data{i}',0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')
end

% ylim([0.4 0.7])
box off%%add boardline
grid off%%add gridline
axis on%%add axis

ax = gca;


set(gca,'XTick',[1:length(meanData)]);

set(gca,'XTickLabel','');


set(gca,'FontSize',12,'Fontname','Cambria','FontWeight','bold');

% set(gca,'YLim',[0 1]);

ylabel('Suppresion score','Fontname','Cambria','FontSize',18)

% ax.YTickLabel = {'-30%','-20%','-10%','0%','10%','20%','30%','40%','50%'};

set(gca, 'FontSize', 20);
% legend(NameList,'Location','NorthEast');
% title(['interaction effect=',num2str(timegroupP(roi))])
set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'off', ...                        % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
ax = gca;
ax.LineWidth = 1.5;

%% -------------------------------Bar graph3--------------------------

beh1 = Sscore_recent; beh2 = Sscore_remote;
meanData = [mean(beh1),mean(beh2)];
disp(meanData)

Data = cell(2,1);
Data{1} = beh1;Data{2} = beh2;



CList = [249, 192, 173;183, 169, 204]./255;

% X-axis labels

hold on
% Plot bars ---------------------------------------------------------------
figure('visible','on','position',[350,200,800,550]);

hold on
NameList = {'Recent','Remote'};

for i = 1:length(meanData)
    b = bar(i,meanData(i),0.5,'stacked');
    set(b(1),'facecolor',CList(i,:))
    XA = b(1).XEndPoints.'*ones(1,size(Data{i},1));
    scatter(XA(:),Data{i},200,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',CList(i,:),'XJitter','rand','XJitterWidth',0.15)
    errorbar(b(1).XEndPoints,meanData(i),std(Data{i}',0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')
end

% ylim([0.4 0.7])
box off%%add boardline
grid off%%add gridline
axis on%%add axis

ax = gca;


set(gca,'XTick',[1:length(meanData)]);

set(gca,'XTickLabel',NameList);


set(gca,'FontSize',30,'Fontname','Cambria','FontWeight','bold');

% set(gca,'YLim',[0 1]);

ylabel('')

ax.YTickLabel = {'-80%','-60%','-40%','-20%','0%','20%','40%','60%','80%'};

% legend(NameList,'Location','NorthEast');
% title(['interaction effect=',num2str(timegroupP(roi))])
set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'off', ...                        % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
ax = gca;
ax.LineWidth = 1.5;



%% -------------Bar graph 4------------------------------------------------
beh1 = SCL(41:61);beh2 = SCL(1:40);
meanData = [mean(beh1),mean(beh2)];
disp(meanData)

Data = cell(2,1);
Data{1} = beh1;Data{2} = beh2;



CList = [152, 215, 184;247, 152, 150]./255;

% X-axis labels
NameList = {'Control','Stress'};

hold on
% Plot bars ---------------------------------------------------------------
figure('visible','on','position',[350,200,800,550]);

hold on
% x = [0.5,0.8];
for i = 1:length(meanData)
    b = bar(i,meanData(i),0.5,'stacked');
    set(b(1),'facecolor',CList(i,:))
    XA = b(1).XEndPoints.'*ones(1,size(Data{i},1));
    scatter(XA(:),Data{i},200,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',CList(i,:),'XJitter','rand','XJitterWidth',0.15)
    errorbar(b(1).XEndPoints,meanData(i),std(Data{i}',0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')
end

% ylim([0.4 0.7])
box off%%add boardline
grid off%%add gridline
axis on%%add axis

ax = gca;


set(gca,'XTick',[1:length(meanData)]);

set(gca,'XTickLabel',NameList);


set(gca,'FontSize',12,'Fontname','Cambria','FontWeight','bold');

% set(gca,'YLim',[0 1]);

ylabel('SCL90','Fontname','Cambria','FontSize',18)

% set(gca,'YTickLabel', {'-40%','-30%','-20%','-10%','0%','10%','20%','30%','40%','50%'});
% set(gca,'YTickLabel', {'-40%','-20%','0%','20%','40%','60%'}); %for Sscore
% set(gca,'YTickLabel', {'-60%','-40%','-20%','0%','20%','40%','60%','80%'});

set(gca, 'FontSize', 20);
% legend(NameList,'Location','NorthEast');
% title(['interaction effect=',num2str(timegroupP(roi))])
set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'off', ...                       % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
ax = gca;
ax.LineWidth = 1.5;
% axis square;
% axis([0, 1, 0, 20])
cd(study_path('pictures'));
saveas(gca,'SCL90.png')
%% Bar graph for ANOVA
% beh1=NT_recent(41:61); beh2=NT_remote(41:61);
% beh3=NT_recent(1:40) ; beh4=NT_remote(1:40);
beh1=Abondon_recent(41:61); beh2=Abondon_remote(41:61);
beh3=Abondon_recent(1:40) ; beh4=Abondon_remote(1:40);
meanData = [mean(beh1),mean(beh2);mean(beh3),mean(beh4)];

DataA = cat(1,beh1',beh2');
DataB = cat(1,beh3',beh4');


CList = [248, 188, 168; 178, 164, 201]./255;
CList = CList([1,2],:);

% X-axis labels
NameList = {'Control','Stress'};

hold on
% Plot bars ---------------------------------------------------------------
barHdl = bar(meanData,'EdgeColor','none','FaceAlpha',.5,'BarWidth',.7);
% Set the color palette
barHdl(1).FaceColor = CList(1,:);
barHdl(2).FaceColor = CList(2,:);

XA1 = barHdl(1).XEndPoints(1).'*ones(1,size(beh1,1));
scatter(XA1(:),beh1(:),120,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',CList(1,:),'XJitter','density','XJitterWidth',0.15)
XA2 = barHdl(1).XEndPoints(2).'*ones(1,size(beh3,1));
scatter(XA2(:),beh3(:),120,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',CList(1,:),'XJitter','density','XJitterWidth',0.15)

XB1 = barHdl(2).XEndPoints(1).'*ones(1,size(beh2,1));
scatter(XB1(:),beh2(:),120,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',CList(2,:),'XJitter','density','XJitterWidth',0.15)
XB2 = barHdl(2).XEndPoints(2).'*ones(1,size(beh4,1));
scatter(XB2(:),beh4(:),120,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',CList(2,:),'XJitter','density','XJitterWidth',0.15)

errorbar(barHdl(1).XEndPoints(1),meanData(1,1),std(beh1',0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')
errorbar(barHdl(1).XEndPoints(2),meanData(2,1),std(beh3',0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')
errorbar(barHdl(2).XEndPoints(1),meanData(1,2),std(beh2',0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')
errorbar(barHdl(2).XEndPoints(2),meanData(2,2),std(beh4',0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')

% scatter(barHdl(1).XEndPoints, meanData(:,1), 200, 'r', 'filled', 'MarkerEdgeColor', 'k', 'LineWidth', 1.5)
% scatter(barHdl(2).XEndPoints, meanData(:,2), 200, 'r', 'filled', 'MarkerEdgeColor', 'k', 'LineWidth', 1.5)

ax = gca;
ax.XTick = 1:length(barHdl(1).XEndPoints);
ax.XTickLabel = NameList(:);

ax1.YLabel.Position = [5 1.4 -1];
ax.LineWidth = 1.5;
ax.TickDir = 'out';
ax.YLim = [0,1.05];
ylabel('Memory accuracy','Fontname','Cambria','FontSize',18)

% set(gca,'YTickLabel', {'0','20%','40%','60%','80%','100%'});

set(gca, 'FontSize', 20,'FontName','Cambria','FontWeight','bold');
% legend(NameList,'Location','NorthEast');
% title(['interaction effect=',num2str(timegroupP(roi))])
set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'off', ...                       % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
ax = gca;
ax.LineWidth = 1.5;


% cd(study_path('pictures'));
% saveas(gca,'NBS_FC_mean_ANOVA_neo_MTL.jpg')
%% Bar graph for Sscore
beh1=Sscore_recent(41:61);beh2=Sscore_remote(41:61);
beh3=Sscore_recent(1:40);beh4=Sscore_remote(1:40);
meanData = [mean(beh1),mean(beh2);mean(beh3),mean(beh4)];

DataA = cat(1,beh1',beh2');
DataB = cat(1,beh3',beh4');


CList = [248, 188, 168; 178, 164, 201]./255;
CList = CList([1,2],:);

% X-axis labels
NameList = {'Control','Stress'};

hold on
% Plot bars ---------------------------------------------------------------
barHdl = bar(meanData,'EdgeColor','none','FaceAlpha',.5,'BarWidth',.7);
% Set the color palette
barHdl(1).FaceColor = CList(1,:);
barHdl(2).FaceColor = CList(2,:);

XA1 = barHdl(1).XEndPoints(1).'*ones(1,size(beh1,1));
scatter(XA1(:),beh1(:),50,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',CList(1,:),'XJitter','density','XJitterWidth',0.15)
XA2 = barHdl(1).XEndPoints(2).'*ones(1,size(beh3,1));
scatter(XA2(:),beh3(:),50,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',CList(1,:),'XJitter','density','XJitterWidth',0.15)

XB1 = barHdl(2).XEndPoints(1).'*ones(1,size(beh2,1));
scatter(XB1(:),beh2(:),50,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',CList(2,:),'XJitter','density','XJitterWidth',0.15)
XB2 = barHdl(2).XEndPoints(2).'*ones(1,size(beh4,1));
scatter(XB2(:),beh4(:),50,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',CList(2,:),'XJitter','density','XJitterWidth',0.15)

errorbar(barHdl(1).XEndPoints(1),meanData(1,1),std(beh1',0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')
errorbar(barHdl(1).XEndPoints(2),meanData(2,1),std(beh3',0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')
errorbar(barHdl(2).XEndPoints(1),meanData(1,2),std(beh2',0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')
errorbar(barHdl(2).XEndPoints(2),meanData(2,2),std(beh4',0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')

ax = gca;
ax.XTick = 1:length(barHdl(1).XEndPoints);
ax.XTickLabel = NameList(:);

ax1.YLabel.Position = [5 1.4 -1];
ax.LineWidth = 1.5;
ax.TickDir = 'out';
% ax.YLim = [0,1.05];
ylabel('','Fontname','Cambria','FontSize',18)

% set(gca,'YTickLabel', {'0','20%','40%','60%','80%','100%'});

set(gca, 'FontSize', 20,'FontName','Cambria','FontWeight','bold');
% legend(NameList,'Location','NorthEast');
% title(['interaction effect=',num2str(timegroupP(roi))])
set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'off', ...                        % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
ax = gca;
ax.LineWidth = 1.5;


% cd(study_path('pictures'));
% saveas(gca,'NBS_FC_mean_ANOVA_neo_MTL.jpg')

%% Bargraph for t_value of Sscore
[~,~,~,T_remote_s] = ttest(Sscore_remote_s);
[~,~,~,T_recent_s] = ttest(Sscore_recent_s);
[~,~,~,T_remote_c] = ttest(Sscore_remote_c);
[~,~,~,T_recent_c] = ttest(Sscore_recent_c);

df = 39; alpha = 0.05;
t_value_39 = tinv(1 - alpha/2, df);

df = 20; alpha = 0.05;
t_value_20 = tinv(1 - alpha/2, df);

meanData = [T_recent_c.tstat,T_remote_c.tstat;...
    T_recent_s.tstat,T_remote_s.tstat];

CList = [248, 188, 168; 178, 164, 201]./255;
CList = CList([1,2],:);

% X-axis labels
NameList = {'Control','Stress'};

hold on
% Plot bars ---------------------------------------------------------------
barHdl = bar(meanData,'EdgeColor','none','FaceAlpha',.5,'BarWidth',.7);
% Set the color palette
barHdl(1).FaceColor = CList(1,:);
barHdl(2).FaceColor = CList(2,:);

plot([barHdl(1).XEndPoints(1)-0.1,barHdl(1).XEndPoints(1)+0.1],[t_value_20,t_value_20],'LineWidth', 2, 'Color', 'black')
plot([barHdl(1).XEndPoints(2)-0.1,barHdl(1).XEndPoints(2)+0.1],[t_value_39,t_value_39],'LineWidth', 2, 'Color', 'black')
plot([barHdl(2).XEndPoints(1)-0.1,barHdl(2).XEndPoints(1)+0.1],[t_value_20,t_value_20],'LineWidth', 2, 'Color', 'black')
plot([barHdl(2).XEndPoints(2)-0.1,barHdl(2).XEndPoints(2)+0.1],[t_value_39,t_value_39],'LineWidth', 2, 'Color', 'black')

ax = gca;
ax.XTick = 1:length(barHdl(1).XEndPoints);
ax.XTickLabel = NameList(:);

ax1.YLabel.Position = [5 1.4 -1];
ax.LineWidth = 1.5;
ax.TickDir = 'out';
% ax.YLim = [0,1.05];
ylabel('','Fontname','Cambria','FontSize',18)

% set(gca,'YTickLabel', {'0','20%','40%','60%','80%','100%'});
ylabel('T-value','Fontname','Cambria','FontSize',18)
set(gca, 'FontSize', 20,'FontName','Cambria','FontWeight','bold');
% legend(NameList,'Location','NorthEast');
set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'off', ...                       % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
ax = gca;
ax.LineWidth = 1.5;

%% Boxchart: overall forgeting
baseline = LTD_baseline_control;
PT = LTD_baseline_stress;
MT_and_PT = (Abondon_recent(1:40)-NT_remote(1:40))*100;
Recall_and_PT = (Abondon_recent(1:40)-Recall_remote(1:40))*100;

[~,p1,~,~] = ttest2(baseline,PT,"Tail","right");
[~,p2,~,~] = ttest(MT_and_PT,PT);
[~,p3,~,~] = ttest(Recall_and_PT,PT);
[~,p4,~,~] = ttest2(baseline,MT_and_PT);
[~,p5,~,~] = ttest2(baseline,Recall_and_PT);

data = [baseline',PT',MT_and_PT',Recall_and_PT']';
meandata = [mean(baseline'),mean(PT'),mean(MT_and_PT'),mean(Recall_and_PT')];
GroupOder = zeros(141, 1);

GroupOder (1:21) = 1;
GroupOder (22:61) = 2;
GroupOder (62:101) = 3;
GroupOder (102:141) = 4;

boxchart(GroupOder,data)
hold on
plot(meandata,'-o','Color', 'black', 'LineWidth', 2,'MarkerFaceColor', 'black')
hold off

set(gca,'XTickLabel','');


set(gca,'FontSize',12,'Fontname','Cambria','FontWeight','bold');

% set(gca,'YLim',[0 1]);

ylabel('Forgetting score','Fontname','Cambria','FontSize',18)

% ax.YTickLabel = {'-30%','-20%','-10%','0%','10%','20%','30%','40%','50%'};

set(gca, 'FontSize', 20);
% legend(NameList,'Location','NorthEast');
% title(['interaction effect=',num2str(timegroupP(roi))])
set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'off', ...                        % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
ax = gca;
ax.LineWidth = 1.5;

%% Boxchart: Sscore

beh1=Sscore_recent(41:61);beh2=Sscore_remote(41:61);
beh3=Sscore_recent(1:40);beh4=Sscore_remote(1:40);
meanData = [mean(beh1),mean(beh2),mean(beh3),mean(beh4)];
data = [beh1',beh2',beh3',beh4'];
GroupOder = zeros(122, 1);

select = beh4;
idx = isoutlier(select,'quartiles');
outliers = select(idx,:);
disp(size(outliers,1))
select(idx,:)=[];
[~,p6,~,~] = ttest(select);

GroupOder (1:21) = 1;
GroupOder (22:42) = 2;
GroupOder (43:82) = 3;
GroupOder (83:122) = 4;

idx = isoutlier(beh3,'quartiles');
outliers = beh3(idx,:);
size(outliers,1)

boxchart(GroupOder,data)
hold on
plot(meanData,'-o','Color', 'black', 'LineWidth', 2,'MarkerFaceColor', 'black')
hold off

set(gca,'XTickLabel','');


set(gca,'FontSize',12,'Fontname','Cambria','FontWeight','bold');

% set(gca,'YLim',[0 1]);

ylabel('SIF','Fontname','Cambria','FontSize',18)

% ax.YTickLabel = {'-30%','-20%','-10%','0%','10%','20%','30%','40%','50%'};

set(gca, 'FontSize', 20);
% legend(NameList,'Location','NorthEast');
% title(['interaction effect=',num2str(timegroupP(roi))])
set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'off', ...                        % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
ax = gca;
ax.LineWidth = 1.5;
%%
select = Abondon_recent(1:40);
idx = isoutlier(select,'quartiles');
outliers = select(idx,:);
disp(size(outliers,1))
select(idx,:)=[];
[~,p6,~,~] = ttest(select);

select = NT_recent(1:40);
idx = isoutlier(select,'quartiles');
outliers = select(idx,:);
disp(size(outliers,1))
select(idx,:)=[];
[~,p6,~,~] = ttest(select);

[~,p6,~,~]=ttest2(Abondon_recent,NT_recent)
