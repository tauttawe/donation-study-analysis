##############################################
#
#  Analysis for "Range-frequency effects can explain and 
#  eliminate prevalence-induced concept change", Study 1
#  David Levari
#  email: dlevari@fas.harvard.edu
#  please email me if you see any errors or have any questions.
#  last update : 26 May 2022
#
###############################################################################

# Instructions ------------------------------------------------------------

# How to use this code: launch a new RStudio session by clicking on 
# the ".Rproj" file in this directory, and then open this R file in 
# that session. The code should run properly.

# Contents ----------------------------------------------------------------

# 1) Setup
# 2) Load and analyze Study 1 data
# 3) Sample descriptives
# 4) Models and plots
# 5) Computational Model of Study 1 data

# 1) Setup -------------------------------------------------------------------

# Load packages
ipak <- function(pkg){
  new.pkg <- pkg[!(pkg %in% installed.packages()[, "Package"])]
  if (length(new.pkg)) 
    install.packages(new.pkg, dependencies = TRUE)
  sapply(pkg, require, character.only = TRUE)
} # function to load the packages or install them if not present
packages <- c("foreign", "tidyverse", "plyr","lme4","here","lazyeval",
              "reshape2","performance")
ipak(packages)

# define function to import JSPsych data for Study 1
study1_dataImporter <- function(datafile){
  filenamestr <- deparse(datafile)
  temp_dataset <-read.csv(datafile, header=TRUE, fill=TRUE)
  if(temp_dataset[1,1] == "rt") {temp_dataset <- temp_dataset[-c(1),]} 
  temp_dataset <- temp_dataset[-c(1:8),] 
  temp_dataset <- temp_dataset[grepl("img|dots",temp_dataset$stimulus),]
  intensities <- temp_dataset$actual_intensity
  intensities <- intensities[is.na(intensities)==FALSE]
  trials <- c(1001:1010,1:(length(intensities)-10))
  temp_dataset <- temp_dataset[temp_dataset$test_part=="fixation",]
  temp_dataset$intensity <- intensities
  temp_dataset$trial <- trials
  return(temp_dataset)
  return(str(c('Reading participant ',
               as.character(temp_dataset$subject_id[1]))))
}

# define function to import JSPsych metadata for Study 1
study1_metadataImporter <- function(datafile){
  filenamestr <- deparse(datafile)
  temp_dataset <-read.csv(datafile, header=TRUE, fill=TRUE)
  if(temp_dataset[1,1] == "rt") {temp_dataset <- temp_dataset[-c(1),]} 
  temp_dataset <- temp_dataset[-c(1:8),] 
  tempMetadata <- temp_dataset[grepl("survey-",temp_dataset$trial_type),]
  tempmeta <- c(as.character(tempMetadata$subject_id[1]),
                as.character(tempMetadata$responses))
  toMatch <- c("Q0","\\\\",'\\\"',"\\{","\\}","\\:")
  tempmeta <- gsub(paste(toMatch,collapse="|"),'',tempmeta)
  thisSubjectMeta <- as.data.frame(rbind(tempmeta))
  names(thisSubjectMeta) <- c("subject_id","age","gender","ease","handed",
                              "glasses","colorblind","english",
                              "purpose","diffOverTime","amountChanged",
                              "thirds","defChanged","comments")
  thisSubjectMeta$highestDuration <- max(temp_dataset$time_elapsed)
  return(thisSubjectMeta)
  return(str(c('Reading participant ',
               as.character(tempMetadata$subject_id[1]))))
}

# define function to grab last n characters from a string (for file parsing)
RIGHT = function(x,n){
  substring(x,nchar(x)-n+1)
}

