clc;clear;
matrics_name='DegreeCentrality';
filename_matric='aDc.txt';

%DegreeCentrality
%NodalEfficiency
%BetweennessCentrality
%NodalLocalEfficiency
%NodalShortestPath
%NodalClustCoeff

 % for i=1:10
 %    if i==10
 %       filename=['CustomPc_Thres0',num2str(i),'.txt']
 %    else
 %       filename=['CustomPc_Thres00',num2str(i),'.txt']
 %    end
 % end

cd ([study_path('Result/Network_result/43/metrics/con3/'),matrics_name,filesep, 'Group1'])
con1stress = textread(filename_matric);
cd ([study_path('Result/Network_result/43/metrics/con3/'),matrics_name,filesep, 'Group2'])
con1control = textread(filename_matric);
cd ([study_path('Result/Network_result/43/metrics/con4/'),matrics_name,filesep, 'Group1'])
con2stress = textread(filename_matric);
cd ([study_path('Result/Network_result/43/metrics/con4/'),matrics_name,filesep, 'Group2'])
con2control = textread(filename_matric);
con3=cat(1,con1stress,con1control);
con4=cat(1,con2stress,con2control);


matric = con4;
matric(:,44) = [];

matric_con    = matric(40:59,:);
matric_stress = matric(1:39,:);
%% for validation
% clc;clear
%
% matrics_name    = {'DegreeCentrality','NodalEfficiency','NodalLocalEfficiency','NodalShortestPath','NodalClustCoeff'};
% filename_matric = {'aDc.txt','aNe.txt','aNLe.txt'};
% for i=1:length(filename_matric)
%     Dir_path = study_path('Result/Network_result/43/nodel_metrics/con3');
%     filename = fullfile(Dir_path,filename_matric{i});
%     data_con3{i}=textread(filename);
% end
%
% for i=1:length(filename_matric)
%     Dir_path = study_path('Result/Network_result/43/nodel_metrics/con4');
%     filename = fullfile(Dir_path,filename_matric{i});
%     data_con4{i}=textread(filename);
% end
% cd(study_path('GPPI'));
% stress=importdata("sublist_stressgroup.txt");
% control=importdata("sublist_controlgroup.txt");
%
% matric = data_con3{1}-data_con4{1};
% matric(:,44) = [];
% matric_con    = matric(control,:);
% matric_stress = matric(stress,:);
%%

%     neo=[21,22,25,26,37:43];
%     MTL=[23,24,27:36];
%     con=[1:20];
%     SFG=[1:6];
%     IFG=[11:16];
%     ONEofIFG=[12];
%     CC=[17:19];
%     MFG=[7:10];
%     whole=[1:43];
%     AMY=[23,24];
%     AMYleft=[23];
%     AMYright=[24];
%     hip=[29:30];
%     para=[31:36];
%     ONEofpara=[32];
%     hip_para=[27:36];
%     ONEofHIP=[29];
%     WHOLE=[1:43];
%     RLPC=[26];
%     LPCC=[21];
%     leftLPC=[25];
%     ONEofSFG=[3];
%     PCC=[21:22];
%     LPC=[25:26];
%     fus=[37:41];
%     PC=[42:43];
%     L_PC=[42];
%     R_PC=[43];
%     oneofSFG=[3];
%     twoofMFG=[7];
%     wholeexcpectamy=[[1:22],[25:43]];
%
%     roi =  [1:43];
%     for i=1:length(roi)
%      con1stress_new(:,i)=con1stress(:,roi(i));
%      con2stress_new(:,i)=con2stress(:,roi(i));
%      con1control_new(:,i)=con1control(:,roi(i));
%      con2control_new(:,i)=con2control(:,roi(i));
%     end
%
%     con1control=con1control_new;
%     con2control=con2control_new;
%     con1stress=con1stress_new;
%     con2stress=con2stress_new;


%     con1control=reshape(con1control,size(con1control,1)*size(con1control,2),1);
%     con2control=reshape(con2control,size(con2control,1)*size(con2control,2),1);
%
%     con1stress=reshape(con1stress,size(con1stress,1)*size(con1stress,2),1);
%     con2stress=reshape(con2stress,size(con2stress,1)*size(con2stress,2),1);


