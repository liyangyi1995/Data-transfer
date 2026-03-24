** Seq 1 Response;
**and subject not in ("591-0207", "591-0204", "591-1002");
libname adam314 'S:\stprog\lyl314\studies\lyl314101\analysis\IB2026\data\adam' access=readonly;
libname rawr 'S:\stprog\lyl314\studies\lyl314101\analysis\IB2026\data\raw' access=readonly;
libname tfldata "S:\stats\IMPT314-101\Translational Data Transfer";

data ex;
    set rawr.ex;
    if EXREC_NY = "Yes";
	if EXORRES = "2 Bags" then do;
		start_time = EXSTTM1_I;
		end_time   = EXENTM2_I;
	end;
	else if EXORRES = "1 Bag" then do;
		start_time = EXSTTM1_I;
		end_time   = EXENTM1_I;
	end;
    keep subject EXSTDT_RAW start_time end_time;
run;

proc sort data=ex;
    by subject;
run;

data dov;
	set rawr.dov;
	if FolderName = "Screening";
	keep subject DOV_INT;
	run;

proc sort;
	by subject;
	run;

data demo1;
	set rawr.dm;
	run;

proc sort;
	by subject;
	run;

data demo;
	merge demo1 dov;
	by subject;
	length race $40;
	BRTHDT_DATE = datepart(BRTHDT_INT);
    DOV_DATE = datepart(DOV_INT);
	age = floor(yrdif(BRTHDT_DATE, DOV_DATE, 'ACTUAL'));
	if RACEAMIND = 1 then race= "American Indian or Alaska Native";
	else if RACEASIAN = 1 then race= "Asian";
	else if RACEBLACK = 1 then race= "Black or African American";
	else if RACEHAWPAC = 1 then race= "Native Hawaiian or Other Pacific Islander";
	else if RACEWHITE = 1 then race= "White";
	else race = "Other";
	keep subject age sex race;
	run;

proc sort;
	by subject;
	run;

data ecog;
	set rawr.qs_ecog;
	if FOLDER = "SCR";
    ecog_number = input(scan(QSSTAT_ECOG_STD, 1, ' -'), best.); ecog = scan(QSSTAT_ECOG_STD, 1, ' -');
    if missing(ecog_number) then do;
        ecog = "1";
        ecogn = 2;
    end;
    else do;
        if ecog_number = 0 then ecogn = 1;
        else if ecog_number = 1 then ecogn = 2;
        else if ecog_number = 2 then ecogn = 3;
        else if ecog_number = 3 then ecogn = 4;
        else if ecog_number = 4 then ecogn = 5;
        else if ecog_number = 5 then ecogn = 6;
    end;
    keep subject ecog;
run;

proc sort;
	by subject;
run;

data adsl;
	set adam314.adsl;
	if IPISCORE = 3 or IPISCORE = 4 then IPI = "Yes";
	else if not missing(IPISCORE) then IPI = "No";
	if STAGEN = 4 then stage = "Yes";
	else if not missing(STAGEN) then stage = "No";
	if TRANS_REFRACT = "Y" then PR = "Yes";
	else PR = "No";
	if LDHCAT = "> ULN" then LDH = "Yes";
	else if LDHCAT = "<= ULN" then LDH = "No";
	if DBLHT = "Y" or TPHT = "Y" then DHTH = "Yes";
	else DHTH = "No";
	keep subject CART_CHT Indication IPI stage PR LDH DHTH;
	run;

proc sort;
	by subject;
run;

data number;
	set rawr.cm_therpre;
	keep subject CMTRTSET_E;
	run;
 
proc sort data=number out=sorted_number nodupkey;
    by subject CMTRTSET_E;
run;

proc sql;
    create table number1 as
    select subject, count(CMTRTSET_E) as count
    from sorted_number
    group by subject;
quit;

proc sql;
    create table bd as
    select subject, 
           case 
               when max(max(TULDIA_TLB, TUSDIA_TLB)) >= 5 then "Yes"
               else "No"
           end as bulky_flag
    from rawr.TU_tlb
    group by subject;
quit;

data ldh;
	set rawr.lb_ldh;
	if FolderName = "Day -5";
	keep subject FolderName LBORRES_LDH;
	run;

proc sort data=ldh;
    by subject descending LBORRES_LDH;
run;

data ldh_highest;
    set ldh;
    by subject;
    if FIRST.subject; 
run;

data ldh_ULN;
	set rawr.lab;
	if AnalyteName = "Lactate Dehydrogenase";
	keep subject LabHigh;
	run;

proc sort nodupkey;
	by subject;
	run;

data ldh_c;
	merge ldh_highest(in=a) ldh_ULN;
	by subject;
	if a;
	if LBORRES_LDH = . then result = "Missing";
	else if LBORRES_LDH > LabHigh then result = "> ULN";
	else if LBORRES_LDH <= LabHigh then result = "<= ULN";
	keep subject LBORRES_LDH Labhigh;
	run;

data ldh_final;
	set ldh_c;
	if subject = "591-2003" then LBORRES_LDH = 2500.001;
	else if subject = "591-2104" then LBORRES_LDH = 457;
	run;

data final;
	merge ex(in=a) demo ecog adsl number1 bd ldh_final;
	by subject;
	if a;
	run;

data result;
	set final;
	label Subject = "Subject ID";
	label EXSTDT_RAW = "Infusion time";
	label ecog = "ECOG at Screening";
	label CART_CHT = "Cohort";
	label IPI = "IPI Score 3 or 4 at Study Entry";
	label STAGE = "Stage IV Disease at Study Entry";
	label Indication = "LBCL Histology at Study Entry.";
	label PR = "Primary Refractory";
	label LDH = "Elevated LDH";
	label count = "# lines of Prior Therapy";
	label BD = "Bulky Disease";
	label DHTH = "Double Hit or Triple Hit";
	label LBORRES_LDH = "LDH";
	label LabHigh = "LDH ULN";
	run;


ods excel file="S:\stats\IMPT314-101\Translational Data Transfer\exceldataset.xlsx" options(sheet_name="Merged Data");
proc print data=result label noobs;
run;
ods excel close;

