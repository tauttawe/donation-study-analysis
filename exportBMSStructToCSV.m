function exportBMSStructToCSV(struct,fn,models)

    % Exports BMS data as a CSV.

    % Used in "Range-frequency effects can explain and eliminate 
    % prevalence-induced concept change"
    % David Levari, dlevari@fas.harvard.edu
    % Last updated  26 May 2022

    struct = rmfield(struct,'g');

    thismm = [];
    for mm = 1:length(struct)
       nextmm = [struct(mm).alpha',....
                 struct(mm).exp_r',...
                 struct(mm).xp',...
                 struct(mm).pxp',...
                 (zeros(1,length(struct(mm).pxp)) + struct(mm).bor)'];
         thismm = [thismm; nextmm];
    end

    fulldata = [{'model','alpha','exp_r','xp',...
        'pxp','bor'};...
        [models',num2cell(thismm)]];

    writematrix(fulldata,fn)