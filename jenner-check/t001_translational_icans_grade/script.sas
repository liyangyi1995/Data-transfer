** Seq 3;
/* From "translational data transfer.sas": highest-grade ICANS per subject.
   The libname pointing at adam314 has been replaced by the mocked WORK.adae
   in autoexec.sas; the filter, descending sort, and first.subject logic
   are exactly as authored. */
proc sort data=adae out=aesi (keep = subject AETOXGRN CART_CHT AEDECOD TRTEMFL SAFFL);
   where TRTEMFL = 'Y' and SAFFL = 'Y' and CART_CHT in ('CAR T Naïve','Relapse/Refractory') and
         AEDECOD in ('Immune effector cell-associated neurotoxicity syndrome');
   by subject;
run;
proc sort data=aesi out=aesi_a;
   by subject descending AETOXGRN; run;
data icans_w_grade;
   set aesi_a;
   by subject;
   if first.subject;
run;

proc print data=icans_w_grade;
run;
