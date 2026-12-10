%%Compute brain-behavior correlations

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

matrix1=con3;
matrix2=con4;

% Import behavioral data

cd(study_path('GPPI'));
stress=importdata("sublist_stressgroup.txt");
control=importdata("sublist_controlgroup.txt");

matrix1_con=matrix1(:,:,control);
matrix2_con=matrix2(:,:,control);
matrix1_stress=matrix1(:,:,stress);
matrix2_stress=matrix2(:,:,stress);


[behavior,head,behavior_raw]=xlsread(study_path('Result/Behavior_result/SPSSdata/behavior_ allscale - 59new.xlsx'));
beh1=cell2mat(behavior_raw(2:end,43));
beh2=cell2mat(behavior_raw(2:end,44));

beh1_stress=beh1(1:39);
beh2_stress=beh2(1:39);
beh1_con=beh1(40:59);
beh2_con=beh2(40:59);


% sig_matrix = zeros(size(matrix1,1),size(matrix1,2));
%
% sig_matrix1 = zeros(size(matrix1,1),size(matrix1,2));
% sig_matrix2 = zeros(size(matrix1,1),size(matrix1,2));
% Aggregate to 18 by 18
% matrix1_con = aggregateROI(matrix1_con);
% matrix2_con = aggregateROI(matrix2_con);
% matrix1_stress = aggregateROI(matrix1_stress);
% matrix2_stress = aggregateROI(matrix2_stress);

r_matrix1_con=ones(size(matrix1_con,1),size(matrix1_con,2));
r_matrix2_con=ones(size(matrix1_con,1),size(matrix1_con,2));
r_matrix1_stress=ones(size(matrix1_con,1),size(matrix1_con,2));
r_matrix2_stress=ones(size(matrix1_con,1),size(matrix1_con,2));


% Compute brain-behavior correlations

for i=1:size(matrix1_con,1)
    for j=1:size(matrix1_con,2)
        matrix_temp1=squeeze(matrix1_con(i,j,:));
        matrix_temp2=squeeze(matrix2_con(i,j,:));
        matrix_temp3=squeeze(matrix1_stress(i,j,:));
        matrix_temp4=squeeze(matrix2_stress(i,j,:));

        [r1,p1]=corr(matrix_temp1,beh1_con);
        [r2,p2]=corr(matrix_temp2,beh2_con);
        [r3,p3]=corr(matrix_temp3,beh1_stress);
        [r4,p4]=corr(matrix_temp4,beh2_stress);

         r_matrix1_con(i,j)=r1;
         r_matrix2_con(i,j)=r2;
         r_matrix1_stress(i,j)=r3;
         r_matrix2_stress(i,j)=r4;

         % if p1 <= 0.05 || p2<= 0.05
         % sig_matrix(i,j) = 1;
         % if p1 <= 0.05
         %    sig_matrix1(i,j) = 1;
         % end
         % if p2 <= 0.05
         %    sig_matrix2(i,j) = 1;
         % end

    end
end
% Roia=1:43;
% Roib=1:43;
% Roia=1:20;
% Roib=21:43;


% r_matrix1_con_squareformed = reshape(r_matrix1_con(Roia,Roib),[length(Roia)*length(Roib),1]);
% r_matrix2_con_squareformed = reshape(r_matrix2_con(Roia,Roib),[length(Roia)*length(Roib),1]);
%
% r_matrix1_stress_squareformed = reshape(r_matrix1_stress(Roia,Roib),[length(Roia)*length(Roib),1]);
% r_matrix2_stress_squareformed = reshape(r_matrix2_stress(Roia,Roib),[length(Roia)*length(Roib),1]);

r_matrix1_con_squareformed = squareform(tril(r_matrix1_con,-1));
r_matrix2_con_squareformed = squareform(tril(r_matrix2_con,-1));

r_matrix1_stress_squareformed = squareform(tril(r_matrix1_stress,-1));
r_matrix2_stress_squareformed = squareform(tril(r_matrix2_stress,-1));


% sig_matrix = squareform(tril(sig_matrix,-1));

%% NBS-selected component

