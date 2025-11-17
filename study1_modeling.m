
% Computational modeling of Study 1 in
% "Range-frequency effects can explain and eliminate prevalence-induced
% concept change"
% David Levari, dlevari@fas.harvard.edu
% Last updated 26 May 2022
% Please contact me with any questions.

% This script simulates stimuli for a binary categorization task, or imports 
% it from real data, and then uses different models to simulate 
% responses to those stimuli. It then uses Bayesian Model Comparison to see
% which one best approximates the actual data.

% MATLAB version used: R2020b (see sessionInfo.txt for more details)

% Model comparison, parameter fitting and recovery are performed via the
% mfit package created by Sam Gershman, which you can download at:
% https://github.com/sjgershm/mfit. 

% HOW TO USE THIS SCRIPT
% To run the entire script, click "run." You will be asked whether
% you want to use prefitted models reported in the paper, or refit
% them (this takes a long time).

% TABLE OF CONTENTS
% 1) Data import
% 2) Set parameters specifications for use in model fitting + recovery
% 3) Model Fitting
% 4) Bayesian Model Selection of Study 1 model fits
% 5) Export model fitting results for plotting in R
% 6) Model recovery
% 7) Bayesian model selection for Model Recovery
% 8) Export actual and recovered parameters from model recovery as CSVs
% 9) Supplemental: Modified Range Frequency Model to estimate range-weights (RFTfull)
% 10) Export estimated range-weight parameters from RFTfull model for analysis in R
% 11) Bayesian Model Selection of RFT vs RFT full


%% 1) Data import

% Ask the user whether they want to load pre-cached model fits from the
% "study1modelFits' directory, or refit the models from scratch.

inputOK = false;
while ~inputOK
    loadCachedModelFits = input('Do you want to use pre-cached model fits? [y/n]: ', 's');
    if ~isempty(loadCachedModelFits) && ismember(loadCachedModelFits, {'y', 'n'})
        inputOK = true; 
    end 
end

% Ask the user whether they want to load pre-cached recovery model fits from the
% "study1modelFits' directory, or refit the models from scratch.

inputOK = false;
while ~inputOK
    loadCachedRecoveryFits = input('Do you want to use pre-cached recovery fits? [y/n]: ', 's');
    if ~isempty(loadCachedRecoveryFits) && ismember(loadCachedRecoveryFits, {'y', 'n'})
        inputOK = true; 
    end 
end

dataFileName = 'GenDataModel3.csv';



% Make sure the script can call mfit functions (place the "mfit-master" folder
% in your working directory or the code below won't work properly).

addpath('mfit-master') 

prefs.nstarts = 5; % set number of starts for model fitting

stimuli = study1_data_importer(dataFileName); % load study data

% stimuli = stimuli(1:2); % uncomment this line to test the code with 2 pps

% Set how many trials the experiment should have
prefs.ntrials = 800; 
for p = 1:length(stimuli)
    stimuli(p).N = 800;
end

%% 2) Set parameters specifications for use in model fitting + recovery

% Model 1: Normal CDF (CDF)

% u = [0.01 100];  % parameters of the uniform prior
% paramCDF(1).name = 'threshold';
% paramCDF(1).logpdf = @(x) 0; % uniform log density function for prior
% paramCDF(1).lb = u(1);    % lower bound
% paramCDF(1).ub = u(2);   % upper bound

% u = [0.01 100];  % parameters of the uniform prior
% paramCDF(2).name = 'stdev';
% paramCDF(2).logpdf = @(x) 0;  % log density function for prior
% paramCDF(2).lb = u(1);    % lower bound
% paramCDF(2).ub = u(2);   % upper bound

% Donation Model 1 (MODEL1)

% u = [0.01 1];  % parameters of the uniform prior
% paramMODEL1(1).name = 'm';
% paramMODEL1(1).logpdf = @(x) 0; 
% paramMODEL1(1).lb = u(1);    % lower bound
% paramMODEL1(1).ub = u(2);   % upper bound
% 
% u = [0.01 100];  % parameters of the uniform prior
% paramMODEL1(2).name = 'b';
% paramMODEL1(2).logpdf = @(x) 0; 
% paramMODEL1(2).lb = u(1);    % lower bound
% paramMODEL1(2).ub = u(2);   % upper bound

% Donation Model 2 (MODEL2)

u = [0.01 1];  % parameters of the uniform prior
paramMODEL2(1).name = 'threshold';
paramMODEL2(1).logpdf = @(x) 0; % uniform log density function for prior
paramMODEL2(1).lb = u(1);    % lower bound
paramMODEL2(1).ub = u(2);   % upper bound
 