# define function to import parameter recovery data from MATLAB
parameterRecoveryImporter <- function(datafile){
  filenamestr <- deparse(datafile)
  temp_dataset <-read.csv(datafile, header=FALSE, fill=TRUE)
  thismodelname <- substr(RIGHT(filenamestr,8),1,3)
  if(thismodelname == "CDF"){names(temp_dataset) <- 
    c("threshold","stdev")}
  if(thismodelname == "MAP"){names(temp_dataset) <- 
    c("threshold","stdev")}
  if(thismodelname == "BTA"){names(temp_dataset) <- 
    c("alpha","beta","stdev")}
  if(thismodelname %in% c("FRQ","RNG","RFT")){names(temp_dataset) <- 
    c("threshold","stdev","windowsize")}
  if(thismodelname %in% c("AVC","WIN")){names(temp_dataset) <- 
    c("threshold","stdev","windowsize","windowalpha")}
  subjects <- c(1:nrow(temp_dataset))
  temp_dataset$subject <- subjects
  temp_dataset_wide <- temp_dataset %>% pivot_longer(!subject,
                                                     names_to="parameter",
                                                     values_to="value",)
  temp_dataset_wide$model <- thismodelname
  return(temp_dataset_wide)
  return(str(c('Reading file ',filenamestr)))
}

# 2) Load and analyze Study 1 data -------------------------------------------

## LOAD AND CLEAN DATA

# Import and merge raw data
list.files(here("study1rawData")) # list filenames of raw data
file_list <- list.files(here("study1rawData"),
                        full.names=TRUE) # store filenames in vector
study1_long <- llply(file_list,study1_dataImporter) 
study1_meta <- llply(file_list,study1_metadataImporter)
study1_long <- rbind.fill(study1_long) 
study1_meta <- rbind.fill(study1_meta)
study1_long <- merge(study1_long,study1_meta,by="subject_id")
rm(study1_meta)

## CLEAN UP DATA FOR ANALYSIS

# Remove variables we aren't using
study1_long[,c("actual_intensity","responses","button_pressed","time","url",
             "test_part","blockcounter","stimulus","trial_index")] <- list(NULL)

# Recode variables
colnames(study1_long)[colnames(study1_long)=="stable"] <- "condition" 
study1_long$response <- ifelse(study1_long$key_press == 70, "0",
                            ifelse(study1_long$key_press == 74, "1",NA))
study1_long$response <- factor(study1_long$response)
study1_long$responsenum <- as.numeric(study1_long$response) -1
study1_long$block <- rep(c(rep(0,10),rep(1:16, each=50)),
                         length(unique(study1_long$subject_id)))
study1_long$condition <- ifelse(study1_long$condition == "true",
                               "Stable Prevalence Condition",
                               "Decreasing Prevalence Condition")
study1_long$condition <- factor(study1_long$condition,
                               levels(factor(study1_long$condition))[c(2,1)])
study1_long$age <- as.numeric(study1_long$age)

# Remove practice rows
study1_long <- study1_long[study1_long$block!="0",]

# Bin trials
x <- study1_long$block
study1_long$timebinnum <- ifelse((0 <= x) & (x <= 3), 1,
                       ifelse((4 <= x) & (x <= 7), 2,
                              ifelse((8 <= x) & (x <= 11), 3, 4)))
rm(x)
study1_long$timebin <- factor(study1_long$timebin)

# Reverse score intensity
study1_long$intensity_raw <- study1_long$intensity
study1_long$intensity <- ((study1_long$intensity) - 100)*-1

# 3) Sample descriptives -----------------------------------------------------

study1_demos <- study1_long[study1_long$trial == 1,]
length(unique(study1_demos$subject_id)) # number of subjects
count(study1_demos$gender) # gender breakdown
mean(study1_demos$age,na.rm=TRUE) # age breakdown
sd(study1_demos$age,na.rm=TRUE) # age SD

# 4) Models and plots-----------------------------------------------------------

## FIT A MODEL

# Rescale predictors between 0 and 1 for GLMM
study1zeroed <- study1_long
study1zeroed$intensity <- study1zeroed$intensity/100
study1zeroed$trial <- study1zeroed$trial/800

