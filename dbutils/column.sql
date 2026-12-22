select * from all_tab_columns
where table_name = upper(:tname)
and column_name = '%' || upper(:cname) || '%'
;

