/* cap input rows for the captured run */
options obs=100;

/* Mock stand-in for the read-only ADaM library adam314 (adam314.adpp),
 * a PK parameter dataset. In data_transfer_use.sas the libname points at
 * a proprietary study path. Columns match what the AUC block reads:
 * subject, PARAMCD (AUCLAST / CMAX), and the numeric result PPORRES. */
data adpp;
  length subject $12 PARAMCD $8 PPORRES 8;
  input subject $ PARAMCD $ PPORRES;
  datalines;
591-0101 AUCLAST 1250.4
591-0101 CMAX 88.2
591-0101 TMAX 4.0
591-0102 AUCLAST 980.1
591-0102 CMAX 61.7
591-0103 CMAX 45.3
591-0104 AUCLAST 1500.0
591-0104 CMAX 102.5
;
run;
