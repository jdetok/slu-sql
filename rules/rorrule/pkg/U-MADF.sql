-- timed 11/24/2026 12:06:46: aidy 2627, 1587 rows, 2.67 seconds
SELECT RORSTAT_PIDM
  FROM RORSTAT, ROBINST, RBRAPBG
 WHERE ROBINST_STATUS_IND = 'A'
   AND ROBINST_AIDY_CODE = RORSTAT_AIDY_CODE
   AND RBRAPBG_PBGP_CODE = 'MR'
   AND RBRAPBG_RUN_NAME = 'ACTUAL'
   AND RORSTAT_PIDM = RBRAPBG_PIDM
   AND RORSTAT_AIDY_CODE = RBRAPBG_AIDY_CODE

   AND (EXISTS
(SELECT 'X'
  FROM SARAPPD A, STVAPDC
 WHERE A.SARAPPD_PIDM = RORSTAT_PIDM
   AND A.SARAPPD_APDC_CODE = STVAPDC_CODE
   AND STVAPDC_INST_ACC_IND = 'Y'
   AND STVAPDC_SIGNF_IND = 'Y'
   AND A.SARAPPD_TERM_CODE_ENTRY||LPAD(A.SARAPPD_APPL_NO,2,0)||LPAD(A.SARAPPD_SEQ_NO,2,0) = 
    (SELECT MAX(B.SARAPPD_TERM_CODE_ENTRY||LPAD(B.SARAPPD_APPL_NO,2,0)||LPAD(B.SARAPPD_SEQ_NO,2,0)) 
       FROM SARAPPD B
      WHERE B.SARAPPD_PIDM = A.SARAPPD_PIDM
	    AND B.SARAPPD_TERM_CODE_ENTRY IN
                (SELECT SORXREF_EDI_QLFR
                    FROM SORXREF
                WHERE SORXREF_EDI_VALUE = 'ALL_TERMS'
                  AND SORXREF_XLBL_CODE = 'ZSFS_VAR'
                  AND SORXREF_BANNER_VALUE = RORSTAT_AIDY_CODE)
            AND B.SARAPPD_PIDM=RORSTAT_PIDM)
   AND EXISTS 
    (SELECT 'X'
	   FROM SARADAP
      WHERE SARADAP_LEVL_CODE = 'UG'
            AND SARADAP_CAMP_CODE = 'SP'
            AND SARADAP_STYP_CODE IN ('F','1','T')
	    AND SARADAP_PIDM = A.SARAPPD_PIDM
		AND SARADAP_TERM_CODE_ENTRY = A.SARAPPD_TERM_CODE_ENTRY
		AND SARADAP_APPL_NO = A.SARAPPD_APPL_NO)

  AND EXISTS 
    (SELECT 'X'
	   FROM SARAATT
      WHERE  SARAATT_ATTS_CODE IN ('SPDE','SPTR') 
	    AND SARAATT_PIDM = A.SARAPPD_PIDM
		AND SARAATT_TERM_CODE = A.SARAPPD_TERM_CODE_ENTRY
		AND SARAATT_APPL_NO = A.SARAPPD_APPL_NO)))


 AND RORSTAT_AIDY_CODE            = :AIDY                                                   
--  AND RORSTAT_PIDM    =:PIDM

