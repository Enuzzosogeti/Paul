/* cap input rows for the captured run */
options obs=100;

/* output directory for the two PROC EXPORT steps in script.sas
   (upstream wrote to a Windows path under &path_out.; this bundle uses
   a plain relative path instead) */
options dlcreatedir;
libname _outdir "./output";
libname _outdir clear;