# MODEL 1: full model 
study1.model1a <- glmer(responsenum ~ (condition + trial + intensity)^3 + 
                          (trial | subject_id),
                       family = binomial,
                       control= glmerControl(optimizer="bobyqa"),
                       data = study1zeroed)
summary(study1.model1a) 
r2_nakagawa(study1.model1a) # effect size
confint(study1.model1a,method="Wald")[11,] # 95% CI

# Check if random slopes improve model fit
study1.model1b <- glmer(responsenum ~ (condition + trial + intensity)^3 + 
                          (1 | subject_id),
                       family = binomial,
                       control= glmerControl(optimizer="bobyqa"),
                       data = study1zeroed)
summary(study1.model1b)
anova(study1.model1a,study1.model1b) # yes

# Check if random intercepts improve model fit
study1.model1c <- glmer(responsenum ~ (condition + trial + intensity)^3 + 
                          (trial - 1 | subject_id),
                        family = binomial,
                        control= glmerControl(optimizer="bobyqa"),
                        data = study1zeroed)
summary(study1.model1c)
anova(study1.model1a,study1.model1c) # yes

# Check if 3-way interaction improves model fit
study1.model1d <- glmer(responsenum ~ condition + trial + intensity +
                          condition*trial +
                          condition*intensity +
                          trial*intensity + 
                          (trial | subject_id),
                        family = binomial,
                        control= glmerControl(optimizer="bobyqa"),
                        data = study1zeroed)
summary(study1.model1d)
anova(study1.model1a,study1.model1d) # yes

## PLOTS

# Figure 1: CDFs by Time and Condition, first and last 200 trials only
figure1 <- study1_long %>% 
  drop_na(responsenum) %>% 
  filter(timebin %in% c(1,4)) %>% 
  ggplot(aes(x = intensity, y = responsenum, color = timebin)) +
  stat_summary_bin(geom = "point",fun = "mean",alpha=.4,binwidth = 5)  +
  stat_smooth(method = "glm", method.args = list(family = "binomial"), 
              se = TRUE) +
  labs(x="Actual Color (less -> more blue)",y="% Dots identified as blue") +
  scale_colour_manual(labels=c("Initial 200 trials", "Final 200 trials"), 
                      name=NULL,values = c("#E69F00", "#0072B2")) +
  scale_y_continuous(labels = scales::percent) + 
  facet_wrap(~condition) + 
  theme_classic()
figure1
ggsave("figure1.png",figure1,w=8,h=3.333)

# 5) Computational model of Study 1 data ----------------------------------

# Export data as CSV for computational modeling in MATLAB

names(study1_long)
study1forMATLAB <- study1_long[,c("subject_id","condition","block","trial",
                                  "intensity", "responsenum","timebin")]

study1forMATLAB <- study1_long[,c("subject_id","condition","block","trial",
                                  "intensity","responsenum")]

study1forMATLAB$responsenum <-study1forMATLAB$responsenum + 1
names(study1forMATLAB) <- c("participant","condition","block","trial",
                            "intensity","response")
study1forMATLAB$condition <- ifelse(study1forMATLAB$condition ==
                                      "Stable Prevalence Condition",0,1)
study1forMATLAB$participant <- as.numeric(factor(study1forMATLAB$participant))

# Uncomment the line below to export Study 1's data for model fitting in MATLAB.
# write.csv(study1forMATLAB,"study1_data.csv",row.names = FALSE)

# Note: the rest of the code below is analyzing files created in MATLAB
# using the study1_modeling.m script file located in this directory. If it isn't
# working, you probably don't have the proper CSVs that were created by 
# that script.

## SHOW NAMES OF MATLAB OUTPUT IN R
outputList <- list.files("study1matlabOutput",full.names=TRUE) # list filenames of raw MATLAB output
outputList

