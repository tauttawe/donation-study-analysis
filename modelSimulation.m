function [simParams,simResults] = modelSimulation(stimuli,model_names,model_params)

    % This function simulates data on a categorization task using the
    % specified computational models.
    
    % Required inputs (generated in the file 'study1_modeling.m'):
    % stimuli: actual data from the categorization task
    % model_names: a 1xN cell array of the names of each model
    % model_params: a 1xN struct of parameter specs for each
                    % model
                        
    % Used in "Range-frequency effects can explain and eliminate 
    % prevalence-induced concept change"
    % David Levari, dlevari@fas.harvard.edu
    % Last updated 20 May 2022
                        
    % Check that the list of models and list of model_params matches.
    % If not, stop and throw an error
    if sum(ismember(model_names,vertcat(model_params.model))) ~= ...
            length(model_names)
        msg = strcat('At least one of the models in your list does not',...
            ' have a corresponding function in this directory of the',...
            ' format rllik[NAME]. Simulation cannot proceed.');
        error(msg)
    end

    % Check that each model in your list has a corresponding rllik function
    % for model-fitting. If not, stop and throw an error.
    list_of_model_funcs = dir(fullfile('rllik*.m'));
    model_file_names = num2cell(zeros(length(list_of_model_funcs),1));
    for k = 1:length(list_of_model_funcs)
        thismodelfilename = list_of_model_funcs(k).name;
        thismodelfilename = erase(thismodelfilename,'rllik');
        thismodelfilename = erase(thismodelfilename,'.m');
        model_file_names{k} = thismodelfilename;
    end

    if sum(ismember(model_names,model_file_names)) ~= length(model_names)
        msg = strcat('At least one of the models in your list does not',...
            ' have a corresponding function in this directory of the',...
            ' format rllik[NAME]. Simulation cannot proceed.');
        error(msg)
    end

    % For each model and supplied parameter specs, generate a random set of 
    % parameter values for each subject being simulated
    for i = 1:length(model_names)
        theseParamSpecs = model_params(find(strcmp(vertcat(model_params.model),...
            model_names{i}))).values;
        simParams(i).model = model_names{i};
        for k = 1:length(stimuli)
            for l = 1:length(theseParamSpecs)
                simParams(i).values(k,l) = unifrnd(theseParamSpecs(l).lb,...
                    theseParamSpecs(l).ub); 
            end
        end
     end
    
    % Generate simulated responses for each model for each participant
    for k = 1:length(stimuli)
        for i = 1:length(simParams)
            thisModelName = simParams(i).model;
            simResults(i).model = thisModelName;
            disp(strcat('... Simulating results for a '," ",...
                        thisModelName,' agent'));
                    thisfunc = str2func(strcat('rllik',thisModelName));
            [~,simResults(i).results(k)] = thisfunc(simParams(i).values(k,:),stimuli(k));
        end 
    end
    
    % Make "responses" in each results frame the simulated responses
    for k = 1:length(stimuli)
        for i = 1:length(simResults)
            simResults(i).results(k).responses = ...
                simResults(i).results(k).simResponse;
        end
    end