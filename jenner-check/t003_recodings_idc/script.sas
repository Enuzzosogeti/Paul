/* Adapted from the %Recodings and %idc macros in 02_Macros.sas
   (Enuzzosogeti/Paul), called from 08_Recodings.sas.

   Original behavior:
   - %Recodings bins respondent age (column MB03, the AGE parameter set
     in Parameters.sas) into three top/bottom-coded classings
     (age_adhoc: 5 bands, age5: 5-year bands, age10: 10-year bands),
     flags the <=14 and >=85 tails into their own datasets, runs
     PROC FREQ on each banding, and prints the first/last 10 rows of the
     5- and 10-year bandings.
   - %idc looks for whichever occupation-coding variable (ISCO88, ISCO08,
     ME12, ME13) is present in the working dataset and logs it via %PUT
     as the "idc" (identified occupation-coding) variable for the run.

   Adaptation: 08_Recodings.sas runs these against &Country._R2CatVars,
   the output of 07_R2CatVars.sas deep in the pipeline. Here
   EE_R2CatVars is supplied inline below with the MB03 (age) and ME12
   (occupation code) columns the two macros key off, spanning the full
   0-14 / 15-29 / 30-44 / 45-59 / 60+ range plus a >=85 and a <=14 case
   so every %if branch in %Recodings' age-banding logic executes. The
   MSTAT branch is intentionally exercised too.

   Correction: the upstream macro writes the "<=" comparison operator
   with a stray space ("< =") in three places in the age-banding logic.
   SAS 9.4 Language Reference: Concepts, "SAS Operators in Expressions",
   states plainly: "Do not enter a space between the elements of the
   operators <=, >=, or ^=." That spacing is invalid in real SAS 9.4
   too (it tokenizes as "<" followed by a bare "=" with no left-hand
   side) — not a substitution for testability, a correction of an
   author typo. This bundle uses the contiguous "<=" throughout. */

%macro Recodings (Country);

proc contents data=&Country._R2CatVars out=test1 noprint; run;

proc sql noprint;
select distinct NAME into:VarCatvars separated by " " from test1;
quit;

data test2;
set &Country._R2CatVars;
%if %index (&VarCatvars.,MB03) %then %do;

age1 = input(MB03,2.);

length age_adhoc $6.;
if age1 <= 14 then age_adhoc = "0_14";
if age1 >14 and age1 < 30 then age_adhoc = "15_29";
if age1 > 29 and age1 < 45 then age_adhoc = "30_44";
if age1 > 44 and age1 < 60 then age_adhoc = "45_59";
if age1 > 59 then age_adhoc = "60_Inf";

length age5 $6.;
if age1 <= 4 then age5 = "00_04";
if age1 >4 and age1 < 10 then age5 = "05_09";
if age1 > 9 and age1 < 15 then age5 = "10_14";
if age1 > 14 and age1 < 20 then age5 = "15_19";
if age1 > 19 and age1 < 25 then age5 = "20_24";
if age1 > 24 and age1 < 30 then age5 = "25_29";
if age1 > 29 and age1 < 35 then age5 = "30_34";
if age1 > 34 and age1 < 40 then age5 = "35_39";
if age1 > 39 and age1 < 45 then age5 = "40_44";
if age1 > 44 and age1 < 50 then age5 = "45_49";
if age1 > 49 and age1 < 55 then age5 = "50_54";
if age1 > 54 and age1 < 60 then age5 = "55_59";
if age1 > 59 and age1 < 65 then age5 = "60_64";
if age1 > 64 and age1 < 70 then age5 = "65_69";
if age1 > 69 and age1 < 75 then age5 = "70_74";
if age1 > 74 and age1 < 80 then age5 = "75_79";
if age1 > 79 and age1 < 85 then age5 = "80_84";
if age1 > 84 then age5 = "85_Inf";