u = [0.2 0.4];  % parameters of the uniform prior
paramMODEL2(2).name = 'stdev';
paramMODEL2(2).logpdf = @(x) 0;  % log density function for prior
paramMODEL2(2).lb = u(1);    % lower bound
paramMODEL2(2).ub = u(2);   % upper bound

% Donation Model 3 (MODEL3)

u = [0.01 1];  % parameters of the uniform prior
paramMODEL3(1).name = 'threshold';
paramMODEL3(1).logpdf = @(x) 0; % uniform log density function for prior
paramMODEL3(1).lb = u(1);    % lower bound
paramMODEL3(1).ub = u(2);   % upper bound

u = [0.2 0.4];  % parameters of the uniform prior
paramMODEL3(2).name = 'stdev';
paramMODEL3(2).logpdf = @(x) 0;  % log density function for prior
paramMODEL3(2).lb = u(1);    % lower bound
paramMODEL3(2).ub = u(2);   % upper bound

% Donation Model 4 (MODEL4)

u = [0.01 1];  % parameters of the uniform prior
paramMODEL4(1).name = 'threshold';
paramMODEL4(1).logpdf = @(x) 0; % uniform log density function for prior
paramMODEL4(1).lb = u(1);    % lower bound
paramMODEL4(1).ub = u(2);   % upper bound

u = [0.2 0.4];  % parameters of the uniform prior
paramMODEL4(2).name = 'stdev';
paramMODEL4(2).logpdf = @(x) 0;  % log density function for prior
paramMODEL4(2).lb = u(1);    % lower bound
paramMODEL4(2).ub = u(2);   % upper bound

% Donation Model 5 (MODEL5)

u = [0.01 1];  % parameters of the uniform prior
paramMODEL5(1).name = 'threshold';
paramMODEL5(1).logpdf = @(x) 0; % uniform log density function for prior
paramMODEL5(1).lb = u(1);    % lower bound
paramMODEL5(1).ub = u(2);   % upper bound

u = [0.2 0.4];  % parameters of the uniform prior
paramMODEL5(2).name = 'stdev';
paramMODEL5(2).logpdf = @(x) 0;  % log density function for prior
paramMODEL5(2).lb = u(1);    % lower bound
paramMODEL5(2).ub = u(2);   % upper bound

% Donation Model 6 (MODEL6)

u = [0.01 1];  % parameters of the uniform prior
paramMODEL6(1).name = 'threshold';
paramMODEL6(1).logpdf = @(x) 0; % uniform log density function for prior
paramMODEL6(1).lb = u(1);    % lower bound
paramMODEL6(1).ub = u(2);   % upper bound

u = [0.2 0.4];  % parameters of the uniform prior
paramMODEL6(2).name = 'stdev';
paramMODEL6(2).logpdf = @(x) 0;  % log density function for prior
paramMODEL6(2).lb = u(1);    % lower bound
paramMODEL6(2).ub = u(2);   % upper bound

% % Donation Model 9 (MODEL9)

u = [0.01 1];  % parameters of the uniform prior
paramMODEL9(1).name = 'threshold';
paramMODEL9(1).logpdf = @(x) 0; % uniform log density function for prior
paramMODEL9(1).lb = u(1);    % lower bound
paramMODEL9(1).ub = u(2);   % upper bound

u = [0.2 0.4];  % parameters of the uniform prior
paramMODEL9(2).name = 'stdev';
paramMODEL9(2).logpdf = @(x) 0;  % log density function for prior
paramMODEL9(2).lb = u(1);    % lower bound
paramMODEL9(2).ub = u(2);   % upper bound

% % Donation Model 10 (MODEL10)

% u = [0.01 1];  % parameters of the uniform prior
% paramMODEL10(1).name = 'threshold';
% paramMODEL10(1).logpdf = @(x) 0; % uniform log density function for prior
% paramMODEL10(1).lb = u(1);    % lower bound
% paramMODEL10(1).ub = u(2);   % upper bound

% u = [0.01 1];  % parameters of the uniform prior
% paramMODEL10(2).name = 'stdev';
% paramMODEL10(2).logpdf = @(x) 0;  % log density function for prior
% paramMODEL10(2).lb = u(1);    % lower bound
% paramMODEL10(2).ub = u(2);   % upper bound

% Model 2: Bayesian MAP estimator (MAP)