cd(study_path('Result/Network_result/43/FC/NBSimformation'));
nbs_result = load('anova_NT.mat');
nbs_result = nbs_result.nbs.NBS;
adj=nbs_result.con_mat{1}+nbs_result.con_mat{1}';
dlmwrite('adj_anova_NT.txt',full(adj),'delimiter',' ','precision','%d');

adj=load('adj_anova_NT.txt');
% adj = squareform(tril(adj,-1));

% r_matrix1_squareformed(adj==0)=[];
% r_matrix2_squareformed(adj==0)=[];

% r_matrix1_squareformed(sig_matrix==0)=[];
% r_matrix2_squareformed(sig_matrix==0)=[];

% NBS
% cd(study_path('Result/Network_result/43/FC/NBSimformation'));
% nbs_result = load('anova_NT.mat');
% nbs_result = nbs_result.nbs.NBS;
% adj=nbs_result.con_mat{1}+nbs_result.con_mat{1}';
% dlmwrite('adj_anova_NT.txt',full(adj),'delimiter',' ','precision','%d');
%
% adj=load('adj_anova_NT.txt');
% adj =  reshape(adj,[43*43,1]);
%
% r_matrix1_con_squareformed(adj==0)=[];
% r_matrix2_con_squareformed(adj==0)=[];
%
% r_matrix1_stress_squareformed(adj==0)=[];
% r_matrix2_stress_squareformed(adj==0)=[];

%% Compare correlations across conditions
for i= 1:length(r_matrix1_con_squareformed)
    [z(i), p_r(i)] = compare_correlations(r_matrix1_stress_squareformed(i), 39, r_matrix2_stress_squareformed(i), 39);
end
%P-value matrix
p_r = p_r';
p_r = squareform(p_r);
%Z-score matrix
z = z';
z = squareform(z);
z_sig = z;
z_sig(p_r >= 0.05) = 0;

without_amy=[1:22,24:43];
% without_amy=[1:6,8:18];

amy_related_P = p_r(23,without_amy);
qvalues = mafdr(amy_related_P);
for i=1:length(without_amy)
if qvalues(i)<0.05
    sig_mask(i)=1;
else
    sig_mask(i)=0;
end
end
amy_related_z = z(23,without_amy);
data(:,1) = amy_related_z;
data(:,2) = amy_related_P;
%%
% Expect an N-by-2 matrix in the workspace
Z  = data(:,1);
P  = data(:,2);

% 1. Sort Z in descending order
[Zs, idx] = sort(Z, 'descend');
Ps        = P(idx);
n         = numel(Zs);

% 2. Prepare the colormap
nC = 256;
cmap = jet(nC);
% Scale Z scores to colormap indices
Zmin = min(Zs); Zmax = max(Zs);
% Avoid division by zero
if Zmax == Zmin
    ci = ones(n,1);
else
    ci = round( (Zs - Zmin) ./ (Zmax - Zmin) * (nC-1) ) + 1;
end

% 3. Plot
figure('Color','w');
hold on;

% 4. Draw optional gray label backgrounds
for k = 1:n
    rectangle('Position',[0.5, k-0.5, 1, 1], 'FaceColor',[0.95 0.95 0.95], 'EdgeColor','none');
    rectangle('Position',[1.5, k-0.5, 1, 1], 'FaceColor',[0.95 0.95 0.95], 'EdgeColor','none');
end

% 5. Show Z and P values in color
for k = 1:n
    col = cmap(ci(k),:);
    % Z column labels
    text(1, k, sprintf('%.3g', Zs(k)), ...
         'HorizontalAlignment','center', 'VerticalAlignment','middle', ...
         'FontWeight','bold', 'Color', col);
    % P column labels
    text(2, k, sprintf('%.3g', Ps(k)), ...
         'HorizontalAlignment','center', 'VerticalAlignment','middle', ...
         'Color', col);
end

% 6. Set plot axes
xlim([0.5 2.5]);
ylim([0.5 n+0.5]);
set(gca, ...
    'XTick', [1 2], ...
    'XTickLabel', {'Z', 'P'}, ...
    'YTick', 1:n, ...
    'YDir', 'reverse', ...       % Show the largest Z at the top
    'TickLength', [0 0], ...
    'FontSize', 12);

