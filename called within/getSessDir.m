
% Use this function to retrieve info about directories

% Created in July 2020
% Written by Antonio Criscuolo


function datadir = getSessDir(group)

if strcmp(computer, 'PCWIN64')
    datadir.main = 'E:\Ageing';
    datadir.data = 'E:\Ageing';

else
    datadir.main = 'D:\Ageing';
    datadir.data = 'D:\Ageing';
end

% Specify group

if nargin <1
    group = input('Group number?');
end

datadir.groupN = group;

if group == 1
    datadir.group = fullfile(datadir.data, 'HY');
    
    files = dir(fullfile(datadir.group, '*.hdr'));
    datadir.NSubj = length(files);
    
    for ss = 1:datadir.NSubj
        tmp = strsplit(files(ss).name, '.');
        datadir.SubjNames{ss} = tmp{1};
    end
else
    datadir.group = fullfile(datadir.data, 'HO');
    
    files = dir(datadir.group);
    n = 1;
    for ss = 1:length(files)
        if ~isempty(dir(fullfile(datadir.group, files(ss).name, '*.vhdr')))
        tmp = strsplit(files(ss).name, '-');
        datadir.SubjNames{n} = tmp{1};
        n = n+1;
        end
    end
    datadir.NSubj = length(datadir.SubjNames);
end

datadir.output = fullfile(datadir.data, 'DATAproc');
datadir.Fig2save = fullfile(datadir.data, 'Figures');
