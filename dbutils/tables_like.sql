SELECT table_name, comments
FROM all_tab_comments
WHERE table_name LIKE '%SBGI%'
ORDER BY table_name;

SELECT table_name, comments
FROM all_tab_comments
WHERE table_name LIKE '%' || upper(:likestr) || '%'
and length(table_name) <= 10
-- and table_name not like '%SAVE%'
ORDER BY table_name;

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
    table_name = upper(:tbl)
    -- AND owner = 'SCHEMA_NAME' -- Optional: uncomment to filter by a specific schema
ORDER BY 
    column_id;