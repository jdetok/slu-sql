select rorgdat_grp_code, rorgdat_aidy_code, rorgdat_type_ind, rorgdat_slct, rorcmpl_sql_statement
from rorgdat join rorcmpl on rorcmpl_slct = rorgdat_slct
where rorgdat_aidy_code = '2728' and rorgdat_type_ind = 'P'
and regexp_like(rorcmpl_sql_statement, 'saradap_appl_no\s*=\s*\(\s*select\s+max\s*\(\s*(\w+\.)?saradap_appl_no\s*\)\s*from\s+saradap(\s+\w+)?\s+where', 'im')
;