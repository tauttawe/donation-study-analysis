function [llik,data] = rllikMODEL1(params,data)
    
    % Calculates log-likelihoods for donation task
    % using weighted strength and believability model.

    % import parameters
    tau = params(1); % starting CDF threshold value
    sigma = params(2); % CDF stdev
    m = params(3); % slope of the strength
    b = params(4); % y-intercept of the strength

    %preallocate trial-by-trial simulation values
    data.simResponse = zeros(1,length(data(end).AMOUNT_DISPLAYED)); 
    data.actualintensity = zeros(1,length(data(end).AMOUNT_DISPLAYED)); 
    data.pResponse = zeros(1,length(data(end).AMOUNT_DISPLAYED));
    data.thiscdf = zeros(1,length(data(end).AMOUNT_DISPLAYED)); 
    data.tau = zeros(1,length(data(end).AMOUNT_DISPLAYED));
    data.sigma = zeros(1,length(data(end).AMOUNT_DISPLAYED)); 
    data.m = zeros(1,length(data(end).AMOUNT_DISPLAYED)); % slope
    data.b = zeros(1,length(data(end).AMOUNT_DISPLAYED)); % y-intercept
    data.streak = zeros(1,length(data(end).AMOUNT_DISPLAYED)); % whether it is a streak data

    for i = 1:length(data.AMOUNT_DISPLAYED)

        % what objective intensity is being seen on this trial?
        x = data.AMOUNT_DISPLAYED(i);
        streak = data.streak(i);

        % Calculate STRENGTH
        STRENGTH = m * x + b;

        % Calculate BELIEVABILITY based on streak or percentage
        if streak == 1
            BELIEVABILITY = 3.6 * exp(-0.03 * x) + 2.5; %for steak data
        else
            BELIEVABILITY = (800/sqrt(8000*pi))*exp(-((x-35)^2)/8000); %for percentage data

        % Calculate the score
        p = 0.0*STRENGTH + 1.0*(BELIEVABILITY/7.0);
        
        % Normalize probability to [0, 1]
        % p = min(max(p, 0), 1);

        % define CDF
        pResponse = normcdf(p,tau,sigma);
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
        data.actualintensity(i) = x;
        data.pResponse(i) = pResponse;
        data.m(i) = m;
        data.b(i) = b;
        data.tau(i) = tau;
        data.sigma(i) = sigma;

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