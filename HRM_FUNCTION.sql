CREATE OR REPLACE FUNCTION HRM.advan(ab number,bc varchar2)
return number
is
b number;
begin 

select ADVANCE.AMOUNT into b
from  ADVANCE
where ADVANCE.EMP_CODE_CODE=ab
and  upper(ADVANCE.MONTHE)=to_char(to_date('01'||'-'||bc||'-'||to_char(sysdate,'yyyy'))-20,'MON');

return b;
exception
when others then
return 0;

end;
/

CREATE OR REPLACE FUNCTION HRM.allown(ab number,bc varchar2)
return number
is
b number;
begin 
select sum(nvl(ALLOWANCE_TRAN_DTL.AMOUNT,0)) into b  
from ALLOWANCE_TRAN_MST,ALLOWANCE_TRAN_DTL
where ALLOWANCE_TRAN_MST.TRAN_MST_ID=ALLOWANCE_TRAN_DTL.TRAN_MST_ID_ID
and ALLOWANCE_TRAN_MST.EMP_CODE_CODE=ab
and upper(ALLOWANCE_TRAN_MST.MONTH)=Upper(bc);
return b;
exception
when others then
return 0;
end;
/

CREATE OR REPLACE FUNCTION HRM.bonus1(ab number,bc varchar2)
return number
is
b number;
begin  
select BONUS.AMOUNT into b
from BONUS
where upper(BONUS.MONTHE)=upper(bc)
and BONUS.EMP_CODE_CODE=ab;
return b;
exception
when others then
return 0;
end;
/

CREATE OR REPLACE FUNCTION HRM.CF_1Formula (s_date  in date,e_date  in date)
return Number is
	op_st_raw	NUMBER(20,2);
	pr_amt		NUMBER(20,2);

	sub_total	NUMBER(20,2);
	cl_st_raw	NUMBER(20,2);
	total		NUMBER(20,2);
	cost_prod	NUMBER(20,2);
	m_cost		NUMBER(20,2);
	op_st_fini	NUMBER(20,2);
	net_total	NUMBER(20,2);
	cl_st_fini	NUMBER(20,2);
	COST_SOLD	NUMBER(20,2);
	sl_amt		NUMBER(20,2);
	gross_profit	NUMBER(20,2);
	sl_admin_exp	NUMBER(20,2);
	net_profit	NUMBER(20,2);

begin
	/* ------------------------- **************** --------------------------- */
  								/* Opening stock of raw materials */
	 	select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into op_st_raw
			from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
				where td.tran_mst_mst_id=tm.tran_mst_id
	  			and td.ac_lg_id=l.ac_lg_id
	  			and l.ac_sg_sg_id=sg.ac_sg_id
	  			and sg.sgroup_type=50
	  			and tm.vc_date between s_date and e_date;

  															/* Purchase */
	 	select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into pr_amt
			from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
				where td.tran_mst_mst_id=tm.tran_mst_id
	  			and td.ac_lg_id=l.ac_lg_id
	  			and l.ac_sg_sg_id=sg.ac_sg_id
	  			and sg.sgroup_type=70
	  			and tm.vc_date between s_date and e_date;

/* ------------------------- **************** --------------------------- */
					sub_total:=nvl(op_st_raw,0)+nvl(pr_amt,0);
/* ------------------------- **************** --------------------------- */
  				/* The following code will calculate closing stock */
	 	select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into cl_st_raw
			from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
				where td.tran_mst_mst_id=tm.tran_mst_id
	  			and td.ac_lg_id=l.ac_lg_id
	  			and l.ac_sg_sg_id=sg.ac_sg_id
	  			and sg.sgroup_type=60
	  			and tm.vc_date between s_date and e_date;
/* ------------------------- **************** --------------------------- */
					total:=nvl(sub_total,0)-nvl(cl_st_raw,0);
/* ------------------------- **************** --------------------------- */

						/*The following query will find out manufacturing cost */
   select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into m_cost
		from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
			where td.tran_mst_mst_id=tm.tran_mst_id
	  			and td.ac_lg_id=l.ac_lg_id
	  			and l.ac_sg_sg_id=sg.ac_sg_id
	  			and sg.sgroup_type=100
	  			and tm.vc_date between s_date and e_date;
/* ------------------------- **************** --------------------------- */
			cost_prod:=nvl(total,0)+nvl(m_cost,0);
/* ------------------------- **************** --------------------------- */
							/* Opening stock of finished goods */
	 select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into op_st_fini
		from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
			where td.tran_mst_mst_id=tm.tran_mst_id
	  		and td.ac_lg_id=l.ac_lg_id
	  		and l.ac_sg_sg_id=sg.ac_sg_id
	  		and sg.sgroup_type=110
	  		and tm.vc_date between s_date and e_date;
/* ------------------------- **************** --------------------------- */
			net_total:=nvl(cost_prod,0)+nvl(op_st_fini,0);
/* ------------------------- **************** --------------------------- */
			/* The following code will calculate closing stock of finished goods */
	 select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into cl_st_fini
		from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
			where td.tran_mst_mst_id=tm.tran_mst_id
	  		and td.ac_lg_id=l.ac_lg_id
	  		and l.ac_sg_sg_id=sg.ac_sg_id
	  		and sg.sgroup_type=120
	  		and tm.vc_date between s_date and e_date;

/* ------------------------- **************** --------------------------- */
			cost_sold:=nvl(net_total,0)-nvl(cl_st_fini,0);
/* ------------------------- **************** --------------------------- */

																/* Sales */
   select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into sl_amt
		from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
			where td.tran_mst_mst_id=tm.tran_mst_id
	  			and td.ac_lg_id=l.ac_lg_id
	  			and l.ac_sg_sg_id=sg.ac_sg_id
	  			and sg.sgroup_type=90
	  			and tm.vc_date between s_date and e_date;
/* ------------------------- **************** --------------------------- */
			gross_profit:=nvl(-sl_amt,0)-nvl(cost_sold,0);
/* ------------------------- **************** --------------------------- */

									/*Selling and Administrative cost*/
   select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into sl_admin_exp
		from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
			where td.tran_mst_mst_id=tm.tran_mst_id
	  			and td.ac_lg_id=l.ac_lg_id
	  			and l.ac_sg_sg_id=sg.ac_sg_id
	  			and sg.sgroup_type=80
	  			and tm.vc_date between s_date and e_date;
/* ------------------------- **************** --------------------------- */
			net_profit:=nvl(gross_profit,0)-nvl(sl_admin_exp,0);
/* ------------------------- **************** --------------------------- */

  return net_profit;
EXCEPTION
	when others then
		null;
end;

/

CREATE OR REPLACE FUNCTION HRM.CF_PR_YEAR(s_date in date)
 return Number is
	op_st_raw	NUMBER(20,2);
	pr_amt		NUMBER(20,2);

	sub_total	NUMBER(20,2);
	cl_st_raw	NUMBER(20,2);
	total		NUMBER(20,2);
	cost_prod	NUMBER(20,2);
	m_cost		NUMBER(20,2);
	op_st_fini	NUMBER(20,2);
	net_total	NUMBER(20,2);
	cl_st_fini	NUMBER(20,2);
	COST_SOLD	NUMBER(20,2);
	sl_amt		NUMBER(20,2);
	gross_profit	NUMBER(20,2);
	sl_admin_exp	NUMBER(20,2);
	net_profit	NUMBER(20,2);

