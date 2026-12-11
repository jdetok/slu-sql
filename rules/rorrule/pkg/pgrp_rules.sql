select rorgdat_grp_code, rorgdat_aidy_code, rorgdat_type_ind, rorgdat_slct, rorcmpl_sql_statement
from rorgdat join rorcmpl on rorcmpl_slct = rorgdat_slct
where rorgdat_aidy_code = '2728' and rorgdat_type_ind = 'A'
-- and rorgdat_grp_code = 'UNIV-T'
and regexp_like(rorcmpl_sql_statement, 'JOIN RBRAPBG', 'i')
-- and rorgdat_grp_code like 'UFH%'

;

select rorgdat_grp_code, rorgdat_aidy_code, rorgdat_type_ind, rorgdat_slct
from rorgdat join rorcmpl on rorcmpl_slct = rorgdat_slct
where rorgdat_aidy_code = '2728' and rorgdat_type_ind = 'A'
-- and rorgdat_grp_code = 'UNIV-T'
and regexp_like(rorcmpl_sql_statement, 'JOIN RBRAPBG', 'i')
-- and rorgdat_grp_code like 'UFH%'
;