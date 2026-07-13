/* cap input rows for the captured run */
options obs=100;

/* Mock stand-in for the read-only ADaM library adam314 (adam314.adae),
 * which in the original points at a proprietary study path. The columns
 * and codes below match exactly what the Seq 3 block of
 * "translational data transfer.sas" reads and filters on. */
data adae;
  length subject $12 CART_CHT $22 AEDECOD $60 TRTEMFL SAFFL $1;
  input subject $ CART_CHT $ AEDECOD $ AETOXGRN TRTEMFL $ SAFFL $;
  datalines;
591-0101 CAR_T_Naive ICANS 2 Y Y
591-0101 CAR_T_Naive ICANS 3 Y Y
591-0102 Relapse_Refractory ICANS 1 Y Y
591-0102 Relapse_Refractory ICANS 4 Y Y
591-0103 CAR_T_Naive ICANS 2 Y Y
591-0104 Relapse_Refractory ICANS 3 Y Y
591-0104 Relapse_Refractory ICANS 2 Y Y
591-0105 CAR_T_Naive CRS 3 Y Y
591-0106 Other ICANS 5 Y Y
591-0107 Relapse_Refractory ICANS 1 N Y
;
run;

/* Re-expand the two underscore-joined tokens back to the exact string
 * literals the script tests, so the WHERE/IN logic runs unmodified. */
data adae;
  set adae;
  if CART_CHT = "CAR_T_Naive" then CART_CHT = "CAR T Naïve";
  else if CART_CHT = "Relapse_Refractory" then CART_CHT = "Relapse/Refractory";
  if AEDECOD = "ICANS" then
    AEDECOD = "Immune effector cell-associated neurotoxicity syndrome";
  else if AEDECOD = "CRS" then AEDECOD = "Cytokine release syndrome";
run;