## ESTIMATED RANGE WEIGHTS FROM MODIFIED VERSION OF MODEL 3 (RFTfull)

estimatedRangeWeights <- read.csv("study1matlabOutput/study1_rangeweights_RFTfull.csv",
                                  header=FALSE)
estimatedRangeWeights <- dplyr::rename(estimatedRangeWeights,rangeweight=V1)
summary(estimatedRangeWeights$rangeweight)
sd(estimatedRangeWeights$rangeweight)

## PARAMETER RECOVERY

# Import and merge raw data
actual_file_list <- outputList[grepl("actualParameters",outputList)] # store filenames in vector
actual <- llply(actual_file_list,parameterRecoveryImporter)
actual <- rbind.fill(actual)
actual <- dplyr::rename(actual, actualValue = value)

recovered_file_list <- outputList[grepl("recoveredParameters",outputList)] # store filenames in vector

recovered <- llply(recovered_file_list,parameterRecoveryImporter)
recovered <- rbind.fill(recovered)
recovered <- dplyr::rename(recovered, recoveredValue = value)

merged <- merge(actual,recovered,by=c("subject","parameter","model"))

# import and add conditions
simConditions <- read.csv("study1matlabOutput/study1_conditionsForRecovery.csv",
                          header=FALSE)
simConditions <- as.data.frame(t(simConditions))
simConditions <- dplyr::rename(simConditions, condition = V1)
simConditions$subject <- c(1:nrow(simConditions))

merged <- merge(merged,simConditions,by=c("subject"))

# Overall parameter correlation, both conditions
cor.test(merged$actualValue,merged$recoveredValue)

# Just the beta-binomial model
cor.test(merged[merged$model=="BTA",]$actualValue,
         merged[merged$model=="BTA",]$recoveredValue)

## BAYESIAN MODEL SELECTION FOR ACTUAL HUMAN DATA FROM STUDY 1

study1_bms_treatment <- read.csv("study1matlabOutput/BMS_results_treatment.csv",header=TRUE)
study1_bms_control <- read.csv("study1matlabOutput/BMS_results_control.csv",header=TRUE)
study1_bms_treatment$Condition <- "Decreasing Prevalence"
study1_bms_control$Condition <- "Stable Prevalence"
study1_bms_all <- rbind(study1_bms_treatment,study1_bms_control)
study1_bms_all$Model <- factor(study1_bms_all$model)
study1_bms_all$Model <- fct_relevel(study1_bms_all$Model, 
                                    "CDF","MAP","RFT","WIN",
                                    "AVC","RNG","FRQ","BTA")
study1_bms_all$Model <- recode(study1_bms_all$Model,
                               "AVC"="Adaptive Value Coding",
                               "CDF"="Normal CDF",
                               "FRQ"="Frequency",
                               "MAP"="MAP",
                               "RFT"="Range Frequency",
                               "RNG"="Range",
                               "WIN"="Window",
                               "BTA" = "Beta Binomial")

# BMS for treatment condition only
figure2 <- study1_bms_all %>% 
  filter(Condition=="Decreasing Prevalence") %>%
  ggplot(aes(x=Model,y=pxp)) +
  geom_col(color="black",fill="black") +
  lims(y=c(0,1)) +
  labs(y="Protected exceedance probability") +
  scale_x_discrete(labels=function(x){sub("\\s", "\n", x)}) +
  theme_classic()
figure2
ggsave("figure2.png",figure2,w=6,h=3)

## PLOT REAL RESPONSES AGAINST SIMULATED ONES

