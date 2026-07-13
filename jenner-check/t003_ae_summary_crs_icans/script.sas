** Seq 1 Response;
/* From "data_transfer_use.sas": derive per-subject CRS and ICANS flags
   with their maximum grade. flagged_long classifies each AE row, PROC
   SUMMARY (nway, class subject event_type) takes the max grade per
   subject/event, then the two event types are split out and merged into
   per-subject flags. The rawr.ae libname (a proprietary study path) is
   replaced by the mocked WORK.ae in autoexec.sas; the classify, summary,
   split and flag logic are exactly as authored. */

data flagged_long;
    set ae;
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

proc print data=final;
run;
