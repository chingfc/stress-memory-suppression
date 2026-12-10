% left_triangle
% clc;clear
% cd(study_path('GPPI/43/43con1_left_triangle'));
% load matrix_tril.mat
% con1 = matrix_tril;
%
% cd(study_path('GPPI/43/43con2_left_triangle'));
% load matrix_tril.mat
% con2 = matrix_tril;
%
% cd(study_path('GPPI/43/43con3_left_triangle'));
% load matrix_tril.mat
% con3 = matrix_tril;
%
% cd(study_path('GPPI/43/43con4_left_triangle'));
% load matrix_tril.mat
% con4 = matrix_tril ;

% un-sym FC matrix
% cd(study_path('GPPI/43/43con3'));
% load MScon3.mat
% con3 = roi_stats_matrix;
%
% cd(study_path('GPPI/43/43con4'));
% load MScon4.mat
% con4 = roi_stats_matrix;

% load data
clc;clear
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

% select ROI
% remote=con3;
% recent=con4;
% remote=abs(con3);
% recent=abs(con4);

% remote(find(remote>0))=0;
% remote=abs(remote);
%
% recent(find(recent>0))=0;
% recent=abs(recent);
%
remote= con1;
recent= con2;

matrix_remote = remote;
matrix_recent = recent;
con1new=[];
con2new=[];

neo=[21,22,25,26,37:43];
MTL=[27:36];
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
mem_L = [AMY_L,HIP_L,Para_L];
mem_R = [AMY_R,HIP_R,Para_R];
pos_L = [PCC_L,LPC_L,FusG_L,PC_L];
pos_R = [PCC_R,LPC_R,FusG_R,PC_R];

rich_club = [AMY_L,HIP_R,Para_L,PC_L,FusG_L];
Non_rich_club = [PCC_R,IFG,PCC_L,SFG,FusG_R];

adj = load(study_path('result/Network_result/43/NBS/group_dif_reorganization/Edge_ComnetMat.mat'));
adj = adj.Comnet;
adj = adj{2};
adj(adj~=0)=1;


% ROI1 = AMY_L;
% ROI2 = find(adj(AMY_L,:)==1);
ROI1 = 23:24;
ROI2 = neo;


filename=['Think_','meanFC_','amy_nbs'];
% filename=['NoThink_','meanFC_','IFG','_','FUS','_left_tri'];
% filename=['TNT','meanFC_','aMFG','_','hip_para'];
saveOption=0;

con1new=matrix_remote(ROI1,ROI2,:);
con2new=matrix_recent(ROI1,ROI2,:);


%%select positive matrix
%  con1new(find(con1new<0))=0
%  con2new(find(con2new<0))=0

con1sum=[];
con2sum=[];

for i=1:59
    sum1=sum(sum(con1new(:,:,i)));
    con1sum=[con1sum,sum1];

    sum2=sum(sum(con2new(:,:,i)));
    con2sum=[con2sum,sum2];
end

% divide into pos- and neg- matrix
% con1new_pos=con1new;
% con1new_neg=con1new;
%
% con1new_pos(find(con1new<0)) = 0
% con1new_neg(find(con1new>0)) = 0
%
% con2new_pos=con2new;
% con2new_neg=con2new;
%
% con2new_pos(find(con1new<0)) = 0
% con2new_neg(find(con1new>0)) = 0
%
% sumcon1 = con1new
% sumcon2 = con2new
%
% for i=1:59
%     sum1=sum(sum(abs(sumcon1(:,:,i))))
%     con1sum=[con1sum,sum1]
%
%     sum2=sum(sum(abs(sumcon2(:,:,i))))
%     con2sum=[con2sum,sum2]
% end



con1sum=con1sum';
con2sum=con2sum';
con1sum=con1sum/(size(con1new,1)*size(con1new,2));
con2sum=con2sum/(size(con1new,1)*size(con1new,2));

% reanrange sequence
cd(study_path('GPPI'));
stress=importdata("sublist_stressgroup.txt");
control=importdata("sublist_controlgroup.txt");

