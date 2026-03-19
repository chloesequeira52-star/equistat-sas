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
data synthetic_full;
    set synthetic_base;

    /* Stronger baseline */
    prob = 0.05;

    /* STRONG insurance effect */
    if insurance = "Uninsured" then prob + 0.35;

    /* Education effect */
    if education = "HS or less" then prob + 0.15;
    else if education = "Some colle" then prob + 0.08;

    /* Race effect */
    if race_eth = "Black" then prob + 0.10;
    else if race_eth = "Hispa" then prob + 0.08;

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
    tables delayed_care*insurance;
    title "Delayed Care by Insurance Status";
run;

proc freq data=synthetic_full;
    tables delayed_care*race_eth;
    title "Delayed Care by Race/Ethnicity";
run;
proc freq data=synthetic_full;
    tables delayed_care*insurance / nocol nopercent;
    title "Delayed Care by Insurance Status";
run;

proc freq data=synthetic_full;
    tables delayed_care*race_eth / nocol nopercent;
    title "Delayed Care by Race/Ethnicity";
run;
proc logistic data=synthetic_full;
    class insurance (ref="Insured") / param=ref;
    model delayed_care(event="1") = insurance;

    title "Crude Logistic Regression: Insurance and Delayed Care";
run;
data synthetic_full;
    set synthetic_base;
    /* (your updated Step 2 code here) */
run;
data synthetic_full;
    set synthetic_base;
    /* (your updated Step 2 code here) */
   data synthetic_full;
    set synthetic_base;

    /* Stronger baseline */
    prob = 0.05;

    /* STRONG insurance effect */
    if insurance = "Uninsured" then prob + 0.35;

    /* Education effect */
    if education = "HS or less" then prob + 0.15;
    else if education = "Some colle" then prob + 0.08;

    /* Race effect */
    if race_eth = "Black" then prob + 0.10;
    else if race_eth = "Hispa" then prob + 0.08;

    /* Age effect */
    if age < 30 then prob + 0.05;
    else if age > 65 then prob + 0.03;

    /* Cap probability */
    if prob > 0.95 then prob = 0.95;

    /* Generate outcome */
    if rand("uniform") < prob then delayed_care = 1;
    else delayed_care = 0;

run;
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

    title "Adjusted Logistic Regression Model";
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

    /* THIS LINE FIXES IT */
    oddsratio insurance;
    oddsratio race_eth;
    oddsratio education;
    oddsratio sex;

run;

ods output close;
data narrative_insurance;
    set or_table;

    /* Only keep insurance row */
    if Effect = "insurance";

    /* Extract values */
    or = OddsRatioEst;
    lower = LowerCL;
    upper = UpperCL;

    /* Determine significance */
    if lower > 1 or upper < 1 then signif = "significant";
    else signif = "not significant";

    /* Determine direction */
    if or > 1 then direction = "higher odds";
    else if or < 1 then direction = "lower odds";
    else direction = "no difference";

    /* Create sentence */
    sentence = 
        "Uninsured individuals had " ||
        strip(put(or, 5.2)) || " times the odds of delayed care compared to insured individuals (95% CI: " ||
        strip(put(lower, 5.2)) || "–" ||
        strip(put(upper, 5.2)) || "), which was " ||
        signif || ".";

run;
proc print data=narrative_insurance noobs;
    var sentence;
run;
proc print data=narrative_insurance noobs;
    var sentence;
run;
data _null_;
    set narrative_insurance;
    put sentence;
run;
proc freq data=or_table;
    tables Effect;
run;
data narrative_insurance;
    set or_table;

    if index(Effect, "insurance") > 0;

    or_value = OddsRatioEst;
    lower = LowerCL;
    upper = UpperCL;

    if lower > 1 or upper < 1 then signif = "not statistically significant";
    else signif = "not statistically significant";

    sentence =
        "Uninsured individuals had " ||
        strip(put(or_value, 5.2)) ||
        " times the odds of delayed care compared to insured individuals (95% CI: " ||
        strip(put(lower, 5.2)) || "–" ||
        strip(put(upper, 5.2)) || "), which was " ||
        signif || ".";
run;
proc print data=narrative_insurance noobs;
    var sentence;
