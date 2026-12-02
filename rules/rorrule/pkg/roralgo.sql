select 
    roralgo_seq_no as seq,
    regexp_substr(roralgo_sql_statement, 'SELECT\s*''([^'']*)''', 1, 1, 'i', 1) as val, 
    roralgo_sql_statement as sql
from roralgo
-- select * from roralgo
where roralgo_process = 'BP'
and roralgo_aidy_code = '2627'
and roralgo_algo_code = 'DEFAULT_AID_PERIOD'
;