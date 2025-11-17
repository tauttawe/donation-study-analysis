function [llik,data] = rllikAVC(params,data)

    % Calculates log-likelihoods for intensity categorization task
    % using a gaussian CDF decision rule with adaptive value coding
    % weighting of stimulus intensity. 
    
    % Used in "Range-frequency effects can explain and eliminate 
    % prevalence-induced concept change"
    % David Levari, dlevari@fas.harvard.edu
    % Last updated  27 Jan 2022
    
    % import parameters
    tau = params(1);
    sigma = params(2);
    windowSize = params(3);
    windowAlpha = params(4);
    Kscale = 100;
    % determine spectrum size
    minintensity = 1;
    maxintensity = max([data.AMOUNT_DISPLAYED]);
    
    spectrum = minintensity:maxintensity; % possible values in continuum

    %preallocate trial-by-trial simulation values
    data.simResponse = zeros(1,length(data(end).AMOUNT_DISPLAYED));
    data.actualintensity = zeros(1,length(data(end).AMOUNT_DISPLAYED)); 
    data.pResponse = zeros(1,length(data(end).AMOUNT_DISPLAYED)); 
    data.thiscdf = zeros(1,length(data(end).AMOUNT_DISPLAYED)); 
    data.tau = zeros(1,length(data(end).AMOUNT_DISPLAYED));
    data.sigma = zeros(1,length(data(end).AMOUNT_DISPLAYED));
    data.threshold = zeros(1,length(data(end).AMOUNT_DISPLAYED)); 
    
    threshold = tau; %initialize threshold for this pp            
    for i = 1:length(data.AMOUNT_DISPLAYED)

        % what objective intensity is being seen?
        actualintensity = data.AMOUNT_DISPLAYED(i);

        % define gaussian CDF for likelihood across intensity spectrum
        thiscdf = normcdf(spectrum,threshold,sigma);

        % update window of recent values
        if i <= round(windowSize) || i < 2
            windowValues = data.actualintensity(1:(i-1));
        else
            windowValues = data.actualintensity((i-round(windowSize)):(i-1));
        end

        % calculate subjective intensity
        perceivedintensity = Kscale*(actualintensity / ...
            (1 + windowAlpha*sum(windowValues)));
         
        perceivedintensity = max(perceivedintensity,minintensity);
        perceivedintensity = min(perceivedintensity,maxintensity);
        
        % get likelihood for this subjective intensity
        pResponse = thiscdf(round(perceivedintensity));
        pResponse = max(eps(1),pResponse);
        pResponse = min(1-eps(1),pResponse);

        % make response based on current pResponse
        coinflip = rand();
        if coinflip < pResponse
             simResponse = 1;
        elseif coinflip > pResponse
             simResponse = 0;
        else
             simResponse = randsample([0,1],1);
        end
        
        % record information from trial
        data.simResponse(i) = simResponse;
        data.actualintensity(i) = actualintensity;
        data.perceivedintensity(i) = perceivedintensity;
        data.pResponse(i) = pResponse;
        data.threshold(i) = threshold;
        data.tau(i) = tau;
        data.sigma(i) = sigma;
        data.thiscdf(i,spectrum) = thiscdf;

    end
    
    data.lliks = zeros(1,length(data.AMOUNT_DISPLAYED)); % initalize by-trial lliks

    for i = 1:length(data.AMOUNT_DISPLAYED)
        if data.donateDecision(i) == 1
            data.lliks(i) = log(data.pResponse(i));
        elseif data.donateDecision(i) == 0
            data.lliks(i) = log((1-data.pResponse(i)));
        end
    end

    
    llik = sum(data.lliks);
    
end