begin
	/* ------------------------- **************** --------------------------- */
  								/* Opening stock of raw materials */
	 	select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into op_st_raw
			from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
				where td.tran_mst_mst_id=tm.tran_mst_id
	  			and td.ac_lg_id=l.ac_lg_id
	  			and l.ac_sg_sg_id=sg.ac_sg_id
	  			and sg.sgroup_type=50
	  			and tm.vc_date < s_date;

  															/* Purchase */
	 	select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into pr_amt
			from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
				where td.tran_mst_mst_id=tm.tran_mst_id
	  			and td.ac_lg_id=l.ac_lg_id
	  			and l.ac_sg_sg_id=sg.ac_sg_id
	  			and sg.sgroup_type=70
	  			and tm.vc_date < s_date;

/* ------------------------- **************** --------------------------- */
					sub_total:=nvl(op_st_raw,0)+nvl(pr_amt,0);
/* ------------------------- **************** --------------------------- */
  				/* The following code will calculate closing stock */
	 	select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into cl_st_raw
			from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
				where td.tran_mst_mst_id=tm.tran_mst_id
	  			and td.ac_lg_id=l.ac_lg_id
	  			and l.ac_sg_sg_id=sg.ac_sg_id
	  			and sg.sgroup_type=60
	  			and tm.vc_date < s_date;
/* ------------------------- **************** --------------------------- */
					total:=nvl(sub_total,0)-nvl(cl_st_raw,0);
/* ------------------------- **************** --------------------------- */

						/*The following query will find out manufacturing cost */
   select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into m_cost
		from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
			where td.tran_mst_mst_id=tm.tran_mst_id
	  			and td.ac_lg_id=l.ac_lg_id
	  			and l.ac_sg_sg_id=sg.ac_sg_id
	  			and sg.sgroup_type=100
	  			and tm.vc_date < s_date;
/* ------------------------- **************** --------------------------- */
			cost_prod:=nvl(total,0)+nvl(m_cost,0);
/* ------------------------- **************** --------------------------- */
							/* Opening stock of finished goods */
	 select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into op_st_fini
		from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
			where td.tran_mst_mst_id=tm.tran_mst_id
	  		and td.ac_lg_id=l.ac_lg_id
	  		and l.ac_sg_sg_id=sg.ac_sg_id
	  		and sg.sgroup_type=110
	  		and tm.vc_date < s_date;
/* ------------------------- **************** --------------------------- */
			net_total:=nvl(cost_prod,0)+nvl(op_st_fini,0);
/* ------------------------- **************** --------------------------- */
			/* The following code will calculate closing stock of finished goods */
	 select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into cl_st_fini
		from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
			where td.tran_mst_mst_id=tm.tran_mst_id
	  		and td.ac_lg_id=l.ac_lg_id
	  		and l.ac_sg_sg_id=sg.ac_sg_id
	  		and sg.sgroup_type=120
	  		and tm.vc_date < s_date;

/* ------------------------- **************** --------------------------- */
			cost_sold:=nvl(net_total,0)-nvl(cl_st_fini,0);
/* ------------------------- **************** --------------------------- */

																/* Sales */
   select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into sl_amt
		from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
			where td.tran_mst_mst_id=tm.tran_mst_id
	  			and td.ac_lg_id=l.ac_lg_id
	  			and l.ac_sg_sg_id=sg.ac_sg_id
	  			and sg.sgroup_type=90
	  			and tm.vc_date < s_date;
/* ------------------------- **************** --------------------------- */
/* Gross profit equals total sales minus total cost of goods sold*/
			gross_profit:=nvl(-sl_amt,0)-nvl(cost_sold,0);
/* ------------------------- **************** --------------------------- */

									/*Selling and Administrative cost*/
   select nvl(sum(nvl(td.dr_amount,0)),0)- nvl(sum(nvl(td.cr_amount,0)),0) into sl_admin_exp
		from tran_mst tm,tran_dtl td,ac_ledger l,ac_sgroup sg
			where td.tran_mst_mst_id=tm.tran_mst_id
	  			and td.ac_lg_id=l.ac_lg_id
	  			and l.ac_sg_sg_id=sg.ac_sg_id
	  			and sg.sgroup_type=80
	  			and tm.vc_date < s_date;
/* ------------------------- **************** --------------------------- */
			net_profit:=nvl(gross_profit,0)-nvl(sl_admin_exp,0);
/* ------------------------- **************** --------------------------- */

  return net_profit;
EXCEPTION
	when others then
		null;
end;

/

CREATE OR REPLACE FUNCTION HRM.FIND_HALF_CONSUME(P_EMP NUMBER,P_MON VARCHAR2)

RETURN NUMBER IS

CURSOR C IS

SELECT SUM(.5) FROM V_LEAVE L
WHERE TO_CHAR(LEAVE_START_DATE,'MM-YYYY')=P_MON
AND LV_RULE_iD<>3
--AND FISCAL_YEAR_ID=P_FISCAL
AND EMP_ID=P_EMP
AND (LEAVE_START_HALF_DAY='Y'
     OR LEAVE_END_HALF_DAY='Y');--)
--	 GROUP BY EMP_ID;

V_CONSUME NUMBER;
BEGIN
OPEN C;
FETCH C INTO V_CONSUME;
CLOSE C;
RETURN NVL(V_CONSUME,0);
END;

/

CREATE OR REPLACE FUNCTION HRM.FIND_PRE_ABSENT_LEAVE(P_EMP NUMBER,P_DAY VARCHAR2,P_MON VARCHAR2,P_YEAR VARCHAR2,
P_TO_DAY VARCHAR2,P_TO_MON VARCHAR2,P_TO_YEAR VARCHAR2,P_STATUS VARCHAR2)
RETURN NUMBER
IS
CURSOR C(V_EMP NUMBER) IS
SELECT COUNT(STATUS) FROM
(SELECT DT,
CASE WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V_EMP
		 	   AND ATTENDANCE_DATE=D.DT) THEN 'P'
		      WHEN 1 = (SELECT 1 FROM HOLIDAY
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'H'
		      WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V_EMP
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'L' ELSE 'A' END STATUS
FROM
(SELECT TO_DATE(P_DAY||P_MON||P_YEAR,'DDMMYYYY')+ROWNUM-1 DT FROM USER_OBJECTS
WHERE ROWNUM BETWEEN TO_CHAR(TO_DATE(P_DAY||P_MON||P_YEAR,'DDMMYYYY'),'DD')
AND  TO_CHAR(TO_DATE(P_TO_DAY||P_TO_MON||P_TO_YEAR,'DDMMYYYY'),'DD'))D

--SELECT DT FROM DATE_GENERATE
--WHERE DT BETWEEN TO_DATE(P_DAY||P_MON||P_YEAR,'DDMMYYYY') AND TO_DATE(P_TO_DAY||P_TO_MON||P_TO_YEAR,'DDMMYYYY'))D
ORDER BY DT)
GROUP BY STATUS
HAVING STATUS=P_STATUS;
V_STATUS NUMBER;
BEGIN
OPEN C(P_EMP);
FETCH C INTO V_STATUS;
CLOSE C;
RETURN V_STATUS;
END;

