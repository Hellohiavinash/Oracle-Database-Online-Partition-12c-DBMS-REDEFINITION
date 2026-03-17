
--method 2 in 12c :-  Use DBMS_REDEFINITION (online method)
--step1:- 
SELECT COUNT(1),min(dT_prod_date),max(dT_prod_date) FROM HD_PRODUCTION partition(SYS_P4705);--2937528


--STEP 2:- Create partitioned interim table 
CREATE TABLE HD_PRODUCTION_NEW
PARTITION BY RANGE(DT_PROD_DATE)
INTERVAL (INTERVAL '1' YEAR)
(
partition p_old_data values less than (date '2018-01-01')
)
as select * from hd_production where 2=1;

--step3:- Validating the Interim table for partitions
select * from all_tab_partitions
where table_name='HD_PRODUCTION_NEW';

--step4 
Begin
DBMS_REDEFINITION.CAN_REDEF_TABLE
(
uname => USER,
tname => 'HD_PRODUCTION'
);
end;
/

--step5 Start redefinition
Begin
DBMS_REDEFINITION.START_REDEF_TABLE
(
uname => USER ,
orig_table => 'HD_PRODUCTION' ,
int_table => 'HD_PRODUCTION_NEW'
);
End;
/

--step6:  Copy dependent objects (indexes, triggers, etc.)
Declare
l_errors pls_integer;
Begin
DBMS_REDEFINITION.COPY_TABLE_DEPENDENTS
(
uname => USER,
orig_table        => 'HD_PRODUCTION',
int_table         => 'HD_PRODUCTION_NEW',
copy_indexes      => DBMS_REDEFINITION.CONS_ORIG_PARAMS,
copy_triggers     => True,
copy_constraints  => True,
copy_privileges   => True,
ignore_errors     => False,
num_errors        => l_errors,
copy_statistics   => False,
copy_mvlog        => False
);
End;
/

--STEP7:- Finish REDEF
Begin
DBMS_REDEFINITION.FINISH_REDEF_TABLE
(
uname => USER,
orig_table => 'HD_PRODUCTION',
int_table => 'HD_PRODUCTION_NEW'
);
End;

--step8:- Validating the Orig table for partitions
select * from all_tab_partitions
where table_name='HD_PRODUCTION';