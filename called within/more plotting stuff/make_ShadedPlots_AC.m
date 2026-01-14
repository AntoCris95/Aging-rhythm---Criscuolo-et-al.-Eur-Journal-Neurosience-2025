
function fig = make_ShadedPlots_AC(data, XAxis, col2use)

if isempty(XAxis)
    XAXis = 1:size(data,2);
end
if nargin < 3
    [cb] = cbrewer('seq', 'Blues', 5);
    col2use(1, :) = cb(5, :);
end

mean_data = nanmean(data);
SE_data = (std(data,'',1,'omitnan'))/sqrt(size(data,1));

fig = shadedErrorBar(XAxis, mean_data, SE_data, 'transparent', 1); hold on;
fixColors(fig, col2use);

AdjAxes_AC;