% 7. Add a colorbar for Z
colormap(cmap);
cb = colorbar;
cb.Label.String = 'Z value';
cb.Ticks = linspace(0,1,5);
cb.TickLabels = arrayfun(@(v) sprintf('%.2g', Zmin + v*(Zmax-Zmin)), linspace(0,1,5), 'UniformOutput',false);

title('Z and P values colored by Z');
hold off;


%% amy heatmap
qvalues_ordered(1:20)=qvalues(1:20);
qvalues_ordered(21)=qvalues(23);
qvalues_ordered(22:31)=qvalues(26:35);
qvalues_ordered(32:33)=qvalues(21:22);
qvalues_ordered(34:35)=qvalues(24:25);
qvalues_ordered(36:42)=qvalues(36:42);

amy_related_z_ordered(1:20)=amy_related_z(1:20);
amy_related_z_ordered(21)=amy_related_z(23);
amy_related_z_ordered(22:31)=amy_related_z(26:35);
amy_related_z_ordered(32:33)=amy_related_z(21:22);
amy_related_z_ordered(34:35)=amy_related_z(24:25);
amy_related_z_ordered(36:42)=amy_related_z(36:42);


Class1=[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,2,2,2,2,2,2,2,2,2,2,2,3,3,3,3,3,3,3,3,3,3,3];
Class2=[1,1,1,1,1,1,2,2,2,2,3,3,3,3,3,3,4,4,4,4,5,6,6,6,6,7,7,7,7,7,7,8,8,9,9,10,10,10,10,10,11,11];
ClassName1={'rPFC','MTL','Post.Neo'};
ClassName2={'SFG','MFG','IFG','ACC','','HIP','Para','PCC','LPC','FusG','PC'};

% Set color
CList1=[205, 0, 0
    68, 84, 147
    255, 192, 0
 ]/256;
CList2=[255, 0, 0
    217, 0, 0
    179, 0, 0
    255, 135, 135
    162, 7, 240
    77, 191, 237
    0, 82, 245
    250, 217, 0
    240, 240, 0
    237, 176, 33
    227, 255, 46
    ]/256;

fig=figure('Position',[100,100,1000,320]);
axMain=axes('Parent',fig);
axMain.Position=[.05,0,.9,.78];
P=axMain.Position;

SHM=SHeatmap(amy_related_z,'Format','sq');
SHM=SHM.draw();
set(SHM.ax, 'XTickLabel', [], 'YTickLabel', []);

SHM.setText();
for i=1:size(amy_related_z,1)
    for j=1:size(amy_related_z,2)
        if qvalues(i,j)<=0.05 && qvalues(i,j)>=0.01
            SHM.setTextMN(i,j,'String','*','FontSize',8)
        elseif qvalues(i,j)<0.01 && qvalues(i,j)>0.001
            SHM.setTextMN(i,j,'String','**','FontSize',8)
        elseif qvalues(i,j)<=0.001
            SHM.setTextMN(i,j,'String','***','FontSize',8)
        else
            SHM.setTextMN(i,j,'String','','FontSize',8)
        end
    end
end

CB=colorbar;
CB.Location='southoutside';
clim([-2,2])

% axBlockT=axes('Parent',fig);
% axBlockT.Position=[P(1),P(2)+P(4)-P(4)/5+0.05,P(3),P(4)/5];
% [X1,Y1]=SClusterBlock(Class1,'Orientation','top','Parent',axBlockT,'MinLim',1,'ColorList',CList1);
% [X2,Y2]=SClusterBlock(Class2,'Orientation','top','Parent',axBlockT,'ColorList',CList2);
%
% %text
% for i=1:length(X1)
%     text(axBlockT,X1(i),Y1(i),ClassName1{i},'FontSize',20,'HorizontalAlignment','center','FontName','Cambria')
% end
% for i=1:length(X2)
%     text(axBlockT,X2(i),Y2(i),ClassName2{i},'FontSize',15,'HorizontalAlignment','center','FontName','Cambria')
% end
%% Volcano plot
% Read data

logFC=amy_related_z;
padj=amy_related_P;

DB_not=(padj>0.5)|(logFC<0.5&logFC>-0.5);
DB_up=padj<=0.05&logFC>=0.5;
DB_down=padj<=0.05&logFC<=-0.5;