/

CREATE OR REPLACE FUNCTION HRM.FUNC_DAILY_STATUS(V_ID NUMBER,V_M CHAR,V_Y CHAR)
RETURN CHAR IS
CURSOR C IS
SELECT EMP_ID FROM EMPLOYEE;
CURSOR EMP_CUR(V_ID NUMBER) IS
SELECT V_ID EID, DT,STATUS FROM ATTENDANCE A,
(SELECT DT, CASE WHEN 1 = (SELECT 1 FROM ATTENDANCE A WHERE ATTENDANCE_DATE=DT
	   			   	 		 AND A.EMP_ID=V_ID)THEN 'PRESENT'
               		 	   	ELSE 'ABSENT' END STATUS
FROM (SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN TO_DATE('01'||V_M||V_Y,'DDMONYYYY') AND LAST_DAY(TO_DATE('01'||V_M||V_Y,'DDMONYYYY')))D
)SUB
WHERE A.EMP_ID(+)=V_ID
AND A.ATTENDANCE_DATE(+)=DT;
REC EMP_CUR%ROWTYPE;
--V_EID C%ROWTYPE;
V_EID NUMBER;
E NUMBER;
BEGIN
OPEN C;
LOOP
FETCH C INTO V_EID;
EXIT WHEN C%NOTFOUND;
FOR REC IN EMP_CUR(V_EID) LOOP
DBMS_OUTPUT.PUT_LINE(REC.DT||' - '||REC.STATUS);
END LOOP;
END LOOP;
CLOSE C;
RETURN (REC.DT ||' '||REC.STATUS);
END FUNC_DAILY_STATUS;

/

CREATE OR REPLACE FUNCTION HRM.FUNC_EARN_LEAVE(P_EMP NUMBER,P_FISCAL NUMBER)
RETURN NUMBER IS
CURSOR C IS
SELECT ROUND(SUM(PRE)/22,2)EL FROM (
SELECT EMP_ID,MON_YEAR MONTH_OF_PAY,TO_DATE('01-'||MON_YEAR,'DD-MM-YYYY'),
TO_CHAR(TO_DATE('01-'||MON_YEAR,'DD-MM-YYYY'),'MM')MON,
TO_CHAR(TO_DATE('01-'||MON_YEAR,'DD-MM-YYYY'),'YYYY')YEAR,
--NVL(A.ABS,0)ABS,NULL HOL ,A.LV,
A.BALANCE PRE FROM ATTENDANCE_BALANCE A
WHERE TO_CHAR(TO_DATE('01-'||MON_YEAR,'DD-MM-YYYY'),'YYYY')=(SELECT TO_CHAR(START_DATE,'YYYY') FROM FISCAL_YEAR WHERE FISCAL_YEAR_ID=P_FISCAL)
AND EMP_ID=P_EMP
UNION
SELECT EMP_ID,MONTH_OF_PAY,TO_DATE('01-'||MONTH_OF_PAY,'DD-MM-YYYY'),
TO_CHAR(TO_DATE('01-'||MONTH_OF_PAY,'DD-MM-YYYY'),'MM')MON,
TO_CHAR(TO_DATE('01-'||MONTH_OF_PAY,'DD-MM-YYYY'),'YYYY')YEAR,
--NVL(S.NO_PAY_DAYS,0)+NVL((SELECT NO_PAY_DAYS FROM BALANCE_SALARY_SHEET WHERE EMP_ID=S.EMP_ID AND MONTH_OF_PAY=S.MONTH_OF_PAY),0)ABS,
--NVL(S.TOT_HOL_DAYS,0)+NVL((SELECT TOT_HOL_DAYS FROM BALANCE_SALARY_SHEET WHERE EMP_ID=S.EMP_ID AND MONTH_OF_PAY=S.MONTH_OF_PAY),0) HOL ,
--S.TOT_LEAVE_DAYS+NVL((SELECT TOT_LEAVE_DAYS FROM BALANCE_SALARY_SHEET WHERE EMP_ID=S.EMP_ID AND MONTH_OF_PAY=S.MONTH_OF_PAY),0+FIND_HALF_CONSUME(EMP_ID,MONTH_OF_PAY)) LV,
S.TOT_PRE_DAYS+NVL((SELECT TOT_PRE_DAYS FROM BALANCE_SALARY_SHEET WHERE EMP_ID=S.EMP_ID AND MONTH_OF_PAY=S.MONTH_OF_PAY),0) - FIND_HALF_CONSUME(EMP_ID,MONTH_OF_PAY)PRE
FROM SALARY_SHEET S
WHERE FISCAL_YEAR_ID=P_FISCAL
AND EMP_ID=P_EMP)A
GROUP BY EMP_ID;
V_EL NUMBER;
BEGIN
OPEN C;
FETCH C INTO V_EL;
CLOSE C;
RETURN V_EL;
END;

/

CREATE OR REPLACE FUNCTION HRM.FUNC_FIND_ABS (
P_EMP_ID NUMBER,
P_DAY VARCHAR2,
P_MON VARCHAR2,
P_YEAR VARCHAR2,
P_TO_DAY VARCHAR2,
P_TO_MON VARCHAR2,
P_TO_YEAR VARCHAR2)
RETURN NUMBER
IS
V_ABS NUMBER;
CURSOR PRE_CUR(V_EMP NUMBER) IS
SELECT COUNT(STATUS)ABS FROM
(
SELECT DT, CASE WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V_EMP
		 	   AND ATTENDANCE_DATE=D.DT) THEN 'P'
		      WHEN 1 = (SELECT 1 FROM HOLIDAY
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'H'
		      WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V_EMP
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'L' ELSE 'A' END STATUS
FROM
(
SELECT TO_DATE(P_DAY||P_MON||P_YEAR,'DDMMYYYY')+ROWNUM-1 DT FROM USER_OBJECTS
WHERE ROWNUM BETWEEN TO_CHAR(TO_DATE(P_DAY||P_MON||P_YEAR,'DDMMYYYY'),'DD')
AND  TO_CHAR(TO_DATE(P_TO_DAY||P_TO_MON||P_TO_YEAR,'DDMMYYYY'),'DD'))D
ORDER BY DT)
WHERE STATUS='A'
GROUP BY TO_CHAR(DT,'MON-YYYY');
ABS NUMBER;
BEGIN
OPEN PRE_CUR(P_EMP_ID);
FETCH PRE_CUR INTO ABS;
V_ABS := NVL(ABS,0);
CLOSE PRE_CUR;
RETURN NVL(ABS,0);--TO_NUMBER(NVL(V_PRE,0));
END;

/