for i=1:length(stress)
    con1sum_stress(i) = con1sum(stress(i));
    con2sum_stress(i) = con2sum(stress(i));
end

for i=1:length(control)
    con1sum_control(i) = con1sum(control(i));
    con2sum_control(i) = con2sum(control(i));
end

con1sum_stress  = con1sum_stress';
con2sum_stress  = con2sum_stress';
con1sum_control = con1sum_control';
con2sum_control = con2sum_control';

con1sum = cat(1,con1sum_stress,con1sum_control);
con2sum = cat(1,con2sum_stress,con2sum_control);

result=cat(2,con1sum,con2sum);
ltd=con2sum-con1sum;

% con1amyleft=squeeze(con1new(1,:,:))
% con2amyleft=squeeze(con2new(1,:,:))
% con1amyright=squeeze(con1new(2,:,:))
% con2amyright=squeeze(con2new(2,:,:))




resultlist_P=[];
resultlist_F=[];
for i=1:1
        groups=['AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABBBBBBBBBBBBBBBBBBBB'];
        groups=groups';
        t=table(groups, result(:,1), result(:,2),...
            'VariableNames',{'groups','con1','con2'});
        time={'con1','con2'}';
        within=table(time,...
            'VariableNames',{'time'});
        rm = fitrm(t,'con1-con2 ~groups','WithinDesign',within);
        [ranovatbl,A,C,D] = ranova(rm,'WithinModel','time');


        timeeffectP(i,1)=table2array(ranovatbl(4,5));
        groupeffectP(i,1)=table2array(ranovatbl(2,5));
        timegroupP(i,1)=table2array(ranovatbl(5,5));



        timeeffectF(i,1)=table2array(ranovatbl(4,4));
        groupeffectF(i,1)=table2array(ranovatbl(2,4));
        timegroupF(i,1)=table2array(ranovatbl(5,4));

        mc_result = multcompare(rm,'groups','by','time','ComparisonType', 'tukey');
        mc_result_con1(i,1) =table2array(mc_result(1,6));
        mc_result_con2(i,1) =table2array(mc_result(3,6));

        SS_A = table2array(ranovatbl(5,1));
        SS_error = table2array(ranovatbl(3,1));

        eta_squared_A = SS_A / (SS_A + SS_error);
end
disp([timegroupF,timegroupP,eta_squared_A])
% [h,p,ci,stats]=ttest(result(40:59,2));
% disp(p);
%% ------------------------------permutation test-------------------------
% multcompare_result3 = multcompare(rm,'time','By','groups','Alpha',0.05);
% control_rec_rem_result =  table2array(multcompare_result3(3,4));
% stress_rem_rec_result =  table2array(multcompare_result3(1,4));
%
% P_interactioneffect=[resultlist_P,timegroupP];
% F_interactioneffect=[resultlist_F,timegroupF];
%
% F_rand=zeros(1,1000);
% control_rec_rem_rand = zeros(1,1000);
% stress_rem_rec_rand = zeros(1,1000);
%
% M  = 1000;
% N1 = 39;
% N2 = 20;
% for num=1:M
%     randnum = randperm(N1+N2);
%     rand_index1 = randnum(1:N1);
%     rand_index2 = randnum(N1+1:N1+N2);
%
%     rand_Para1 = result(rand_index1,:);
%     rand_Para2 = result(rand_index2,:);
%     result_rand=cat(1,rand_Para1,rand_Para2);
%     result_rand_copy=result_rand;
%     for i=1:59
%         randnum_two=randperm(2);
%         result_rand(i,1)=result_rand_copy(i,randnum_two(1));
%         result_rand(i,2)=result_rand_copy(i,randnum_two(2));
%     end
%     con3newmean= result_rand(:,1);
%     con4newmean= result_rand(:,2);
%     for j=1:1
%         %%AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABBBBBBBBBBBBBBBBBBBB
%         %%AAAAAAAAAAAAAAAAAAAAABABABBAAABAAAAABBAAABAABABBBABBABBBBBB
%         groups=['AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABBBBBBBBBBBBBBBBBBBB'];
%         groups=groups';
%         t=table(groups, con3newmean(:,j),con4newmean(:,j),...
%             'VariableNames',{'groups','con1','con2'});
%         time={'con1','con2'}';
%         within=table(time,...
%             'VariableNames',{'time'});
%         rm = fitrm(t,'con1-con2 ~groups','WithinDesign',within);
%         [ranovatbl,A,C,D] = ranova(rm,'WithinModel','time');
%
%         timegroupF(j,1)=table2array(ranovatbl(5,4));
%         multcompare_result_rand = multcompare(rm,'time','By','groups','Alpha',0.05);
%         control_rec_rem =  table2array(multcompare_result_rand (3,4));
% %         stress_rem_rec =  table2array(multcompare_result_rand (1,4));
%     end
%     F_rand(num) = timegroupF;
%     control_rec_rem_rand(num) = control_rec_rem;
% %     stress_rem_rec_rand(num) = stress_rem_rec;
%     disp(num)
%
% end
%  P_interactioneffect_rand = (1+length(find(F_rand >= F_interactioneffect)))/(M+1)
%  P_control_rec_rem_rand = (1+length(find(control_rec_rem_rand <= control_rec_rem_result)))/(M+1)
%  P_stress_rem_rec_rand = (1+length(find(stress_rem_rec_rand >= stress_rem_rec_result)))/(M+1)
%
%  P_interactioneffect
%  P_control_rec_rem = table2array(multcompare_result3(3,6))
%  P_stress_rem_rec = table2array(multcompare_result3(1,6))


