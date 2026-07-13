/*=========================================================
Synthetic population + outcome model, then delayed-care
crosstabs by insurance and race/ethnicity (PROC FREQ).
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

    /* Stronger baseline */
    prob = 0.05;

    /* STRONG insurance effect */
    if insurance = "Uninsured" then prob + 0.35;

    /* Education effect */
    if education = "HS or less" then prob + 0.15;
    else if education = "Some college" then prob + 0.08;

    /* Race effect */
    if race_eth = "Black" then prob + 0.10;
    else if race_eth = "Hispanic" then prob + 0.08;

    /* Age effect */
    if age < 30 then prob + 0.05;
    else if age > 65 then prob + 0.03;

    /* Cap probability */
    if prob > 0.95 then prob = 0.95;

    /* Generate outcome */
    if rand("uniform") < prob then delayed_care = 1;
    else delayed_care = 0;
run;

proc freq data=synthetic_full;
    tables delayed_care;
    title "Overall Prevalence of Delayed Care";
run;

proc freq data=synthetic_full;
    tables delayed_care*insurance / nocol nopercent;
    title "Delayed Care by Insurance Status";
run;

proc freq data=synthetic_full;
    tables delayed_care*race_eth / nocol nopercent;
    title "Delayed Care by Race/Ethnicity";
run;