ax=gca;
hold(ax,'on');
grid(ax,'on');

% Adjust axis limits and ticks===================================
ax.XLim=[-3,3];
ax.YLim=[-2,2];
ax.XTick=-3:1:3;
ax.YTick=-2:0.5:2;
% =========================================================================
ax.XLabel.String='log_2(FoldChange)';
ax.XLabel.FontSize=14;
ax.XLabel.FontName='Cambria';
ax.XLabel.FontWeight='bold';
ax.YLabel.String='-log_{10}(padj)';
ax.YLabel.FontSize=14;
ax.YLabel.FontName='Cambria';
ax.YLabel.FontWeight='bold';

ax.Color=[235,235,235]./255;
ax.GridColor=[1 1 1];
ax.LineWidth=1.4;
ax.GridAlpha=0.5;
ax.XColor=[44,62,80]./255;
ax.YColor=[44,62,80]./255;
Hdl_not=scatter(logFC(DB_not),-log(padj(DB_not))./log(10),30,'filled',...
    'MarkerFaceColor',[190,190,190]./255,'MarkerEdgeColor',[190,190,190]./255,...
    'MarkerFaceAlpha',0.6);
Hdl_up=scatter(logFC(DB_up),-log(padj(DB_up))./log(10),30,'filled',...
    'MarkerFaceColor',[196,88,62]./255,'MarkerEdgeColor',[196,88,62]./255,...
    'MarkerFaceAlpha',0.6);
Hdl_down=scatter(logFC(DB_down),-log(padj(DB_down))./log(10),30,'filled',...
    'MarkerFaceColor',[1,114,182]./255,'MarkerEdgeColor',[1,114,182]./255,...
    'MarkerFaceAlpha',0.6);

plot([ax.XLim(1),ax.XLim(2)],[-log(0.05)/log(10),-log(0.05)/log(10)],...
    'LineWidth',1.2,'Color',[.2,.2,.2],'LineStyle','-.')
plot([-0.5,-0.5],[ax.YLim(1),ax.YLim(2)],...
    'LineWidth',1.2,'Color',[.2,.2,.2],'LineStyle','-.')
plot([0.5,0.5],[ax.YLim(1),ax.YLim(2)],...
    'LineWidth',1.2,'Color',[.2,.2,.2],'LineStyle','-.')

lgd=legend(ax,[Hdl_up,Hdl_not,Hdl_down],{'up','not','down'});
lgd.Title.String='threshold';
lgd.FontSize=12;
lgd.Title.FontSize=13;
lgd.EdgeColor=[44,62,80]./255;
lgd.TextColor=[44,62,80]./230;
lgd.FontName='Cambria';
lgd.Location='best';
%% Compare mean left amygdala correlations
amyL_con3_con = squeeze(mean(matrix1_con(23,:,:)));
amyL_con4_con = squeeze(mean(matrix2_con(23,:,:)));
[r1_mean_con,p1_mean_con]=corr(amyL_con3_con,beh1_con);
[r2_mean_con,p2_mean_con]=corr(amyL_con4_con,beh2_con);

amyL_con3_stress = squeeze(mean(matrix1_stress(23,:,:)));
amyL_con4_stress = squeeze(mean(matrix2_stress(23,:,:)));
[r1_mean_stress,p1_mean_stress]=corr(amyL_con3_stress,beh1_stress);
[r2_mean_stress,p2_mean_stress]=corr(amyL_con4_stress,beh2_stress);


%% Compare dependent correlations across conditions (Meng test)
r_Sscore_recent_cor_remote_con = corr(beh1_con,beh2_con);
r_Sscore_recent_cor_remote_stress = corr(beh1_stress,beh2_stress);

for i= 1:length(r_matrix1_con_squareformed)
    r12 = r_matrix1_stress_squareformed(i);
    r13 = r_matrix2_stress_squareformed(i);
    r23 = r_Sscore_recent_cor_remote_stress;
    n   = 39;
    [z_meng(i), p_r_meng(i)] = meng_test(r12, r13, r23,n);
