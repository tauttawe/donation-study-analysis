% Parameters
n = 50;           % Number of people simulated

% Preallocate logical array
data.participant = zeros(1,5000);
data.AMOUNT_DISPLAYED = zeros(1,5000);
data.donateDecision = zeros(1,5000);
data.streak = zeros(1,5000);

% Generate boolean data using a loop
idx=1;
for i = 1:n
    tau=rand();
    sigma=rand();
	for j = 1:100
    	data.participant(idx)=i;
    	data.AMOUNT_DISPLAYED(idx)=randi([2,98]);
    	data.streak(idx)=1;
    	x=data.AMOUNT_DISPLAYED(idx);
    	y=data.streak(idx);

    	% Calculate STRENGTH
        STRENGTH = x/100.0;

        % Calculate BELIEVABILITY based on streak or percentage
        BELIEVABILITY = y*(3.6 * exp(-0.03 * x) + 2.5) + (1-y)*((800/sqrt(8000*pi))*exp(-((x-35)^2)/8000));

        % Calculate the score
        p = 0.3*STRENGTH + 0.7*(BELIEVABILITY/7.0);

        pResponse = normcdf(p,tau,sigma);

        coinflip = rand();
        if coinflip < pResponse
             simResponse = 1;
        elseif coinflip > pResponse
             simResponse = 0;
        else
             simResponse = randsample([0,1],1);
        end

    	data.donateDecision(idx)=simResponse;

    	idx=idx+1;

    end
end

% Export to CSV
thispp = [];
for pp = 1:length(data)
   nextpp = [data(pp).participant'....
             data(pp).AMOUNT_DISPLAYED',...
             data(pp).donateDecision',...
             data(pp).streak'];
     thispp = [thispp; nextpp];
end

fulldata = [{'participant','AMOUNT_DISPLAYED','donateDecision','streak'};...
    num2cell(thispp)];

fid = fopen("GenDataModel3.csv", 'w') ;
fprintf(fid, '%s,', fulldata{1,1:end-1}) ;
fprintf(fid, '%s\n', fulldata{1,end}) ;
fclose(fid) ;
dlmwrite("GenDataModel3.csv", fulldata(2:end,:), '-append') ;