CREATE OR REPLACE FUNCTION HRM.FUNC_FIND_ABS_FOR_OFFICER (P_MON VARCHAR2,P_YEAR VARCHAR2)
RETURN NUMBER
IS
CURSOR FIND_EMP IS
(SELECT E.EMP_ID,SR.CONSIDER_ATTND_DAYS CONSIDER FROM EMPLOYEE E,SALARY_RULE SR
WHERE CONSIDER_ATTND_DAYS > 0);
CURSOR PRE_CUR(V_EMP NUMBER,V_MON VARCHAR2,V_YEAR VARCHAR2,CONSIDER NUMBER) IS
SELECT COUNT(STATUS)ABS FROM
(
SELECT DT, CASE WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V_EMP
		 	   AND ATTENDANCE_DATE=D.DT) THEN 'P'
		      WHEN 1 = (SELECT 1 FROM HOLIDAY
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'H'
		      WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V_EMP
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'L' ELSE 'A' END STATUS
FROM
(SELECT DT FROM DATE_GENERATE
WHERE DT BETWEEN TO_DATE('01'||V_MON||V_YEAR,'DDMMYYYY') AND
TO_DATE(CONSIDER||V_MON||V_YEAR,'DDMMYYYY'))D)
--TO_DATE((SELECT (CONSIDER_ATTND_DAYS) FROM SALARY_RULE S
--	   WHERE CONSIDER_ATTND_DAYS > 0)||V_MON||V_YEAR,'DDMMYYYY'))D)
WHERE STATUS='P'
GROUP BY TO_CHAR(DT,'MON-YYYY');
ABS NUMBER;
EMP_REC FIND_EMP%ROWTYPE;
BEGIN
OPEN FIND_EMP;
LOOP
FETCH FIND_EMP INTO EMP_REC;
EXIT WHEN FIND_EMP%NOTFOUND;
OPEN PRE_CUR(EMP_REC.EMP_ID,P_MON,P_YEAR,EMP_REC.CONSIDER);
FETCH PRE_CUR INTO ABS;
DBMS_OUTPUT.PUT_LINE(EMP_REC.EMP_ID||'-'||ABS);
CLOSE PRE_CUR;
END LOOP;
CLOSE FIND_EMP;
RETURN NVL(ABS,0);--TO_NUMBER(NVL(V_PRE,0));
END;

/

CREATE OR REPLACE FUNCTION HRM.FUNC_FIND_HOL (
P_EMP_ID NUMBER,
P_DAY VARCHAR2,
P_MON VARCHAR2,
P_YEAR VARCHAR2,
P_TO_DAY VARCHAR2,
P_TO_MON VARCHAR2,
P_TO_YEAR VARCHAR2)
RETURN NUMBER
IS
V_ABS NUMBER;
CURSOR PRE_CUR(V_EMP NUMBER) IS
SELECT COUNT(STATUS)ABS FROM
(
SELECT DT, CASE    WHEN 1 = (SELECT 1 FROM HOLIDAY
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'H'
		      END STATUS
FROM
(
SELECT TO_DATE(P_DAY||P_MON||P_YEAR,'DDMMYYYY')+ROWNUM-1 DT FROM USER_OBJECTS
WHERE ROWNUM BETWEEN TO_CHAR(TO_DATE(P_DAY||P_MON||P_YEAR,'DDMMYYYY'),'DD')
AND  TO_CHAR(TO_DATE(P_TO_DAY||P_TO_MON||P_TO_YEAR,'DDMMYYYY'),'DD'))D
ORDER BY DT)
WHERE STATUS='H'
GROUP BY TO_CHAR(DT,'MON-YYYY');
ABS NUMBER;
BEGIN
OPEN PRE_CUR(P_EMP_ID);
FETCH PRE_CUR INTO ABS;
V_ABS := NVL(ABS,0);
CLOSE PRE_CUR;
RETURN NVL(ABS,0);--TO_NUMBER(NVL(V_PRE,0));
END;

/

CREATE OR REPLACE FUNCTION HRM.FUNC_FIND_LV (
P_EMP_ID NUMBER,
P_DAY VARCHAR2,
P_MON VARCHAR2,
P_YEAR VARCHAR2,
P_TO_DAY VARCHAR2,
P_TO_MON VARCHAR2,
P_TO_YEAR VARCHAR2)
RETURN NUMBER
IS
V_ABS NUMBER;
CURSOR PRE_CUR(V_EMP NUMBER) IS
SELECT COUNT(STATUS)ABS FROM
(
SELECT DT, CASE   WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=V_EMP
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN 'L' ELSE 'A' END STATUS
FROM
(
SELECT TO_DATE(P_DAY||P_MON||P_YEAR,'DDMMYYYY')+ROWNUM-1 DT FROM USER_OBJECTS
WHERE ROWNUM BETWEEN TO_CHAR(TO_DATE(P_DAY||P_MON||P_YEAR,'DDMMYYYY'),'DD')
AND  TO_CHAR(TO_DATE(P_TO_DAY||P_TO_MON||P_TO_YEAR,'DDMMYYYY'),'DD'))D
ORDER BY DT)
WHERE STATUS='L'
GROUP BY TO_CHAR(DT,'MON-YYYY');
ABS NUMBER;
BEGIN
OPEN PRE_CUR(P_EMP_ID);
FETCH PRE_CUR INTO ABS;
V_ABS := NVL(ABS,0);
CLOSE PRE_CUR;
RETURN NVL(ABS,0);--TO_NUMBER(NVL(V_PRE,0));
END;

/

CREATE OR REPLACE FUNCTION HRM.FUNC_FIND_PRE (
P_EMP_ID NUMBER,
P_DAY VARCHAR2,
P_MON VARCHAR2,
P_YEAR VARCHAR2,
P_TO_DAY VARCHAR2,
P_TO_MON VARCHAR2,
P_TO_YEAR VARCHAR2)
RETURN NUMBER
IS
V_ABS NUMBER;
CURSOR PRE_CUR(V_EMP NUMBER) IS
SELECT COUNT(STATUS)ABS FROM
(
SELECT DT, CASE WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=V_EMP
		 	   AND ATTENDANCE_DATE=D.DT) THEN 'P'
		      END STATUS
FROM
(
SELECT TO_DATE(P_DAY||P_MON||P_YEAR,'DDMMYYYY')+ROWNUM-1 DT FROM USER_OBJECTS
WHERE ROWNUM BETWEEN TO_CHAR(TO_DATE(P_DAY||P_MON||P_YEAR,'DDMMYYYY'),'DD')
AND  TO_CHAR(TO_DATE(P_TO_DAY||P_TO_MON||P_TO_YEAR,'DDMMYYYY'),'DD'))D
ORDER BY DT)
WHERE STATUS='P'
GROUP BY TO_CHAR(DT,'MON-YYYY');
ABS NUMBER;
BEGIN
OPEN PRE_CUR(P_EMP_ID);
FETCH PRE_CUR INTO ABS;
V_ABS := NVL(ABS,0);
CLOSE PRE_CUR;
RETURN NVL(ABS,0);--TO_NUMBER(NVL(V_PRE,0));
END;

/

CREATE OR REPLACE FUNCTION HRM.FUNC_HALF_LEAVE(P_EMP NUMBER,P_MON VARCHAR2,P_YEAR VARCHAR2)
RETURN VARCHAR2 IS