end
%P-value matrix
p_r_meng = p_r_meng';
p_r_meng_squareform = squareform(p_r_meng);
%Z-score matrix
z_meng = z_meng';
z_meng = squareform(z_meng);
z_sig_meng = z_meng;
z_sig_meng(p_r_meng >= 0.05) = 0;

qvalues = mafdr(p_r_meng);
[qvalues_plot, pi0] = mafdr(p_r_meng, 'Showplot', true);
%% Plot the Z matrix for condition differences
data =z_sig;

treeFig=figure('Position',[100,300,1000,600]);
ax=axes(treeFig);
ax.NextPlot='add';
ax.DataAspectRatio=[1,1,1];
ax.XColor='none';
ax.YColor='none';

% Draw the heatmap
sqX=[-1,0,1,0];
sqY=[0,1,0,-1];
for i=1:size(data,1)
    for j=i:size(data,1)
        fill(ax,sqX+(i-1)+(j-1),sqY-(i-1)+(j-1),data(i,j),'EdgeColor','none')
    end
end
axis(ax,'tight')

% clim(ax,[-0.6,0.601])
colormap(slanCM(95))
cbHdl=colorbar(ax);
cbHdl.Location='southoutside';
cbHdl.FontName='Cambria';
cbHdl.FontSize=25;
clim([-5,5])
% NameList = cell(43,1);
% for i=1:43
%     NameList{i} = num2str(i);
% end
%
% if true
% for i=1:size(data,1)
%     text(ax,-1/2+2*(i-1),-1/2,NameList{i}+" ",'FontSize',12,...
%         'FontName','Cambria','HorizontalAlignment','right','Rotation',45)
% end
% end
cd(study_path('pictures'));
% saveas(gca,'Connectivity_cor_ssore_con_recent.png')
%% Group difference in condition-related correlation changes
for i= 1:length(r_matrix1_con_squareformed)
    r12A = r_matrix1_con_squareformed(i);
    r13A = r_matrix2_con_squareformed(i);
    nA = 20;
    r12B = r_matrix1_stress_squareformed(i);
    r13B = r_matrix2_stress_squareformed(i);
    nB = 39;
    [z_dif(i), p_r_dif(i)] = compare_r_diff_across_groups(r12A, r13A, nA, r12B, r13B, nB);
end
%P-value matrix
p_r_dif = p_r_dif';
p_r_dif = squareform(p_r_dif);
%Z-score matrix
z_dif = z_dif';
z_dif = squareform(z_dif);
z_sig_dif = z_dif;
z_sig_dif(p_r_dif >= 0.05) = 0;

without_amy=[1:22,24:43];
amy_related_P = p_r_dif(23,without_amy);
qvalues = mafdr(amy_related_P);

sig_index_amy = find(qvalues<0.05);

amy_related_z = z_dif(23,without_amy);

amy_sig = zeros(size(z_dif));
amy_sig(23,sig_index_amy) = z_dif(23,sig_index_amy);
amy_sig(sig_index_amy,23) = z_dif(sig_index_amy,23);
% % Overlap with the NBS component
% overlap = nnz(z_sig_dif & adj);  % Count nonzero elements
% adj_number = nnz(adj);
% overlap_ratio = overlap / adj_number;
%% Save results
cd(study_path('GPPI/BrainNet_roi_imof'));
writematrix(amy_sig, 'Connectivity_cor_Sscore_amy_sig_dif.txt', 'Delimiter', 'tab');
%% Bootstrap group difference in condition-related correlation changes
matrix1_con_left_tri = get_lower_triangular(matrix1_con, false);
matrix2_con_left_tri = get_lower_triangular(matrix2_con, false);
matrix1_str_left_tri = get_lower_triangular(matrix1_stress, false);
matrix2_str_left_tri = get_lower_triangular(matrix2_stress, false);
n_boot = 1000;
for i = 1:length(matrix1_con_left_tri)
    X1A = matrix1_con_left_tri(i,:)';
    X2A = matrix2_con_left_tri(i,:)';
    Y1A = beh1_con;
    Y2A = beh2_con;

    X1B = matrix1_str_left_tri(i,:)';
    X2B = matrix2_str_left_tri(i,:)';
    Y1B = beh1_stress;
    Y2B = beh2_stress;
    [p_boot(i)] = bootstrap_diff_of_corr_diffs(X1A, X2A, Y1A, Y2A, ...
                                                             X1B, X2B, Y1B, Y2B, n_boot);
    disp(i);
