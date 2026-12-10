clc;clear;
file_path= [study_path('contrast_spikemodel_59/con59')];

activation_mask = spm_read_vols(spm_vol(study_path('Result/Activation_result/NT_remote_recent/control/myMask.nii')));
Suppression_mask1 = spm_read_vols(spm_vol(study_path('Result/RSA/similarity/suppression_uniformity-test_z_FDR_0.01.nii/suppression_uniformity-test_z_FDR_0.01.nii')));
Suppression_mask2 = spm_read_vols(spm_vol(study_path('ROI(networkanalysis)/ROI6mm43/WholeMask/WholeMask.nii')));
Suppression_mask3 = spm_read_vols(spm_vol(study_path('ROI(networkanalysis)/ROI6mm43/LAMY_003_6mm_roi.nii')));
Suppression_mask4 = spm_read_vols(spm_vol(study_path('ROI(networkanalysis)/ROI6mm43/subnetwork/control.nii')));
Suppression_mask5 = spm_read_vols(spm_vol(study_path('ROI(networkanalysis)/ROI6mm43/different region/IFG.nii')));
retrieval_mask1    = spm_read_vols(spm_vol(study_path('Result/RSA/similarity/retrieval_uniformity-test_z_FDR_0.01.nii/myMask.nii')));
retrieval_mask2    = spm_read_vols(spm_vol(study_path('Result/Activation_result/control_remote_recent/myMask.nii')));

selected_mask = Suppression_mask2;

for i=1:59
    con_file_path1=fullfile(file_path,'con_0003');
    con_file_path2=fullfile(file_path,'con_0004');
    files = dir(con_file_path1);
    files_names = files(i+2).name;

    con_file_path1=fullfile(con_file_path1,files_names);
    con_file_path2=fullfile(con_file_path2,files_names);

    con_matrix1 = spm_read_vols(spm_vol(con_file_path1));
    con_matrix2 = spm_read_vols(spm_vol(con_file_path2));

    selected_mask = selected_mask(:);

    con_matrix1=con_matrix1(:);
    con_matrix2=con_matrix2(:);

    con_matrix1=con_matrix1(selected_mask(:)==1);
    con_matrix2=con_matrix2(selected_mask(:)==1);

    distance_matrix = con_matrix1-con_matrix2;

    distance_vector(i,:) = distance_matrix;
    distance_matrix = distance_matrix(~isnan(distance_matrix));
    index1=~isnan(con_matrix1);
    index2=~isnan(con_matrix2);
    index=index1 & index2;
    con_matrix1 = con_matrix1(index);
    con_matrix2 = con_matrix2(index);

    % distance_matrix(distance_matrix>0)=0;
    % distance_euclidean(i) = norm(distance_matrix);
    distance_euclidean(i) = pdist(cat(1,con_matrix1',con_matrix2'),'correlation');
    % distance_abs(i) = sum(abs(distance_matrix));
    distance_abs(i) = sum(distance_matrix);

    disp(i);
end

cd(study_path('GPPI'));
stress  = importdata("sublist_stressgroup.txt");
control = importdata("sublist_controlgroup.txt");

distance_vector_c = distance_vector(control,:);
distance_vector_s = distance_vector(stress,:);

distance_euclidean_stress = distance_euclidean(stress);
distance_euclidean_control = distance_euclidean(control);

distance_abs_stress = distance_abs(stress);
distance_abs_control = distance_abs(control);

distance_euclidean_stress_mean = mean(distance_euclidean_stress);
distance_euclidean_control_mean = mean(distance_euclidean_control);

distance_abs_stress_mean = mean(distance_abs_stress);
distance_abs_control_mean = mean(distance_abs_control);

[~,p1,~,~] = ttest2(distance_euclidean_stress,distance_euclidean_control);
[~,p2,~,stats] = ttest2(distance_abs_stress,distance_abs_control);
t=stats.tstat;
group1= distance_abs_stress;
group2= distance_abs_control;

[h, p] = ttest2(group1, group2);

% Compute the mean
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
result = [t;p;d];
disp(result);
%% BarGraph
meanData = [mean(distance_abs_control),mean(distance_abs_stress)];
% disp(meanData)

Data1 = distance_abs_control;Data2 = distance_abs_stress;
meanData = [mean(Data1),mean(Data2)];
disp(meanData)

Data = cell(2,1);
Data{1} = Data1';Data{2} = Data2';



CList = [152, 215, 184 ;247, 152, 150]./255;

% X-axis labels
NameList = {'Control','Stress'};

hold on
% Plot bars ---------------------------------------------------------------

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


% set(gca,'YTickLabel', {'-40%','-30%','-20%','-10%','0%','10%','20%','30%','40%','50%'});
% set(gca,'YTickLabel', {'-40%','-20%','0%','20%','40%','60%'}); %for Sscore
% set(gca,'YTickLabel', {'-60%','-40%','-20%','0%','20%','40%','60%','80%'});

set(gca, 'FontSize', 16);
ylabel('NARI','Fontname','Cambria','FontSize',16)
% legend(NameList,'Location','NorthEast');
% title(['interaction effect=',num2str(timegroupP(roi))])
set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'off', ...                        % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
ax = gca;
ax.LineWidth = 1.5;
