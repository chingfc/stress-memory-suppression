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

matric = 2;

con3 = data_con3{matric};
con4 = data_con4{matric};


con3(:,44)=[];
con4(:,44)=[];

cd(study_path('GPPI'));
stress=importdata("sublist_stressgroup.txt");
control=importdata("sublist_controlgroup.txt");

con3_stress = con3(stress,:);
con3_con = con3(control,:);

con4_stress = con4(stress,:);
con4_con = con4(control,:);

con3 = cat(1,con3_stress,con3_con);
con4 = cat(1,con4_stress,con4_con);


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

for i=1:length(ROI_list)
    temp = con3;

    temp = mean(temp(:,ROI_list{i}),2);

    result_con3(:,i) = temp;

end



for i=1:length(ROI_list)
    temp = con4;

    temp = mean(temp(:,ROI_list{i}),2);

    result_con4(:,i) = temp;

end

% con3 = result_con3;
% con4 = result_con4;
%% mean scatter plot
% x=mean(con3(1:39,:));
% y=mean(con4(1:39,:));

x=mean(con3(40:59,:));
y=mean(con4(40:59,:));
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
%%
x=mean(con3(1:39,:));
y=mean(con4(1:39,:));
y=y-x;
p = polyfit(x, y, 1);
slope1 = p(1);

[r1,p1] = corr(x',y');

x=mean(con3(40:59,:));
y=mean(con4(40:59,:));
y=y-x;
p = polyfit(x, y, 1);
slope2 = p(1);

[r2,p2] = corr(x',y');

x=mean(con3(40:59,:));
y=mean(con3(1:39,:));
y=y-x;
p = polyfit(x, y, 1);
slope3 = p(1);

[r3,p3] = corr(x',y');

x=mean(con4(40:59,:));
y=mean(con4(1:39,:));
y=y-x;
p = polyfit(x, y, 1);
slope4 = p(1);

[r4,p4] = corr(x',y');

% result_1 = slope1-slope2;
% result_2 = slope4-slope3;

result_1 = r1-r2;
result_2 = r4-r3;

%% permutation test 1
M  = 10000;
N1 = 20;
N2 = 39;

Rr_randlist=zeros(1,M);



for num=1:M
    randnum = randperm(N1+N2);

    rand_index1 = randnum(1:N1);
    rand_index2 = randnum(N1+1:N1+N2);

    x=mean(con3(rand_index1,:));
    y=mean(con4(rand_index1,:));
    [r_rand1]=corr(x',y')
    y=y-x;
    p = polyfit(x, y, 1);
    slope1_rand = p(1);

    x=mean(con3(rand_index2,:));
    y=mean(con4(rand_index2,:));
    [r_rand2]=corr(x',y')
    y=y-x;
    p = polyfit(x, y, 1);
    slope2_rand = p(1);

    % rand_result(num) = slope1_rand - slope2_rand;
    rand_result(num) = r_rand1 - r_rand2;

    disp(num)

end
clear slope1_rand slope2_rand
P_permute_test_1 = (1+length(find(rand_result >= result_1)))/(M+1);

%% permutation test 2
M  = 10000;
N1 = 20;
N2 = 39;

Rr_randlist=zeros(1,M);



for num=1:M
    randnum = randperm(N1+N2);

    rand_index1 = randnum(1:N1);
    rand_index2 = randnum(N1+1:N1+N2);

    x=mean(con3(rand_index1,:));
    y=mean(con3(rand_index2,:));
    y=y-x;
    p = polyfit(x, y, 1);
    slope1_rand = p(1);

    x=mean(con4(rand_index1,:));
    y=mean(con4(rand_index2,:));
    y=y-x;
    p = polyfit(x, y, 1);
    slope2_rand = p(1);

    rand_result(num) = slope2_rand - slope1_rand;

    disp(num)

end
clear slope1_rand slope2_rand
P_permute_test_2 = (1+length(find(rand_result >= result_2)))/(M+1);
