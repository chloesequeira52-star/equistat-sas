/*=========================================================
Adjusted logistic regression with CLASS reference coding,
ODDSRATIO statements, and ODS OUTPUT to capture the odds
ratio table (or_table).
=========================================================*/

data synthetic_base;
    call streaminit(12345);   /* sets seed for reproducibility */

    do id = 1 to 1000;
        age = rand("integer", 18, 80);

        if rand("uniform") < 0.50 then sex = "Female";
        else sex = "Male";

        p_race = rand("uniform");
        if p_race < 0.45 then race_eth = "White";
        else if p_race < 0.65 then race_eth = "Black";
        else if p_race < 0.85 then race_eth = "Hispanic";
        else race_eth = "Other";

        if rand("uniform") < 0.80 then insurance = "Insured";
        else insurance = "Uninsured";

        p_edu = rand("uniform");
        if p_edu < 0.30 then education = "HS or less";
        else if p_edu < 0.70 then education = "Some college";
        else education = "College+";

        output;
    end;

    drop p_race p_edu;
run;

data synthetic_full;
    set synthetic_base;

    prob = 0.05;
    if insurance = "Uninsured" then prob + 0.35;
    if education = "HS or less" then prob + 0.15;
    else if education = "Some college" then prob + 0.08;
    if race_eth = "Black" then prob + 0.10;
    else if race_eth = "Hispanic" then prob + 0.08;
    if age < 30 then prob + 0.05;
    else if age > 65 then prob + 0.03;
    if prob > 0.95 then prob = 0.95;

    if rand("uniform") < prob then delayed_care = 1;
    else delayed_care = 0;
run;

ods output OddsRatios=or_table;

proc logistic data=synthetic_full;
    class insurance (ref="Insured")
          sex (ref="Female")
          race_eth (ref="White")
          education (ref="College+") / param=ref;

    model delayed_care(event="1") =
        insurance
        age
        sex
        race_eth
        education;

    oddsratio insurance;
    oddsratio race_eth;
    oddsratio education;
    oddsratio sex;

    title "Adjusted Logistic Regression Model";
run;

ods output close;

proc print data=or_table;
    title "Extracted Odds Ratio Table (or_table)";
run;
