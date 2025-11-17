% Read the data
data = readtable('sample_streak_data.csv');

% Recode donateDecision: 1 for 'donated', 0 for 'kept'
data.donateDecision_numeric = zeros(height(data),1); % default to 0
data.donateDecision_numeric(strcmpi(data.donateDecision, 'donated')) = 1;

% Recode condition: 1 for 'streak', 0 for 'percentage'
data.condition_numeric = zeros(height(data),1); % default to 0
data.condition_numeric(strcmpi(data.condition, 'streak')) = 1;

% Select only the relevant columns
colsToKeep = {'participant', 'AMOUNT_DISPLAYED', 'donateDecision_numeric', 'condition_numeric'};

allData = data(:,colsToKeep);

% Rename 'donateDecision_numeric' to 'donateDecision' for output
% Rename 'condition_numeric' to 'condition' for output
allData.Properties.VariableNames{'donateDecision_numeric'} = 'donateDecision';
allData.Properties.VariableNames{'condition_numeric'} = 'streak';

% Write to new CSV files
writetable(allData, 'donation_data.csv');