%% ---------------------------------Bar graph------------------------------
% result_dif = result(:,1)-result(:,2);
% beh1 = result_dif(40:59);beh2 = result_dif(1:39);
% meanData = [mean(beh1),mean(beh2)];
% disp(meanData)
%
% Data = cell(2,1);
% Data{1} = beh1;Data{2} = beh2;
%
%
%
% CList = [152, 215, 184 ;247, 152, 150]./255;
%
% % X-axis labels
% NameList = {'Control','Stress'};
%
% hold on
% % Plot bars ---------------------------------------------------------------
% figure('visible','on','position',[350,200,800,550]);
%
% hold on
%
% for i = 1:length(meanData)
%     b = bar(i,meanData(i),0.5,'stacked');
%     set(b(1),'facecolor',CList(i,:))
%     XA = b(1).XEndPoints.'*ones(1,size(Data{i},1));
%     scatter(XA(:),Data{i},200,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
%                       'CData',CList(i,:),'XJitter','rand','XJitterWidth',0.15)
%     errorbar(b(1).XEndPoints,meanData(i),std(Data{i}',0,2),'vertical',...
%     'LineStyle','none','LineWidth',1,'Color','k')
% end
%
% % ylim([0.4 0.7])
% box off%%add boardline
% grid off%%add gridline
% axis on%%add axis
%
% ax = gca;
%
%
% set(gca,'XTick',[1:length(meanData)]);
%
% set(gca,'XTickLabel',NameList);
%
%
% set(gca,'FontSize',12,'Fontname','Cambria','FontWeight','bold');
%
% % set(gca,'YLim',[0 1]);
%
% ylabel('Change in FC form Remote to Recent','Fontname','Cambria','FontSize',18)
%
% % set(gca,'YTickLabel', {'-40%','-30%','-20%','-10%','0%','10%','20%','30%','40%','50%'});
% % set(gca,'YTickLabel', {'-40%','-20%','0%','20%','40%','60%'}); %for Sscore
% % set(gca,'YTickLabel', {'-60%','-40%','-20%','0%','20%','40%','60%','80%'});
%
% set(gca, 'FontSize', 20);
% % legend(NameList,'Location','NorthEast');
% % title(['interaction effect=',num2str(timegroupP(roi))])
% set(gca, 'Box', 'off', ...                                         % Box
%          'XGrid', 'off', 'YGrid', 'on', ...                        % Grid
%          'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
%          'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
%          'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
% ax = gca;
% ax.LineWidth = 1.5;

%% ----------------------------Anova bargraph--------------------------------------
meanData = [mean(con2sum_control),mean(con1sum_control);mean(con2sum_stress),mean(con1sum_stress)];
DataA = cat(1,con1sum_stress',con2sum_stress');
DataB = cat(1,con1sum_control',con2sum_control');


CList = [248, 188, 168; 178, 164, 201;]./255;
CList = CList([1,2],:);

% X-axis labels
NameList = {'Control','Stress'};

hold on
% Plot bars ---------------------------------------------------------------
barHdl = bar(meanData,'EdgeColor','none','FaceAlpha',.5,'BarWidth',.7);
% Set the color palette
barHdl(1).FaceColor = CList(1,:);
barHdl(2).FaceColor = CList(2,:);

XA = barHdl(1).XEndPoints.'*ones(1,size(DataA,2));
scatter(XA(:),DataA(:),55,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',CList(1,:),'XJitter','rand','XJitterWidth',0.15)
XB = barHdl(2).XEndPoints.'*ones(1,size(DataB,2));
scatter(XB(:),DataB(:),55,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',CList(2,:),'XJitter','rand','XJitterWidth',0.15)

errorbar(barHdl(1).XEndPoints,meanData(:,1),std(DataA,0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')
errorbar(barHdl(2).XEndPoints,meanData(:,2),std(DataB,0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')


ax = gca;
ax.XTick = 1:length(barHdl(1).XEndPoints);
ax.XTickLabel = NameList(:);
set(gca,'FontSize',12,'Fontname','Cambria','FontWeight','bold');

ax.YLabel.String = 'Functional Connectivity (a.u.)';
ax.YLabel.FontSize = 15;
ax1.YLabel.Position = [5 1.4 -1];
ax.LineWidth = 1.5;
ax.TickDir = 'out';

% cd(study_path('pictures'));
% saveas(gca,'FCsum_ANOVA_HIP_neo.png')

%% --------------------------------Save Data-------------------------------
% if timegroupP<0.05
%     cd(study_path('Result/Network_result/43/FC/T_NT_FC_siginteraction'));
%     mkdir(filename)
%     cd(filename)
%     picname=[filename,'.png'];
%     saveas(gcf,picname)
% end
% if saveOption == 1
%
%     picpath = study_path('pictures');
%     % save data
%     filename_stress = strcat(filename,'_stress.csv');
%     filename_control = strcat(filename,'_control.csv');
%
% %     filename_stress = strcat('Think_',filename,'_stress.csv');
% %     filename_control = strcat('Think_',filename,'_control.csv');
% %
%     sheet = 1;
%     xlRange = 'B2';
%
%     %stress
%     % Set the column headers for the table
%     header = {'Group', 'Thinkremote'};
%
%     % Create two columns with identical values for each stress condition
%     colone_remote = repmat({'stressremote'}, length(stress), 1);
%     colone_recent = repmat({'stressrecent'}, length(stress), 1);
%
%     % Concatenate the two sets of column values and transpose them
%     colone = [colone_remote', colone_recent']';
%
%     % Combine the stress data from both conditions into a single matrix
%     stress_data = [con1sum_stress', con2sum_stress']';
%
%     % Create a table using the column headers and stress data
%     table_stress = table(colone, stress_data, 'VariableNames', header);
%
%     % Change the current directory to the specified path
%     cd(picpath);
%
%     % Remove any existing files with the specified file name
%     delete(filename_stress);
%
%     % Write the table to a CSV file with the specified file name
%     writetable(table_stress, filename_stress, 'Delimiter', ',', 'QuoteStrings', true);
%
%     %control
%     header={'Group', 'Thinkremote'};
%     colone_remote=repmat({'controlremote'}, length(con), 1);
%     colone_recent=repmat({'controlrecent'}, length(con), 1);
%     colone=[colone_remote',colone_recent']';
%
%     control_data=[con1sum_control',con2sum_control']';
%
%     table_control=table(colone,control_data,'VariableNames', header);
%     cd(picpath);
%     delete(filename_control);
%     writetable(table_control,filename_control,'Delimiter', ',', 'QuoteStrings', true);
% end
