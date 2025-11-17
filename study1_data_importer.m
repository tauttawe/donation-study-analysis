

function [realdata] = study1_data_importer(datafile)

    % Imports data from Study 1. 
    
    % Used in "Range-frequency effects can explain and eliminate 
    % prevalence-induced concept change"
    % David Levari, dlevari@fas.harvard.edu
    % Last updated 26 May 2022
    
    opts = detectImportOptions(datafile);

    opts = setvartype(opts,{'donateDecision'},'double');
    temptable = readtable(datafile,opts);
    tempdata = table2array(temptable(:,1:3));

    % create indices for number of participants
    numPps = length(unique(tempdata(:,1)));
    pps = unique(tempdata(:,1));

    % create nested struct of study data
    for i = 1:length(pps)
       index1 = tempdata(:,1) == pps(i);
       realdata(i).participant = tempdata(index1,1)';
       realdata(i).AMOUNT_DISPLAYED = tempdata(index1,2)';
       realdata(i).donateDecision = tempdata(index1,3)';
       %realdata(i).streak = tempdata(index1,4)';
    end