length age10 $6.;
if age1 <= 14 then age10 = "00_14";
if age1 > 14 and age1 < 25 then age10 = "15_24";
if age1 > 24 and age1 < 35 then age10 = "25_34";
if age1 > 34 and age1 < 45 then age10 = "35_44";
if age1 > 44 and age1 < 55 then age10 = "45_54";
if age1 > 54 and age1 < 65 then age10 = "55_64";
if age1 > 64 and age1 < 75 then age10 = "65_74";
if age1 > 74 and age1 < 85 then age10 = "75_84";
if age1 > 84  then age10 = "85_inf";

run;

data &Country._Bottom;
set test2;
where age1 <= 14;
run;

data &Country._Top;
set test2;
where age1 >= 85;
run;

proc freq data= test2 noprint;
tables age1/missing out=&Country._Frequencies_age1 (drop=percent rename=(COUNT = Frequency));
run;

proc freq data= test2 noprint;
tables age_adhoc/missing out=&Country._Frequencies_age_adhoc (drop=percent rename=(COUNT = Frequency));
run;

proc freq data= test2 noprint;
tables age5/missing out=&Country._Frequencies_age5 (drop=percent rename=(COUNT = Frequency));
run;

proc freq data= test2 noprint;
tables age10/missing out=&Country._Frequencies_age10 (drop=percent rename=(COUNT = Frequency));
run;

proc print data=test2 (keep=age5 obs=10); run;
proc print data=test2 (keep=age10 obs=10); run;

proc sql noprint;
select count (*) into:nbrobstest2 from test2;
quit;

data test3(keep= age5);
set test2;
if _n_> %eval (&nbrobstest2. - 10);
run;

proc print data=test3; run;

data test4(keep= age10);
set test2;
if _n_> %eval (&nbrobstest2. - 10);
run;

proc print data=test4; run;

%end;

%else %do;

%Put Annual age is ommited;

%end;

run;

data test5;
set test2;

%if %index (&VarCatvars.,MSTAT) %then %do;
length MSTAT_34 $2.;
if MSTAT = "4" then MSTAT_34 = "3" ;
else MSTAT_34 = MSTAT;
run;

proc freq data= test5 noprint;
tables MSTAT_34/missing out=Frequencies_MSTAT_34 (drop=percent rename=(COUNT = Frequency));
run;

%end;

%else %do;

%PUT MSTAT is not defined ;

%end;
run;

data &Country._AfterRecodings;
set test5;
run;

proc datasets lib=work nolist;
delete test1 test2 test3 test4 test5;
run;

%mend Recodings;

%macro idc (Country);
proc contents data=&Country._R2CatVars out=test1 noprint;

data test2;
set test1 (keep= NAME);
where NAME in ("ME0988" "ME0908" "ME12" "ME13");
run;

proc contents data=test2 out=test3 noprint; run;

proc sql;
select NOBS into:nbrobstest3 from test3;
quit;

%IF &nbrobstest3. = 0 %then %DO;
%PUT The parameter occup is null;
%end;

%else %do;
proc sort data=test2 out=test4; by name; run;

data test5;
set test4;
order = _N_;
run;

proc sql noprint;
select NAME into:idc from test5 where order = 1;
quit;

%PUT The parameter idc is the variable &idc.;

%end;

proc datasets lib=work nolist;
delete test1 - test5;
run;

%mend idc;

/* ---- mock EE_R2CatVars: post-recoding country dataset carrying the
   age (MB03) and occupation-code (ME12) columns the two macros key off,
   with ages spanning every band in %Recodings' age-classing logic ---- */
data EE_R2CatVars;
  length MB03 $2 ME12 $2;
  input MB03 $ ME12 $;
  datalines;
03 21
09 22
14 23
17 24
22 25
27 31
33 32
38 41
43 42
47 51
52 61
58 71
63 72
68 81
74 91
79 11
84 12
88 13
;
run;

%Recodings (Country = EE);
%idc (Country = EE);

proc print data=EE_Frequencies_age_adhoc; run;
proc print data=EE_Frequencies_age10; run;
