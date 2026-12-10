clc;clear;
cd(study_path('GPPI/43/43con1sym'));
load matrices.mat
con1=roi_stats_matrix;

cd(study_path('GPPI/43/43con2sym'));
load matrices.mat
con2=roi_stats_matrix;

cd(study_path('GPPI/43/43con3sym'));
load matrices.mat
con3=roi_stats_matrix;

cd(study_path('GPPI/43/43con4sym'));
load matrices.mat
con4=roi_stats_matrix;

% con3 = abs(con3);
% con4 = abs(con4);

matrix=con3-con4;
%

% matrix=matrix(1:20,21:43,:);

cd(study_path('GPPI'));
stress=importdata("sublist_stressgroup.txt");
control=importdata("sublist_controlgroup.txt");

matrix_control = matrix(:,:,control);

% matrix=matrix(:,:,stress);
matrix=matrix(:,:,stress);

[behavior,head,behavior_raw] = xlsread(study_path('Result/Behavior_result/SPSSdata/behavior_ allscale - 59new.xlsx'));

beh=cell2mat(behavior_raw(2:end,43));

%% zscore
% version = behavior_raw(2:end,2);
% beh_v1=[];beh_v2=[];
%
% for i=1:length(version)
%     if version{i}=='A'
%         beh_v1 = [beh_v1,beh(i)];
%     else
%         beh_v2 = [beh_v2,beh(i)];
%     end
% end
%
% beh_v1 = zscore(beh_v1);
% beh_v2 = zscore(beh_v2);
%
% beh_after_zscore = [];
% countA=0;
% countB=0;
%
% for i=1:length(version)
%     if version{i}=='A'
%         countA=countA+1;
%         beh_after_zscore(i) = beh_v1(countA);
%     else
%         countB=countB+1;
%         beh_after_zscore(i) = beh_v2(countB);
%     end
% end
%
% beh = beh_after_zscore';

%%
% beh=beh1-beh2;
beh_stress = beh(1:39);
beh_control = beh(40:59);
beh_ltd = cell2mat(behavior_raw(2:end,72));
beh_ltd_s = beh_ltd(1:39);

beh_selected = beh_stress;

r_matrix = ones(size(matrix,1),size(matrix,2));
p_matrix = ones(size(matrix,1),size(matrix,2));

for i=1:size(matrix,1)
    for j=1:size(matrix,2)
        matrix_temp=squeeze(matrix(i,j,:));
        [r,p]=corr(matrix_temp,beh_selected,'Type','Spearman');
        r_matrix(i,j)=r;
        p_matrix(i,j)=p;
    end
end

%% heatmap version 1
df = length(beh_selected)-1;
alpha = 0.05;
t_005 = tinv(1 - alpha/2, df);
r_005 = sqrt(t_005^2 / (t_005^2 + df));

alpha = 0.01;
t_001 = tinv(1 - alpha/2, df);
r_001 = sqrt(t_001^2 / (t_001^2 + df));

Data = r_matrix;

low_triangle = Data;
upper_triangle = Data;
upper_triangle(abs(upper_triangle)<r_005) = 0;

figure()
SHM_m1=SHeatmap(low_triangle,'Format','sq');
SHM_m1=SHM_m1.draw();
SHM_m1=SHM_m1.setType('tril');  % Reassign the object before adding labels
SHM_m1.setColLabel('Visible','off')
varName = cell(1, 43);
for i = 1:43
    varName{i} = num2str(i);
end
SHM_m1.setVarName(varName)

SHM_m2=SHeatmap(upper_triangle,'Format','acirc');
SHM_m2=SHM_m2.draw();
SHM_m2.setType('triu0');
SHM_m2.setRowLabel('Visible','off')
SHM_m2.setColLabel('Visible','off') % Show the hidden Var-1 label
SHM_m2.setVarName(varName)
clim([-0.6,0.601])
colormap(slanCM(92))
% %
% cd(study_path('pictures'));
% % saveas(gca,'FCdif_cor_SS_control_heatmap.png')
% %
mean_con_mean = squeeze(mean(mean(matrix,1),2));

[r_all,p_all]=corr(mean_con_mean,beh_selected);

%% scatter plot
x=mean_con_mean;
y=beh_selected;
scatter(x, y,200,'filled','CData',[176, 3, 0]/255,'MarkerFaceAlpha',.5);
% Fit a straight line
p = polyfit(x, y, 1);
slope = p(1);
intercept = p(2);
fprintf('slope is %f，intercept is %f\n', slope, intercept);
set(gca,'FontSize',25,'Fontname','Cambria','FontWeight','bold');
% Plot the fitted line
hold on
plot(x, polyval(p, x),'LineWidth',5,'Color',[145, 157, 160]/255);
hold off
% cd(study_path('pictures'));
% saveas(gca,'FCdif_cor_SS_stress.png')

