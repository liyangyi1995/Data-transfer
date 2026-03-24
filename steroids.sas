** Seq 1 Response;
libname adam314 'S:\stprog\lyl314\studies\lyl314101\analysis\ASH2025_Abstract\data\adam' access=readonly;
libname rawr 'S:\stprog\lyl314\studies\lyl314101\analysis\ASH2025_Abstract\data\raw' access=readonly;
libname tfldata "S:\stats\IMPT314-101\Translational Data Transfer";

data ster;
	set adam314.adcm;
	if CART_CHT = "CAR T Naïve" or CART_CHT = "Relapse/Refractory";
	if SAFFL = "Y";
	keep subject TRTSDT;
	run;

proc sort nodupkey;
	by subject;
	run;

data dose;
	set rawr.cm;
	where (CMTRT_ATC4 = "GLUCOCORTICOIDS" and CMTRT_PRODUCT ne "TRIAMCINOLONE")
        or CMTRT_PRODUCT = "TOCILIZUMAB";
	if CMDOSUSP > '' then CMDOSU_STD= CMDOSUSP;
	if CMDOSFRQSP > '' then CMDOSFRQ_STD = CMDOSFRQSP;
	if index(CMSTDT_RAW,"UN UNK") then CMSTDT_RAW=catx(" ", "01 JAN", put(CMSTDT_YYYY,4.));
    cmstdt = input(compress(CMSTDT_RAW),date9.);  
    cmendt = input(compress(CMENDT_RAW),date9.);
	format cmstdt cmendt date9.;
	keep SUBJECT CMTRT_PRODUCT CMSTDT_RAW cmstdt CMENDT_RAW cmendt CMDOSTXT CMDOSU_STD CMDOSFRQ_STD;
	run;

proc sort;
	by subject;
	run;

data final1;
	merge ster(in=a) dose(in=b);
	by subject;
	if a and b;
	run;

data final;
	set final1;
	if CMSTDT >= TRTSDT;
	run;

data result;
	set final(drop = CMSTDT CMENDT);
	label Subject = "Subject ID";
	label TRTSDT = "Infusion Date";
	label CMTRT_PRODUCT = "Medication Name";
	label CMSTDT_RAW = "Start date";
	label CMENDT_RAW = "Stop date";
	label CMDOSTXT = "Dose";
	label CMDOSU_STD = "Unit";
	label CMDOSFRQ_STD = "Frequency";
	run;


ods excel file="S:\stats\IMPT314-101\Translational Data Transfer\steroids.xlsx" options(sheet_name="Merged Data");
proc print data=result label noobs;
run;
ods excel close;

