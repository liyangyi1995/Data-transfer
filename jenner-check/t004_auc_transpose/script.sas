** Seq 1 Response;
/* From "data_transfer_use.sas": pull the AUCLAST and CMAX PK parameters
   and pivot them to one row per subject with a column each. The
   adam314.adpp libname (a proprietary study path) is replaced by the
   mocked WORK.adpp in autoexec.sas; the filter, PROC TRANSPOSE (id
   PARAMCD, var PPORRES) and keep are exactly as authored. */

data auc;
	set adpp;
	if PARAMCD = "AUCLAST" or PARAMCD = "CMAX";
	keep subject PARAMCD PPORRES;
	run;

proc transpose data=auc out=auc_t;
by subject;
id PARAMCD;
var PPORRES;
run;

data auc_t;
	set auc_t;
	keep subject AUCLAST CMAX;
	run;

data aucfinal;
	set auc_t;
	label Subject = "Subject ID";
	run;

proc print data=aucfinal label;
run;
