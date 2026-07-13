** Seq 1 Response;
/* From "excel_dataset.sas": derive the per-subject bulky-disease flag.
   For each subject, PROC SQL takes the maximum over lesions of the larger
   of the two diameters and flags "Yes" once it reaches 5. The rawr.TU_tlb
   libname (a proprietary study path) is replaced by the mocked WORK.TU_tlb
   in autoexec.sas; the nested max() and CASE logic are exactly as
   authored. */

proc sql;
    create table bd as
    select subject,
           case
               when max(max(TULDIA_TLB, TUSDIA_TLB)) >= 5 then "Yes"
               else "No"
           end as bulky_flag
    from TU_tlb
    group by subject;
quit;

proc print data=bd;
run;
