function newStim = stimGrabberStudy1(stimuli,n)
      
    % Returns stimuli for the requested number of participants in each
    % condition.
    % ncontrol = Stable Prevalence
    % ntreatment = Decreasing Prevalence
    
    % Used in "Range-frequency effects can explain and eliminate 
    % prevalence-induced concept change"
    % David Levari, dlevari@fas.harvard.edu
    % Last updated 20 May 2022
    
    % Check that the requested number of pps is equal to or smaller than
    % the total number of pps in the dataset. If not, throw an error.
    if n > length(stimuli)
        msg = strcat('Not enough subjects, make Ns smaller.');
        error(msg)
    end
    
    newStim = stimuli;
    
    % Create a simple new field in the data struct with the condition (0/1)
    % for p = 1:length(stimuli)
    %     newStim(p).cond = newStim(p).condition(1);
    % end
    
    % Get the indices for pps in condtions zero and one
    
    % stim0 = newStim([newStim.cond]==0);
    % stim1 = newStim([newStim.cond]==1);
    
    % Only get the specified number of pps from each condition
    % stim0 = stim0(1:ncontrol);
    % stim1 = stim1(1:ntreatment);

    % Recombine the structs into the final truncated dataset
    % newStim = [stim0,stim1];

end