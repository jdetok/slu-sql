 SELECT 'MFS2' FROM DUAL, spriden z
WHERE z.spriden_pidm in
(SELECT SPRIDEN_PIDM
  FROM SPRIDEN, ROBINST 
 WHERE ROBINST_STATUS_IND = 'A' 
AND (EXISTS 
(SELECT 'X' 
   FROM SATURN.SGBSTDN E 
  WHERE E.SGBSTDN_PIDM = SPRIDEN_PIDM 
    AND E.SGBSTDN_LEVL_CODE = 'PM' 
    AND E.SGBSTDN_STST_CODE = 'AS' 
    AND E.SGBSTDN_TERM_CODE_EFF = 
     (SELECT MAX(F.SGBSTDN_TERM_CODE_EFF) 
        FROM SGBSTDN F 
       WHERE F.SGBSTDN_TERM_CODE_EFF <= ROBINST_CURRENT_TERM_CODE 
         AND F.SGBSTDN_PIDM = E.SGBSTDN_PIDM))) 
AND (EXISTS 
 (SELECT 'X' 
    FROM SGRSATT 
           WHERE (SGRSATT_TERM_CODE_EFF = '202510' 
              AND SGRSATT_ATTS_CODE IN ('M1'))
              AND SGRSATT_TERM_CODE_EFF >=
                (SELECT MAX(G.SGBSTDN_TERM_CODE_EFF) 
                                FROM SGBSTDN G 
                               WHERE G.SGBSTDN_TERM_CODE_EFF <= ROBINST_CURRENT_TERM_CODE 
                                 AND G.SGBSTDN_PIDM = SPRIDEN_PIDM) 
              AND SGRSATT_PIDM = SPRIDEN_PIDM))
   AND ROBINST_AIDY_CODE            = :AIDY       
AND SPRIDEN_PIDM    = z.spriden_pidm )
  and z.spriden_change_ind is null
--  and z.spriden_pidm = :PIDM
;

SELECT 'MFS2'
FROM DUAL, spriden z
WHERE z.spriden_pidm IN (
    SELECT SPRIDEN_PIDM
    FROM SPRIDEN, ROBINST
    WHERE ROBINST_STATUS_IND = 'A'
    AND (
        EXISTS (
            SELECT 'X'
            FROM SATURN.SGBSTDN E
            WHERE E.SGBSTDN_PIDM = SPRIDEN_PIDM
            AND E.SGBSTDN_LEVL_CODE = 'PM'
            AND E.SGBSTDN_STST_CODE = 'AS'
            AND E.SGBSTDN_TERM_CODE_EFF = (
                SELECT MAX(F.SGBSTDN_TERM_CODE_EFF)
                FROM SGBSTDN F
                WHERE F.SGBSTDN_TERM_CODE_EFF <= ROBINST_CURRENT_TERM_CODE
                AND F.SGBSTDN_PIDM = E.SGBSTDN_PIDM
            )
        )
    )
    AND (
        EXISTS (
            SELECT 'X'
            FROM SGRSATT
            WHERE (
                SGRSATT_TERM_CODE_EFF = '202510'
                AND SGRSATT_ATTS_CODE IN ('M1')
            )
            AND SGRSATT_TERM_CODE_EFF >= (
                SELECT MAX(G.SGBSTDN_TERM_CODE_EFF)
                FROM SGBSTDN G
                WHERE G.SGBSTDN_TERM_CODE_EFF <= ROBINST_CURRENT_TERM_CODE
                AND G.SGBSTDN_PIDM = SPRIDEN_PIDM
            )
            AND SGRSATT_PIDM = SPRIDEN_PIDM
        )
    )
    AND ROBINST_AIDY_CODE = :AIDY
    AND SPRIDEN_PIDM = z.spriden_pidm
)
AND z.spriden_change_ind IS NULL
--  AND z.spriden_pidm = :PIDM
;
