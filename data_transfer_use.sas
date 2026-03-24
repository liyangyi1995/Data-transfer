** Seq 1 Response;
libname adam314 'S:\stprog\lyl314\studies\lyl314101\analysis\scratch\data\adam' access=readonly;
libname rawr 'S:\stprog\lyl314\studies\lyl314101\analysis\scratch\data\raw' access=readonly;
libname tfldata "S:\stats\IMPT314-101\Translational Data Transfer";

data ex;
	set rawr.ex;
	if EXREC_NY = "Yes";
	keep subject;
	run;

proc sort;
	by subject;
	run;

data scan;
    set adam314.adrs(rename=(AVISIT=RSTPT AVALC=RSEVAL_STD ADT=TUDT_VIS_RAW));
    if PARAM = "Per Visit Overall Response by Investigator" and RSEVAL_STD > '' ;
    keep subject RSTPT RSEVAL_STD TUDT_VIS_RAW;
run;

proc sort;
	by subject;
	run; 

data scan;
	merge scan(in=a) ex(in=b);
	by subject;
	if a and b;
	run;

proc sql;
    create table scan_patient as
    select subject,
           max(
             case 
               when RSEVAL_STD = "Progressive Disease (PD)"
               then 1 
               else 0 
             end
           ) as has_PD
    from scan
    group by subject;
quit;

data scan_final;
    merge scan(in=a)
          scan_patient(in=b);
    by subject;
    if not a then delete;
    length RSEVAL $200;
    RSEVAL = coalescec(RSEVAL_STD, RSEVAL_CT, RSEVA_NL);
    if has_PD = 1 then PD_flag = "Yes";
    else             PD_flag = "No";

    keep subject RSTPT TUDT_VIS_RAW RSEVAL PD_flag;
run;

proc sort data=scan_final;
    by subject;
run;

data bor2;
	set adam314.adrs;
	if PARAM = "Best Overall Response by Investigator" and AVALC > '' and EFFD84FL = "Y";
	keep subject AVALC CART_CHT;
	run;

data bor1;
	merge bor2(in=a) ex(in=b);
	by subject;
	if a and b;
	run;

data dor;
	set adam314.adtteff;
	if PARAM = "Duration of Overall Response" and AVAL > '';
	keep subject AVAL;
	run;

proc sort;	
	by subject;
	run;

data bor;
	merge bor1(in=a) dor(in=b);
	by subject;
	if a;
	run;

data bor;
	set bor;
	label Subject = "Subject ID";
	run;

data response;
	merge scan_final(in=a) bor(in=b) ex(in=c);
	by subject;
	if a and b and c;
	run;

data response2;
	set response;
	label Subject = "Subject ID";
	label RSTPT = "Visit Name";
	label TUDT_VIS_RAW = "Assessment Date";
	label RSEVAL = "Response";
	label AVALC = "BOR";
	keep subject RSTPT TUDT_VIS_RAW RSEVAL PD_flag AVALC;
	run;

data response1;
	set response;
	label Subject = "Subject ID";
	label AVALC = "BOR";
	label AVAL = "DOR";
	keep subject AVALC CART_CHT AVAL;
	run;

proc sort data=response1 nodupkey;
    by subject;
run;

data flagged_long;
    set rawr.ae;
    length event_type $8;
    if AETERM_PT = "Cytokine release syndrome" then event_type = "CRS";
    else if AETERM_PT = "Immune effector cell-associated neurotoxicity syndrome" then event_type = "ICANS";
    else delete;
    AE_GRADE = input(scan(AESEV_STD, 2, ' '), 8.);
run;

proc summary data=flagged_long nway;
    class subject event_type;
    var AE_GRADE;
    output out=max_per_event (drop=_type_ _freq_) 
           max(AE_GRADE)=MAX_GRADE;
run;

data crs_max;
    set max_per_event (where=(event_type="CRS") 
                       rename=(MAX_GRADE=CRS_GRADE));
    keep subject CRS_GRADE;
run;