% u = [0.01 100];  % parameters of the uniform prior
% paramMAP(1).name = 'threshold';
% paramMAP(1).logpdf = @(x) 0;
% paramMAP(1).lb = u(1);    % lower bound
% paramMAP(1).ub = u(2);   % upper bound
% 
% u = [0.01 100];  % parameters of the uniform prior
% paramMAP(2).name = 'stdev';
% paramMAP(2).logpdf = @(x) 0;
% paramMAP(2).lb = u(1);    % lower bound
% paramMAP(2).ub = u(2);   % upper bound

% Model 3: Range-Frequency (RFT)

% u = [0.01 100];  % parameters of the uniform prior
% paramRFT(1).name = 'threshold';
% paramRFT(1).logpdf = @(x) 0;
% paramRFT(1).lb = u(1);    % lower bound
% paramRFT(1).ub = u(2);   % upper bound
% 
% u = [0.01 100];  % stdev
% paramRFT(2).name = 'stdev';
% paramRFT(2).logpdf = @(x) 0;
% paramRFT(2).lb = u(1);    % lower bound
% paramRFT(2).ub = u(2);   % upper bound
% 
% u = [1 90];  % parameters of the uniform prior
% paramRFT(3).name = 'window size';
% paramRFT(3).logpdf = @(x) 0;
% paramRFT(3).lb = u(1);    % lower bound
% paramRFT(3).ub = u(2);   % upper bound

% % Model 4: Moving Window (WIN)

% u = [0.01 100];  % parameters of the uniform prior
% paramWIN(1).name = 'threshold';
% paramWIN(1).logpdf = @(x) 0;
% paramWIN(1).lb = u(1);    % lower bound
% paramWIN(1).ub = u(2);   % upper bound

% u = [0.01 100];  % parameters of the uniform prior
% paramWIN(2).name = 'stdev';
% paramWIN(2).logpdf = @(x) 0;
% paramWIN(2).lb = u(1);    % lower bound
% paramWIN(2).ub = u(2);   % upper bound

% u = [1 90];  % parameters of the uniform prior
% paramWIN(3).name = 'window size';
% paramWIN(3).logpdf = @(x) 0;
% paramWIN(3).lb = u(1);    % lower bound
% paramWIN(3).ub = u(2);   % upper bound

% u = [0.01 1];  % parameters of the uniform prior
% paramWIN(4).name = 'window alpha';
% paramWIN(4).logpdf = @(x) 0;
% paramWIN(4).lb = u(1);    % lower bound
% paramWIN(4).ub = u(2);   % upper bound

% % Model 5: Adaptive Value Coding (AVC)

% u = [0.01 100];  % parameters of the uniform prior
% paramAVC(1).name = 'threshold';
% paramAVC(1).logpdf = @(x) 0;
% paramAVC(1).lb = u(1);    % lower bound
% paramAVC(1).ub = u(2);   % upper bound

% u = [0.01 100];  % stdev
% paramAVC(2).name = 'stdev';
% paramAVC(2).logpdf = @(x) 0;
% paramAVC(2).lb = u(1);    % lower bound
% paramAVC(2).ub = u(2);   % upper bound

% u = [1 90];  % parameters of the uniform prior
% paramAVC(3).name = 'window size';
% paramAVC(3).logpdf = @(x) 0;
% paramAVC(3).lb = u(1);    % lower bound
% paramAVC(3).ub = u(2);   % upper bound

% u = [0.01 1];  % parameters of the uniform prior
% paramAVC(4).name = 'window alpha';
% paramAVC(4).logpdf = @(x) 0;
% paramAVC(4).lb = u(1);    % lower bound
% paramAVC(4).ub = u(2);   % upper bound

% Model 6: Range Only (RNG)

% u = [0.01 100];  % parameters of the uniform prior
% paramRNG(1).name = 'threshold';
% paramRNG(1).logpdf = @(x) 0;
% paramRNG(1).lb = u(1);    % lower bound
% paramRNG(1).ub = u(2);   % upper bound
% 
% u = [0.01 100];  % parameters of the uniform prior
% paramRNG(2).name = 'stdev';
% paramRNG(2).logpdf = @(x) 0;
% paramRNG(2).lb = u(1);    % lower bound
% paramRNG(2).ub = u(2);   % upper bound
% 
% u = [1 90];  % parameters of the uniform prior
% paramRNG(3).name = 'window size';
% paramRNG(3).logpdf = @(x) 0;
% paramRNG(3).lb = u(1);    % lower bound
% paramRNG(3).ub = u(2);   % upper bound

% Model 7: Frequency only (FRQ)

