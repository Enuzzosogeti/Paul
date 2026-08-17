/* Adapted from the %R2CatVars macro in 02_Macros.sas (Enuzzosogeti/Paul),
   called from 07_R2CatVars.sas.

   Original behavior: for a fixed list of survey variables (HA08, HB075,
   HC23, HC24, MA05, MB01, MB011, MB012, MB03, ME0908, ME0988 for the
   2-char sentinel "99", and HA09, HI11, MB02, MB04, MB042, MC01, MC02,
   ME01-ME04, ME12, ME13 for the 1-char sentinel "9"/"Z") the macro
   replaces the "not specified" survey code with "NA" wherever that
   variable is present in the working dataset "temp6" (the country file
   produced by 04_DataSplitByCountry.sas).

   Adaptation: 07_R2CatVars.sas builds temp6 by importing an external
   not_specified.csv and reading it against the real HBS pipeline
   dataset; here temp6 is supplied inline below with a representative
   subset of columns (HA08, HA09, MB02, MB03, MB04, ME12) carrying both
   sentinel and legitimate values, so the macro's %index/attrib/rename
   logic runs unmodified against real column names from the repo. */

%macro R2CatVars (Country);

proc contents data=temp6 out=test1 noprint; run;

proc sql noprint;
select distinct NAME into:varscountry separated by " " from test1;
quit;

data test2;
set temp6;

%if %index(&varscountry.,HA08) %then %do;
if HA08 = "99" then HA08 = "NA";
%end;

%if %index(&varscountry.,HB075) %then %do;
if HB075 = "99" then HB075 = "NA";
%end;

%if %index(&varscountry.,HC23) %then %do;
if HC23 = "99" then HC23 = "NA";
%end;

%if %index(&varscountry.,HC24) %then %do;
if HC24 = "99" then HC24 = "NA";
%end;

%if %index(&varscountry.,MA05) %then %do;
if MA05 = "99" then MA05 = "NA";
%end;

%if %index(&varscountry.,MB01) %then %do;
if MB01 = "99" then MB01 = "NA";
%end;

%if %index(&varscountry.,MB011) %then %do;
if MB011 = "99" then MB011 = "NA";
%end;

%if %index(&varscountry.,MB012) %then %do;
if MB012 = "99" then MB012 = "NA";
%end;

%if %index(&varscountry.,MB03) %then %do;
if MB03 = "99" then MB03 = "NA";
%end;

%if %index(&varscountry.,ME0908) %then %do;
if ME0908 = "99" then ME0908 = "NA";
%end;

%if %index(&varscountry.,ME0988) %then %do;
if ME0988 = "99" then ME0988 = "NA";
%end;

%if %index(&varscountry.,HA09) %then %do;
attrib HA09_1 format=$char2. length=$2.;
HA09_1 = HA09;
if HA09 = "9" then HA09_1 = "NA";
drop HA09;
rename HA09_1 = HA09;
%end;

%if %index(&varscountry.,HI11) %then %do;
attrib HI11_1 format=$char2. length=$2.;
HI11_1 = HI11;
if HI11 = "9" then HI11_1 = "NA";
drop HI11;
rename HI11_1 = HI11;
%end;

%if %index(&varscountry.,MB02) %then %do;
attrib MB02_1 format=$char2. length=$2.;
MB02_1 = MB02;
if MB02 = "9" then MB02_1 = "NA";
drop MB02;
rename MB02_1 = MB02;
%end;

%if %index(&varscountry.,MB04) %then %do;
attrib MB04_1 format=$char2. length=$2.;
MB04_1 = MB04;
if MB04 = "9" then MB04_1 = "NA";
drop MB04;
rename MB04_1 = MB04;
%end;

%if %index(&varscountry.,MB042) %then %do;
attrib MB042_1 format=$char2. length=$2.;
MB042_1 = MB042;
if MB042 = "9" then MB042_1 = "NA";
drop MB042;
rename MB042_1 = MB042;
%end;

%if %index(&varscountry.,MB05) %then %do;
attrib MB05_1 format=$char2. length=$2.;
MB05_1 = MB05;
if MB05 = "9" then MB05_1 = "NA";
drop MB05;
rename MB05_1 = MB05;
%end;

%if %index(&varscountry.,MC01) %then %do;
attrib MC01_1 format=$char2. length=$2.;
MC01_1 = MC01;
if MC01 = "9" then MC01_1 = "NA";
drop MC01;
rename MC01_1 = MC01;
%end;

%if %index(&varscountry.,MC02) %then %do;
attrib MC02_1 format=$char2. length=$2.;
MC02_1 = MC02;
if MC02 = "9" then MC02_1 = "NA";
drop MC02;
rename MC02_1 = MC02;
%end;

%if %index(&varscountry.,ME01) %then %do;
attrib ME01_1 format=$char2. length=$2.;
ME01_1 = ME01;
if ME01 = "9" then ME01_1 = "NA";
drop ME01;
rename ME01_1 = ME01;
%end;

%if %index(&varscountry.,ME02) %then %do;
attrib ME02_1 format=$char2. length=$2.;
ME02_1 = ME02;
if ME02 = "9" then ME02_1 = "NA";
drop ME02;
rename ME02_1 = ME02;
%end;

%if %index(&varscountry.,ME03) %then %do;
attrib ME03_1 format=$char2. length=$2.;
ME03_1 = ME03;
if ME03 = "9" then ME03_1 = "NA";
drop ME03;
rename ME03_1 = ME03;
%end;

%if %index(&varscountry.,ME04) %then %do;
attrib ME04_1 format=$char2. length=$2.;
ME04_1 = ME04;
if ME04 = "Z" then ME04_1 = "NA";
drop ME04;
rename ME04_1 = ME04;
%end;

%if %index(&varscountry.,ME12) %then %do;
attrib ME12_1 format=$char2. length=$2.;
ME12_1 = ME12;
if ME12 = "9" then ME12_1 = "NA";
drop ME12;
rename ME12_1 = ME12;
%end;

%if %index(&varscountry.,ME13) %then %do;
attrib ME13_1 format=$char2. length=$2.;
ME13_1 = ME13;
if ME13 = "9" then ME13_1 = "NA";
drop ME13;
rename ME13_1 = ME13;
%end;

run;

data &Country._R2CatVars;
set test2;
run;

proc datasets lib=work nolist;
delete test1 test2;
run;

%mend R2CatVars;

/* ---- mock temp6: a household-country dataset with a representative
   subset of survey columns, mixing "not specified" sentinel codes ("9",
   "99") with legitimate values ---- */
data temp6;
  length HA08 $2 HA09 $1 MB02 $1 MB03 $2 MB04 $1 ME12 $1;
  input HA08 $ HA09 $ MB02 $ MB03 $ MB04 $ ME12 $;
  datalines;
02 1 1 34 1 1
99 2 2 61 4 9
03 9 1 29 2 1
01 1 2 45 1 2
99 1 1 12 9 1
05 2 2 40 2 1
02 9 1 22 3 9
04 1 2 24 1 1
;
run;

%R2CatVars (Country = EE);

proc print data=EE_R2CatVars; run;
