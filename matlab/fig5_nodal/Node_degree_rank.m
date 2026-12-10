clc;clear

matrics_name    = {'DegreeCentrality','NodalEfficiency','NodalLocalEfficiency','NodalShortestPath','NodalClustCoeff'};
filename_matric = {'aDc.txt','aNe.txt','aNLe.txt'};
for i=1:length(filename_matric)
    Dir_path = study_path('Result/Network_result/43/nodel_metrics/con3');
    filename = fullfile(Dir_path,filename_matric{i});
    data_con3{i}=textread(filename);
end

for i=1:length(filename_matric)
    Dir_path = study_path('Result/Network_result/43/nodel_metrics/con4');
    filename = fullfile(Dir_path,filename_matric{i});
    data_con4{i}=textread(filename);
end

%% nodal strength
% cd(study_path('Result/Network_result/43/nodel_metrics'));
% load con3_aBC.mat
% load con4_aBC.mat
% data_con3{4} = con3_matric_AUC';
% data_con4{4} = con4_matric_AUC';
% load con3_aEV.mat
% load con4_aEV.mat
% data_con3{5} = con3_matric_AUC';
% data_con4{5} = con4_matric_AUC';

% filename_matric = {'aDc','aNe','aNLe','aBC','aEV'};
filename_matric = {'aDc','aNe','aNLe'};
SFG = 1:6;
MFG = 7:10;
IFG = 11:16;
CC = 17:20;
PCC_L = 21;
PCC_R = 22;
AMY_L = 23;
AMY_R = 24;
LPC_L = 25;
LPC_R = 26;
HIP_L = [28,30];
HIP_R = [27,29];
Para_L= [32,34,36];
Para_R= [31,33,35];
FusG_L = [37,39,41];
FusG_R = [38,40];
PC_R = 42;
PC_L = 43;

ROI_list=cell(1);

ROI_list{1,1}  = SFG  ;  ROI_list{1,2}  = MFG;
ROI_list{1,3}  = IFG  ;  ROI_list{1,4}  = CC;
ROI_list{1,5}  = AMY_L;  ROI_list{1,6}  = AMY_R;
ROI_list{1,7}  = HIP_L;  ROI_list{1,8} = HIP_R;
ROI_list{1,9} = Para_L; ROI_list{1,10} = Para_R;
ROI_list{1,11} = FusG_L; ROI_list{1,12} = FusG_R;
ROI_list{1,13} = PC_L;   ROI_list{1,14} = PC_R;
ROI_list{1,15}  = PCC_L;  ROI_list{1,16}  = PCC_R;
ROI_list{1,17} = LPC_L;   ROI_list{1,18}= LPC_R;

% result_con3_con = cell(3,1);
% result_con3_stress = cell(3,1);
% result_con4_con = cell(3,1);
% result_con4_stress = cell(3,1);

result_con3_con = cell(3,1);
result_con3_stress = cell(3,1);
result_con4_con = cell(3,1);
result_con4_stress = cell(3,1);
%
% load(study_path('Code/NBS_topology_nodel_level_con3.mat'))
% load(study_path('Code/NBS_topology_nodel_level_con4.mat'))
%
% data_con3 = con3_nbs_each_nodel;
% data_con4 = con4_nbs_each_nodel;


cd(study_path('GPPI'));
stress=importdata("sublist_stressgroup.txt");
control=importdata("sublist_controlgroup.txt");

for j=1:length(filename_matric)
    for i=1:length(ROI_list)
        temp = data_con3{j};

        temp_con = temp(control,:);
        temp_stress = temp(stress,:);

        temp_con = mean(temp_con(:,ROI_list{i}),2);
        temp_stress = mean(temp_stress(:,ROI_list{i}),2);

        result_con3_con{j}(:,i) = temp_con;
        result_con3_stress{j}(:,i) = temp_stress;
    end
end

for j=1:length(filename_matric)
    for i=1:length(ROI_list)
        temp = data_con4{j};

        temp_con = temp(control,:);
        temp_stress = temp(stress,:);

        temp_con = mean(temp_con(:,ROI_list{i}),2);
        temp_stress = mean(temp_stress(:,ROI_list{i}),2);

        result_con4_con{j}(:,i) = temp_con;
        result_con4_stress{j}(:,i) = temp_stress;
    end