run;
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
        strip(put(lower, 5.2)) || "–" ||
        strip(put(upper, 5.2)) || "), which was " ||
        strip(signif) || ".";
    end;

    /* Race sentences */
    else if Effect = "race_eth Black vs White" then do;
        sentence =
        "Black individuals had " ||
        strip(put(or_value, 5.2)) ||
        " times the odds of delayed care compared to White individuals (95% CI: " ||
        strip(put(lower, 5.2)) || "–" ||
        strip(put(upper, 5.2)) || "), which was " ||
        strip(signif) || ".";
    end;

    else if Effect = "race_eth Hispa vs White" then do;
        sentence =
        "Hispanic individuals had " ||
        strip(put(or_value, 5.2)) ||
        " times the odds of delayed care compared to White individuals (95% CI: " ||
        strip(put(lower, 5.2)) || "–" ||
        strip(put(upper, 5.2)) || "), which was " ||
        strip(signif) || ".";
    end;

    else if Effect = "race_eth Other vs White" then do;
        sentence =
        "Individuals in the Other race/ethnicity category had " ||
        strip(put(or_value, 5.2)) ||
        " times the odds of delayed care compared to White individuals (95% CI: " ||
        strip(put(lower, 5.2)) || "–" ||
        strip(put(upper, 5.2)) || "), which was " ||
        strip(signif) || ".";
    end;

    /* Education sentences */
    else if Effect = "education HS or less vs College+" then do;
        sentence =
        "Individuals with a high school education or less had " ||
        strip(put(or_value, 5.2)) ||
        " times the odds of delayed care compared to those with a college education or higher (95% CI: " ||
        strip(put(lower, 5.2)) || "–" ||
        strip(put(upper, 5.2)) || "), which was " ||
        strip(signif) || ".";
    end;

    else if Effect = "education Some colle vs College+" then do;
        sentence =
        "Individuals with some college education had " ||
        strip(put(or_value, 5.2)) ||
        " times the odds of delayed care compared to those with a college education or higher (95% CI: " ||
        strip(put(lower, 5.2)) || "–" ||
        strip(put(upper, 5.2)) || "), which was " ||
        strip(signif) || ".";
    end;

    if sentence ne "";
run;
proc print data=narrative_all noobs;
    var Effect sentence;
run;
proc sql noprint;
    select sentence into :ins_sentence trimmed
    from narrative_all
    where index(Effect, "insurance") > 0;

    select sentence into :hs_sentence trimmed
    from narrative_all
    where Effect = "education HS or less vs College+";

    select sentence into :sc_sentence trimmed
    from narrative_all
    where Effect = "education Some colle vs College+";
quit;
data final_paragraph;
    length paragraph $1000;

    paragraph =
    "In the adjusted logistic regression model, " ||
    "&ins_sentence " || 
    "Education was strongly associated with delayed care. " ||
    "&hs_sentence " ||
    "&sc_sentence";

run;
proc print data=final_paragraph noobs;
    var paragraph;
run;
data narrative_all2;
    set or_table;

    length sentence $350 signif $35;

    or_value = OddsRatioEst;
    lower    = LowerCL;
    upper    = UpperCL;

    if lower > 1 or upper < 1 then signif = "statistically significant";
    else signif = "not statistically significant";

    /* Insurance */
    if index(Effect, "insurance") > 0 then do;
        sentence =
        "Uninsured individuals had " ||
        strip(put(or_value, 5.2)) ||
        " times the odds of delayed care compared to insured individuals (95% CI: " ||
        strip(put(lower, 5.2)) || "–" ||
        strip(put(upper, 5.2)) || "), which was " ||
        strip(signif) || ".";
        output;
    end;

    /* Race/ethnicity */
    else if index(Effect, "race_eth") > 0 and index(Effect, "Black") > 0 and index(Effect, "White") > 0 then do;
        sentence =
        "Black individuals had " ||
        strip(put(or_value, 5.2)) ||
        " times the odds of delayed care compared to White individuals (95% CI: " ||
        strip(put(lower, 5.2)) || "–" ||
        strip(put(upper, 5.2)) || "), which was " ||
        strip(signif) || ".";
        output;
    end;

    else if index(Effect, "race_eth") > 0 and index(Effect, "Hispa") > 0 and index(Effect, "White") > 0 then do;
        sentence =
        "Hispanic individuals had " ||
        strip(put(or_value, 5.2)) ||
        " times the odds of delayed care compared to White individuals (95% CI: " ||
        strip(put(lower, 5.2)) || "–" ||
        strip(put(upper, 5.2)) || "), which was " ||
        strip(signif) || ".";
        output;
    end;

    else if index(Effect, "race_eth") > 0 and index(Effect, "Other") > 0 and index(Effect, "White") > 0 then do;
        sentence =
        "Individuals in the Other race/ethnicity category had " ||
        strip(put(or_value, 5.2)) ||
        " times the odds of delayed care compared to White individuals (95% CI: " ||
        strip(put(lower, 5.2)) || "–" ||
        strip(put(upper, 5.2)) || "), which was " ||
        strip(signif) || ".";
        output;
    end;

    /* Education */
    else if index(Effect, "education") > 0 and index(Effect, "HS or less") > 0 then do;
        sentence =
        "Individuals with a high school education or less had " ||
        strip(put(or_value, 5.2)) ||
        " times the odds of delayed care compared to those with a college education or higher (95% CI: " ||
        strip(put(lower, 5.2)) || "–" ||
        strip(put(upper, 5.2)) || "), which was " ||
        strip(signif) || ".";
        output;
    end;

    else if index(Effect, "education") > 0 and index(Effect, "Some colle") > 0 then do;
        sentence =
        "Individuals with some college education had " ||
        strip(put(or_value, 5.2)) ||
        " times the odds of delayed care compared to those with a college education or higher (95% CI: " ||
        strip(put(lower, 5.2)) || "–" ||
        strip(put(upper, 5.2)) || "), which was " ||
        strip(signif) || ".";
        output;
    end;