end
p_boot = p_boot';
p_boot = squareform(p_boot);
cd(study_path('Code/Code_Self_Written/Connectivity/Brain_cor_behavior'));
save('p_boot.mat','p_boot')
%% Plot Z scores for group differences in correlation changes
%% amy heatmap
qvalues_ordered(1:20)=qvalues(1:20);
qvalues_ordered(21)=qvalues(23);
qvalues_ordered(22:31)=qvalues(26:35);
qvalues_ordered(32:33)=qvalues(21:22);
qvalues_ordered(34:35)=qvalues(24:25);
qvalues_ordered(36:42)=qvalues(36:42);

amy_related_z_ordered(1:20)=amy_related_z(1:20);
amy_related_z_ordered(21)=amy_related_z(23);
amy_related_z_ordered(22:31)=amy_related_z(26:35);
amy_related_z_ordered(32:33)=amy_related_z(21:22);
amy_related_z_ordered(34:35)=amy_related_z(24:25);
amy_related_z_ordered(36:42)=amy_related_z(36:42);


Class1=[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,2,2,2,2,2,2,2,2,2,2,2,3,3,3,3,3,3,3,3,3,3,3];
Class2=[1,1,1,1,1,1,2,2,2,2,3,3,3,3,3,3,4,4,4,4,5,6,6,6,6,7,7,7,7,7,7,8,8,9,9,10,10,10,10,10,11,11];
ClassName1={'rPFC','MTL','Post.Neo'};
ClassName2={'SFG','MFG','IFG','ACC','','HIP','Para','PCC','LPC','FusG','PC'};

% Set color
CList1=[205, 0, 0
    68, 84, 147
    255, 192, 0
 ]/256;
CList2=[255, 0, 0
    217, 0, 0
    179, 0, 0
    255, 135, 135
    162, 7, 240
    77, 191, 237
    0, 82, 245
    250, 217, 0
    240, 240, 0
    237, 176, 33
    227, 255, 46
    ]/256;

fig=figure('Position',[100,100,1000,320]);
axMain=axes('Parent',fig);
axMain.Position=[.05,0,.9,.78];
P=axMain.Position;

SHM=SHeatmap(amy_related_z,'Format','sq');
SHM=SHM.draw();
set(SHM.ax, 'XTickLabel', [], 'YTickLabel', []);
SHM.setText();
for i=1:size(amy_related_z,1)
    for j=1:size(amy_related_z,2)
        if qvalues(i,j)<=0.05 && qvalues(i,j)>=0.01
            SHM.setTextMN(i,j,'String','*','FontSize',8)
        elseif qvalues(i,j)<0.01 && qvalues(i,j)>0.001
            SHM.setTextMN(i,j,'String','**','FontSize',8)
        elseif qvalues(i,j)<=0.001
            SHM.setTextMN(i,j,'String','***','FontSize',8)
        else
            SHM.setTextMN(i,j,'String','','FontSize',8)
        end
    end
end

CB=colorbar;
CB.Location='southoutside';
clim([-2,2])

% axBlockT=axes('Parent',fig);
% axBlockT.Position=[P(1),P(2)+P(4)-P(4)/5+0.05,P(3),P(4)/5];
% [X1,Y1]=SClusterBlock(Class1,'Orientation','top','Parent',axBlockT,'MinLim',1,'ColorList',CList1);
% [X2,Y2]=SClusterBlock(Class2,'Orientation','top','Parent',axBlockT,'ColorList',CList2);
%
% %text
% for i=1:length(X1)
%     text(axBlockT,X1(i),Y1(i),ClassName1{i},'FontSize',20,'HorizontalAlignment','center','FontName','Cambria')
% end
% for i=1:length(X2)
%     text(axBlockT,X2(i),Y2(i),ClassName2{i},'FontSize',15,'HorizontalAlignment','center','FontName','Cambria')
% end
%% Left amygdala correlations
ROI = 8:9;
r12A = mean(r_matrix1_con(23,ROI));
r13A = mean(r_matrix2_con(23,ROI));
nA   = 20;
r12B = mean(r_matrix1_stress(23,ROI));
r13B = mean(r_matrix2_stress(23,ROI));
nB   = 39;
[z_dif, p_r_dif] = compare_r_diff_across_groups(r12A, r13A, nA, r12B, r13B, nB);