CDFdata <- read.csv("study1matlabOutput/study1_CDF_latents.csv",header=TRUE)
MAPdata <- read.csv("study1matlabOutput/study1_MAP_latents.csv",header=TRUE)
RFTdata <- read.csv("study1matlabOutput/study1_RFT_latents.csv",header=TRUE)
WINdata <- read.csv("study1matlabOutput/study1_WIN_latents.csv",header=TRUE)
AVCdata <- read.csv("study1matlabOutput/study1_AVC_latents.csv",header=TRUE)
RNGdata <- read.csv("study1matlabOutput/study1_RNG_latents.csv",header=TRUE)
FRQdata <- read.csv("study1matlabOutput/study1_FRQ_latents.csv",header=TRUE)
BTAdata <- read.csv("study1matlabOutput/study1_BTA_latents.csv",header=TRUE)

CDFdata$model <- "CDF"
MAPdata$model <- "MAP"
RFTdata$model <- "RFT"
WINdata$model <- "WIN"
AVCdata$model <- "AVC"
RNGdata$model <- "RNG"
FRQdata$model <- "FRQ"
BTAdata$model <- "BTA"

allSimulatedResponses <- rbind(CDFdata,
                               MAPdata,
                               WINdata,
                               RFTdata,
                               AVCdata,
                               RNGdata,
                               FRQdata,
                               BTAdata)

rm(CDFdata,
   MAPdata,
   WINdata,
   RFTdata,
   AVCdata,
   RNGdata,
   FRQdata,
   BTAdata)

allSimulatedResponses$model <- factor(allSimulatedResponses$model)
allSimulatedResponses$model <- fct_relevel(allSimulatedResponses$model, 
                                    "CDF","MAP","RFT","WIN",
                                    "AVC","RNG","FRQ","BTA")
allSimulatedResponses$model <- recode(allSimulatedResponses$model,
                               "AVC"="Adaptive Value Coding",
                               "CDF"="Normal CDF",
                               "FRQ"="Frequency",
                               "MAP"="MAP",
                               "RFT"="Range Frequency",
                               "RNG"="Range",
                               "WIN"="Window",
                               "BTA" = "Beta Binomial")

allSimulatedResponses$condition <- as.factor(allSimulatedResponses$condition)
allSimulatedResponses$condition <- plyr::revalue(allSimulatedResponses$condition, 
                                                 c("0"="Stable Prevalence", 
                                                   "1"="Decreasing Prevalence"))

x <- allSimulatedResponses$block
allSimulatedResponses$timebinnum <- ifelse((0 <= x) & (x <= 3), 1,
                                      ifelse((4 <= x) & (x <= 7), 2,
                                        ifelse((8 <= x) & (x <= 11), 3, 4)))
rm(x)
allSimulatedResponses$timebin <- factor(allSimulatedResponses$timebin)

# Figure 3: Simulated vs real responses for each model
figure3 <- allSimulatedResponses %>% 
  pivot_longer(cols=response:simResponse,names_to="responseType",
               values_to="responseValue") %>%
  filter(timebin %in% c(1,4)) %>% 
  ggplot(aes(x = intensity, y = responseValue, color = timebin,
             linetype=responseType,alpha=responseType)) +
  geom_line(stat = "smooth",method="glm", 
            method.args = list(family = "binomial"), 
            se = TRUE,size=1) +
  labs(x="Actual Color (less -> more blue)",y="% Dots identified as blue") +
  scale_colour_manual(labels=c("Initial 200 trials", "Final 200 trials"), 
                      name="Block",values = c("#E69F00", "#0072B2")) +
  scale_alpha_manual(labels=c("Actual","Simulated"), 
                      name="Response",values = c(0.4,1)) +
  scale_linetype_manual(labels=c("Actual","Simulated"), 
                      name="Response",values = c(4,1)) +
  # scale_x_discrete(labels=function(x){sub("\\s", "\n", x)}) +
  scale_y_continuous(breaks= c(0,.5,1),labels = scales::percent) + 
  facet_grid(model~condition, labeller = labeller(model = label_wrap_gen(13))) +
  theme_classic() +
  theme(legend.position = "right")
figure3
ggsave("figure3.png",figure3, width=8,height=8)

