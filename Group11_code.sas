ods rtf file="/home/u64027280/Materiale/Project/SASWork.rtf";

/*Creating the library:*/
libname project '/home/u64027280/Materiale/Project';

/* 
Datasets Description:
proc contents data=project.employees;
run;
proc contents data=project.travel_expense;
run;
*/

/*Sorting the datasets:*/
proc sort data=project.employees out=data1;
by Employee_ID;
run;
proc sort data=project.travel_expense out=data2;
by Employee_ID;
run;

/*Creation of the "All" dataset:*/
data All;
merge data1 (in=e) data2(in=x);
by Employee_ID;
if x;
Job_Dep=CATX(" ",Job_title, Department);
Hire_Age=((Hire_Date-Birth_Date)/(365.25));
if Gender="M" then Gender_CD=0; 
if Gender="F" then Gender_CD=1;
format Salary DOLLAR6.;
format Birth_Date Hire_Date date9.; 
keep Employee_ID Gender Gender_CD Salary Birth_Date Hire_Date Hire_Age Job_Dep Job_Title 
Trip_ID Exp1-Exp5;
run;

/*User defined format for the character version of the expense:*/
proc format ;
value class  low-100='Very low expense'
             100<-300='Low expense'         
             300<-500='High expense'
             500-high='Very high expense'
             other='No expenses';
run;

/*Array for the EXP_C variables:*/
data arrayall;
set All;
length EXP_C1-EXP_C5 $20;
array exp[5] Exp1-Exp5;
array chrexp[5]  EXP_C1-EXP_C5;
do i = 1 to dim(exp);
        chrexp[i] = put(exp[i], class.);
    end;
    drop i;
run;

/*Report excluding variables EXP1-EXP5 and 2nd level employees:*/
title "Employees's info and their travel expenses";
Proc report data=arrayall(drop=EXP1-EXP5);
where Job_Title not like "% II";
run;
title;

/*Table that summarizes the main descriptive statistics:*/
proc means data=arrayall noprint;
class gender;
var Hire_Age;
output out=stat;
run;

/*Last Observation Carried Forward method and creation new dataset:*/
data LOCF (keep= Employee_ID LOCF_VAR1-LOCF_VAR5 Total Perc1-Perc5);
set arrayall;
array a[*] Exp1-Exp5;
array b[*] LOCF_VAR1-LOCF_VAR5;
array p[*] Perc1-Perc5;
if cmiss(Exp2, Exp3, Exp4, Exp5)<4 and a[1] ne . then do;
   b[1]=a[1];
   do i=2 to dim(a);
	if a[i] ne . then b[i]=a[i];
	else b[i]=b[i-1];
   end;
end;
Total=sum(of LOCF_VAR1-LOCF_VAR5);
do i=1 to dim(b);
p[i]=(b[i]/Total)*100;
end;
run;

/*Final report for travel expenses after the imputation of the missing values:*/
proc report data=LOCF;
define _all_/display;
run;
ods rtf close;