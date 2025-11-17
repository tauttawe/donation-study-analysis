function exportStructToCSV(struct,fn)

    % Exports simulated and actual response data from models as CSVs
    
    % Used in "Range-frequency effects can explain and eliminate 
    % prevalence-induced concept change"
    % David Levari, dlevari@fas.harvard.edu
    % Last updated  27 Jan 2022
    
    % struct = rmfield(struct,'thiscdf');

    thispp = [];
    for pp = 1:length(struct)
       nextpp = [struct(pp).participant'....
                 struct(pp).AMOUNT_DISPLAYED',...
                 struct(pp).donateDecision',...
                 struct(pp).simResponse',...
                 struct(pp).p',...
                 struct(pp).pResponse',...
                 struct(pp).tau',...
                 struct(pp).sigma',...
                 struct(pp).lliks'];
         thispp = [thispp; nextpp];
    end

    fulldata = [{'participant','AMOUNT_DISPLAYED','donateDecision','simResponse','p','pResponse','tau','sigma','lliks'};...
        num2cell(thispp)];

    fid = fopen(fn, 'w') ;
    fprintf(fid, '%s,', fulldata{1,1:end-1}) ;
    fprintf(fid, '%s\n', fulldata{1,end}) ;
    fclose(fid) ;
    dlmwrite(fn, fulldata(2:end,:), '-append') ;