% u = [0.01 100];  % parameters of the uniform prior
% paramFRQ(1).name = 'threshold';
% paramFRQ(1).logpdf = @(x) 0;
% paramFRQ(1).lb = u(1);    % lower bound
% paramFRQ(1).ub = u(2);   % upper bound
% 
% u = [0.01 100];  % parameters of the uniform prior
% paramFRQ(2).name = 'stdev';
% paramFRQ(2).logpdf = @(x) 0;
% paramFRQ(2).lb = u(1);    % lower bound
% paramFRQ(2).ub = u(2);   % upper bound
% 
% u = [1 90];  % parameters of the uniform prior
% paramFRQ(3).name = 'window size';
% paramFRQ(3).logpdf = @(x) 0;
% paramFRQ(3).lb = u(1);    % lower bound
% paramFRQ(3).ub = u(2);   % upper bound

% Model 8: Beta-binomial (BTA)

% u = [0.01 100];  % parameters of the uniform prior
% paramBTA(1).name = 'alpha';
% paramBTA(1).logpdf = @(x) 0; 
% paramBTA(1).lb = u(1);    % lower bound
% paramBTA(1).ub = u(2);   % upper bound
% 
% u = [0.01 100];  % parameters of the uniform prior
% paramBTA(2).name = 'beta';
% paramBTA(2).logpdf = @(x) 0;  
% paramBTA(2).lb = u(1);    % lower bound
% paramBTA(2).ub = u(2);   % upper bound
% 
% u = [0.01 100];  % parameters of the uniform prior
% paramBTA(3).name = 'stdev';
% paramBTA(3).logpdf = @(x) 0;
% paramBTA(3).lb = u(1);    % lower bound
% paramBTA(3).ub = u(2);   % upper bound

% Combine params and results each into a single struct for model simulation
% and recovery

param_vars = who('-regexp', 'param');
model_ind = [1,2,3,4,5,6]; % (optional) reorder models to match paper
param_vars = param_vars(model_ind);

for k = 1:length(param_vars)
    paramSpecs(k).model = param_vars(k);
    paramSpecs(k).model = erase(paramSpecs(k).model,'param');
    paramSpecs(k).values = eval(param_vars{k});
end

% Save parameter specifications for use in model recovery later in this
% script
save('study1modelFits/study1_parameter_specifications.mat','paramSpecs')

%% 3) Model Fitting

% Fit each model to actual human data from Study 1
% (warning: this section can take a long time to run from
% scratch.)

if loadCachedModelFits == 'y'
    disp('...Loading pre-cached fits and proceeding to BMS...')
    load('study1modelFits/modelFits_study1.mat')
