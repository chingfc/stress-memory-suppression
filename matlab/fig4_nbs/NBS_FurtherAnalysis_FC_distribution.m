clc;clear
% cd(study_path('Result/Network_result/43/FC/NBSimformation'));
% nbs_result = load('anova_NT.mat');
% nbs_result = nbs_result.nbs.NBS;
% adj=nbs_result.con_mat{1}+nbs_result.con_mat{1}';
% dlmwrite('adj_anova_NT.txt',full(adj),'delimiter',' ','precision','%d');
%
% adj=load('adj_anova_NT.txt');
adj = load(study_path('result/Network_result/43/NBS/group_dif_reorganization/Edge_ComnetMat.mat'));
adj = adj.Comnet;
adj = adj{2};
adj(adj~=0)=1;
cd(study_path('GPPI/BrainNet_roi_imof'));
dlmwrite('NBS_NT_anova_network_new.txt',adj,'delimiter','\t')
%% caculate the sum of NBS selected FCs strenths between two groups
cd(study_path('GPPI/43/43con3sym'));
load matrices.mat
con3=roi_stats_matrix;

cd(study_path('GPPI/43/43con4sym'));
load matrices.mat
con4=roi_stats_matrix;
%% ROI
% control = 1:20;
% MTL     = [23,24,27:36];
% neo     = [21,22,25,26,37:43];
%
%
% con_con  = length(find(adj(control,control)==1));
% con_MTL  = length(find(adj(control,MTL)==1));
% con_neo  = length(find(adj(control,neo)==1));
% MTL_MTL  = length(find(adj(MTL,MTL)==1));
% MTL_neo  = length(find(adj(MTL,neo)==1));
% neo_neo  = length(find(adj(neo,neo)==1));
%
% nbs_distribution_matrix = [con_con,con_MTL,con_neo;con_MTL,MTL_MTL,MTL_neo;...
%     con_neo,MTL_neo,neo_neo];
%
% figure()
% SHM_m1=SHeatmap(nbs_distribution_matrix,'Format','sq');
% SHM_m1=SHM_m1.draw();
% SHM_m1=SHM_m1.setType('tril');  % Reassign the object before adding labels
% SHM_m1.setColLabel('Visible','off')
% varName = {'con','MTL','neo'};
%
% SHM_m1.setVarName(varName)
% colormap(slanCM(21))
% set(gca, 'FontSize', 50)
%% ROI distribution
SFG = 1:6;
MFG = 7:10;
IFG = 11:16;
CC = 17:20;
PCC_L = 21;
PCC_R = 22;
AMY_L = 23;
AMY_R = 24;
HIP_L = [28,30];
HIP_R = [27,29];
Para_L= [32,34,36];
Para_R= [31,33,35];
FusG_L = [37,39,41];
FusG_R = [38,40];
PC_R = 42;
PC_L = 43;
LPC_L = 25;
LPC_R = 26;

ROI_list =cell(1);

ROI_list{1,1}  = SFG  ;  ROI_list{1,2}  = MFG;
ROI_list{1,3}  = IFG  ;  ROI_list{1,4}  = CC;
ROI_list{1,5}  = AMY_L;  ROI_list{1,6}  = AMY_R;
ROI_list{1,7}  = HIP_L;  ROI_list{1,8}  = HIP_R;
ROI_list{1,9}  = Para_L; ROI_list{1,10} = Para_R;
ROI_list{1,11} = FusG_L; ROI_list{1,12} = FusG_R;
ROI_list{1,13} = PC_L;   ROI_list{1,14} = PC_R;
ROI_list{1,15} = PCC_L;  ROI_list{1,16} = PCC_R;
ROI_list{1,17} = LPC_L;  ROI_list{1,18} = LPC_R;


Fc_For_EachNode = sum(adj);

for i=1:length(ROI_list)
    roi = ROI_list{i};

    temp = sum(Fc_For_EachNode(roi))/(length(roi)*42);
    result(i) = temp;
end

[result_sorted, indexA] = sort(result,'descend');
%% Bargragh
ROI_cell = {'SFG','MFG','IFG','CC','AMY_L','AMY_R','HIP-L',...
    'HIP-R','Para-L','Para-R','FusG-L','FusG-R','PC-L','PC-R','PCC-L','PCC-R','LPC-L','LPC-R'};
colorList=[229, 57, 48;
          193, 52, 44;
          155, 51, 43;
          239, 128, 126;
          162, 7, 240;
          162, 7, 240;
          104, 175, 204;
          104, 175, 204;
          72, 88, 149;
          72, 88, 149;
          220, 153, 57;
          220, 153, 57;
          205, 218, 88;
          205, 218, 88;
          234, 196, 66;
          234, 196, 66;
          222, 221, 73;
          222, 221, 73;]./255;

x = ROI_cell(indexA);
c = colorList(indexA,:);
% C_List = [235, 204, 44]/255;
% G = bar(result_sorted','EdgeColor','k');
% G.FaceColor = C_List(1,:);

hold on
for i=1:length(result_sorted)
    b = bar(i,result_sorted(i),0.75,'stacked');  %Adjustable bar width
    set(b(1),'facecolor',c(i,:))
end


set(gca, 'XTick',[1:length(x)],'XTickLabel', x)
set(gca, 'Box', 'off', ...                                    % Box
    'XGrid', 'off', 'YGrid', 'off', ...                       % Grid
    'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
    'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
    'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors

% Background color
set(gcf,'Color',[1 1 1])
ax = gca;
set(gca, 'FontSize', 9,'Fontname','Cambria','FontWeight','bold');
ax.YTickLabel = {'0%','5%','10%','15%','20%','25%','30%','35%','40%','45%','50%'};
ylabel('NBS edge proportion','Fontname','Cambria','FontSize',15)
% cd(study_path('pictures'));
% saveas(gca,'NBS_fc_distribution_nodelevel.png')
