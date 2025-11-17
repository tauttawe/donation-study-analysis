function result = coin_flip(x, m, b, streak)
    % Calculate STRENGTH
    STRENGTH = m * x + b;
    
    % Calculate BELIEVABILITY based on streak or percentage
    if streak == 1
        BELIEVABILITY = 3.6 * exp(-0.03 * x) + 2.5;
    else
        BELIEVABILITY = (800/sqrt(8000*pi))*exp(-((x-35)^2)/8000);
    
    % Calculate the coin flip probability
    p = 0.5 * STRENGTH + 0.5 * (BELIEVABILITY/7.0);
    
    % Normalize probability to [0, 1]
    p = min(max(p, 0), 1);
    
    % Generate a random number and compare with probability
    result.p=p;
    if rand() < p
        result.response = 1;
    else
        result.responses = 0;
    end
end