;
select rorstat_pidm
from rorstat
join robinst on robinst_status_ind = 'A' and robinst_aidy_code = rorstat_aidy_code
where rorstat_aidy_code = :AIDY
and exists (
    select 1 from rbrapbg
    where rbrapbg_pidm = rorstat_pidm
    and rbrapbg_aidy_code = rorstat_aidy_code
    and rbrapbg_run_name = 'ACTUAL'
    and rbrapbg_pbgp_code = 'MR'
)
and exists (
    select 1 from saradap a
    join sarappd b on a.saradap_pidm = b.sarappd_pidm
        and b.sarappd_appl_no = a.saradap_appl_no
        and b.sarappd_term_code_entry = a.saradap_term_code_entry
    join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_signf_ind = 'Y'
        and c.stvapdc_inst_acc_ind = 'Y'
    join robinst on robinst_status_ind = 'A' and robinst_aidy_code = rorstat_aidy_code
    where a.saradap_pidm = rorstat_pidm
    and a.saradap_levl_code = 'UG'
    and a.saradap_camp_code = 'SP'
    and a.saradap_styp_code in ('F', '1', 'T')
    and a.saradap_term_code_entry = (
        select max(z.saradap_term_code_entry) from saradap z
        where z.saradap_pidm = a.saradap_pidm
        and substr(z.saradap_term_code_entry, 0 , 4) = robinst_aidy_end_year
    )
    and a.saradap_appl_no = (
        select max(z.saradap_appl_no) from saradap z
        where z.saradap_pidm = a.saradap_pidm
        and z.saradap_term_code_entry = a.saradap_term_code_entry
    )
    and b.sarappd_seq_no = (
        select max(z.sarappd_seq_no) from sarappd z
        where z.sarappd_pidm = b.sarappd_pidm
        and z.sarappd_term_code_entry = b.sarappd_term_code_entry
        and z.sarappd_appl_no = b.sarappd_appl_no
    )
    and exists (
        select 1 from saraatt
        where saraatt_pidm = a.saradap_pidm
        and saraatt_term_code >= a.saradap_term_code_entry
        and saraatt_atts_code in ('SPDE', 'SPTR')
    )
)
;
-- and rorstat_pidm = :PIDM


-- rework 2 - latest significant decision in the aid year must be accepted,
-- and its application must be UG / SP / F,1,T with an SPDE or SPTR attribute
select rorstat_pidm
from rorstat, robinst
where rorstat_aidy_code = :AIDY
-- and rorstat_pidm = :PIDM
and robinst_status_ind = 'A'
and robinst_aidy_code = rorstat_aidy_code
and exists (
    select 1 from rbrapbg
    where rbrapbg_pidm = rorstat_pidm
    and rbrapbg_aidy_code = rorstat_aidy_code
    and rbrapbg_run_name = 'ACTUAL'
    and rbrapbg_pbgp_code = 'MR'
)
and exists (
    select 1 from sarappd b, stvapdc c, saradap a
    where b.sarappd_pidm = rorstat_pidm
    -- stvapdc
    and c.stvapdc_code = b.sarappd_apdc_code
    and c.stvapdc_signf_ind = 'Y'
    and c.stvapdc_inst_acc_ind = 'Y'
    -- saradap
    and a.saradap_pidm = b.sarappd_pidm
    and a.saradap_term_code_entry = b.sarappd_term_code_entry
    and a.saradap_appl_no = b.sarappd_appl_no
    and a.saradap_levl_code = 'UG'
    and a.saradap_camp_code = 'SP'
    and a.saradap_styp_code in ('F', '1', 'T')
    -- latest term in the aid year with a significant decision
    and b.sarappd_term_code_entry = (
        select max(z.sarappd_term_code_entry) from sarappd z, stvapdc y
        where z.sarappd_pidm = b.sarappd_pidm
        and y.stvapdc_code = z.sarappd_apdc_code
        and y.stvapdc_signf_ind = 'Y'
        and substr(z.sarappd_term_code_entry, 0, 4) = robinst_aidy_end_year
    )
    -- latest application in that term with a significant decision
    and b.sarappd_appl_no = (
        select max(z.sarappd_appl_no) from sarappd z, stvapdc y
        where z.sarappd_pidm = b.sarappd_pidm
        and z.sarappd_term_code_entry = b.sarappd_term_code_entry
        and y.stvapdc_code = z.sarappd_apdc_code
        and y.stvapdc_signf_ind = 'Y'
    )
    -- latest significant decision on that application
    and b.sarappd_seq_no = (
        select max(z.sarappd_seq_no) from sarappd z, stvapdc y
        where z.sarappd_pidm = b.sarappd_pidm
        and z.sarappd_term_code_entry = b.sarappd_term_code_entry
        and z.sarappd_appl_no = b.sarappd_appl_no
        and y.stvapdc_code = z.sarappd_apdc_code
        and y.stvapdc_signf_ind = 'Y'
    )
    -- attribute on the same application
    and exists (
        select 1 from saraatt
        where saraatt_pidm = a.saradap_pidm
        and saraatt_term_code = a.saradap_term_code_entry
        and saraatt_appl_no = a.saradap_appl_no
        and saraatt_atts_code in ('SPDE', 'SPTR')
    )
)
;