elseif loadCachedModelFits == 'n'
    % disp('... Fitting control CDF model');
    % resultsCDF = mfit_optimize_parallel(@rllikCDF,...
    %     paramCDF,stimuli,prefs.nstarts);

    % disp('... Fitting MODEL1 model');
    % resultsMODEL1 = mfit_optimize_parallel(@rllikMODEL1,...
    %     paramMODEL1,stimuli,prefs.nstarts);

    disp('... Fitting MODEL2 model');
    resultsMODEL2 = mfit_optimize_parallel(@rllikMODEL2,...
        paramMODEL2,stimuli,prefs.nstarts);

    disp('... Fitting MODEL3 model');
    resultsMODEL3 = mfit_optimize_parallel(@rllikMODEL3,...
        paramMODEL3,stimuli,prefs.nstarts);

    disp('... Fitting MODEL4 model');
    resultsMODEL4 = mfit_optimize_parallel(@rllikMODEL4,...
        paramMODEL4,stimuli,prefs.nstarts);

    disp('... Fitting MODEL5 model');
    resultsMODEL5 = mfit_optimize_parallel(@rllikMODEL5,...
        paramMODEL5,stimuli,prefs.nstarts);

    disp('... Fitting MODEL6 model');
    resultsMODEL6 = mfit_optimize_parallel(@rllikMODEL6,...
        paramMODEL6,stimuli,prefs.nstarts);

    % disp('... Fitting MODEL7 model');
    % resultsMODEL7 = mfit_optimize_parallel(@rllikMODEL7,...
    %     paramMODEL7,stimuli,prefs.nstarts);

    % disp('... Fitting MODEL8 model');
    % resultsMODEL8 = mfit_optimize_parallel(@rllikMODEL8,...
    %     paramMODEL8,stimuli,prefs.nstarts);
    % 
    disp('... Fitting MODEL9 model');
    resultsMODEL9 = mfit_optimize_parallel(@rllikMODEL9,...
        paramMODEL9,stimuli,prefs.nstarts);
    % 
    % disp('... Fitting MODEL10 model');
    % resultsMODEL10 = mfit_optimize_parallel(@rllikMODEL10,...
    %     paramMODEL10,stimuli,prefs.nstarts);

    % disp('... Fitting MAP model');
    % resultsMAP = mfit_optimize_parallel(@rllikMAP,...
    %     paramMAP,stimuli,prefs.nstarts);

    % disp('... Fitting Range-Frequency model');
    % resultsRFT = mfit_optimize_parallel(@rllikRFT,...
    %     paramRFT,stimuli,prefs.nstarts);

    % disp('... Fitting Moving Window model');
    % resultsWIN = mfit_optimize_parallel(@rllikWIN,...
    %     paramWIN,stimuli,prefs.nstarts);

    % disp('... Fitting AVC model');
    % resultsAVC = mfit_optimize_parallel(@rllikAVC,...
    %     paramAVC,stimuli,prefs.nstarts);

    % disp('... Fitting Range-Only model');
    % resultsRNG = mfit_optimize_parallel(@rllikRNG,...
    %     paramRNG,stimuli,prefs.nstarts);
    % 
    % disp('... Fitting Frequency-Only model');
    % resultsFRQ = mfit_optimize_parallel(@rllikFRQ,...
    %     paramFRQ,stimuli,prefs.nstarts);
    % 
    % disp('... Fitting Beta binomial model');
    % resultsBTA = mfit_optimize_parallel(@rllikBTA,...
    %     paramBTA,stimuli,prefs.nstarts);

    % Put all model fitting results in a single struct and reorder to match paper
    results_vars = who('-regexp', 'results');
    %results_ind = [1,2,3,4]; % set model order to match paper
    %results_vars = results_vars(results_ind); % reorder models

    % Create large struct of all fits from all models, by condition
    for i = 1:length(results_vars)
        %results.control(i) = resultsSlicer(eval(results_vars{i}),stimuli,0);
        %results.treatment(i) = resultsSlicer(eval(results_vars{i}),stimuli,1);
        results.all(i) = eval(results_vars{i});
        %results.treatment(i) = eval(results_vars{i});
        %results.control(i) = eval(results_vars{i});
    end
end



%% 4) Bayesian Model Selection of Study 1 model fits

% Make a text list of the models
model_names_temp = {results.all.likfun};
model_names = num2cell(zeros(1,length(model_names_temp)));
for k=1:length(model_names_temp)
    model_names{k} = func2str(model_names_temp{k});
end 
model_names = erase(model_names,'rllik');
model_names = convertCharsToStrings(model_names);
clear model_names_temp;

% Define list of the models to comparem
model_ind = [1:length(model_names)];

% Compute and store BMS results by condition
disp('...doing BMS on model fits from Study 1...')
% bms_results.treatment = mfit_bms(results.treatment(model_ind));x
% bms_results.control = mfit_bms(results.control(model_ind));
bms_results.all = mfit_bms(results.all(model_ind));

% (optional) Redo BMS using BICs
% bms_results.treatment_bic = mfit_bms(results.treatment(model_ind),1);
% bms_results.control_bic = mfit_bms(results.control(model_ind),1);
% bms_results.all_bic = mfit_bms(results.all(model_ind),1);

% Plot BMS results for treatment condition only
%figure(1);
%subplot(2,2,1);
%bar(bms_results.treatment.pxp); colormap bone;
%set(gca,'XTick',[1:length(model_ind)],'XTickLabel',model_names(model_ind),'FontSize',8,'YLim',[0 1]);
%ylabel('Protected exceedance probability','FontSize',10);
%title('Bayesian model comparison (Treatment)','FontSize',12);

% Plot BMS results for control condition only
%subplot(2,2,2);
%bar(bms_results.control.pxp); colormap jet;
%set(gca,'XTick',[1:length(model_ind)],'XTickLabel',model_names(model_ind),'FontSize',8,'YLim',[0 1]);
%ylabel('Protected exceedance probability','FontSize',10);
%title('Bayesian model comparison (Control)','FontSize',12);

% Plot BMS results for all subjects together
subplot(2,2,[3,4]);
bar(bms_results.all.pxp); colormap bone;
set(gca,'XTick',[1:length(model_ind)],'XTickLabel',model_names(model_ind),'FontSize',8,'YLim',[0 1]);
ylabel('Protected exceedance probability','FontSize',10);
title('Bayesian model comparison (All)','FontSize',12);

