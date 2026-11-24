-- timed 11/24/2026 14:32:55: aidy 2627, 17062 rows, 1.24 seconds
SELECT DISTINCT(RORSTAT_PIDM) 
FROM RORSTAT 
WHERE RORSTAT_TGRP_CODE     IN ('NAT','CLSDST','WITHDR')
AND RORSTAT_AIDY_CODE            = :AIDY                          
-- AND RORSTAT_PIDM                      =:PIDM