CURSOR H_LV_CUR(V_EMP NUMBER,V_MON VARCHAR2,V_YEAR VARCHAR2)IS
SELECT NVL(SUM(HALF)/2,0) TOT_HALF FROM
(SELECT COUNT(LEAVE_START_HALF_DAY)HALF FROM LEAVE_REGISTER
WHERE EMP_ID=V_EMP
AND TO_CHAR(LEAVE_START_DATE,'MMYYYY')=V_MON||V_YEAR
AND LEAVE_START_HALF_DAY='Y'
UNION ALL
SELECT COUNT(LEAVE_END_HALF_DAY)HALF FROM LEAVE_REGISTER
WHERE EMP_ID=V_EMP
AND TO_CHAR(LEAVE_START_DATE,'MMYYYY')=V_MON||V_YEAR
AND LEAVE_END_HALF_DAY='Y');
REC VARCHAR2(10);
BEGIN
OPEN H_LV_CUR(P_EMP,P_MON,P_YEAR);
FETCH H_LV_CUR INTO REC;
CLOSE H_LV_CUR;
RETURN REC;
END;

/

CREATE OR REPLACE FUNCTION HRM.FUNC_OT(V_EMP NUMBER,P_MON VARCHAR2,P_YEAR VARCHAR2)
RETURN NUMBER
IS
V_OT_TIME NUMBER := 0;

CURSOR CUR(P_EMP NUMBER) IS
SELECT DT,SUM(OT)OT FROM
(SELECT DT,OT FROM
(SELECT TO_CHAR(DT,'MMYYYY')DT,
SUBSTR(OT,1,INSTR(OT,':')-1)+ROUND((SUBSTR(OT,INSTR(OT,':')+1,LENGTH(OT)))/60,2)OT
FROM
(SELECT  DT,
		 CASE WHEN STATUS LIKE 'HOLIDAY%' THEN '00:00'
	 WHEN (OUT_TIME > OT_TIME AND OUT_TIME <  EX_OT_TIME)
                   AND ROUND((OUT_TIME-OFF_OUT_TIME)*24*60)>GAP_TIME AND STATUS <> 'HOLIDAY'
		     THEN TO_CHAR(TRUNC(ATTENDANCE_DATE)+(OUT_TIME-OT_TIME),'HH24:MI')
			 WHEN OUT_TIME > EX_OT_TIME
			 THEN '0'||TO_CHAR(MAX_OT)||':00'
			 ELSE '00:00' END OT

/*,STATUS,OFF_IN_TIME,IN_TIME,OUT_TIME,
CASE WHEN STATUS LIKE '%(S-HALF)' AND STATUS NOT LIKE 'H%' THEN
     CASE WHEN IN_TIME > OFF_IN_TIME+(5/24) AND STATUS NOT LIKE 'H%' THEN
	 TO_CHAR(ATTENDANCE_DATE+(IN_TIME-(OFF_IN_TIME+(5/24))),'HH24:MI') ELSE NULL END
  WHEN IN_TIME > OFF_IN_TIME+((GAP_TIME/60)/24) AND STATUS NOT LIKE 'H%' THEN
	   TO_CHAR(ATTENDANCE_DATE+(IN_TIME - OFF_IN_TIME),'HH24:MI')
	   END LATE_IN,
	   CASE WHEN STATUS LIKE '%(E-HALF)' AND STATUS NOT LIKE 'H%' THEN OFF_OUT_TIME-(5/24)
	   ELSE OFF_OUT_TIME END OFF_OUT_TIME,
       CASE WHEN STATUS LIKE '%(E-HALF)' AND STATUS NOT LIKE 'H%' THEN
	       CASE WHEN OUT_TIME < OFF_OUT_TIME-(5/24) AND STATUS NOT LIKE 'H%'
		   THEN TO_CHAR(ATTENDANCE_DATE+(OFF_OUT_TIME-(5/24)-OUT_TIME),'HH24:MI') ELSE NULL END
	   WHEN OUT_TIME < OFF_OUT_TIME AND STATUS NOT LIKE 'H%' THEN
	   TO_CHAR(ATTENDANCE_DATE+(OFF_OUT_TIME-TO_DATE(TO_CHAR(OUT_TIME,'DDMMYYYYHH24:MI'),'DDMMYYYYHH24:MI')),'HH24:MI') END EARLY_OUT,
	 	NVL(FLOOR((OUT_TIME-IN_TIME)*24),'00')||':'||
		CASE WHEN ROUND(MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)<10 THEN '0'||ROUND(MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)
		ELSE NVL(TO_CHAR(ROUND(MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)),'00')
		 END  WH,

		CASE
		WHEN STATUS LIKE 'HOLIDAY%' THEN
		NVL(FLOOR((OUT_TIME-IN_TIME)*24),'00')||':'||
		CASE WHEN ROUND(MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)<10 THEN '0'||ROUND(MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)
		ELSE NVL(TO_CHAR(ROUND(MOD(((OUT_TIME-IN_TIME)*24*3600),3600)/60)),'00') END
		WHEN OUT_TIME > EX_OT_TIME
		THEN CASE WHEN FLOOR((OUT_TIME- EX_OT_TIME)*24) < 10 THEN '0' END||
		TO_CHAR(FLOOR((OUT_TIME- EX_OT_TIME)*24))||':'||
			 CASE WHEN ROUND(MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60) < 10
			 	  	   THEN '0'||ROUND(MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)
				  ELSE TO_CHAR(ROUND(MOD((OUT_TIME- EX_OT_TIME)*24*3600,3600)/60)) END
		ELSE '00:00' END EX_OT */
		FROM
(
SELECT DT,
(SELECT IN_TIME FROM ATTENDANCE WHERE ATTENDANCE_DATE=DT AND EMP_ID=P_EMP)IN_TIME,
(SELECT OUT_TIME FROM ATTENDANCE WHERE ATTENDANCE_DATE=DT AND EMP_ID=P_EMP)OUT_TIME,
(SELECT ATTENDANCE_DATE FROM ATTENDANCE WHERE ATTENDANCE_DATE=DT AND EMP_ID=P_EMP)ATTENDANCE_DATE,
(SELECT TO_DATE(TO_CHAR(DT,'DDMMYYYY')||TO_CHAR(SHIFT_START_TIME,'HH24MI'),'DDMMYYYYHH24MI') FROM SHIFT WHERE SHIFT_NO=
(SELECT SHIFT_NO FROM ATTENDANCE WHERE EMP_ID=P_EMP AND ATTENDANCE_DATE=DT))OFF_IN_TIME,
(SELECT TO_DATE(TO_CHAR(DT,'DDMMYYYY')||TO_CHAR(SHIFT_END_TIME,'HH24MI'),'DDMMYYYYHH24MI') FROM SHIFT WHERE SHIFT_NO=
(SELECT SHIFT_NO FROM ATTENDANCE WHERE EMP_ID=P_EMP AND ATTENDANCE_DATE=DT))OFF_OUT_TIME,
(SELECT TO_DATE(TO_CHAR(DT,'DDMMYYYY')||TO_CHAR(OT_TIME_START,'HH24MI'),'DDMMYYYYHH24MI') FROM SHIFT WHERE SHIFT_NO=
(SELECT SHIFT_NO FROM ATTENDANCE WHERE EMP_ID=P_EMP AND ATTENDANCE_DATE=DT))OT_TIME,
(SELECT TO_DATE(TO_CHAR(DT,'DDMMYYYY')||TO_CHAR(OT_TIME_END,'HH24MI'),'DDMMYYYYHH24MI') FROM SHIFT WHERE SHIFT_NO=
(SELECT SHIFT_NO FROM ATTENDANCE WHERE EMP_ID=P_EMP AND ATTENDANCE_DATE=DT))EX_OT_TIME,
(SELECT MAX_OT FROM SHIFT WHERE SHIFT_NO=
(SELECT SHIFT_NO FROM ATTENDANCE WHERE EMP_ID=P_EMP AND ATTENDANCE_DATE=DT))MAX_OT,
(SELECT GAP_TIME FROM SHIFT WHERE SHIFT_NO=
(SELECT SHIFT_NO FROM ATTENDANCE WHERE EMP_ID=P_EMP AND ATTENDANCE_DATE=DT))GAP_TIME,
CASE  --WHEN 1=(SELECT 1 FROM WEEKDAY WHERE DT=WEEK_DAY AND EMP_ID=V.EMP_ID) THEN 'HOLIDAY'
			WHEN TO_CHAR(DT,'DY')=(SELECT WEEK_DAY FROM EMPLOYEE WHERE EMP_ID=P_EMP) THEN 'HOLIDAY'
	   		WHEN 1 = (SELECT 1 FROM HOLIDAY
				   WHERE DT BETWEEN HOLIDAY_FROM_DATE AND HOLIDAY_END_DATE) THEN 'HOLIDAY'
			WHEN 1=(SELECT 1 FROM V_LEAVE WHERE HALF_DATE=DT AND EMP_ID=P_EMP) THEN
			(SELECT HALF_LEAVE_NAME FROM V_LEAVE WHERE HALF_DATE=DT AND EMP_ID=P_EMP)
			WHEN 1 = (SELECT 1 FROM LEAVE_REGISTER WHERE EMP_ID=P_EMP
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE ) THEN
				    (SELECT LEAVE_NAME FROM V_LEAVE
					WHERE EMP_ID=P_EMP
				   AND DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE)
   		    WHEN 1 = (SELECT 1 FROM ATTENDANCE WHERE EMP_ID=P_EMP AND ATTENDANCE_DATE=D.DT) THEN 'PRESENT'
			ELSE 'ABSENT' END STATUS
FROM
(SELECT TO_DATE('01'||P_MON||P_YEAR,'DDMMYYYY')+ROWNUM-1 DT FROM DATE_GENERATE
WHERE ROWNUM <= TO_CHAR(LAST_DAY(TO_DATE('01'||P_MON||P_YEAR,'DDMMYYYY')),'DD'))D))))
GROUP BY DT;
REC CUR%ROWTYPE;
BEGIN
OPEN CUR(V_EMP);
FETCH CUR INTO REC;
V_OT_TIME := REC.OT;
--V_EX_OT_TIME := REC.EX_OT;
--V_LATE := REC.LATE;
--V_EARLY := REC.EARLY;
RETURN V_OT_TIME;
CLOSE CUR;
END;