matric_con_mean=mean(matric_con,1);
matric_stress_mean=mean(matric_stress,1);

for i=1:20
    x=matric_con_mean;
    y=matric_con(i,:);
    y=y-x;
    p = polyfit(x, y, 1);
    slope = p(1);
    result_list_con(i)=slope;
end

for i=1:39
    x=matric_con_mean;
    y=matric_stress(i,:);
    y=y-x;
    p = polyfit(x, y, 1);
    slope = p(1);
    result_list_stress(i)=slope;
end

result_list_con_mean=mean(result_list_con);
result_list_stress_mean=mean(result_list_stress);
result=result_list_con_mean-result_list_stress_mean;

result_list=cat(1,result_list_con',result_list_stress');

%% Permutation test
M  = 10000;
N1 = 20;
N2 = 39;

Rr_randlist=zeros(1,M);



for num=1:M
    randnum = randperm(N1+N2);

    rand_index1 = randnum(1:N1);
    rand_index2 = randnum(N1+1:N1+N2);

    rand_Para1  = result_list(rand_index1);
    rand_Para2  = result_list(rand_index2);


    rand_Para1_mean   = mean(rand_Para1);
    rand_Para2_mean   = mean(rand_Para2);

    Rr_randlist(num) =  rand_Para1_mean-rand_Para2_mean;

    disp(num)

end

P_permute_test = (1+length(find(Rr_randlist >= result)))/(M+1);

[h,p_test,ci,stats]=ttest2(result_list_con,result_list_stress);


%% mean scatter plot
x=mean(matric_con);
y=mean(matric_stress);
y=y-x;
scatter(x, y);
% Fit a straight line
p = polyfit(x, y, 1);
slope = p(1);
intercept = p(2);
fprintf('slope is %f, intercept is %f\n', slope, intercept);
% Plot the fitted line
hold on
plot(x, polyval(p, x));
hold off
%
%
result_plot(:,1)=x';
result_plot(:,2)=y';

fprintf('P_permute_test is %f\n',P_permute_test);
fprintf('P_test is %f',p_test);

%% t_test for each link
p_ecah_Link=[];
dif_list=[];
for i=1:43
    [h,p,ci,stats]=ttest2(matric_con(:,i),matric_stress(:,i));
    dif_list(i)=mean(matric_con(:,i))-mean(matric_stress(:,i));
    p_ecah_Link(i)=p;
end
p_ecah_Link = p_ecah_Link';
%%  save data for satter

% csvwrite(study_path('pictures/NT_HDI_Degree_scatterplot.csv'),result_plot);

%% Bargapgh
meanData = [mean(result_list_con),mean(result_list_stress)];
disp(meanData)

DataA = result_list_con;
DataB = result_list_stress;
Data = cell(2,1);
Data{1} = DataA;Data{2} = DataB;

CList = [152, 215, 184, 248, 152, 150]./255;

% X-axis labels
NameList = {'Control','Stress'};

hold on
% Plot bars ---------------------------------------------------------------
figure('visible','on','position',[350,200,800,550]);


color = [152, 215, 184;248, 152, 150]/255;
hold on

for i = 1:length(meanData)
    b = bar(i,meanData(i),0.5,'stacked','EdgeColor','none','FaceAlpha',.5);
    set(b(1),'facecolor',color(i,:))
    XA = b(1).XEndPoints.'*ones(1,size(Data{i},2));
    scatter(XA(:),Data{i},80,'filled','o','MarkerEdgeColor','k','LineWidth',.8,...
                      'CData',color(i,:),'XJitter','rand','XJitterWidth',0.15)
    errorbar(b(1).XEndPoints,meanData(i),std(Data{i},0,2),'vertical',...
    'LineStyle','none','LineWidth',1,'Color','k')
end

% ylim([0.4 0.7])
box off%%add boardline
grid off%%add gridline
axis on%%add axis

set(gca,'XTick',[1:length(meanData)]);

set(gca,'XTickLabel',NameList);

set(gca,'FontSize',18,'Fontname','Arial','FontWeight','bold');

% set(gca,'YLim',[0 1]);

% ylabel('Activation Reorganization index','Fontname','Arial','FontSize',18)

% cd(study_path('pictures'));
% saveas(gca,'NT_HDI_Degree_Bargragh.jpg')
