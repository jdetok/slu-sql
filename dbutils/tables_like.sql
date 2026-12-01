SELECT table_name, comments
FROM all_tab_comments
WHERE table_name LIKE 'SH%GPA%'
ORDER BY table_name;

select * from stvmajr where stvmajr_code = 'BIOL';
desc stvmajr;

SELECT table_name, column_name, data_type, data_length
FROM all_tab_columns
-- WHERE table_name like 'RPRLAPP%' 
where column_name like '%ONE_UP%';

SELECT table_name, comments
FROM   all_tab_comments
WHERE  owner = 'GENERAL'
  AND  (table_name LIKE 'GJB%' OR table_name LIKE 'GJR%' OR table_name LIKE 'GUR%JOB%')
ORDER  BY table_name;

SELECT table_name, column_name
FROM   all_tab_columns
-- WHERE  owner = 'BANINST1'  -- or your Banner owner, e.g. GENERAL
  where  column_name LIKE '%PELL%'
  and table_name LIKE '%RC%'
ORDER  BY table_name;

select rcresar_pell_elgbl from rcresar ; 

select * from sfrstcr where sfrstcr_term_code = '202718';
select rokmisc.f_calc_stud_bill_hrs('202718', 1176506, 'N') from dual;

SELECT 
    column_name, 
    data_type, 
    data_length, 
    data_precision, 
    data_scale, 
    nullable
FROM 
    all_tab_columns
WHERE 
    table_name = 'ROBINST'
    -- AND owner = 'SCHEMA_NAME' -- Optional: uncomment to filter by a specific schema
ORDER BY 
    column_id;