/

CREATE OR REPLACE FUNCTION HRM.FUNC_TOTAL_LEAVE(P_EMP NUMBER,P_LV_RULE_ID NUMBER,P_LV_SL_NO NUMBER)
RETURN NUMBER IS
CURSOR LV_CUR(V_EMP NUMBER,V_LV_RULE_ID NUMBER,V_LV_SL_NO NUMBER) IS
SELECT (NVL(B.FULL,0)-NVL(A.HALF,0)) TOTAL FROM
(SELECT EMP_ID,LV_RULE_ID,LV_SL_NO,SUM(STATUS)HALF FROM (
SELECT LV_SL_NO,LV_RULE_ID,EMP_ID,LEAVE_START_DATE,LEAVE_END_DATE,LEAVE_START_HALF_DAY,LEAVE_END_HALF_DAY,
CASE
WHEN TRUNC(LEAVE_START_DATE)=TRUNC(LEAVE_END_DATE)
	  AND LEAVE_START_HALF_DAY='Y' AND LEAVE_END_HALF_DAY='Y' THEN 0
WHEN LEAVE_START_DATE<> LEAVE_END_DATE
	 AND LEAVE_START_HALF_DAY='Y' AND LEAVE_END_HALF_DAY='Y' THEN 2
WHEN LEAVE_START_HALF_DAY='Y' AND LEAVE_END_HALF_DAY='N' THEN 1
WHEN LEAVE_START_HALF_DAY='N' AND LEAVE_END_HALF_DAY='Y' THEN 1
ELSE 0
END STATUS
FROM LEAVE_REGISTER LR)
WHERE EMP_ID=V_EMP
AND LV_RULE_ID=V_LV_RULE_ID
AND LV_SL_NO=V_LV_SL_NO
GROUP BY EMP_ID,LV_RULE_ID,LV_SL_NO
)A,
(SELECT EMP_ID,LV_RULE_ID,LV_SL_NO,
COUNT(DT)*2 FULL
FROM LEAVE_REGISTER LR,DATE_GENERATE
WHERE DT BETWEEN LEAVE_START_DATE AND LEAVE_END_DATE
AND EMP_ID=V_EMP
AND LV_RULE_ID=V_LV_RULE_ID
AND LV_SL_NO=V_LV_SL_NO
GROUP BY EMP_ID,LV_RULE_ID,LV_SL_NO)B
WHERE A.EMP_ID=B.EMP_ID
AND A.LV_RULE_ID=B.LV_RULE_ID;
V_CUR NUMBER;
/*CURSOR OP_LV IS
SELECT OP_BALANCE FROM OPENING_LEAVE
WHERE LEAVE_TYPE_ID=(SELECT LEAVE_TYPE_ID FROM LEAVE_RULE WHERE LV_RULE_ID = P_LV_RULE_ID)
AND EMP_ID=P_EMP;
V_OP_LV NUMBER;
*/
BEGIN
OPEN LV_CUR(P_EMP,P_LV_RULE_ID,P_LV_SL_NO);
FETCH LV_CUR INTO  V_CUR;
CLOSE LV_CUR;
RETURN NVL(V_CUR,0);
END;

/

CREATE OR REPLACE FUNCTION HRM.lat_time_con(ab varchar2)
 return varchar2
 is
 a varchar2(10);
 b varchar2(10);
 cd  varchar2(10); 
 begin
 if  length(ab)=10 then
 a:=substr(ab,1,2);
 b:=substr(ab,4,2);
 cd:=a||b;
 elsif  length(ab)=9 then
 if substr(ab,-2,2)='PM' then
 cd:='1500';
 else
 a:=substr(ab,1,1);
 b:=substr(ab,3,2);
 cd:=a||b;
 end if;
 end if;
 return cd;
 end ;
/

CREATE OR REPLACE FUNCTION HRM.loan_deduc(ab number,bc varchar2)
return number
is
b number;
begin 
select amount into b
from loan_pay
where loan_pay.EMP_CODE_CODE=ab
and upper(month)=upper(BC);
return b;
exception
when others then
return 0;
end;
/

CREATE OR REPLACE FUNCTION HRM.lv_inf(a date,card varchar2)
return varchar2
is
cursor ab is
select  LEAV_ENTRY.S_DATE,E_DATE
from LEAV_ENTRY,EMP_CARD_ASSIGN
where LEAV_ENTRY.EMP_CODE_CODE=EMP_CARD_ASSIGN.EMP_CODE_CODE
and  EMP_CARD_ASSIGN.CARD_NO_NO=card;
cd varchar2(20);
begin
for bc in ab loop
--cd:='Holy Day';
if  a between bc.s_date and bc.e_date then
cd:='b';
end if;
end loop;
return cd;
end;
/

