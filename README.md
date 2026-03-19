# EquiStat-SAS: Automated Health Inequity Analysis Pipeline

## Overview
EquiStat-SAS is a SAS-based pipeline that simulates public health data, performs logistic regression analyses, detects health inequities, and automatically generates publication-style narrative summaries of results.

## Features
- Synthetic dataset generation with built-in inequities  
- Automated logistic regression (PROC LOGISTIC)  
- Extraction of odds ratios using ODS OUTPUT  
- Detection of disparities across race/ethnicity and education  
- Automatic generation of results paragraphs  

## Example Output
In adjusted logistic regression analyses, insurance status was not significantly associated with delayed care (OR=0.98, 95% CI: 0.65–1.47).

Compared with White individuals:
- Black individuals had higher odds of delayed care (OR=2.04, 95% CI: 1.31–3.18)  
- Hispanic individuals had elevated odds (OR=1.93, 95% CI: 1.26–2.95)  

Educational disparities were pronounced:
- HS or less: OR=5.33 (95% CI: 3.27–8.69)  
- Some college: OR=3.17 (95% CI: 1.95–5.17)  

## Methods
- Logistic regression using PROC LOGISTIC  
- CLASS statements for categorical variables  
- ODS OUTPUT for extracting model results  
- SAS DATA steps and macro variables for narrative generation  

## Tools Used
- SAS  
- Epidemiologic modeling techniques  