run;
proc print data=narrative_all2 noobs;
    var Effect sentence;
run;
proc sql noprint;
    select sentence into :ins_sentence trimmed
    from narrative_all2
    where index(Effect, "insurance") > 0;

    select sentence into :black_sentence trimmed
    from narrative_all2
    where index(Effect, "Black") > 0;

    select sentence into :hisp_sentence trimmed
    from narrative_all2
    where index(Effect, "Hispa") > 0;

    select sentence into :other_sentence trimmed
    from narrative_all2
    where index(Effect, "Other") > 0;

    select sentence into :hs_sentence trimmed
    from narrative_all2
    where index(Effect, "HS or less") > 0;

    select sentence into :sc_sentence trimmed
    from narrative_all2
    where index(Effect, "Some colle") > 0;
quit;
%put &=ins_sentence;
%put &=black_sentence;
%put &=hisp_sentence;
%put &=other_sentence;
%put &=hs_sentence;
%put &=sc_sentence;
data final_paragraph2;
    length paragraph $2000;

    paragraph =
    "In the adjusted logistic regression model, insurance status was not significantly associated with delayed care. " ||
    "&ins_sentence " ||
    "However, important racial/ethnic disparities were observed. " ||
    "&black_sentence " ||
    "&hisp_sentence " ||
    "&other_sentence " ||
    "Educational disparities were also evident. " ||
    "&hs_sentence " ||
    "&sc_sentence";

run;

proc print data=final_paragraph2 noobs;
    var paragraph;
run;
proc sql noprint;
    select OddsRatioEst, LowerCL, UpperCL
        into :ins_or, :ins_lcl, :ins_ucl
    from or_table
    where index(Effect, "insurance") > 0;

    select OddsRatioEst, LowerCL, UpperCL
        into :black_or, :black_lcl, :black_ucl
    from or_table
    where index(Effect, "Black") > 0;

    select OddsRatioEst, LowerCL, UpperCL
        into :hisp_or, :hisp_lcl, :hisp_ucl
    from or_table
    where index(Effect, "Hispa") > 0;

    select OddsRatioEst, LowerCL, UpperCL
        into :other_or, :other_lcl, :other_ucl
    from or_table
    where index(Effect, "Other") > 0;

    select OddsRatioEst, LowerCL, UpperCL
        into :hs_or, :hs_lcl, :hs_ucl
    from or_table
    where index(Effect, "HS or less") > 0;

    select OddsRatioEst, LowerCL, UpperCL
        into :sc_or, :sc_lcl, :sc_ucl
    from or_table
    where index(Effect, "Some colle") > 0;
quit;
data polished_paragraph;
    length paragraph $2500;

    paragraph =
    "In the adjusted logistic regression model, insurance status was not significantly associated with delayed care (OR=" ||
    strip(put(&ins_or, 5.2)) || ", 95% CI: " ||
    strip(put(&ins_lcl, 5.2)) || "–" ||
    strip(put(&ins_ucl, 5.2)) || "). " ||

    "Compared with White individuals, Black individuals had higher odds of delayed care (OR=" ||
    strip(put(&black_or, 5.2)) || ", 95% CI: " ||
    strip(put(&black_lcl, 5.2)) || "–" ||
    strip(put(&black_ucl, 5.2)) || "), while Hispanic individuals had an OR of " ||
    strip(put(&hisp_or, 5.2)) || " (95% CI: " ||
    strip(put(&hisp_lcl, 5.2)) || "–" ||
    strip(put(&hisp_ucl, 5.2)) || "). " ||

    "Individuals in the Other race/ethnicity category had an OR of " ||
    strip(put(&other_or, 5.2)) || " compared with White individuals (95% CI: " ||
    strip(put(&other_lcl, 5.2)) || "–" ||
    strip(put(&other_ucl, 5.2)) || "). " ||

    "Educational disparities were pronounced: individuals with a high school education or less had " ||
    strip(put(&hs_or, 5.2)) || " times the odds of delayed care (95% CI: " ||
    strip(put(&hs_lcl, 5.2)) || "–" ||
    strip(put(&hs_ucl, 5.2)) || "), and those with some college education had " ||
    strip(put(&sc_or, 5.2)) || " times the odds (95% CI: " ||
    strip(put(&sc_lcl, 5.2)) || "–" ||
    strip(put(&sc_ucl, 5.2)) || "), both compared with individuals with a college education or higher.";

run;

proc print data=polished_paragraph noobs;
    var paragraph;
run;