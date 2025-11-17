% Read the data
data = readtable('sample_streak_data.csv');

% Recode donateDecision: 1 for 'donated', 0 for 'kept'
data.donateDecision_numeric = zeros(height(data),1); % default to 0
data.donateDecision_numeric(strcmpi(data.donateDecision, 'donated')) = 1;

% Select only the relevant columns
colsToKeep = {'participant', 'AMOUNT_DISPLAYED', 'donateDecision_numeric'};

% Split by 'condition'
streakData = data(strcmpi(data.condition, 'streak'), colsToKeep);
percentData = data(strcmpi(data.condition, 'percent'), colsToKeep);

% Rename 'donateDecision_numeric' to 'donateDecision' for output
streakData.Properties.VariableNames{'donateDecision_numeric'} = 'donateDecision';
percentData.Properties.VariableNames{'donateDecision_numeric'} = 'donateDecision';

% Write to new CSV files
writetable(streakData, 'streak_data.csv');
writetable(percentData, 'percent_data.csv');