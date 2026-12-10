clc;clear
cd(study_path('GPPI/43/43con3sym'));
load matrices.mat
con1=roi_stats_matrix;

cd(study_path('GPPI/43/43con4sym'));
load matrices.mat
con2=roi_stats_matrix;

directed_reorganization=con1-con2;

% directed_reorganization(find(directed_reorganization>0))=0;
% directed_reorganization=abs(directed_reorganization);

con_list=importdata(study_path('GPPI/sublist_controlgroup.txt'));
stress_list=importdata(study_path('GPPI/sublist_stressgroup.txt'));

con1_con = con1(:,:,con_list);
con2_con = con2(:,:,con_list);
con1_str = con1(:,:,stress_list);
con2_str = con2(:,:,stress_list);

directed_reorganization_control = directed_reorganization(:,:,con_list);
directed_reorganization_stress = directed_reorganization(:,:,stress_list);

directed_reorganization_order = cat(3,directed_reorganization_control,directed_reorganization_stress);
% directed_reorganization_order = cat(3,con1_str,con2_str);

for i = 1:size(directed_reorganization_order,3)
    temp = squareform(tril(directed_reorganization_order(:,:,i),-1));
    data(:,i) =   temp;
end
data = data';
% ------------------------------------NBS----------------------------------
adj = load(study_path('result/Network_result/43/NBS/group_dif_reorganization/Edge_ComnetMat.mat'));
adj = adj.Comnet;
adj = adj{2};
% adj([1:22,24:43],[1:22,24:43]) = 0;
adj=squareform(tril(adj,-1))';

for i=1:size(data,1)
    temp = data(i,:);
    temp(adj==0)=[];
    data_nbs(i,:)=temp;
end
data = data_nbs;

% % ------------------------------------Non-NBS----------------------------------
% adj = load(study_path('result/Network_result/43/NBS/group_dif_reorganization/Edge_ComnetMat.mat'));
% adj = adj.Comnet;
% adj = adj{2};
% % adj([1:22,24:43],[1:22,24:43]) = 0;
% adj=squareform(tril(adj,-1))';
%
% for i=1:40
%     temp = data(i,:);
%     temp(adj~=0)=[];
%     data_nbs(i,:)=temp;
% end
% data = data_nbs;

% Define inputs
% Supply the analysis variables below
participant_data = mean(data,2); % Participant by feature matrix
labels = cat(1,zeros(length(con_list),1),ones(length(stress_list),1));% Column vector of class labels

% %shuffle
% x = 1:59;
% shuffled_x = x(randperm(length(x)));
%
% participant_data=participant_data(shuffled_x);
% labels = labels(shuffled_x);

num_samples = size(participant_data, 1);
num_folds = num_samples;

for i = 1:num_folds
    % Create training and test sets
    train_data = participant_data;
    train_data(i, :) = []; % Exclude the held-out participant
    train_labels = labels;
    train_labels(i) = [];

    test_data = participant_data(i, :);
    test_label = labels(i);

    model = fitglm(train_data, train_labels,'Distribution', 'binomial');
    predict_label = predict(model, test_data);
    accuracy = (round(predict_label) == test_label);
    predict_score_List(i) = predict_label;
    predict_label_List(i) = round(predict_label);
    cv_acc(i) = accuracy;
end
% Calculate mean classification accuracy
avg_accuracy = mean(cv_acc,2);
%%  ROC

[x,y,T,AUC] = perfcurve(labels,predict_score_List,'1');

fill_x = [x(1); x(:); x(end)]; % Close the polygon with the line endpoints
fill_y = [0; y(:); 0]; % Close the bottom of the filled region at zero
% Draw the filled region
fill(fill_x, fill_y, [218, 225, 238]/255, 'FaceAlpha', 0.8,'EdgeColor',[255,255,255]/255);
hold on

plot(x,y,'Color',[110, 117, 180]/255,'LineWidth',2)
ylabel('TPR(sensitivity)')
xlabel('FPR(1-Specificity)')
title('ROC Curve for Logistic Regression')
ax = gca;
ax.XLim=[-0.1,1.1];
ax.YLim=[-0.1,1.1];
rocObj = rocmetrics(labels,predict_score_List,'1');
plot(rocObj)
set(gca,'FontSize',12,'Fontname','Cambria','FontWeight','bold');

set(gca, 'Box', 'off', ...                                         % Box
         'XGrid', 'off', 'YGrid', 'off', ...                        % Grid
         'TickDir', 'out', 'TickLength', [.005 .005], ...          % Ticks
         'XMinorTick', 'off', 'YMinorTick', 'off', ...             % Minor ticks
         'XColor', [.1 .1 .1],  'YColor', [.1 .1 .1])              % Axis colors
%% Confusion matrix

A = cell(size(labels)); % Create an empty cell array B with the size of A

for i = 1:numel(labels)
    if labels(i) == 1
        A{i} = 'Stress';
    else
        A{i} = 'Control';
    end
end

B = cell(size(predict_label_List)); % Create an empty cell array B with the size of A

for i = 1:numel(predict_label_List)
    if predict_label_List(i) == 1
        B{i} = 'Stress';
    else
        B{i} = 'Control';
    end
end

cm = confusionchart(A, B);
% cm.ColumnSummary = 'column-normalized';
cm.RowSummary = 'row-normalized';
ylabel('')
xlabel('')
% ylabel('True class')
% xlabel('Predicted class')
set(gca,'FontSize',20,'Fontname','Cambria');

cm = [11,9;5,34];

%% permutation test
% num_permutations = 5000;
% null_acc = zeros(num_folds, 1);
% data_selected = participant_data;
%
% tic
% for i = 1:num_permutations
%     % Permute class labels
%     permuted_labels = labels(randperm(num_samples));
%
%     for j = 1:num_folds
%         train_data = data_selected;
%         train_data(j, :) = []; % Exclude the held-out participant
%         train_labels = permuted_labels;
%         train_labels(j) = [];
%         test_data = data_selected(j, :);
%         test_label = permuted_labels(j);
%
%         % Train and test the SVM
%         model = fitglm(train_data, train_labels);
%         predict_label = predict(model, test_data);
%         accuracy = (round(predict_label) == test_label);
%         null_acc(j) = accuracy;
%     end
%     disp(i)
%     null_acc_mean(i) = mean(null_acc);
% end
%
% elapsedTime = toc;
% disp(['Elapsed time: ', num2str(elapsedTime), ' seconds']);
%
%
% % Calculate p-values
% p_value = sum(null_acc_mean >= M) / num_permutations;