end
% control
result_con3 =result_con3_con;
result_con4 =result_con4_con;

for j=1:length(filename_matric)
    for i=1:length(ROI_list)
        temp1 = result_con3{j}(:,i);
        temp2 = result_con4{j}(:,i);
        [h,p,ci,stats] = ttest(temp1,temp2);
        t_result(j,i) = stats.tstat;
        p_result1(j,i) = p;
    end
end

sum_t_result_con = sum(t_result);

[sum_t_result_sorted, indexA_con] = sort(sum_t_result_con,'descend');
t_result_sorted_con = t_result(:,indexA_con);
p_result1_sorted = p_result1(:,indexA_con);

ROI_cell = {'SFG','MFG','IFG','CC','AMY_L','AMY_R','HIP-L',...
    'HIP-R','Para-L','Para-R','FusG-L','FusG-R','PC-L','PC-R','PCC-L','PCC-R','LPC-L','LPC-R'};
% ROI_cell = {'SFG','MFG','IFG','CC','AMY_L','AMY_R','HIP-L',...
%     'HIP-R','Para-L','Para-R','FusG-L','FusG-R','PC-L','PC-R'};
x = ROI_cell(indexA_con);

G = bar(t_result_sorted_con','stacked','EdgeColor','k');
C_List = [191, 60, 150;255, 226, 151;63, 121, 179]/255;
G(1).FaceColor = C_List(1,:);
G(2).FaceColor = C_List(2,:);
G(2).FaceColor = C_List(3,:);


set(gca, 'XTick',[1:length(x)],'XTickLabel', x)
set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'on', ...                        % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors

% Background color
set(gcf,'Color',[1 1 1])
set(gca, 'FontSize', 9);
cd(study_path('Code/Code_Self_Written/Connectivity/NBS'));
result = load("nbs_node_result.mat").result;
result = result(indexA_con);

[r,p]=corr(result',sum_t_result_sorted');

%% cor nbs
cd(study_path('Code/Code_Self_Written/Connectivity/NBS'));
index_nbs = load('indexA_nbs.mat');
index_nbs = index_nbs.indexA;
%% stress
result_con3 =result_con3_stress;
result_con4 =result_con4_stress;

for j=1:length(filename_matric)
    for i=1:length(ROI_list)
        temp1 = result_con3{j}(:,i);
        temp2 = result_con4{j}(:,i);
        [h,p,ci,stats] = ttest(temp1,temp2);
        t_result(j,i) = stats.tstat;
        p_result2(j,i) = p;
    end
end

sum_t_result_str = sum(t_result);

[sum_t_result_sorted, indexA_str] = sort(sum_t_result_str,'descend');

t_result_sorted = t_result(:,indexA_con);
p_result2_sorted = p_result2(:,indexA_con);

G = bar(t_result_sorted','stacked','EdgeColor','k');
C_List = [191, 60, 150;255, 226, 151;63, 121, 179]/255;
G(1).FaceColor = C_List(1,:);
G(2).FaceColor = C_List(2,:);
G(2).FaceColor = C_List(3,:);


set(gca, 'XTick',[1:length(x)],'XTickLabel', x)
set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'on', ...                        % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
set(gca,'YLim',[-8,2])
% Background color
set(gcf,'Color',[1 1 1])
set(gca, 'FontSize', 9);
%% stress vs control
for j=1:length(filename_matric)
    for i=1:length(ROI_list)
        temp1 = result_con3_con{j}(:,i);
        temp2 = result_con4_con{j}(:,i);
        temp3 = result_con3_stress{j}(:,i);
        temp4 = result_con4_stress{j}(:,i);

        temp5=temp1-temp2;
        temp6=temp3-temp4;

        [h,p,ci,stats] = ttest2(temp5,temp6);
        t_result(j,i) = stats.tstat;
        p_result3(j,i) = p;
    end
end

sum_t_result_con_vs_str = sum(t_result);

[sum_t_result_sorted, indexA] = sort(sum_t_result_con_vs_str,'descend');
t_result_sorted_con_vs_str = t_result(:,indexA);
p_result3_sorted = p_result3(:,indexA);

x = ROI_cell(indexA_con);
C_List = [191, 60, 150;255, 226, 151;63, 121, 179]/255;

G = bar(t_result_sorted_con_vs_str','stacked','EdgeColor','k');
G(1).FaceColor = C_List(1,:);
G(2).FaceColor = C_List(2,:);
G(2).FaceColor = C_List(3,:);


set(gca, 'XTick',[1:length(x)],'XTickLabel', x)
set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'on', ...                        % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors

% Background color
set(gcf,'Color',[1 1 1])
set(gca, 'FontSize', 9);

%%
[r_c,p_c] = corr(sum_t_result_con_vs_str',sum_t_result_con');
[r_s,p_s] = corr(sum_t_result_con_vs_str',sum_t_result_str');
[r_1,p_1] = corr(sum_t_result_con',sum_t_result_str');
%% degree rank

result_degree = mean(result_con4_con{3});


G = bar(result_degree(indexA_con)','EdgeColor','k');
C_List = [4, 156, 76]/255;
G.FaceColor = C_List(1,:);
x = ROI_cell(indexA_con);

set(gca, 'XTick',[1:length(x)],'XTickLabel', x)
set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'on', ...                        % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
% set(gca,'YLim',[4,10])
% Background color
set(gcf,'Color',[1 1 1])
set(gca, 'FontSize', 9);
%%
[sortedScores, sortedIndices] = sort(mean(result_con4_stress{1}),'descend');
rank=[1:length(ROI_cell)];
rank(sortedIndices) = rank;
rank_con4(1,:) = rank;

[sortedScores, sortedIndices] = sort(mean(result_con4_stress{2}),'descend');
rank=[1:length(ROI_cell)];
rank(sortedIndices) = rank;
rank_con4(2,:) = rank;

[sortedScores, sortedIndices] = sort(mean(result_con4_stress{3}),'descend');
rank=[1:length(ROI_cell)];
rank(sortedIndices) = rank;
rank_con4(3,:) = rank;

rank_con4_sum =sum(rank_con4);

[sortedScores, sortedIndices] = sort(rank_con4_sum,'descend');
rank_con4_stress=[1:length(ROI_cell)];
rank_con4_stress(sortedIndices) = rank_con4_stress;
% -------------------------------con3-------------------------------------
[sortedScores, sortedIndices] = sort(mean(result_con3_stress{1}),'descend');
rank=[1:length(ROI_cell)];
rank(sortedIndices) = rank;
rank_con3(1,:) = rank;

[sortedScores, sortedIndices] = sort(mean(result_con3_stress{2}),'descend');
rank=[1:length(ROI_cell)];
rank(sortedIndices) = rank;
rank_con3(2,:) = rank;

[sortedScores, sortedIndices] = sort(mean(result_con3_stress{3}),'descend');
rank=[1:length(ROI_cell)];
rank(sortedIndices) = rank;
rank_con3(3,:) = rank;

rank_con3_sum =sum(rank_con3);

[sortedScores, sortedIndices] = sort(rank_con3_sum,'descend');
rank_con3_stress=[1:length(ROI_cell)];
rank_con3_stress(sortedIndices) = rank_con3_stress;
%%
[sortedScores, sortedIndices] = sort(mean(result_con4_con{1}),'descend');
rank=[1:length(ROI_cell)];
rank(sortedIndices) = rank;
rank_con4(1,:) = rank;

[sortedScores, sortedIndices] = sort(mean(result_con4_con{2}),'descend');
rank=[1:length(ROI_cell)];
rank(sortedIndices) = rank;
rank_con4(2,:) = rank;

[sortedScores, sortedIndices] = sort(mean(result_con4_con{3}),'descend');
rank=[1:length(ROI_cell)];
rank(sortedIndices) = rank;
rank_con4(3,:) = rank;

rank_con4_sum =sum(rank_con4);

[sortedScores, sortedIndices] = sort(rank_con4_sum,'descend');
rank_con4_con=[1:length(ROI_cell)];
rank_con4_con(sortedIndices) = rank_con4_con;
% -------------------------------con3-------------------------------------
[sortedScores, sortedIndices] = sort(mean(result_con3_con{1}),'descend');
rank=[1:length(ROI_cell)];
rank(sortedIndices) = rank;
rank_con3(1,:) = rank;

[sortedScores, sortedIndices] = sort(mean(result_con3_con{2}),'descend');
rank=[1:length(ROI_cell)];
rank(sortedIndices) = rank;
rank_con3(2,:) = rank;

[sortedScores, sortedIndices] = sort(mean(result_con3_con{3}),'descend');
rank=[1:length(ROI_cell)];
rank(sortedIndices) = rank;
rank_con3(3,:) = rank;

rank_con3_sum =sum(rank_con3);

[sortedScores, sortedIndices] = sort(rank_con3_sum,'descend');
rank_con3_con=[1:length(ROI_cell)];
rank_con3_con(sortedIndices) = rank_con3_con;

%%
result_degree = rank_con3_con;

G = bar(result_degree','EdgeColor','k');
% G = bar(result_degree(indexA_con)','EdgeColor','k');
C_List = [4, 156, 76]/255;
G.FaceColor = C_List(1,:);

x = ROI_cell;
% x = ROI_cell(indexA_con);
set(gca,'ylim',[-15,15]);
set(gca, 'XTick',[1:length(x)],'XTickLabel', x)
set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'off', ...                        % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
% set(gca,'YLim',[4,10])
% Background color
% Get the current axes
ax = gca;

set(gca, 'FontSize', 9);
set(gcf,'Color',[1 1 1])

% result_degree1 = mean(result_con4_con{3});
% result_degree1 = result_degree1(indexA_con);
% sum_top5_con4 = sum(result_degree1(1:5));
% sum_top12_16_con4 = sum(result_degree1(12:16));
%
% result_degree2 = mean(result_con3_con{3});
% result_degree2 = result_degree2(indexA_con);
% sum_top5_con3 = sum(result_degree2(1:5));
% sum_top12_16_con3 = sum(result_degree2(12:16));

%%
x=rank_con3_stress;
y=rank_con4_stress;
y=y-x;
p = polyfit(x, y, 1);
slope1 = p(1);

x=rank_con3_stress;
y=rank_con3_con;
y=y-x;
p = polyfit(x, y, 1);
slope2 = p(1);

x=rank_con4_stress;
y=rank_con4_con;
y=y-x;
p = polyfit(x, y, 1);
slope3 = p(1);

x=rank_con3_con;
y=rank_con4_con;
y=y-x;
p = polyfit(x, y, 1);
slope4 = p(1);

x=rank_con3_con;
y=rank_con4_stress;
y=y-x;
p = polyfit(x, y, 1);
slope5 = p(1);

x=rank_con3_stress;
y=rank_con4_con;
y=y-x;
p = polyfit(x, y, 1);
slope6 = p(1);

disp([slope1,slope2,slope3,slope4,slope5,slope6])
%% scatter
top5 = sum(sum(t_result_sorted_con_vs_str(:,1:5)));
end5 = sum(sum(t_result_sorted_con_vs_str(:,14:18)));

x1=sum_t_result_con;
x2=sum_t_result_str;

y=sum_t_result_con_vs_str;

[r1,p1] = corr(x1',y');
[r2,p2] = corr(x2',y');

figure;
scatter(x1, y,500,'filled','CData',[156, 213, 181]/255,'MarkerFaceAlpha',.5);
hold on
scatter(x2, y,500,'filled','CData',[245, 152, 150]/255,'MarkerFaceAlpha',.5);

% Fit a straight line

ax = gca;
ax.XLabel.String = '';
ax.YLabel.String = '';
set(gca,'FontSize',30,'Fontname','Cambria','FontWeight','bold');
% Plot the fitted line
p1 = polyfit(x1, y, 1);
p2 = polyfit(x2, y, 1);

plot(x1, polyval(p1, x1),'LineWidth',5,'Color',[203, 236, 219]/255);
plot(x2, polyval(p2, x2),'LineWidth',5,'Color',[249, 150, 149]/255);

x_fit1 = linspace(min(x1), max(x1), 100);
y_fit1 = polyval(p1, x_fit1);

x_fit2 = linspace(min(x2), max(x2), 100);
y_fit2 = polyval(p2, x_fit2);
%
% conf_interval1 = polyconf(p1, x_fit1, 'alpha', 0.05);
% fill([x_fit1, fliplr(x_fit1)], [conf_interval1(:)', fliplr(conf_interval1(:))'], 'r');
%
% conf_interval2 = polyconf(p2, x_fit2, 'alpha', 0.05);
% fill([x_fit2, fliplr(x_fit2)], [conf_interval2(:)', fliplr(conf_interval2(:))'], 'b');

hold off
