
% runSTATS_AC

if method == 1

    % mixed models

    GroupN = 2;
    varOI = [HY; HO];

    f = numel(HY); % subj * trials
    GroupID = ones([size(varOI,1)*size(varOI,2),1]); % subj * trials across groups
    GroupID(f+1:f*2) = 2; % group 2

    PID = 1:size(varOI,1); PID = repmat(PID', [1,size(varOI,2)]); % participant ID (1,2,3,..)
    PID = reshape(PID', [numel(PID), 1]); % vectorize

    % prep data

    varOI = reshape(varOI', [numel(varOI),1]);

    Tab = table(varOI, GroupID, PID, 'VariableNames', {'varOI', 'Group', 'Participant'});
    lme = fitlme(Tab, 'varOI ~ Group + (1 | Participant)', 'StartMethod', 'random'); % intercept varies per participant, random effect

    [B, Bnames, stats] = randomEffects(lme);

    Stats.(fname).lme = lme;
    Stats.(fname).randEff = stats;

    if Stats.(fname).lme.anova{end,end} < .05
        % p2show = sprintf('p = %s', num2str(round(Stats.(fname).lme.anova{end,end},3)));
        % 
        % a = gca; a.YLim(2) = a.YLim(2)*1.2;
        % text(a.XLim(2)*.4, a.YLim(2)*.7, p2show, 'fontsize', 12, 'fontweight', 'bold', 'color', 'c');
    end

elseif method == 2

    HY = HY(:); HO =  HO(:);


    % Stats w permutation tests
    permutations = 1000;
    [p, obsdiff, effectsize] = permutationTest(HY, HO, permutations);

    if p ~= 0 && p < .001
        p2show = 'p < .001';
    else
        p2show = sprintf('p = %s', num2str(round(p,3)));
    end
    if p <= .05
    a = gca; a.YLim(2) = a.YLim(2)*1.2;
    text(a.XLim(2)*.4, a.YLim(2)*.7, p2show, 'fontsize', 12, 'fontweight', 'bold', 'color', 'c');
    end

    if vars == 1
        Stats.(fname).perm{1,1} = 'pvals'; Stats.(fname).perm{1,2} = 'Obs Diff'; Stats.(fname).perm{1,3} = 'Eff Size';
        Stats.(fname).perm{2,1} = p; Stats.(fname).perm{2,2} = obsdiff; Stats.(fname).perm{2,3} = effectsize;
    else
        Stats2.(fname).perm{1,1} = 'pvals'; Stats2.(fname).perm{1,2} = 'Obs Diff'; Stats2.(fname).perm{1,3} = 'Eff Size';
        Stats2.(fname).perm{2,1} = p; Stats2.(fname).perm{2,2} = obsdiff; Stats2.(fname).perm{2,3} = effectsize;
    end


elseif method == 3


    NSubj = 22; GroupN = [11,11];
    GroupLabels = cell([NSubj,1]);
    GroupLabels(1:11) = {'HY'};
    GroupLabels(12:end) = {'HO'};

    Timepoints = [3:7]'; % tone positions

    GroupData = nan(NSubj,length(Timepoints));

    for tt = 1:length(Timepoints)
        GroupData(:,tt) = [AvgPeak.N100.PeakAmplitude{1}(1:GroupN(1),tt);AvgPeak.N100.PeakAmplitude{2}(1:GroupN(2),tt)];
    end

    % Create a table

    T = table(GroupLabels, GroupData(:,1), GroupData(:,2), GroupData(:,3), GroupData(:,4), GroupData(:,5), ...
        'VariableNames', {'Group', 't3','t4','t5','t6','t7'});


    % Fit a repeated measures model

    RM = fitrm(T, 't3-t7 ~ Group', 'WithinDesign', Timepoints);


    % Perform repeated measures analysis of variance

    ranovatbl = ranova(RM);

    Stats.N100PeakAmp.RM = RM;
    Stats.N100PeakAmp.RMtable = ranovatbl;


    % levene's test of homogeneity of variance

    % data1 = GroupData(1:GroupN(1),:);
    % data2 = GroupData(GroupN(1)+1:end,:);
    % 
    % [p,stats] = vartestn([data1(:), data2(:)], 'testtype','LeveneQuadratic', 'display', 'off');
    % 
    % % STATS.([fname '_levene_p']) = p;
    % % STATS.([fname '_levene']) = stats;
    % 
    % 
    % % Normality
    % 
    % data2use = [data1(:); data2(:)]; 
    % % data2use = data2use - nanmean(data2use);
    % % figure; histogram(data2use); 
    % 
    % outliers = 2.5*median(abs(data2use), 1,'omitnan');
    % data2use(abs(data2use) >= outliers) = nan;
    % 
    % figure; histogram(data2use);
    % 
    % % data2use = data2use - nanmean(data2use);
    % % figure; histogram(data2use);
    % 
    % [H, pValue, SWstatistic] = swtest(data2use, .05)
    % 
    % % Sphericity
    % 
    % tbl = mauchly(RM)


    
    % Follow-up within groups

% %     % Create a table
% % 
% %     sub2use = 1:18;
% %     sub2use = 18:36;
% % 
% %     T = table(GroupLabels(sub2use), GroupData(sub2use,1), GroupData(sub2use,2), GroupData(sub2use,3), GroupData(sub2use,4), GroupData(sub2use,5), ...
% %         'VariableNames', {'Group', 't3','t4','t5','t6','t7'});
% % 
% % 
% %     % Fit a repeated measures model
% % 
% %     RM = fitrm(T, 't3-t7 ~ 1', 'WithinDesign', Timepoints);
% % 
% % 
% %     % Perform repeated measures analysis of variance
% % 
% %     ranovatbl = ranova(RM)



end