%% Plot the spatial correlation
% x=r_matrix1_con_squareformed;
% y=r_matrix2_con_squareformed;
% [r,pvalue] = corr(x,y);
%
% scatter(x, y,'filled','CData',[36,59,66]/255,'MarkerFaceAlpha',.5);
%
% % Fit a straight line
% p = polyfit(x, y, 1);
% slope = p(1);
% intercept = p(2);
% fprintf('slope is %f，intercept is %f\n', slope, intercept);
% ax = gca;
% ax.XLabel.String = 'r(FC-cor-Ssore)--control';
% ax.YLabel.String = 'r(FC-cor-Ssore)--stress';
% set(gca,'FontSize',16,'Fontname','Cambria','FontWeight','bold');
% % Plot the fitted line
% hold on
% plot(x, polyval(p, x),'LineWidth',5);
% hold off

% cd(study_path('pictures'));
% saveas(gca,'Connnectivity_cor_Ssore_con3Andcon4_stress_scatter.png')
%% Dice similarity
% r_matrix1(sig_matrix1 == 0) = 0;
% r_matrix2(sig_matrix2 == 0) = 0;
%
% [diceCoeff] = NetworkSimilarity_Dice_Similarity(r_matrix1, r_matrix2);
%% heat map
% data = r_matrix2_con;
%
% treeFig=figure('Position',[100,300,1000,600]);
% ax=axes(treeFig);
% ax.NextPlot='add';
% ax.DataAspectRatio=[1,1,1];
% ax.XColor='none';
% ax.YColor='none';
%
% % Draw the heatmap
% sqX=[-1,0,1,0];
% sqY=[0,1,0,-1];
% for i=1:size(data,1)
%     for j=i:size(data,1)
%         fill(ax,sqX+(i-1)+(j-1),sqY-(i-1)+(j-1),data(i,j),'EdgeColor','none')
%     end
% end
% axis(ax,'tight')
%
% clim(ax,[-0.6,0.601])
% colormap(slanCM(111))
% cbHdl=colorbar(ax);
% cbHdl.Location='southoutside';
% cbHdl.FontName='Cambria';
% cbHdl.FontSize=25;

% NameList = cell(43,1);
% for i=1:43
%     NameList{i} = num2str(i);
% end
%
% if true
% for i=1:size(data,1)
%     text(ax,-1/2+2*(i-1),-1/2,NameList{i}+" ",'FontSize',12,...
%         'FontName','Cambria','HorizontalAlignment','right','Rotation',45)
% end
% end
% cd(study_path('pictures'));
% saveas(gca,'Connectivity_cor_ssore_con_recent.png')
%% r value bargraph
% [r1,p1]=corr(r_matrix1_con_squareformed,r_matrix2_con_squareformed);
% [r2,p2]=corr(r_matrix1_stress_squareformed,r_matrix2_stress_squareformed);
% [r3,p3]=corr(r_matrix1_con_squareformed,r_matrix1_stress_squareformed);
% [r4,p4]=corr(r_matrix2_con_squareformed,r_matrix2_stress_squareformed);
%
% data=[r1,r2,r3,r4];
% NameList={'C-rem;C-rec','S-rem;S-rec','C-rem;S-rem','C-rec;S-rec'}
% b=bar(data);
% set(b(1),'facecolor',[0, 0, 0])
% set(gca,'FontSize',12,'Fontname','Cambria','FontWeight','bold');
% set(gca,'XTickLabel',NameList);
% % set(gca,'YLim',[0 1]);
% xtickangle(45);
% ylabel('Spatial correation','Fontname','Cambria','FontSize',18)
% set(gca, 'Box', 'off', ...                                         % Box
%          'XGrid', 'off', 'YGrid', 'off', ...                       % Grid
%          'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
%          'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
%          'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
% ax = gca;
% ax.LineWidth = 1.5;
% set(gca,'XTickLabel',NameList);
