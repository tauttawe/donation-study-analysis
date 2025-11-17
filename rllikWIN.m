function [llik,data] = rllikWIN(params,data)

    % Calculates log-likelihoods for intensity categorization task
    % using a gaussian CDF decision rule with a moving window.
    
    % Used in "Range-frequency effects can explain and eliminate 
    % prevalence-induced concept change"
    % David Levari, dlevari@fas.harvard.edu
    % Last updated  31 Oct 2019

    % import parameters
    tau = params(1);
    sigma = params(2);
    windowSize = params(3);
    windowAlpha = params(4);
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
    data.windowMean = zeros(1,length(data(end).AMOUNT_DISPLAYED));
    data.windowScale = zeros(1,length(data(end).AMOUNT_DISPLAYED));   
    
    threshold = tau; %initialize threshold for this pp            
    for i = 1:length(data.AMOUNT_DISPLAYED)

        % what objective intensity is being seen?
        actualintensity = data.AMOUNT_DISPLAYED(i);

        % define gaussian CDF for likelihood across intensity spectrum
        thiscdf = normcdf(spectrum,threshold,sigma);

        % get likelihood for this intensity
        pResponse = thiscdf(actualintensity);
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

        % update window of recent values
        if i <= round(windowSize) || i < 2
            windowValues = data.actualintensity(1:i);
        else
            windowValues = data.actualintensity((i-round(windowSize)):i);
        end

        % calculate mean recent intensity value from window
        windowMean = mean(windowValues);

        % determine distance between mean and current threshold
        windowScale = windowMean - threshold;

        % use mean to update threshold
        threshold = threshold + windowScale*windowAlpha;

        % record information from trial
        data.simResponse(i) = simResponse;
        data.actualintensity(i) = actualintensity;
        data.windowMean(i) = windowMean;
        data.windowScale(i) = windowScale;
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