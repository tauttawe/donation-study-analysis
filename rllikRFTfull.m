function [llik,data] = rllikRFTfull(params,data)

    % Calculates log-likelihoods for intensity categorization task
    % using a gaussian CDF decision rule with Range-Frequency 
    % weighting of stimulus intensity with fixed range weight. 
    
    % Used in "Range-frequency effects can explain and eliminate 
    % prevalence-induced concept change"
    % David Levari, dlevari@fas.harvard.edu
    % Last updated 2-20-18

    % import parameters
    tau = params(1); % CDF threshold value
    sigma = params(2); % CDF stdev
    comparisonSetLength = params(3); % how many trials in comparison set
    rangeWeight = params(4); %range-weighting value 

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
    data.intensityInContext = zeros(1,length(data(end).AMOUNT_DISPLAYED));
    data.intensityubjective = zeros(1,length(data(end).AMOUNT_DISPLAYED));
    data.minContext = zeros(1,length(data(end).AMOUNT_DISPLAYED)); 
    data.maxContext = zeros(1,length(data(end).AMOUNT_DISPLAYED));   
    
    threshold = tau; %initialize threshold for this participant    
    
    for i = 1:length(data.AMOUNT_DISPLAYED)

        % what objective intensity is being seen on this trial?
        actualintensity = data.AMOUNT_DISPLAYED(i);

        % RANGE FREQUENCY IMPLEMENTATION
        if i < 5 % don't start range-frequency comparisons until trial 5
            intensitySubjective = actualintensity;
            intensityInContext = actualintensity/maxintensity;
            minContext = NaN;
            maxContext = NaN;
        else
            % get comparison set from local history
            if i <= round(comparisonSetLength)
                comparisonValues = [data.actualintensity(1:(i-1)) actualintensity];
            else
                comparisonValues = [data.actualintensity((i-round(comparisonSetLength)):(i-1)) actualintensity];
            end

            % get rank of current intensity in comparison rank
            intensitiesRanked = cat(2,comparisonValues(1:end-1),actualintensity);
            fullContext = cat(1,cat(2,zeros(1,length(intensitiesRanked)-1),999),...
                                intensitiesRanked);
            fullContext = sortrows(fullContext',2)';
            [~,thisRank] = find(fullContext==999);
            maxRank = length(fullContext);

            % define minimum and maximum possible values to get range 
            minContext = minintensity;
            maxContext = maxintensity;

            % calculate current intensity's subjective intensity as a function
            % of comparison set range and rank
            intensityInContext = rangeWeight*((actualintensity-minContext)/...
                                         (maxContext-minContext+1)) + ...
                             (1-rangeWeight)*((thisRank-1)/...
                                              (maxRank-1));
            
            % rescale intensity as intensity value
            intensitySubjective = intensityInContext*maxintensity; 
            
            % make sure subjective intensity is a real intensity
             if intensitySubjective < minintensity
                 intensitySubjective = maxintensity;
             elseif intensitySubjective > maxintensity
                 intensitySubjective = maxintensity;
             end

        end

        % define CDF to get likelihoods for all possible intensities
        thiscdf = normcdf(spectrum,threshold,sigma);

        % get likelihood for this intensity
        pResponse = thiscdf(round(intensitySubjective));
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

        % record information from this trial
        data.simResponse(i) = simResponse;
        data.actualintensity(i) = actualintensity;
        data.intensityInContext(i) = intensityInContext;
        data.intensitySubjective(i) = intensitySubjective;
        data.minContext(i) = minContext;
        data.maxContext(i) = maxContext;
        data.pResponse(i) = pResponse;
        data.threshold(i) = threshold;
        data.tau(i) = tau;
        data.sigma(i) = sigma;
        data.thiscdf(i,spectrum) = thiscdf;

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