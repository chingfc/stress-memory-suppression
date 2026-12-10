clc;clear

cd(study_path('GPPI/43/43con3sym'));
load matrices.mat
con3=roi_stats_matrix;

cd(study_path('GPPI/43/43con4sym'));
load matrices.mat
con4=roi_stats_matrix;

cd(study_path('GPPI'));
stress=importdata("sublist_stressgroup.txt");
control=importdata("sublist_controlgroup.txt");

con3_s = squeeze(mean(con3(:,:,stress),3));
con4_s = squeeze(mean(con4(:,:,stress),3));
con3_c = squeeze(mean(con3(:,:,control),3));
con4_c = squeeze(mean(con4(:,:,control),3));

con3_s = squareform(tril(con3_s(:,:,1),-1));
con4_s = squareform(tril(con4_s(:,:,1),-1));
con3_c = squareform(tril(con3_c(:,:,1),-1));
con4_c = squareform(tril(con4_c(:,:,1),-1));

% con3_s = normalize(con3_s, 'range', [-1, 1]);
% con4_s = normalize(con4_s, 'range', [-1, 1]);
% con3_c = normalize(con3_c, 'range', [-1, 1]);
% con4_c = normalize(con4_c, 'range', [-1, 1]);

adj = load(study_path('result/Network_result/43/NBS/group_dif_reorganization/Edge_ComnetMat.mat'));
adj = adj.Comnet;
adj = adj{2};
adj(adj~=0)=1;

adj = squareform(tril(adj,-1));

con3_s(adj~=1)=[];
con4_s(adj~=1)=[];
con3_c(adj~=1)=[];
con4_c(adj~=1)=[];

[r1,p1] = corr(con3_s',con4_s');
[r2,p2] = corr(con3_c',con4_c');

d1 = pdist2(con3_s,con4_s,"cosine");
d2 = pdist2(con3_c,con4_c,"cosine");


%%
for i=1:39
    temp1 = squareform(tril(squeeze(con3(:,:,stress(i))),-1));
    temp2 = squareform(tril(squeeze(con4(:,:,stress(i))),-1));
    dis_s(1,i) = pdist2(temp1,temp2,"euclidean") ;
    dis_s(2,i) = pdist2(temp1,temp2,"squaredeuclidean") ;
    dis_s(3,i) = pdist2(temp1,temp2,"correlation") ;
    dis_s(4,i) = pdist2(temp1,temp2,"cosine") ;
    dis_s(5,i) = corr(temp1',temp2') ;
end

for i=1:20
    temp1 = squareform(tril(squeeze(con3(:,:,control(i))),-1));
    temp2 = squareform(tril(squeeze(con4(:,:,control(i))),-1));
    dis_c(1,i) = pdist2(temp1,temp2,"euclidean") ;
    dis_c(2,i) = pdist2(temp1,temp2,"squaredeuclidean") ;
    dis_c(3,i) = pdist2(temp1,temp2,"correlation") ;
    dis_c(4,i) = pdist2(temp1,temp2,"cosine") ;
    dis_c(5,i) = corr(temp1',temp2') ;
end

mean_dis_s = mean(dis_s,2);
mean_dis_c = mean(dis_c,2);


[behavior,head,behavior_raw]=xlsread(study_path('Result/Behavior_result/SPSSdata/behavior_ allscale - 59new.xlsx'));
beh=cell2mat(behavior_raw(2:end,43));

beh_stress=beh(1:39);
beh_control=beh(40:59);

matrix = 4;
[r_c,p_c] = corr(dis_c(matrix,:)',beh_control);
[r_s,p_s] = corr(dis_s(matrix,:)',beh_stress);
[r_w,p_w] = corr(cat(1,dis_s(matrix,:)',dis_c(matrix,:)'),beh);