data icans_max;
    set max_per_event (where=(event_type="ICANS") 
                       rename=(MAX_GRADE=ICANS_GRADE));
    keep subject ICANS_GRADE;
run;

data final_combined;
    merge 
        crs_max    (in=hasCRS)
        icans_max  (in=hasICANS);
    by subject;
    if hasCRS   then CRS_FLAG   = 'Y'; else CRS_FLAG   = 'N';
    if hasICANS then ICANS_FLAG = 'Y'; else ICANS_FLAG = 'N';;
    length CRS_GRADE_char ICANS_GRADE_char $3;

    if CRS_FLAG = 'Y'   then CRS_GRADE_char   = strip(put(CRS_GRADE,  3.));
    else CRS_GRADE_char   = "";

    if ICANS_FLAG = 'Y' then ICANS_GRADE_char = strip(put(ICANS_GRADE,3.));
    else ICANS_GRADE_char = "";

    keep 
        subject 
        CRS_FLAG    CRS_GRADE_char
        ICANS_FLAG  ICANS_GRADE_char;
run;

data final;
    retain subject
           CRS_FLAG   CRS_GRADE
           ICANS_FLAG ICANS_GRADE;

    set final_combined
        (rename=(
            CRS_GRADE_char   = CRS_GRADE
            ICANS_GRADE_char = ICANS_GRADE
        ));
    keep subject
         CRS_FLAG   CRS_GRADE
         ICANS_FLAG ICANS_GRADE;
run;

data iechs;
	set adam314.adae;
	if IECHSFL = "Y";
	ATOXGRC = strip(put(ATOXGRN,best.));
	keep subject IECHSFL ATOXGRC ;
	run;

data spd;
	set adam314.adsl;
	length unit $6;
	if spdldc > '';
	unit = 'mm^2';
	keep subject spdldc unit;
	run;

data ldh;	
	set adam314.adlb;
	if LBTEST = "Lactate Dehydrogenase" and VISIT = "DAY -5";
	keep subject LBSTRESN;
	run;

proc sort;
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
	BRTHDT_DATE = datepart(BRTHDT_INT);
    DOV_DATE = datepart(DOV_INT);
	age = floor(yrdif(BRTHDT_DATE, DOV_DATE, 'ACTUAL'));
	keep subject age;
	run;

proc sort;
	by subject;
	run;

data safe;
	set adam314.adrs;
	if SAFFL = 'Y';
	keep subject;
	run;

proc sort;
	by subject;
	run;

data safety2;
  merge final(in=a) iechs(in=b) spd(in=c) ex(in=d) demo(in=e) safe(in=f) ldh(in=g);
  by subject;
  if d and f and g;
  if missing(ICANS_FLAG) then ICANS_FLAG = "N";
  if missing(CRS_FLAG)   then CRS_FLAG   = "N";
  if missing(IECHSFL)    then IECHSFL    = "N";
run;

data safety;
    set safety2;
    label 
        spdldc   = "PreLDC SPD"
        IECHSFL  = "IECHS_FLAG"
        ATOXGRC  = "IECHS_GRADE"
		SPDLDC = "SPD"
		subject = "Subject ID"
		LBSTRESN = "LDH"
    ;
run;

data lab;
    set adam314.adlb;
    if (LBTEST in (
        'Lactate Dehydrogenase',
        'Immunoglobulin G',
        'Neutrophils',
        'Lymphocytes',
        'Leukocytes',
        'Alkaline Phosphatase',
        'Albumin',
        'Hemoglobin',
        'Aspartate Aminotransferase',
        'C Reactive Protein',
        'Ferritin')
        and LBORRES > '' 
        and LBORRES ne "ND");
    keep subject VISIT LBTEST LBORRES LBSTRESU LBORRHI LBDT;
run;

proc sort data=lab;
    by subject;
run;

data lab;
	merge lab(in=a) ex(in=b);
	by subject;
	if a and b;
	run;

