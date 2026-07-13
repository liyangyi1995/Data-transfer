/* cap input rows for the captured run */
options obs=100;

/* Mock stand-in for the read-only raw library rawr (rawr.TU_tlb), which
 * in excel_dataset.sas points at a proprietary study path. Columns match
 * what the bulky-disease PROC SQL block reads: subject and the two
 * tumour-lesion diameters TULDIA_TLB / TUSDIA_TLB. A subject is flagged
 * "Yes" when the largest single-lesion diameter reaches 5. */
data TU_tlb;
  length subject $12 TULDIA_TLB 8 TUSDIA_TLB 8;
  input subject $ TULDIA_TLB TUSDIA_TLB;
  datalines;
591-0101 3.2 2.1
591-0101 5.4 1.0
591-0102 2.0 1.5
591-0102 3.1 2.8
591-0103 6.0 4.9
591-0104 1.1 0.9
591-0104 4.9 4.8
;
run;
