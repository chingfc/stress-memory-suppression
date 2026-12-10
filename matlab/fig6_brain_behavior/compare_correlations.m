function [z, p] = compare_correlations(r1, n1, r2, n2)
    % Inputs:
    %   r1, r2: Two correlation coefficients (e.g., 0.5 and 0.7)
    %   n1, n2: Sample sizes for each correlation
    % Outputs:
    %   z: Fisher z statistic
    %   p: Two-sided p-value
    % if abs(r1) >= 1 || abs(r2) >= 1
    % error('Correlations r1 and r2 must be in (-1, 1).');
    % end
    %
    % if n1 <= 3 || n2 <= 3
    % error('Sample sizes n1 and n2 must exceed 3.');
    % end

    % Fisher r-to-z transformation
    z1 = 0.5 * log((1 + r1) / (1 - r1));
    z2 = 0.5 * log((1 + r2) / (1 - r2));

    % Standard error
    se = sqrt(1 / (n1 - 3) + 1 / (n2 - 3));

    % z statistic
    z = (z1 - z2) / se;

    % Two-sided p-value
    p = 2 * (1 - normcdf(abs(z)));
end
