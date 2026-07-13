/* cap input rows for the captured run */
options obs=100;

/* Mock stand-ins for the two read-only libraries steroids.sas reads:
 *   adam314.adcm  -> WORK.adcm   (ADaM concomitant meds)
 *   rawr.cm       -> WORK.cm     (raw CM)
 * Columns and code values match exactly what steroids.sas filters and
 * keeps. The original libnames point at proprietary study paths. */
data adcm;
  length subject $12 CART_CHT $22 SAFFL $1 TRTSDT 8;
  informat TRTSDT date9.;
  format TRTSDT date9.;
  input subject $ CART_CHT $ SAFFL $ TRTSDT;
  datalines;
591-0101 CAR_T_Naive Y 01JAN2025
591-0102 Relapse_Refractory Y 15FEB2025
591-0103 CAR_T_Naive Y 10MAR2025
591-0104 Other Y 20MAR2025
591-0105 Relapse_Refractory N 01APR2025
;
run;
data adcm;
  set adcm;
  if CART_CHT = "CAR_T_Naive" then CART_CHT = "CAR T Naïve";
  else if CART_CHT = "Relapse_Refractory" then CART_CHT = "Relapse/Refractory";
run;

data cm;
  length subject $12 CMTRT_ATC4 $20 CMTRT_PRODUCT $20
         CMDOSTXT $20 CMDOSUSP $12 CMDOSFRQSP $12
         CMSTDT_RAW $12 CMENDT_RAW $12 CMSTDT_YYYY 8;
  input subject $ CMTRT_ATC4 $ CMTRT_PRODUCT $ CMDOSTXT $ CMDOSUSP $ CMDOSFRQSP $ CMSTDT_RAW $ CMENDT_RAW $ CMSTDT_YYYY;
  datalines;
591-0101 GLUCOCORTICOIDS DEXAMETHASONE 10mg 10mg QD 05JAN2025 08JAN2025 2025
591-0102 GLUCOCORTICOIDS PREDNISONE 20mg 20mg BID 20FEB2025 25FEB2025 2025
591-0102 OTHERCLASS TOCILIZUMAB 8mg/kg . . 21FEB2025 21FEB2025 2025
591-0103 GLUCOCORTICOIDS TRIAMCINOLONE 5mg 5mg QD 12MAR2025 14MAR2025 2025
591-0104 GLUCOCORTICOIDS DEXAMETHASONE 8mg 8mg QD 22MAR2025 24MAR2025 2025
;
run;