data lab;
	set lab;
	label Subject = "Subject ID";
	label LBTEST = "Lab";
	label LBORRES = "Value";
	label LBORRHI = "ULN";
	label VISIT = "Visit Name";
	run;

data lab2;
	set adam314.adlb;
	if subject = "591-0407" and compress(LBCAT) = "HEMATOLOGY";
	keep subject VISIT LBTEST LBORRES LBSTRESU LBORRHI LBDT;

data lab2;
	set lab2;
	label Subject = "Subject ID";
	label LBTEST = "Lab";
	label LBORRES = "Value";
	label LBORRHI = "ULN";
	label VISIT = "Visit Name";
	run;

data prior_treatment1;
	set rawr.cm_therpre;
	keep keep subject CMTRTSET_E CMSTDT_RAW CMENDT_RAW
         CMTRT_1  CMTRTENDT_1_RAW
         CMTRT_2  CMTRTENDT_2_RAW
         CMTRT_3  CMTRTENDT_3_RAW
         CMTRT_4  CMTRTENDT_4_RAW
         CMTRT_5  CMTRTENDT_5_RAW
         CMTRT_6  CMTRTENDT_6_RAW
         CMTRT_7  CMTRTENDT_7_RAW
         CMTRT_8  CMTRTENDT_8_RAW
         CMTRT_9  CMTRTENDT_9_RAW
         CMTRT_10 CMTRTENDT_10_RAW;
run;

proc sort;
	by subject;
	run;

data prior_treatment;
	merge prior_treatment1(in=a) ex(in=b);
	by subject;
	if a and b;
	run;

data bridge;
	set rawr.bridge;
	keep subject BRIDGENAME_PRODUCT;
	run;

proc sort;
	by subject;
	run;

data all;
	merge ex(in=a) bridge(in=b);
	by subject;
	if a and b;
	run;

data result;
	set all;
	label Subject = "Subject ID";
	label BRIDGENAME_PRODUCT = "Bridging Tx";
	label BRIDGESTDT_RAW = "Start date";
	label BRIDGEENDT_RAW = "Stop date";
	run;

data auc;
	set adam314.adpp;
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

ods excel file="S:\stats\IMPT314-101\Translational Data Transfer\bridge_therapy.xlsx" options(sheet_name="Merged Data");
proc print data=result label noobs;
run;
ods excel close;

ods excel file="S:\stats\IMPT314-101\Translational Data Transfer\auc.xlsx" options(sheet_name="Merged Data");
proc print data=aucfinal label noobs;
run;
ods excel close;

/*
ods excel file="S:\stats\IMPT314-101\Translational Data Transfer\scan.xlsx" options(sheet_name="Merged Data");
proc print data=scan;
run;
ods excel close;

ods excel file="S:\stats\IMPT314-101\Translational Data Transfer\BOR.xlsx" options(sheet_name="Merged Data");
proc print data=bor;
run;
ods excel close;
*/

ods excel file="S:\stats\IMPT314-101\Translational Data Transfer\response.xlsx" options(sheet_name="Merged Data");
proc print data=response2 label noobs;
run;
ods excel close;

ods excel file="S:\stats\IMPT314-101\Translational Data Transfer\safety.xlsx" options(sheet_name="Merged Data");
proc print data=safety label noobs;
run;
ods excel close;

ods excel file="S:\stats\IMPT314-101\Translational Data Transfer\lab.xlsx" options(sheet_name="Merged Data");
proc print data=lab label noobs;
run;
ods excel close;

ods excel file="S:\stats\IMPT314-101\Translational Data Transfer\lab407.xlsx" options(sheet_name="Merged Data");
proc print data=lab2 label noobs;
run;
ods excel close;

ods excel file="S:\stats\IMPT314-101\Translational Data Transfer\Prior_Treatment.xlsx" options(sheet_name="Merged Data");
proc print data=Prior_Treatment;
run;
ods excel close;

ods excel file="S:\stats\IMPT314-101\Translational Data Transfer\BOR.xlsx" options(sheet_name="Merged Data");
proc print data=response1 label noobs;
run;
ods excel close;
