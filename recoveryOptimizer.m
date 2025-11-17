function [recoveryResults] = recoveryOptimizer(simResults,paramSpecs,realModel,nstarts)

    % This function recovers data simulated by different models on a 
    % categorization task using those same models.
    
    % Used in "Range-frequency effects can explain and eliminate 
    % prevalence-induced concept change"
    % David Levari, dlevari@fas.harvard.edu
    % Last updated 20 May 2022
    
    structSize = length(paramSpecs);
    recoveryResults = struct('realModel', cell(1, structSize), ...
                             'thisModel', cell(1, structSize),...
                             'results',cell(1, structSize));
    for i = 1:length(paramSpecs)
        thisSimModel = char(paramSpecs(i).model);
        theseSimParamsSpecs = paramSpecs(find(strcmp(vertcat(paramSpecs.model),...
            thisSimModel))).values;
        thisSimFunc = str2func(strcat('rllik',thisSimModel));
        tempStringName = strcat('... Fitting'," ",thisSimModel,...
            ' model to simulated'," ",realModel,' data');
        disp(tempStringName);
        recoveryResults(i).realModel = realModel;
        recoveryResults(i).thisModel = thisSimModel;
        recoveryResults(i).results = mfit_optimize_parallel(thisSimFunc,...
            theseSimParamsSpecs,simResults,nstarts);
    end
        
end