CREATE OR REPLACE FUNCTION HRM.sal_deduc(ab number,bc varchar2)
return number
is
a number;
b number;
c number;
d number;
e number;
begin
select employee.SALARY into a
from employee
where employee.EMP_CODE=ab;
b:=a/20;
select  count(*) into c
from DAILY_ATTEND,EMP_CARD_ASSIGN
where DAILY_ATTEND.CARD_NO_NO=EMP_CARD_ASSIGN.CARD_NO_NO
and EMP_CARD_ASSIGN.EMP_CODE_CODE=ab
and upper(DAILY_ATTEND.MONTH)=upper(bc);
d:=20-c;
e:=d*b;
return e;
exception
when others then
return 0;
end;
/

CREATE OR REPLACE FUNCTION HRM.SPELL(nval in number) return varchar2 is
	SD VARCHAR2(15);
	ONES  varchar2(120);
	tens  varchar2(120);
	teens varchar2(120);
	cr varchar2(2);
	wcr varchar(50);
	LA varchar2(2);
	wla varchar(50);
	TH varchar2(2);
	wth varchar2(50);
	x1 number(1);
	x2 number(1);
	hu varchar2(1);
	whu varchar2(20);
	DE VARCHAR2(2);
	WDE varchar2(50);
	w_final varchar2(250);
	ln number;
	decnum number:=(nval-trunc(nval))*100;
	decm varchar2(50);
BEGIN
	if decnum>0 then
	decm:=' AND PAISA '||substr(TO_CHAR(TO_DATE(25,'J'),'JSP'),1,
	instr(TO_CHAR(TO_DATE(25,'J'),'JSP'),'-')-1)||' '||
	substr(TO_CHAR(TO_DATE(25,'J'),'JSP'),instr(TO_CHAR(TO_DATE(25,'J'),'JSP'),'-')+1);
	else
	 decm:=' ';
	end if;
	ONES:='ONE  TWO  THREEFOUR FIVE SIX  SEVENEIGHTNINE ';
	TENS:='TEN    TWENTY THIRTY FOURTY FIFTY  SIXTY  SEVENTYEIGHTY NINETY ';
	TEENS:='ELEVEN   TWELVE   THIRTEEN FOURTEEN FIFTEEN  SIXTEEN  SEVENTEENEIGHTEEN NINTEEN  ';
	SD:=TO_CHAR(nval,'999999999');
	ln:=9-length(rtrim(ltrim(sd)));
	sd:=lpad(rtrim(ltrim(sd)),9,'0');
	cr:=substr(sd,1,2);
	la:=substr(sd,3,2);
	th:=substr(sd,5,2);
	hu:=substr(sd,7,1);
	de:=substr(sd,8,2);
	--- for core
	if to_number(cr)=0 then
		wcr:='';
	elsif to_number(cr)>=1 and to_number(cr)<=9 then
		wcr:=substr(ones,(to_number(cr)*5)-5+1,5)||' CORE ';
	elsif to_number(cr) IN (10,20,30,40,50,60,70,80,90) then
		wcr:=substr(tens,((cr/10)*7)-7+1,7)||' CORE ';
	elsif to_number(cr)>=11 and to_number(cr)<=19 then
		wcr:=substr(teens,(cr-10)*9-9+1,9)||' CORE ';
	else
		x1:=to_number(substr(cr,1,1));
		x2:=to_number(substr(cr,2,1));
		wcr:=substr(tens,(x1*7)-7+1,7)||' '||substr(ones,(x2*5)-5+1,5)||' CORE ';
	end if;
	--- for lac
	if to_number(la)=0 then
		wla:='';
	elsif to_number(la)>=1 and to_number(la)<=9 then
		wla:=substr(ones,(to_number(la)*5)-5+1,5)||' LAC ';
	elsif to_number(la) IN (10,20,30,40,50,60,70,80,90) then
		wla:=substr(tens,((la/10)*7)-7+1,7)||' LAC ';
	elsif to_number(la)>=11 and to_number(la)<=19 then
		wla:=substr(teens,(la-10)*9-9+1,9)||' LAC ';
	else
		x1:=to_number(substr(la,1,1));
		x2:=to_number(substr(la,2,1));
		wla:=substr(tens,(x1*7)-7+1,7)||' '||substr(ones,(x2*5)-5+1,5)||' LAC ';
	end if;
	--- for thousand
	if to_number(th)=0 then
		wth:='';
	elsif to_number(th)>=1 and to_number(th)<=9 then
		wth:=substr(ones,(to_number(th)*5)-5+1,5)||' THOUSAND ';
	elsif to_number(th) IN (10,20,30,40,50,60,70,80,90) then
		wth:=substr(tens,((th/10)*7)-7+1,7)||' THOUSAND ';
	elsif to_number(th)>=11 and to_number(th)<=19 then
		wth:=substr(teens,(th-10)*9-9+1,9)||' THOUSAND ';
	else
		x1:=to_number(substr(th,1,1));
		x2:=to_number(substr(th,2,1));
		wth:=substr(tens,(x1*7)-7+1,7)||' '||substr(ones,(x2*5)-5+1,5)||' THOUSAND ';
	end if;
	--- for hundred
	if to_number(hu)=0 then
		whu:='';
	elsif to_number(hu)>=1 and to_number(hu)<=9 then
		whu:=substr(ones,(to_number(hu)*5)-5+1,5)||' HUNDRED ';
	end if;
--- for DECADE
	if to_number(de)=0 then
		wde:='';
	elsif to_number(de)>=1 and to_number(de)<=9 then
		wde:=substr(ones,(to_number(de)*5)-5+1,5);
	elsif to_number(de) IN (10,20,30,40,50,60,70,80,90) then
		wde:=substr(tens,((de/10)*7)-7+1,7);
	elsif to_number(de)>=11 and to_number(de)<=19 then
		wde:=substr(teens,(de-10)*9-9+1,9);
	else
		x1:=to_number(substr(de,1,1));
		x2:=to_number(substr(de,2,1));
		wde:=substr(tens,(x1*7)-7+1,7)||' '||substr(ones,(x2*5)-5+1,5);
	end if;
    return (NVL(WCR,'')||NVL(WLA,'')||NVL(wth,'')||NVL(whu,'')||WDE||decm);
END;

/

CREATE OR REPLACE FUNCTION HRM.time_conv(ab  number) return varchar2
 is 
 bc  varchar2(20);
cd number;
begin
if  length(ab)=6 then
  cd:=substr(ab,1,2);
elsif  length(ab)=5 then
 cd:=substr(ab,1,1);
 end if;
if  cd>12 then
 bc:=cd-12;
 bc:=bc||':'||substr(ab,3,2)||':'||substr(ab,5,2)|| 'PM';
 elsif cd<12 then
if  length(ab)=5 then
 bc:=cd||':'||substr(ab,2,2)||':'||substr(ab,4,2)|| 'AM';
  elsif length(ab)=6 then
 bc:=cd||':'||substr(ab,3,2)||':'||substr(ab,5,2)|| 'AM';
 end if;
 elsif cd=12 then
 bc:=cd||':'||substr(ab,3,2)||':'||substr(ab,5,2)|| 'PM';
 end  if;
 return bc;
