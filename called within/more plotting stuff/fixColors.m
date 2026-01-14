
function fixColors(fig, col2use)

edgeColor = col2use+(1-col2use)*0.2;

fig.mainLine.Color = col2use;
fig.patch.FaceColor = col2use+.01;
fig.patch.FaceAlpha = .7;
fig.edge(1).Color = edgeColor;
fig.edge(2).Color = edgeColor;