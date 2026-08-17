/* Adapted from 04_DataSplitByCountry.sas (Enuzzosogeti/Paul) + the macros
   %Content_Sort_HH_HM and %Export_vars_HH_HM from 02_Macros.sas.

   Original behavior: merges the household (HH) and household-member (HM)
   files for a survey country by the household id (HA04/MA04), then derives
   an "individual weight" for HA10 by dividing the household weight by the
   household size (HB05) whenever the household-member count disagrees with
   the recorded household size (the flag_weight logic).

   Adaptation for this bundle: the upstream script reads HH_&Country. /
   HM_&Country. from a libname pointed at the author's local disk
   (donnees, set in Parameters.sas) and writes text exports to a Windows
   path (&path_out.). Here HH_EE / HM_EE are supplied inline below (same
   shape: COUNTRY, YEAR, HA04/MA04 household id, HB05 household size,
   HA10 household weight) and the two PROC EXPORT steps are swapped for a
   relative ./output path so the run is self-contained. The merge, the
   flag_weight derivation, and the macro calls are unchanged. */

%macro Content_Sort_HH_HM (data,Country,LastVar);

proc contents data= &data._&Country.
              out = &data._&Country._vars noprint;
run;

proc sort data=&data._&Country. out=&data._&Country._1;
by Country Year &LastVar.;
run;

%mend Content_Sort_HH_HM;

%macro Export_vars_HH_HM (data,Country);

proc export data= &data._&Country._vars (keep= NAME)
            outfile= "./output/&Country._vars_&data..txt"
            dbms = tab replace;
            delimiter = "," ;
            putnames = no;
run;

%mend Export_vars_HH_HM;

/* ---- mock HH (household) file for country EE, same columns the
   upstream libname "donnees.HH_EE" would supply ---- */
data HH_EE;
  length COUNTRY $4.;
  input COUNTRY $ YEAR HA04 HA10 HB05;
  datalines;
EE 2015 100001 1.30 2
EE 2015 100002 1.55 3
EE 2015 100003 1.10 1
EE 2015 100004 1.90 4
EE 2015 100005 1.20 2
EE 2015 100006 1.40 3
EE 2015 100007 1.60 2
EE 2015 100008 1.05 1
;
run;

/* ---- mock HM (household-member) file for country EE. MA04 renamed to
   HA04 downstream to match; hb05 recomputed per-member-count so some
   households trigger flag_weight = "n" (mismatched count) and some "y" ---- */
data HM_EE;
  length COUNTRY $4.;
  input COUNTRY $ YEAR MA04 MB03;
  datalines;
EE 2015 100001 34
EE 2015 100002 61
EE 2015 100002 58
EE 2015 100002 29
EE 2015 100003 45
EE 2015 100004 12
EE 2015 100004 40
EE 2015 100005 22
EE 2015 100005 24
EE 2015 100006 71
EE 2015 100007 19
EE 2015 100007 20
EE 2015 100008 5
;
run;

%Content_Sort_HH_HM (data= HH , Country = EE , LastVar = HA04);
%Content_Sort_HH_HM (data= HM , Country = EE , LastVar = MA04);

data temp;
length COUNTRY $4.;
merge HH_EE_1 HM_EE_1 (rename=(MA04 = HA04));
by Country Year HA04;
run;

proc freq data=temp order=data noprint;
tables COUNTRY * HA04 * hb05 /out=temp1 (drop=percent);
run;

data temp2;
set temp1;
if HB05 = COUNT then flag_weight = "y";
if HB05 ne COUNT then flag_weight = "n";
run;

proc sort data= temp out=temp3; by COUNTRY HA04; run;
proc sort data= temp2 out=temp4; by COUNTRY HA04; run;

data temp5;
merge temp3 temp4 (drop= COUNT);
by COUNTRY HA04;
run;

data temp6 (drop= flag_weight);
set temp5;
if flag_weight = "n" then HA10 = HA10/HB05;
run;

proc export data=temp6
            outfile = "./output/EE.txt"
            dbms = tab replace;
            delimiter = ",";
            putnames = yes;
run;

%Export_vars_HH_HM (data=HH, Country= EE);
%Export_vars_HH_HM (data=HM, Country= EE);

proc print data=temp6; run;

proc datasets lib=work nolist;
delete temp temp1 temp2 temp3 temp4 temp5;
run;