end;
/

CREATE OR REPLACE FUNCTION HRM.total_attendance(card  varchar2,fdate date,tdate date)
return number
is
m number;
begin
select count( intime) into m
from(select    card_no_no,T_date,time_conv(sum(intime)) intime,time_conv(sum(lnc_in)) lnc_in,time_conv(sum( lnc_out)) lnc_out,time_conv(sum(outtime)) outtime
from(select  card_no_no,T_date,sum(intime) intime,sum(outtime) outtime,0 lnc_in,0 lnc_out
from(
select  DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE,min(to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2)))  intime,0 outtime
from  DAILY_ATTEND
group by DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE
union all
select  DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE,0 intime, max(to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))) outtime
from  DAILY_ATTEND
group by DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE
)
where card_no_no like  nvl(card,'%')
group by card_no_no,T_date
UNION ALL
select    CARD_NO_NO,T_DATE,0 intime,0 outtime,SUM(LNC_IN) LNC_IN,SUM( lnc_out)  lnc_out
from (SELECT  CD.CARD_NO_NO,CD.T_DATE,MIN(CD.LNC_IN) LNC_IN,0 lnc_out
FROM (select  DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE,to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))  lnc_in
from  DAILY_ATTEND
where  DAILY_ATTEND.CARD_NO_NO like nvl(card,'%')
--and  to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))
) cd,
(select  DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE,min(to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))) min_time  
from  DAILY_ATTEND
where DAILY_ATTEND.CARD_NO_NO like nvl(card,'%')
group by DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE
)  bc
where cd.T_DATE=BC.T_DATE
and cd.CARD_NO_NO=bc.CARD_NO_NO
AND  cd.LNC_IN>BC.min_time  
GROUP BY CD.CARD_NO_NO,CD.T_DATE
union all
select  lnc_ot.card_no_no,lnc_ot.t_date,0 LNC_IN,nvl(min(lnc_out),0) lnc_out
from (select  DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE,to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))  lnc_out
from  DAILY_ATTEND
where  DAILY_ATTEND.CARD_NO_NO like nvl(card,'%')
--and  to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))
)lnc_ot,
(SELECT  CD.CARD_NO_NO,CD.T_DATE,MIN(CD.LNC_IN) min_time
FROM (select  DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE,to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))  lnc_in
from  DAILY_ATTEND
where  DAILY_ATTEND.CARD_NO_NO like nvl(card,'%')
--and  to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))
) cd,
(select DAILY_ATTEND.CARD_NO_NO, DAILY_ATTEND.T_DATE,min(to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))) min_time  
from  DAILY_ATTEND
where DAILY_ATTEND.CARD_NO_NO  like nvl(card,'%')
group by DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE
)  bc
where cd.T_DATE=BC.T_DATE
and cd.CARD_NO_NO=bc.CARD_NO_NO
AND  cd.LNC_IN>BC.min_time  
GROUP BY CD.CARD_NO_NO,CD.T_DATE
) lnc_bc
where lnc_ot.T_DATE=lnc_bc.T_DATE
and lnc_ot.card_no_no=lnc_bc.card_no_no
AND lnc_ot.lnc_out>lnc_bc.min_time  
GROUP BY lnc_ot.CARD_NO_NO,lnc_ot.T_DATE
)GROUP BY  CARD_NO_NO,T_DATE
)
where T_date between fdate and tdate
 group by card_no_no,T_date
 );
return m;
end;
/

CREATE OR REPLACE FUNCTION HRM.total_late(card  varchar2,fdate date,tdate date)
return number
is
m number;
begin
select count( intime) into m
from(select    card_no_no,T_date,time_conv(sum(intime)) intime,time_conv(sum(lnc_in)) lnc_in,time_conv(sum( lnc_out)) lnc_out,time_conv(sum(outtime)) outtime
from(select  card_no_no,T_date,sum(intime) intime,sum(outtime) outtime,0 lnc_in,0 lnc_out
from(
select  DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE,min(to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2)))  intime,0 outtime
from  DAILY_ATTEND
group by DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE
union all
select  DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE,0 intime, max(to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))) outtime
from  DAILY_ATTEND
group by DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE
)
where card_no_no like  nvl(card,'%')
group by card_no_no,T_date
UNION ALL
select    CARD_NO_NO,T_DATE,0 intime,0 outtime,SUM(LNC_IN) LNC_IN,SUM( lnc_out)  lnc_out
from (SELECT  CD.CARD_NO_NO,CD.T_DATE,MIN(CD.LNC_IN) LNC_IN,0 lnc_out
FROM (select  DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE,to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))  lnc_in
from  DAILY_ATTEND
where  DAILY_ATTEND.CARD_NO_NO like nvl(card,'%')
--and  to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))
) cd,
(select  DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE,min(to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))) min_time  
from  DAILY_ATTEND
where DAILY_ATTEND.CARD_NO_NO like nvl(card,'%')
group by DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE
)  bc
where cd.T_DATE=BC.T_DATE
and cd.CARD_NO_NO=bc.CARD_NO_NO
AND  cd.LNC_IN>BC.min_time  
GROUP BY CD.CARD_NO_NO,CD.T_DATE
union all
select  lnc_ot.card_no_no,lnc_ot.t_date,0 LNC_IN,nvl(min(lnc_out),0) lnc_out
from (select  DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE,to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))  lnc_out
from  DAILY_ATTEND
where  DAILY_ATTEND.CARD_NO_NO like nvl(card,'%')
--and  to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))
)lnc_ot,
(SELECT  CD.CARD_NO_NO,CD.T_DATE,MIN(CD.LNC_IN) min_time
FROM (select  DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE,to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))  lnc_in
from  DAILY_ATTEND
where  DAILY_ATTEND.CARD_NO_NO like nvl(card,'%')
--and  to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))
) cd,
(select DAILY_ATTEND.CARD_NO_NO, DAILY_ATTEND.T_DATE,min(to_number(substr(DAILY_ATTEND.TIME,1,2)||substr(DAILY_ATTEND.TIME,4,2)||substr(DAILY_ATTEND.TIME,7,2))) min_time  
from  DAILY_ATTEND
where DAILY_ATTEND.CARD_NO_NO  like nvl(card,'%')
group by DAILY_ATTEND.CARD_NO_NO,DAILY_ATTEND.T_DATE
)  bc
where cd.T_DATE=BC.T_DATE
and cd.CARD_NO_NO=bc.CARD_NO_NO
AND  cd.LNC_IN>BC.min_time  
GROUP BY CD.CARD_NO_NO,CD.T_DATE
) lnc_bc
where lnc_ot.T_DATE=lnc_bc.T_DATE
and lnc_ot.card_no_no=lnc_bc.card_no_no
AND lnc_ot.lnc_out>lnc_bc.min_time  
GROUP BY lnc_ot.CARD_NO_NO,lnc_ot.T_DATE
)GROUP BY  CARD_NO_NO,T_DATE
)
where T_date between fdate and tdate
 group by card_no_no,T_date
 )where  to_number(lat_time_con( intime))>959;
return m;
end;
/
