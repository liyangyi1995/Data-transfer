/* cap input rows for the captured run */
options obs=100;

/* Mock stand-in for the read-only raw library rawr (rawr.ae), which in
 * data_transfer_use.sas points at a proprietary study path. Columns and
 * the AETERM_PT / AESEV_STD text match what the CRS/ICANS summary block
 * reads. AESEV_STD holds a grade token in its second space-delimited
 * word (e.g. "Grade 3"), exactly as the script's scan() expects. */
data ae;
  length subject $12 AETERM_PT $60 AESEV_STD $12;
  input subject $ AETERM_PT $ AESEV_STD $;
  datalines;
591-0101 CRS Grade_2
591-0101 CRS Grade_3
591-0102 ICANS Grade_1
591-0102 CRS Grade_2
591-0103 ICANS Grade_4
591-0103 ICANS Grade_2
591-0104 CRS Grade_1
591-0105 OTHER Grade_5
;
run;
data ae;
  set ae;
  AESEV_STD = translate(AESEV_STD, ' ', '_');
  if AETERM_PT = "CRS" then AETERM_PT = "Cytokine release syndrome";
  else if AETERM_PT = "ICANS"
    then AETERM_PT = "Immune effector cell-associated neurotoxicity syndrome";
run;