%% meadian-split in stress
[B,I] = sort(mean_con_mean');
beh_low = beh_stress(I(1:20));
beh_high = beh_stress(I(21:39));

FC_low = mean_con_mean(I(1:20));
FC_high = mean_con_mean(I(21:39));

beh_low_ltd = beh_ltd_s(I(1:20));
beh_high_ltd = beh_ltd_s(I(21:39));

%% Bargargh beh
[h,p1,ci,stats]=ttest2(beh_low,beh_high);
[h,p2,ci,stats]=ttest2(beh_low,beh_control);
[h,p3,ci,stats]=ttest2(beh_stress,beh_control);
[h,p4,ci,stats]=ttest2(beh_low_ltd,beh_high_ltd);

group1=beh_low;
group2=beh_high;

M1 = mean(group1);
M2 = mean(group2);

% Compute standard deviation
SD1 = std(group1);
SD2 = std(group2);

% Compute pooled standard deviation
n1 = length(group1);
n2 = length(group2);
SD_pooled = sqrt(((n1 - 1) * SD1^2 + (n2 - 1) * SD2^2) / (n1 + n2 - 2));

% Compute Cohen's d
d = (M1 - M2) / SD_pooled;

anova_data = cat(1,beh_low,beh_high);
anova_data = cat(1,anova_data,beh_control);
group_var = cell(59, 1);
group_var(1:20) = {'beh_low'};
group_var(21:39) = {'beh_high'};
group_var(40:59) = {'beh_control'};

[p, tbl, stats] = anova1(anova_data,group_var);%anova
[c,~,~,gnames] = multcompare(stats);
tbl = array2table(c,"VariableNames", ...
    ["Group A","Group B","Lower Limit","A-B","Upper Limit","P-value"]);
tbl.("Group A") = gnames(tbl.("Group A"));
tbl.("Group B") = gnames(tbl.("Group B"))


meanData = [mean(beh_control),mean(beh_high),mean(beh_low)];
disp(meanData)

Data = cell(3,1);
Data{1} = beh_control;Data{2} = beh_high;Data{3} = beh_low;



CList = [152, 215, 184; 248, 152, 150;176, 3, 0]./255;

% X-axis labels
NameList = {'Control','Stress high fc change','Stress low fc change'};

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

set(gca,'XTick',[1:length(meanData)]);

set(gca,'XTickLabel',NameList);
% set(gca, 'XTickLabel', {})

set(gca,'FontSize',12,'Fontname','Arial','FontWeight','bold');

% set(gca,'YLim',[0 1]);

ylabel('','Fontname','Arial','FontSize',18)

% set(gca,'YTickLabel', {'-40%','-30%','-20%','-10%','0%','10%','20%','30%','40%','50%'});
set(gca,'YTickLabel', {'-40%','-20%','0%','20%','40%','60%'}); %for Sscore
% set(gca,'YTickLabel', {'-60%','-40%','-20%','0%','20%','40%','60%','80%'});

set(gca, 'FontSize', 20);
% legend(NameList,'Location','NorthEast');
% title(['interaction effect=',num2str(timegroupP(roi))])
set(gca, 'Box', 'off', ...                                         % Box
    'XGrid', 'off', 'YGrid', 'on', ...                        % Grid
    'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
    'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
    'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
ax = gca;
ax.LineWidth = 1.5;

% cd(study_path('pictures'));
% saveas(gca,'Representaion similarity between recent and remote_NT_MFG.jpg')
%% Bargargh FC
FC_control = squeeze(mean(mean(matrix_control,1),2));

[h,p3,ci,stats]=ttest2(FC_low,FC_high);
[h,p4,ci,stats]=ttest2(FC_low,FC_control);



meanData = [mean(FC_control),mean(FC_high),mean(FC_low)];
disp(meanData)

Data = cell(3,1);
Data{1} = FC_control;Data{2} = FC_high;Data{3} = FC_low;

CList = [152, 215, 184; 248, 152, 150;176, 3, 0]./255;

% X-axis labels
NameList = {'Control','Stress high fc change','Stress low fc change'};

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

set(gca,'XTick',[1:length(meanData)]);

% set(gca,'XTickLabel',NameList);
set(gca, 'XTickLabel', {})

set(gca,'FontSize',12,'Fontname','Arial','FontWeight','bold');

% set(gca,'YLim',[0 1]);

ylabel('','Fontname','Arial','FontSize',18)
set(gca, 'FontSize', 20);
set(gca, 'Box', 'off', ...                                         % Box
    'XGrid', 'off', 'YGrid', 'on', ...                        % Grid
    'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
    'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
    'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
ax = gca;
ax.LineWidth = 1.5;           % Axis colors

% legend(NameList,'Location','NorthEast');
% title(['interaction effect=',num2str(timegroupP(roi))])


% cd(study_path('pictures'));
% saveas(gca,'Representaion similarity between recent and remote_NT_MFG.jpg')
