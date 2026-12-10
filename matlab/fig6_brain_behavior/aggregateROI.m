function conn18 = aggregateROI(conn43)
% aggregateROI Aggregates a 43x43xN connectivity matrix into an 18x18xN ROI matrix
%
%   conn18 = aggregateROI(conn43) takes a 3D matrix conn43 of size
%   [43, 43, N] (e.g., N subjects) and returns conn18 of size [18, 18, N],
%   where each ROI is defined by predefined node indices and values are
%   averaged over all node pairs within each ROI-ROI block.
%
%   Example:
%       conn43 = randn(43,43,59);
%       conn18 = aggregateROI(conn43);
%       size(conn18)  % should be [18 18 59]

    % Check input dimensions
    if ndims(conn43) ~= 3 || size(conn43,1) ~= 43 || size(conn43,2) ~= 43
        error('Input must be a 43x43xN matrix.');
    end

    % Define ROI node indices
    roiNodes = {
        1:6,        ... % 1  SFG
        7:10,       ... % 2  MFG
        11:16,      ... % 3  IFG
        17:20,      ... % 4  CC
        21,         ... % 5  PCC_L
        22,         ... % 6  PCC_R
        23,         ... % 7  AMY_L
        24,         ... % 8  AMY_R
        25,         ... % 9  LPC_L
        26,         ... % 10 LPC_R
        [28,30],    ... % 11 HIP_L
        [27,29],    ... % 12 HIP_R
        [32,34,36], ... % 13 Para_L
        [31,33,35], ... % 14 Para_R
        [37,39,41], ... % 15 FusG_L
        [38,40],    ... % 16 FusG_R
        42,         ... % 17 PC_R
        43            % 18 PC_L
    };
    nROI = numel(roiNodes);
    nSubj = size(conn43,3);

    % Preallocate output
    conn18 = zeros(nROI, nROI, nSubj);

    % Loop over subjects
    for sub = 1:nSubj
        M = conn43(:,:,sub);
        for i = 1:nROI
            idx_i = roiNodes{i};
            for j = 1:nROI
                idx_j = roiNodes{j};
                block = M(idx_i, idx_j);
                conn18(i,j,sub) = mean(block(:));
            end
        end
    end
end