%% 5) Export model fitting results for plotting in R

% Export model latents to CSVs
resultsToExport = results.all(model_ind);
for i = 1:length(resultsToExport)
    thismodel = func2str(resultsToExport(i).likfun);
    thismodel = erase(thismodel,'rllik');
    % thismodel = thismodel(1:3);
    thisfn = strcat('study1matlabOutput/study1_',thismodel,'_latents.csv');
    exportStructToCSV(resultsToExport(i).latents,thisfn);
end

% Export BMS results of treatment condition to CSV
% exportBMSStructToCSV(bms_results.treatment,...
%   'study1matlabOutput/BMS_results_treatment.csv',model_names);

% Export BMS results of both conditions combined to CSV
exportBMSStructToCSV(bms_results.all,...
   'study1matlabOutput/BMS_results_all.csv',model_names);

% Supplemental: Export BMS results of control condition to CSV
% exportBMSStructToCSV(bms_results.control,...
%    'study1matlabOutput/BMS_results_control.csv',model_names);

%% 6) Model recovery

addpath('mfit-master') 

prefs.nstartsRecovery = 5; % set number of starts for recovery model-fitting

% load parameter specifications from the base directory if they weren't 
% already created by the first section of this script
if exist('paramSpecs','var') ~= 1
    try(load('study1modelFits/study1_parameter_specifications.mat'));
    catch
       error('Error: No parameter values available for recovery.');
    end
end

% Fit and recovery the data simulated by each model
% (warning: this can take a very long time to run from scratch.)

if loadCachedRecoveryFits == 'y'
    disp('...Loading pre-cached recovery fits and proceeding to BMS...')
    disp('(this may take a few minutes)')
    load('study1modelFits/modelRecovery_study1.mat')
elseif loadCachedRecoveryFits == 'n'    
    % Set list and order of models being compared in recovery
    modelsForSimulation = vertcat([paramSpecs.model]);
    modelsForRecovery = modelsForSimulation;

    % Import data from Study 1 to use for recovery
    stimuli = study1_data_importer(dataFileName);
    prefs.ntrials = 800;
    for p = 1:length(stimuli)
        stimuli(p).N = 800;
    end

    % Get stimuli from a specified number of participants for use in simulation
    % (the first number is the number of participants to simulate in the 
    % control condition; the second number is how many to simulate in the treatment condition). 
    stimuli = stimGrabberStudy1(stimuli,10); 
    % stimuli = stimGrabberStudy1(stimuli,1,1); % uncomment to test code with 2 pps

    % Simulate new parameters and responses from each model
    [simParams,simResults] = modelSimulation(stimuli,modelsForSimulation,...
                                             paramSpecs);

    % Do model recovery for every model (takes a long time)
    [recoveryCDF] = recoveryOptimizer(...
        simResults(find(strcmp(vertcat({simResults.model}),'CDF'))).results,...
        paramSpecs,'CDF',prefs.nstartsRecovery);
    [recoveryMAP] = recoveryOptimizer(...
        simResults(find(strcmp(vertcat({simResults.model}),'MAP'))).results,...
        paramSpecs,'MAP',prefs.nstartsRecovery);
    [recoveryRFT] = recoveryOptimizer(...
        simResults(find(strcmp(vertcat({simResults.model}),'RFT'))).results,...
        paramSpecs,'RFT',prefs.nstartsRecovery);
    [recoveryWIN] = recoveryOptimizer(...
        simResults(find(strcmp(vertcat({simResults.model}),'WIN'))).results,...
        paramSpecs,'WIN',prefs.nstartsRecovery);
    [recoveryAVC] = recoveryOptimizer(...
        simResults(find(strcmp(vertcat({simResults.model}),'AVC'))).results,...
        paramSpecs,'AVC',prefs.nstartsRecovery);
    [recoveryRNG] = recoveryOptimizer(...
        simResults(find(strcmp(vertcat({simResults.model}),'RNG'))).results,...
        paramSpecs,'RNG',prefs.nstartsRecovery);
    [recoveryFRQ] = recoveryOptimizer(...
        simResults(find(strcmp(vertcat({simResults.model}),'FRQ'))).results,...
        paramSpecs,'FRQ',prefs.nstartsRecovery);
    [recoveryBTA] = recoveryOptimizer(...
        simResults(find(strcmp(vertcat({simResults.model}),'BTA'))).results,...
        paramSpecs,'BTA',prefs.nstartsRecovery);

    % Combine recovery results into new struct for each real model 
    recoveryResultsAll = [];
    for i = 1:length(modelsForRecovery)
        recoveryResultsAll(i).model = modelsForRecovery{i};
        thisStruct = eval(strcat('recovery',modelsForRecovery{i}));
        for k = 1:length(modelsForRecovery)
            thisModelFit = thisStruct(find(strcmp({thisStruct.thisModel},...
                modelsForRecovery{k}))).results;
            thisStructAll(k) = thisModelFit;
        end
        recoveryResultsAll(i).fits = thisStructAll;
    end

    % Split recovery results by condition
    for i = 1:length(recoveryResultsAll)
        recoveryResults(i).model = modelsForSimulation{i};
        for k = 1:length(recoveryResultsAll)
          %  recoveryResults(i).control(k) = resultsSlicer(recoveryResultsAll(i).fits(k),stimuli,0);
          %  recoveryResults(i).treatment(k) = resultsSlicer(recoveryResultsAll(i).fits(k),stimuli,1);
            recoveryResults(i).all(k) = recoveryResultsAll(i).fits(k);
        end
    end
