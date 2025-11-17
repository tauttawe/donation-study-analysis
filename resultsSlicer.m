function newresults = resultsSlicer(results,stim,condition)

    % Takes a combined set of model results and returns only those in
    % a specific condition
    
    % Used in "Range-frequency effects can explain and eliminate 
    % prevalence-induced concept change"
    % David Levari, dlevari@fas.harvard.edu
    % Last updated 25 May 2022
    
    % find pps in stim with the desired condition
    for i = 1:length(stim)
        conds(i) = (stim(i).condition(1));
    end
    
    newresults = results;
    
    for k = 1:length(results)
        newresults(k).logpost = newresults.logpost([find(conds == condition)]);
        newresults.loglik = newresults.loglik([find(conds == condition)]);
        newresults.x = newresults.x([find(conds == condition)],:);
        newresults.H = newresults.H([find(conds == condition)]);
        newresults.bic = newresults.bic([find(conds == condition)]);
        newresults.aic = newresults.aic([find(conds == condition)]);
        newresults.latents = newresults.latents([find(conds == condition)]);
    end