function [llik,data] = rllikCDF(params,data)
    
    % Calculates log-likelihoods for categorization task
    % using a fixed gaussian CDF decision rule (no adaptation).
    
    % Used in "Range-frequency effects can explain and eliminate 
    % prevalence-induced concept change"
    % David Levari, dlevari@fas.harvard.edu
    % Last updated  31 Oct 2019

    % import parameters
    tau = params(1); % starting CDF threshold value
    sigma = params(2); % CDF stdev
    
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
    
    for i = 1:length(data.AMOUNT_DISPLAYED)

        % what objective intensity is being seen on this trial?
        actualintensity = data.AMOUNT_DISPLAYED(i);

        % define CDF to get likelihoods for all possible values
        thiscdf = normcdf(spectrum,tau,sigma);

        % get likelihood for this value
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

        % record information from trial
        data.simResponse(i) = simResponse;
        data.actualintensity(i) = actualintensity;
        data.pResponse(i) = pResponse;
        data.tau(i) = tau;
        data.sigma(i) = sigma;
        data.thiscdf(i,1:maxintensity) = thiscdf;

    end
    
    data.lliks = zeros(1,length(data.AMOUNT_DISPLAYED)); % initalize by-trial lliks
    
    % record llik for this trial
    for i = 1:length(data.AMOUNT_DISPLAYED)
        if data.donateDecision(i) == 1
            data.lliks(i) = log(data.pResponse(i));
        elseif data.donateDecision(i) == 0
            data.lliks(i) = log((1-data.pResponse(i)));
        end
    end
    
    % get summed llik for participant
    llik = sum(data.lliks);
    
end