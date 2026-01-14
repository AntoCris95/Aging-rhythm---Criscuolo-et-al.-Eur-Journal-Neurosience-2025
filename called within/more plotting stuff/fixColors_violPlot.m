

function fixColors_violPlot(fig, col2use)

N = length(fig{3}.Children); Nelem = N-2; % 2 Line

if ~exist('col2use', 'var')

    % colour palette
    [cb] = cbrewer('seq', 'Blues', 12);
    col2use(1, :) = cb(12, :);
    col2use(2, :) = cb(10, :);
    col2use(3, :) = cb(8, :);
end

Ncols = size(col2use,1);
if Nelem > Ncols
    col2use = repmat(col2use, [round(Nelem/Ncols), 1]);
end

col2use = col2use(size(col2use,1):-1:1,:);

for nn = 3:N
    fig{3}.Children(nn).FaceColor = col2use(nn-2,:);
    fig{3}.Children(nn).FaceAlpha = 1; % could fade
end

a = gca; 
a.XColor = ones([1,3]);
AdjAxes_AC