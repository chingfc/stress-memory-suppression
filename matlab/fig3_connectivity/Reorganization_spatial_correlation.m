clc;clear all

cd(study_path('GPPI/43/43con3sym/group1'));
load stressFC.mat
con1stress = stressFC;
cd(study_path('GPPI/43/43con3sym/group2'));
load controlFC.mat
con1con = controlFC;
cd(study_path('GPPI/43/43con4sym/group1'));
load stressFC.mat
con2stress = stressFC;
cd(study_path('GPPI/43/43con4sym/group2'));
load controlFC.mat
con2con =  controlFC;

cd(study_path('Result/Network_result/43/FC/NBSimformation'));
nbs_result = load('anova_NT.mat');
nbs_result = nbs_result.nbs.NBS;
adj=nbs_result.con_mat{1}+nbs_result.con_mat{1}';
dlmwrite('adj_anova_NT.txt',full(adj),'delimiter',' ','precision','%d');

adj=load('adj_anova_NT.txt');
adj=squareform(tril(adj,-1))';

for i=1:20
    con1connew(:,i) = squareform(tril(con1con(:,:,i),-1));
    con2connew(:,i) = squareform(tril(con2con(:,:,i),-1));
end

for i=1:39
    con1stressnew(:,i) =  squareform(tril(con1stress(:,:,i),-1));
    con2stressnew(:,i) =  squareform(tril(con2stress(:,:,i),-1));
end

tlist_control=[];
plist_control=[];
tlist_stress=[];
plist_stress=[];

for j=1:903
    [h1,p1,ci1,stats1]=ttest(con1connew(j,:),con2connew(j,:));
    tlist_control=[stats1.tstat,tlist_control];
    plist_control=[p1,plist_control];

    [h2,p2,ci2,stats2]=ttest(con1stressnew(j,:),con2stressnew(j,:));
    tlist_stress=[stats2.tstat,tlist_stress];
    plist_stress=[p2,plist_stress];
end

% tlist_control(adj==0)=[];
% tlist_stress(adj==0)=[];

% [r,p_result]=corr(tlist_control',tlist_stress','Type','Spearman');
[r,p_result]=corr(tlist_control',tlist_stress');
%% ----------------------------------Scatter plot------------------------
x=tlist_control';
y=tlist_stress';
scatter(x, y,'filled','CData',[36,59,66]/255,'MarkerFaceAlpha',.5);

% Fit a straight line
p = polyfit(x, y, 1);
slope = p(1);
intercept = p(2);
fprintf('slope is %f，intercept is %f\n', slope, intercept);
ax = gca;
ax.XLabel.String = 't-score(recent-remote):Control';
ax.YLabel.String = 't-score(recent-remote):Stress';
ax.FontSize = 16;
ax.FontName = 'Cambria'
% Plot the fitted line
hold on
plot(x, polyval(p, x));
hold off

% cd(study_path('pictures'));
% saveas(gca,'reorganization_spatial_correlation_scatterplot.png')
