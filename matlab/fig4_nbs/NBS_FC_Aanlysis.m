clc;clear
% cd(study_path('Result/Network_result/43/FC/NBSimformation'));
% nbs_result = load('anova_NT.mat');
% nbs_result = nbs_result.nbs.NBS;
% adj=nbs_result.con_mat{1}+nbs_result.con_mat{1}';
% dlmwrite('adj_anova_NT.txt',full(adj),'delimiter',' ','precision','%d');
%
% adj=load('adj_anova_NT.txt');
% Non_adj = 1-adj;
% whole = adj+Non_adj;
adj = load(study_path('result/Network_result/43/NBS/group_dif_reorganization/Edge_ComnetMat.mat'));
adj = adj.Comnet;
adj = adj{2};
adj(adj~=0)=1;
Non_adj = 1-adj;
whole = adj+Non_adj;

%% caculate the sum of NBS selected FCs strenths between two groups
cd(study_path('GPPI/43/43con3sym'));
load matrices.mat
con3=roi_stats_matrix;

cd(study_path('GPPI/43/43con4sym'));
load matrices.mat
con4=roi_stats_matrix;

for i=1:59
  temp1 = con3(:,:,i);
  temp1(find(adj == 0))=0;
  con3_sum_nbs(i) =sum(sum(temp1));

  temp2 = con3(:,:,i);
  temp2(find(Non_adj == 0))=0;
  con3_sum_Non_nbs(i) =sum(sum(temp2));

  temp3 = con3(:,:,i);
  temp3(find(whole == 0))=0;
  con3_sum_whole(i) =sum(sum(temp3));

end

for i=1:59
  temp1 = con4(:,:,i);
  temp1(find(adj == 0))=0;
  con4_sum_nbs(i) =sum(sum(temp1));

  temp2 = con4(:,:,i);
  temp2(find(Non_adj == 0))=0;
  con4_sum_Non_nbs(i) =sum(sum(temp2));

  temp3 = con4(:,:,i);
  temp3(find(whole == 0))=0;
  con4_sum_whole(i) =sum(sum(temp3));
end


cd(study_path('GPPI'));
stress=importdata("sublist_stressgroup.txt");
control=importdata("sublist_controlgroup.txt");

con3_con4_sum_nbs =con3_sum_nbs-con4_sum_nbs;
con3_con4_sum_Non_nbs =con3_sum_Non_nbs-con4_sum_Non_nbs;
con3_con4_sum_whole =con3_sum_whole-con4_sum_whole;


con3_con4_sum_nbs_control = con3_con4_sum_nbs(control)/length(find(adj == 1));
con3_con4_sum_nbs_stress  = con3_con4_sum_nbs(stress)/length(find(adj == 1));

con3_con4_sum_Non_nbs_control = con3_con4_sum_Non_nbs(control)/length(find(Non_adj == 1));
con3_con4_sum_Non_nbs_stress  = con3_con4_sum_Non_nbs(stress)/length(find(Non_adj == 1));

con3_con4_sum_whole_control = con3_con4_sum_whole(control)/length(find(whole == 1));
con3_con4_sum_whole_stress  = con3_con4_sum_whole(stress)/length(find(whole == 1));


control = [con3_con4_sum_whole_control',con3_con4_sum_nbs_control',con3_con4_sum_Non_nbs_control'];
stress  = [con3_con4_sum_whole_stress',con3_con4_sum_nbs_stress',con3_con4_sum_Non_nbs_stress'];

%% Bargapgh for ttest

for i=1:3
[h,p(i),ci,stats] = ttest2(control(:,i),stress(:,i));
end
meanData = cat(2,mean(control)',mean(stress)');

DataA = control';
DataB = stress';


CList = [152, 215, 184; 247, 152, 150]./255;
CList = CList([1,2],:);

% X-axis labels
NameList = {'Whole','NBS','non-NBS'};

hold on
% Plot bars ---------------------------------------------------------------
barHdl = bar(meanData,'EdgeColor','none','FaceAlpha',1,'BarWidth',0.8);
% Set the color palette
barHdl(1).FaceColor = CList(1,:);
barHdl(2).FaceColor = CList(2,:);

errorbar(barHdl(1).XEndPoints,meanData(:,1),std(DataA,0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k','CapSize',5)
errorbar(barHdl(2).XEndPoints,meanData(:,2),std(DataB,0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k','CapSize',5)


XA = barHdl(1).XEndPoints.'*ones(1,size(DataA,2));
scatter(XA(:),DataA(:),50,'filled','o','MarkerEdgeColor','k','LineWidth',.1,...
                      'CData',CList(1,:),'XJitter','rand','XJitterWidth',0.09,'MarkerFaceAlpha',0.7)
XB = barHdl(2).XEndPoints.'*ones(1,size(DataB,2));
scatter(XB(:),DataB(:),50,'filled','o','MarkerEdgeColor','k','LineWidth',.1,...
                      'CData',CList(2,:),'XJitter','rand','XJitterWidth',0.09,'MarkerFaceAlpha',0.7)



ax = gca;
ax.XTick = 1:length(barHdl(1).XEndPoints);
ax.XTickLabel = NameList(:);

ax.YLabel.String = '';
ax.YLabel.FontSize = 15;
ax1.YLabel.Position = [5 1.4 -1];
ax.TickDir = 'out';
ylabel('Change in FC form Remote to Recent','Fontname','Cambria','FontSize',16)
% ax.YLim = [-4,3];
ax.LineWidth = 1.5;
set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'off', ...                        % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
set(gca,'FontSize',16,'Fontname','Cambria','FontWeight','bold');
% Background color
set(gcf,'Color',[1 1 1])
% cd(study_path('pictures'));
% saveas(gca,'NBS_FC_analysis.jpg')

%% CircosChart
Data  = adj;
Class = [1,1,1,1,1,1,2,2,2,2,3,3,3,3,3,3,4,4,4,4,5,5,6,6,7,7,8,8,8,8,9,9,9,...
    9,9,9,10,10,10,10,10,10,11,11];
className = {'SFG','MFG','IFG','CC','PCC','Amy','LPC','Hip','PhG',...
    'FusG','PC'};

CC=circosChart(Data,Class,'ClassName',className);
CC=CC.draw();
colorList=[229, 57, 48;
          193, 52, 44;
          155, 51, 43;
          239, 128, 126;
          234, 196, 66;
          162, 7, 240;
          222, 221, 73;
          104, 175, 204;
          72, 88, 149;
          220, 153, 57;
          205, 218, 88]./255;
CC.setColor(1:11,colorList)
className = {'SFG','MFG','IFG','CC','PCC','Amy','LPC','Hip','PhG',...
    'FusG','PC'};
CC.setClassLabel('FontName','Cambria','FontSize',22)
