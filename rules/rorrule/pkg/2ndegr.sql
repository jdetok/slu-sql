SELECT DISTINCT(RCRAPP1_PIDM)
  FROM RCRAPP1,RCRAPP3,SARADAP, ROBINST
 WHERE ROBINST_STATUS_IND = 'A'
   AND SARADAP_STYP_CODE IN ('1','T','R','F')
   AND RCRAPP1_CURR_REC_IND = 'Y'
   AND RCRAPP1_DEGREE_BY_JULY = '1'
   AND RCRAPP3_YR_IN_COLL_2 IN ('1','2','3')
   AND RCRAPP3_AIDY_CODE = RCRAPP1_AIDY_CODE
   AND ROBINST_AIDY_CODE = RCRAPP1_AIDY_CODE
   AND RCRAPP3_INFC_CODE = RCRAPP1_INFC_CODE
   AND RCRAPP3_SEQ_NO = RCRAPP1_SEQ_NO
   AND RCRAPP3_PIDM = RCRAPP1_PIDM
   AND SARADAP_PIDM = RCRAPP1_PIDM
  AND (EXISTS
(SELECT 'X'
  FROM SARAPPD A, STVAPDC
 WHERE A.SARAPPD_PIDM = RCRAPP1_PIDM
   AND A.SARAPPD_APDC_CODE = STVAPDC_CODE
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
                  AND SORXREF_BANNER_VALUE = RCRAPP1_AIDY_CODE)
            AND B.SARAPPD_PIDM=RCRAPP1_PIDM)
   AND EXISTS 
    (SELECT 'X'
	   FROM SARADAP
      WHERE SARADAP_LEVL_CODE = 'UG'
	    AND SARADAP_PIDM = A.SARAPPD_PIDM
		AND SARADAP_TERM_CODE_ENTRY = A.SARAPPD_TERM_CODE_ENTRY
		AND SARADAP_APPL_NO = A.SARAPPD_APPL_NO)))
        and exists (
    select 1 from sordegr
    where sordegr_pidm = rcrapp1_pidm
    and sordegr_degc_code like 'B%' 
    and sordegr_degc_date is not null
)
   AND RCRAPP1_AIDY_CODE = :AIDY      
--    AND RCRAPP1_PIDM =:PIDM

;

-- rewrite
select rcrapp1_pidm from rcrapp1
join rcrapp3 on rcrapp3_pidm = rcrapp1_pidm
    and rcrapp3_aidy_code = rcrapp1_aidy_code
    and rcrapp3_infc_code = rcrapp1_infc_code
    and rcrapp3_seq_no = rcrapp1_seq_no
    and rcrapp3_yr_in_coll_2 in ('1', '2', '3')
join robinst on robinst_aidy_code = rcrapp1_aidy_code and robinst_status_ind = 'A'
where rcrapp1_curr_rec_ind = 'Y'
and rcrapp1_degree_by_july = '1'
and exists (
    select 1 from saradap a
    join sarappd b on a.saradap_pidm = b.sarappd_pidm
        and b.sarappd_appl_no = a.saradap_appl_no
        and b.sarappd_term_code_entry = a.saradap_term_code_entry
    join stvapdc c on c.stvapdc_code = b.sarappd_apdc_code
        and c.stvapdc_signf_ind = 'Y'
        and c.stvapdc_inst_acc_ind = 'Y'
    left join sorlfos on sorlfos_pidm = a.saradap_pidm 
        and sorlfos_term_code = a.saradap_term_code_entry
        and sorlfos_majr_code = a.saradap_majr_code_1
    where a.saradap_pidm = rcrapp1_pidm
    and a.saradap_styp_code in ('1', 'T', 'R', 'F')
    and a.saradap_degc_code_1 like 'B%'
    and a.saradap_term_code_entry = (
        select max(z.saradap_term_code_entry) from saradap z
        where z.saradap_pidm = a.saradap_pidms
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
)
and exists (
    select 1 from sordegr
    where sordegr_pidm = rcrapp1_pidm
    and sordegr_degc_code like 'B%' 
    and sordegr_degc_date is not null
)
and rcrapp1_aidy_code = :AIDY
and rcrapp1_pidm = :PIDM
;
-- and sordegr_degc_code like 'BA%' 
    -- and regexp_like(sordegr_degc_code, '^B[AS].')
select * from stvdegc where stvdegc_code like 'B%';
select * from stvdegc where regexp_like(stvdegc_code, '^B[AS].');

-- janice: include only BA? BS too? BS% ? 
-- BBS	Bachelor of Business Studies
-- BLS	Bachelor of Liberal Studies
-- BMS	Bachelor of Medical Science
-- BUACS	B of Urban Affairs Comnty Ser
-- BDS	Bachelor of Dental Surgery 

select * from sorpcol where sorpcol_sbgi_code = '006933';
select * from sorpcol where sorpcol_pidm = 1035410;

select * from sobsbgi where sobsbgi_sbgi_code = '006933';
select * from sordegr where sordegr_pidm = 1035410;
select * from sordegr ;

select spriden_pidm from spriden where spriden_id = '001031349' and spriden_change_ind is null;
