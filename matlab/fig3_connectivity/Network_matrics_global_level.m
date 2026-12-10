clc;clear;
matrics_name='NetworkEfficiency';
filename_matric='aEloc.txt ';

%aEg.txt
%aEloc.txt
%aCp.txt
%aLp.txt

%NetworkEfficiency
%SmallWorld


    cd ([study_path('Result/Network_result/43/metrics/con3/'),matrics_name,filesep, 'Group1'])
    con1stress = textread(filename_matric);
    cd ([study_path('Result/Network_result/43/metrics/con3/'),matrics_name,filesep, 'Group2'])
    con1control = textread(filename_matric);
    cd ([study_path('Result/Network_result/43/metrics/con4/'),matrics_name,filesep, 'Group1'])
    con2stress = textread(filename_matric);
    cd ([study_path('Result/Network_result/43/metrics/con4/'),matrics_name,filesep, 'Group2'])
    con2control = textread(filename_matric);

    %study_path('result/network/Think/newdivide/neo/con1/')
    % Alternative con1 metrics directory.
    con3=cat(1,con1stress(:,1),con1control(:,1));
    con4=cat(1,con2stress(:,1),con2control(:,1));



    %% select ROI
    filename=['whole','_','LE','.xlsx'];
    result=cat(2,con3,con4);

    %% reanrange sequence
% cd(study_path('GPPI'));
% stress = importdata('sublist_stressgroup.txt')
% control = importdata('sublist_controlgroup.txt')
% seqlist =cat(1,stress,control)
% resultnew=zeros(length(seqlist),2)
% for i=1:length(seqlist)
%     resultnew(i,:) = result(seqlist(i),:)
% end
    %% normailty test

    con1stress=con3(1:39);
    con1control=con3(40:59);
    con2stress=con4(1:39);
    con2control=con4(40:59);

    [h1,p1,k1,c1] = lillietest(con1stress);
    [h2,p2,k2,c2] = lillietest(con1control);
    [h3,p3,k3,c3] = lillietest(con2stress);
    [h4,p4,k4,c4] = lillietest(con2control);
    %% Statis
    resultlist_P=[];
    resultlist_F=[];
    for j=1:1
        %%AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABBBBBBBBBBBBBBBBBBBB
        %%AAAAAAAAAAAAAAAAAAAAABABABBAAABAAAAABBAAABAABABBBABBABBBBBB
        groups=['AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABBBBBBBBBBBBBBBBBBBB']
        groups=groups'
        t=table(groups, result(:,1),result(:,2),...
            'VariableNames',{'groups','con1','con2'});
        time={'con1','con2'}';
        within=table(time,...
            'VariableNames',{'time'})
        rm = fitrm(t,'con1-con2 ~groups','WithinDesign',within);
        [ranovatbl,A,C,D] = ranova(rm,'WithinModel','time')


        timeeffectP(j,1)=table2array(ranovatbl(4,5))
        groupeffectP(j,1)=table2array(ranovatbl(2,5))
        timegroupP(j,1)=table2array(ranovatbl(5,5))



        timeeffectF(j,1)=table2array(ranovatbl(4,4))
        groupeffectF(j,1)=table2array(ranovatbl(2,4))
        timegroupF(j,1)=table2array(ranovatbl(5,4))

    end
% multcompare_result1 = multcompare(rm,'groups','Alpha',0.05);
% multcompare_result2 = multcompare(rm,'time','Alpha',0.05);

multcompare_result3 = multcompare(rm,'time','By','groups','Alpha',0.05)
control_rec_rem_result =  table2array(multcompare_result3(3,4))
stress_rem_rec_result =  table2array(multcompare_result3(1,4))

P_interactioneffect=[resultlist_P,timegroupP];
F_interactioneffect=[resultlist_F,timegroupF];

% F_rand=zeros(1,1000);
% control_rec_rem_rand = zeros(1,1000);
% stress_rem_rec_rand = zeros(1,1000);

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
%         stress_rem_rec =  table2array(multcompare_result_rand (1,4));
%     end
%     F_rand(num) = timegroupF;
%     control_rec_rem_rand(num) = control_rec_rem;
%     stress_rem_rec_rand(num) = stress_rem_rec;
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

%  end

% resultlist_orinal=resultlist
% resultlist(find(resultlist>0.05))=0

% interactionlist=[]
% for i=1:44
%     if timegroupP(i)<0.05
%         interactionlist=[interactionlist,i]
%     end
% end
%  interactioncell= num2cell(interactionlist)
%
% for i=1:length(interactionlist)
%     newlist=[]
%     newlist=cat(2,con3(:,interactionlist(i)),con4(:,interactionlist(i)))
%     newmeanlist=[]
%     newmeanlist=[mean(con3stress(:,interactionlist(i))),mean(con4stress(:,interactionlist(i)));mean(con3control(:,interactionlist(i))),mean(con4control(:,interactionlist(i)))]
%     interactioncell{2,i}=newlist
%     interactioncell{3,i}=newmeanlist
% end

% path=study_path('result/network/paper_result');
% filepath=[path,'\',filename];
% variablenames={'P_interactioneffect_rand',' P_control_rec_rem_rand','P_stress_rem_rec_rand','P_interactioneffect',' P_control_rec_rem','P_stress_rem_rec'};
% data={P_interactioneffect_rand, P_control_rec_rem_rand,P_stress_rem_rec_rand,P_interactioneffect, P_control_rec_rem,P_stress_rem_rec};
% %  variablenames={'P_interactioneffect_rand',' P_control_rec_rem_rand','P_interactioneffect',' P_control_rec_rem'};
% %  data={P_interactioneffect_rand, P_control_rec_rem_rand,P_interactioneffect, P_control_rec_rem};
%
% ALLdata=cat(1,variablenames,data);
% xlswrite(filepath,ALLdata);
%% ----------------------------Bar-----------------------------------------
result = result(:,1)-result(:,2);
beh1 = result(40:59);beh2 = result(1:39);
meanData = [mean(beh1),mean(beh2)];
disp(meanData)

Data = cell(2,1);
Data{1} = beh1;Data{2} = beh2;



CList = [152, 215, 184 ;247, 152, 150]./255;

% X-axis labels
NameList = {'Control','Stress'};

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

set(gca,'XTickLabel',NameList);


set(gca,'FontSize',12,'Fontname','Cambria','FontWeight','bold');

% set(gca,'YLim',[0 1]);

ylabel('Change in Gamma form Remote to Recent','Fontname','Cambria','FontSize',18)

% set(gca,'YTickLabel', {'-40%','-30%','-20%','-10%','0%','10%','20%','30%','40%','50%'});
% set(gca,'YTickLabel', {'-40%','-20%','0%','20%','40%','60%'}); %for Sscore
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
