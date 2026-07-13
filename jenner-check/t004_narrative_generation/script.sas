/*=========================================================
Automated narrative generation: from the ODS OUTPUT odds
ratio table, build significance/direction sentences in a
DATA step, pull them into macro variables with PROC SQL
SELECT INTO, and assemble a polished results paragraph.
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
run;

ods output close;

data narrative_all;
    set or_table;

    length group $40 comparison $80 sentence $300 signif $35 direction $20;

    /* Keep only the main comparisons we want */
    if index(Effect, "insurance") > 0 or
       index(Effect, "race_eth") > 0 or
       index(Effect, "education") > 0;

    or_value = OddsRatioEst;
    lower    = LowerCL;
    upper    = UpperCL;

    /* Statistical significance */
    if lower > 1 or upper < 1 then signif = "statistically significant";
    else signif = "not statistically significant";

    /* Direction */
    if or_value > 1 then direction = "higher";
    else if or_value < 1 then direction = "lower";
    else direction = "equal";

    /* Insurance sentence */
    if index(Effect, "insurance") > 0 then do;
        sentence =
        "Uninsured individuals had " ||
        strip(put(or_value, 5.2)) ||
        " times the odds of delayed care compared to insured individuals (95% CI: " ||
        strip(put(lower, 5.2)) || "-" ||
        strip(put(upper, 5.2)) || "), which was " ||
        strip(signif) || ".";
    end;

    else if index(Effect, "education") > 0 and index(Effect, "HS or less") > 0 then do;
        sentence =
        "Individuals with a high school education or less had " ||
        strip(put(or_value, 5.2)) ||
        " times the odds of delayed care compared to those with a college education or higher (95% CI: " ||
        strip(put(lower, 5.2)) || "-" ||
        strip(put(upper, 5.2)) || "), which was " ||
        strip(signif) || ".";
    end;

    if sentence ne "";
run;

proc print data=narrative_all noobs;
    var Effect sentence;
    title "Auto-Generated Result Sentences";
run;

proc sql noprint;
    select sentence into :ins_sentence trimmed
    from narrative_all
    where index(Effect, "insurance") > 0;
quit;

data final_paragraph;
    length paragraph $1000;
    paragraph =
    "In the adjusted logistic regression model, " ||
    "&ins_sentence";
run;

proc print data=final_paragraph noobs;
    var paragraph;
    title "Assembled Results Paragraph";
run;
