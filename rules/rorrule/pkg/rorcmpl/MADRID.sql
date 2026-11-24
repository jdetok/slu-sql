-- timed 11/24/2026 14:33:28: aidy 2627, 801 rows, 0.12 seconds
SELECT DISTINCT(RORSTAT_PIDM) 
FROM RORSTAT 
WHERE RORSTAT_TGRP_CODE     =  'MADRNU'
AND RORSTAT_AIDY_CODE            = :AIDY                            
-- AND RORSTAT_PIDM                      =:PIDM
