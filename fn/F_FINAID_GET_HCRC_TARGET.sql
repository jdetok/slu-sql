create or replace FUNCTION            F_FINAID_GET_HCRC_TARGET
(
   in_pidm               number,
   in_aidy_code          varchar2,
   in_need_amount        number,
   in_NDRK_value         varchar2,
   in_final_minimum      number,
   in_max_with_pell      number         DEFAULT   0 )
return number
--
-- FILE NAME..: f_finaid_get_hcrc_target.sql
-- AUTHOR       kappjd
-- RELEASE....: 8x
-- PRODUCT....: FinAid
-- COPYRIGHT..: Copyright (c) HCL 2018
--
-- DESCRIPTION:
--
--    Dec 10, 2018    Requirements
--    CHG #### (Lokesh should raise)
--    New HCRC model for FinAid packaging and awarding for 1920 forward,
--        replacing Noel Levitz plans for most packaging
--    Use a 4th parameter of NDRK value IF it is passed in;
--        otherwise retrieve it using a specific cursor.
--    The value returned should be as follows:
--        1.   Determine if  IN_NDRK_VALUE has been passed in and if not, call cursor to calculate it.
--        2.   find the percent, minimum and maximum from the table RZRhcrc
--             for the intersection of _ACRK value and _NDRK value within _AIDY_CODE
--        3.   Get an initial target_amount by multiplying the _PERCENT  value times the IN_NEED_AMOUNT value
--        4.   return target_amount bounded by the minimum and maximum
--        5.   IF a final_minimim (paramater 5) is included, ensure it is the real TRUE minimum
--        6.   IF    there is a sixth paramater (expected only for NDRK=8 rules),
--             THEN  take that value to compare
--                   and then THAT is the true FINAL_MAXIMUM.
--    Set a public synonym for the function so you do NOT need to specify the function owner when calling the function.
--    Grant execute on the function to:
--        FAISMGR
--        BANINST1
--        SLU_SUPPORT_TABLES
--    Possible other grants may apply; review other functions owned by BANINST1 (i.e.  F_FA_AMT_TERM_FNC)
--        to see if other grants could apply. 
--
-- DESCRIPTION END
--
as
  /*TDX START
   var_acrk                      varchar2(1)      := NULL;
   var_ndrk                      varchar2(1)      := NULL;
   */
   var_acrk                      varchar2(5)      := NULL;
   var_ndrk                      varchar2(5)      := NULL;
  /*TDX END*/
   var_minimum                   number           := 0;
   var_maximum                   number           := 0;
   var_percent                   number(6,4)      := 0;
   var_max_with_pell             number           := 0;
   target_amount                 number           := 0;
--
--
cursor     get_acrk_value IS
  select   robnyud_value_23
  from     robnyud
  where    robnyud_pidm                 =  IN_PIDM
  and      substr(robnyud_value_27,0,4) =  '20' || substr(IN_AIDY_CODE, 3, 2);
--
--
--      IF    fourth parameter is passed in and is valid (values 1 through 8),
--      THEN  DO NOT call this cursor and instead use the value passed in.
--
cursor     get_ndrk_value  IS
  select   rzrndrk_ndrk_rating
  from     SLU_SUPPORT_TABLES.rzrndrk
  where    rzrndrk_aidy_code           =  IN_AIDY_CODE
    and    rzrndrk_need_floor          <= IN_NEED_AMOUNT
    and    rzrndrk_need_ceiling        >  IN_NEED_AMOUNT
    and    rzrndrk_fafsa_filed_ind     = (
--              return an 'N' if no FAFSA filed for this student this aid year, else return a 'Y'
                select   decode(trunc(rorstat_appl_rcvd_date,'YEAR'),NULL,'N','Y')
                from     rorstat
                where    rorstat_pidm         =  IN_PIDM
                  and    rorstat_aidy_code    =  IN_AIDY_CODE);
--
--
cursor  get_model_data IS
  select   rzrhcrc_pct_applied_to_need,
           rzrhcrc_minimum_target,
           rzrhcrc_maximum_target
  from     SLU_SUPPORT_TABLES.rzrhcrc
  where    rzrhcrc_aidy_code            = IN_AIDY_CODE
    and    rzrhcrc_acrk_stored          = var_acrk
    and    rzrhcrc_ndrk_computed        = var_ndrk;
--
--
begin
--
  if     (IN_NDRK_VALUE  is NULL)
  then
         open  get_ndrk_value;
         fetch get_ndrk_value into var_ndrk;
         close get_ndrk_value;
  else
         var_ndrk := IN_NDRK_VALUE;
  end if;
--
--
  open  get_acrk_value;
  fetch get_acrk_value into var_acrk;
  close get_acrk_value;
--
--
  open  get_model_data;
  fetch get_model_data into 
      var_percent,
      var_minimum,
      var_maximum;
  close get_model_data;

  target_amount := var_percent * IN_NEED_AMOUNT;

  if   target_amount <= var_minimum
  then
       target_amount := var_minimum;
  end if;

  if   target_amount >= var_maximum
  then
       target_amount := var_maximum;
  end if;

  if   in_final_minimum > target_amount
  then
       target_amount := in_final_minimum;
  end if;

  if   in_max_with_pell > 0
  then
       if  target_amount > in_max_with_pell
       then
           target_amount := in_max_with_pell;
       end if;
  end if;

return target_amount;
end;