end

%% 7) Bayesian model selection for Model Recovery
disp('...doing BMS on recovery fits from Study 1...')
for i = 1:length(modelsForRecovery)
   % bms_recoveryResults.control(i) = mfit_bms(recoveryResults(i).control);
   % bms_recoveryResults.treatment(i) = mfit_bms(recoveryResults(i).treatment);
    bms_recoveryResults.all(i) = mfit_bms(recoveryResults(i).all);
end

% % Optional: Refit BMS with BICs
% for i = 1:length(modelsForRecovery)
%     bms_recoveryResults.control(i) = mfit_bms(recoveryResults(i).control,1);
%     bms_recoveryResults.treatment(i) = mfit_bms(recoveryResults(i).treatment,1);
%     bms_recoveryResults.all(i) = mfit_bms(recoveryResults(i).all,1);
% end

% Add model name to BMS struct
for i = 1:length(modelsForRecovery)
    thisModel = modelsForRecovery{i};
    % bms_recoveryResults.control(i).model = thisModel;
    % bms_recoveryResults.treatment(i).model = thisModel;
    bms_recoveryResults.all(i).model = thisModel;
end
             
% Store BMS values from recovery in a struct 
for i = 1:length(bms_recoveryResults.treatment)
    % recoveryOutput.treatment.xps(i,:) = bms_recoveryResults.treatment(i).xp;
    % recoveryOutput.treatment.pxps(i,:) = bms_recoveryResults.treatment(i).pxp;
    % recoveryOutput.control.xps(i,:) = bms_recoveryResults.control(i).xp;
    % recoveryOutput.control.pxps(i,:) = bms_recoveryResults.control(i).pxp;
    recoveryOutput.all.xps(i,:) = bms_recoveryResults.all(i).xp;
    recoveryOutput.all.pxps(i,:) = bms_recoveryResults.all(i).pxp;
end

figure(2);
imagesc(recoveryOutput.all.pxps); colormap(flipud(gray));
title('Recovery PXPs for Study 1','FontSize',20);
set(gca,'XTick',[1:length(modelsForRecovery)],'XTickLabel',...
    modelsForRecovery,'FontSize',10,...
    'YTick',[1:length(modelsForSimulation)],'YTickLabel',...
    modelsForSimulation,'FontSize',10);
xlabel('Model use to fit data','FontSize',10);
ylabel('Model use to generate data','FontSize',10);



%% 8) Export actual and recovered parameters from model recovery as CSVs

% Recovered parameters (all subjects)
% for i = 1:length(recoveryResults)
%     x = recoveryResults(i).all(i).x;
%     thisModelName = recoveryResults(i).model;
%     writematrix(x,strcat('study1matlabOutput/recoveredParameters',...
%         thisModelName,'.csv'));
% end
% 
% % Actual parameters (all subjects)
% for i = 1:length(simParams)
%     x = simParams(i).values;
%     thisModelName = erase(simParams(i).model,'params');
%     writematrix(x,strcat('study1matlabOutput/actualParameters',...
%         thisModelName,'.csv'));
% end
% 
% % Conditions for each subject
% for k=1:length(simResults(1).results)
%     conds(k) = simResults(1).results(k).condition(1);
% end
% writematrix(conds,'study1matlabOutput/study1_conditionsForRecovery.csv')

%% 9) Supplemental: Modified Range Frequency Model to estimate range-weights (RFTfull)

prefs.nstarts = 5; 

% Set parameters for RFTfull model

