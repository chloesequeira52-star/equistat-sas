/*=========================================================
STEP 1: CREATE SYNTHETIC BASE POPULATION
This creates 1,000 fake individuals with demographic variables
=========================================================*/

data synthetic_base;
    call streaminit(12345);   /* sets seed for reproducibility */

    do id = 1 to 1000;

        /* Age: random integer from 18 to 80 */
        age = rand("integer", 18, 80);

        /* Sex: about 50/50 split */
        if rand("uniform") < 0.50 then sex = "Female";
        else sex = "Male";

        /* Race/ethnicity: assign realistic-ish proportions */
        p_race = rand("uniform");
        if p_race < 0.45 then race_eth = "White";
        else if p_race < 0.65 then race_eth = "Black";
        else if p_race < 0.85 then race_eth = "Hispanic";
        else race_eth = "Other";

        /* Insurance: most insured, some uninsured */
        if rand("uniform") < 0.80 then insurance = "Insured";
        else insurance = "Uninsured";

        /* Education: 3-level categorical variable */
        p_edu = rand("uniform");
        if p_edu < 0.30 then education = "HS or less";
        else if p_edu < 0.70 then education = "Some college";
        else education = "College+";

        output;
    end;

    drop p_race p_edu;
run;
proc print data=synthetic_base(obs=10);
    title "First 10 Observations of Synthetic Base Dataset";
run;

proc freq data=synthetic_base;
    tables sex race_eth insurance education;
    title "Frequency Distributions for Synthetic Base Dataset";
run;

proc means data=synthetic_base n mean min max;
    var age;
    title "Summary Statistics for Age";
run;
