To reproduce the analyses from "Range-frequency effects can explain and eliminate prevalence-induced concept change":

1) Download the mfit toolbox by Sam Gershman, available at https://github.com/sjgershm/mfit. Place the "mfit-master" folder in this directory.

2) The MATLAB script "study1_modeling.m" contains the code for the computational modeling of Study 1 data. When you run the script, you will be asked whether to refit the models from scratch (this takes a very long time), or use the model fits in the "study1modelFits" directory. This script will create a series of CSV files stored in the "study1matlabOutput" directory.

3) To analyze the behavioral data and plot the computational modeling data in R, use RStudio and open the "study1_analysis.Rproj" file. Then run the code in study1_analysis.R to reproduce the plots and statistics in the paper.

4) Please contact the author with any questions, concerns, or bugs.