u = [0.01 100];  % parameters of the uniform prior
paramRFTfull(1).name = 'threshold';
paramRFTfull(1).logpdf = @(x) 0;
paramRFTfull(1).lb = u(1);    % lower bound
paramRFTfull(1).ub = u(2);   % upper bound

u = [0.01 100];  % stdev
paramRFTfull(2).name = 'stdev';
paramRFTfull(2).logpdf = @(x) 0;
paramRFTfull(2).lb = u(1);    % lower bound
paramRFTfull(2).ub = u(2);   % upper bound

u = [1 90];  % parameters of the uniform prior
paramRFTfull(3).name = 'window size';
paramRFTfull(3).logpdf = @(x) 0;
paramRFTfull(3).lb = u(1);    % lower bound
paramRFTfull(3).ub = u(2);   % upper bound

u = [0 1];  % parameters of the uniform prior
paramRFTfull(4).name = 'range weight';
paramRFTfull(4).logpdf = @(x) 0;
paramRFTfull(4).lb = u(1);    % lower bound
paramRFTfull(4).ub = u(2);   % upper bound

if loadCachedModelFits == 'y'
    disp('...Loading pre-cached RFTfull fit and proceeding to BMS...')
    load('study1modelFits/RFTvsRFTfull_modelFits_study1.mat')
elseif loadCachedModelFits == 'n'
    % Fit RFTfull model to actual data from Study 1
    disp('... Fitting Range-Frequency model (full)');
    resultsRFTfull = mfit_optimize_parallel(@rllikRFTfull,...
        paramRFTfull,stimuli,prefs.nstarts);

    % Put all model fitting results in a single struct and reorder to match paper
    results_vars = {'resultsRFT','resultsRFTfull'};

    % Create large struct of all fits from all models, by condition
    for i = 1:length(results_vars)
        resultsRFTcomparison.control(i) = resultsSlicer(eval(results_vars{i}),stimuli,0);
        resultsRFTcomparison.treatment(i) = resultsSlicer(eval(results_vars{i}),stimuli,1);
        resultsRFTcomparison.all(i) = eval(results_vars{i});
    end
end

%% 10) Export estimated range-weight parameters from RFTfull model for analysis in R

rangeweights = resultsRFTcomparison.all(2).x(:,4);
writematrix(rangeweights,'study1matlabOutput/study1_rangeweights_RFTfull.csv');

%% 11) Bayesian Model Selection of RFT vs RFT full

% Make a text list of the models
model_names_temp = {resultsRFTcomparison.treatment.likfun};
rft_model_names = num2cell(zeros(1,length(model_names_temp)));
for k=1:length(model_names_temp)
    rft_model_names{k} = func2str(model_names_temp{k});
end 
rft_model_names = erase(rft_model_names,'rllik');
rft_model_names = convertCharsToStrings(rft_model_names);
clear model_names_temp;

% Define list of the models to compare
rft_model_ind = [1:length(rft_model_names)];

% Do Bayesian Model Selection for RFT vs RFTfull
rft_bms_results.treatment = mfit_bms(resultsRFTcomparison.treatment(rft_model_ind));
rft_bms_results.control = mfit_bms(resultsRFTcomparison.control(rft_model_ind));
rft_bms_results.all = mfit_bms(resultsRFTcomparison.all(rft_model_ind));

% Plot BMS results for treatment condition only
figure(3);
subplot(2,2,1);
bar(rft_bms_results.treatment.pxp); colormap bone;
set(gca,'XTick',[1:length(rft_model_ind)],'XTickLabel',rft_model_names(rft_model_ind),'FontSize',8,'YLim',[0 1]);
ylabel('Protected Exceedance probability','FontSize',10);
title('BMS for RFT models (Treatment)','FontSize',12);

% Plot BMS results for control condition only
subplot(2,2,2);
bar(rft_bms_results.control.pxp); colormap jet;
set(gca,'XTick',[1:length(rft_model_ind)],'XTickLabel',rft_model_names(rft_model_ind),'FontSize',8,'YLim',[0 1]);
ylabel('Protected Exceedance probability','FontSize',10);
title('BMS for RFT models (Control)','FontSize',12);

% Plot BMS results for all subjects together
subplot(2,2,[3 4]);
bar(rft_bms_results.all.pxp); colormap bone;
set(gca,'XTick',[1:length(rft_model_ind)],'XTickLabel',rft_model_names(rft_model_ind),'FontSize',8,'YLim',[0 1]);
ylabel('Protected Exceedance probability','FontSize',10);
title('BMS for RFT models (All)','FontSize',12);

