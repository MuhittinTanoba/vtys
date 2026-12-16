CREATE DATABASE YeniDB;
go

use YeniDB;
go

CREATE TABLE dept(
	deptno numeric(2) PRIMARY KEY,
	deptname varchar(20) NOT NULL,
	location varchar(20)
)
go

CREATE TABLE emp(
	empno numeric CONSTRAINT pk_emp PRIMARY KEY,
	ename VARCHAR(10) CONSTRAINT nn_ename NOT NULL CONSTRAINT upper_ename CHECK (ename = UPPER(ename)),
	job VARCHAR(9),
	mgr numeric CONSTRAINT fk_mgr REFERENCES emp(empno),
	hiredate DATE DEFAULT CURRENT_TIMESTAMP,
	sal numeric(10,2) CONSTRAINT ck_sal CHECK (sal > 500),
	comm numeric(9,0) DEFAULT NULL,
	deptno numeric(2) CONSTRAINT nn_deptno NOT NULL
	CONSTRAINT fk_deptno REFERENCES dept(deptno) 
)
go
