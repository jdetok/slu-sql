select 
    roralgo_seq_no as seq,
    regexp_substr(roralgo_sql_statement, 'SELECT\s*''([^'']*)''', 1, 1, 'i', 1) as val, 
    roralgo_sql_statement as sql
from roralgo
-- select * from roralgo
where roralgo_process = 'A'
and roralgo_aidy_code = '2627'
-- and roralgo_algo_code = 'DEFAULT_AID_PERIOD'
;

select rorgdat_grp_code, rorgdat_aidy_code, rorgdat_type_ind, rorgdat_slct
-- , rorcmpl_sql_statement
from rorgdat join rorcmpl on rorcmpl_slct = rorgdat_slct
where rorgdat_aidy_code = '2627' and rorgdat_type_ind = 'A'
-- and REGEXP_LIKE(rorcmpl_sql_statement, '^\s*AND\s+RPRAWRD_AIDY_CODE\s*=\s*''2526''\s*$', 'im')
and REGEXP_LIKE(rorcmpl_sql_statement, '^\s*''2526''\s*$', 'im')
;
-- and rorgdat_grp_code like 'UFH%'
-- TO_NUMBER(:AIDY ) - 101