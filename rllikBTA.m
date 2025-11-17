function [llik,data] = rllikBTA(params,data)
    
    % Calculates log-likelihoods for intensity categorization task
    % using a beta-binomial learning model.
    
    % Used in "Range-frequency effects can explain and eliminate 
    % prevalence-induced concept change"
    % David Levari, dlevari@fas.harvard.edu
    % Last updated 20 May 2022

    % import parameters
    alpha_par = params(1); % alpha parameter for beta distribution
    beta_par = params(2); % beta parameter for beta distribution
    sigma = params(3);

    % determine spectrum size
    minintensity = 1;
    maxintensity = max([data.AMOUNT_DISPLAYED]);
    
    spectrum = minintensity:maxintensity; % possible values in continuum

    %preallocate trial-by-trial simulation values
    data.simResponse = zeros(1,length(data(end).AMOUNT_DISPLAYED));
    data.actualintensity = zeros(1,length(data(end).AMOUNT_DISPLAYED)); 
    data.pResponse = zeros(1,length(data(end).AMOUNT_DISPLAYED)); 
    data.thiscdf = zeros(1,length(data(end).AMOUNT_DISPLAYED)); 
    data.alphapar = zeros(1,length(data(end).AMOUNT_DISPLAYED));
    data.betapar = zeros(1,length(data(end).AMOUNT_DISPLAYED));
    data.threshold = zeros(1,length(data(end).AMOUNT_DISPLAYED)); 
    data.prior = zeros(1,length(data(end).AMOUNT_DISPLAYED));
    
    % define starting parameters and initialize prior
    currentAlpha = alpha_par;
    currentBeta = beta_par;
    
    prior = log(betapdf(spectrum/100,currentAlpha,currentBeta));
    
    for i = 1:length(data.AMOUNT_DISPLAYED)

        % use current prior to update threshold value
        [~,threshold] = max(prior);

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
        
        % Update beta dist parameters based on response
        if simResponse == 1
            currentAlpha = currentAlpha + 1;
        else
            currentBeta = currentBeta + 1;
        end

        % Get posterior
        posterior = log(betapdf(spectrum/100,currentAlpha,currentBeta));

        % record information from trial
        data.simResponse(i) = simResponse;
        data.actualintensity(i) = actualintensity;
        data.pResponse(i) = pResponse;
        data.alpha_par(i) = currentAlpha;
        data.beta_par(i) = currentBeta;
        data.threshold(i) = threshold;
        data.thiscdf(i,spectrum) = thiscdf;
        data.prior(i,spectrum) = prior;

        % set new prior to current posterior for upcoming trial
        prior = posterior;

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