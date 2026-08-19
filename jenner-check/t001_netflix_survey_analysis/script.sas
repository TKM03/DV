/* Adapted from Assignment (1) (1).sas (TKM03/DV) for the Jenner compatibility
   bundle. Logic, variable names, and PROC steps are unchanged from the
   original assignment; only the data source was swapped from PROC IMPORT of
   a hardcoded local CSV path to an inline pipe-delimited DATALINES step with
   synthetic rows shaped like the original survey (same columns, same
   category labels -- including the exact "8 to 10 hours" / "Good
   recommendation system" text the WHERE clauses further down filter on --
   and same imputation targets), and the external LIBNAME "mydata" was
   swapped for WORK so the bundle is self-contained. */

/* synthetic stand-in for the original PROC IMPORT of the Netflix Malaysian
   Customer Review survey CSV -- columns and category values match the
   original script's fields; several rows carry missing values to exercise
   the imputation branch below, same as real survey non-response would. */
data data;
	infile datalines dlm='|' missover;
	length Timestamp $20 gender $10 age $10 state $20 monthly_income $30
	       subscription_reason $40 subscription_plan $10 payment $60
	       device $20 pref_time $10 watch_duration $20 fav_genre $40
	       movie_recom $60 rating $2 netflix_recom $2 feedback $40;
	input Timestamp $ gender $ age $ state $ monthly_income $ subscription_reason $
	      subscription_plan $ payment $ device $ pref_time $ watch_duration $
	      fav_genre $ movie_recom $ rating $ netflix_recom $ feedback $;
	datalines;
2024-01-05|Female|18 - 25|Selangor|RM1000 - RM2999|Have a wide variety of shows|Premium|Credit and Debit Cards|PCs & Laptops|Weekends|1 to 3 hours|Action, Comedy|Extraction 2|5|5|Great service
2024-01-06|Male|26 - 33|Johor|RM3000 - RM4999|Affordable pricing|Basic|E-Wallet|Smartphone|Weekdays|4 to 6 hours|Drama, Thriller|Stranger Things|4|4|Good selection
2024-01-07|Female|18 - 25|Selangor|.|Good recommendation system|Premium|Credit and Debit Cards|Smart TV|Weekends|8 to 10 hours|Horror, Thriller|Wednesday|5|5|Love it
2024-01-08|Male|34 - 41|Penang|RM5000 - RM6999|Have a wide variety of shows|Standard|Online Banking|Smartphone|Weekdays|1 to 3 hours|Comedy, Romance|Extraction 2|3|3|OK
2024-01-09|.|26 - 33|Negeri Sembilan|RM3000 - RM4999|Affordable pricing|Premium|Credit and Debit Cards|PCs & Laptops|Weekends|More than 10 hours|Action, Adventure|Money Heist|5|4|Excellent
2024-01-10|Female|42 - 49|Kuala Lumpur|RM7000 - RM8999|Good recommendation system|Premium|E-Wallet|Smart TV|Weekdays|4 to 6 hours|Documentary|Our Planet|4|5|Very good
2024-01-11|Male|18 - 25|Johor|RM1000 - RM2999|Have a wide variety of shows|Basic|Credit and Debit Cards|Smartphone|Weekends|1 to 3 hours|Comedy, Action|Extraction 2|3|3|Fine
2024-01-12|Female|26 - 33|Selangor|RM3000 - RM4999|.|Standard|Online Banking|PCs & Laptops|Weekdays|8 to 10 hours|Drama, Romance|The Crown|4|4|Nice
2024-01-13|Male|34 - 41|Penang|RM5000 - RM6999|Good recommendation system|Premium|Credit and Debit Cards|Smart TV|Weekends|4 to 6 hours|Thriller, Horror|Wednesday|5|5|Great
2024-01-14|Female|18 - 25|Kuala Lumpur|RM1000 - RM2999|Affordable pricing|Basic|E-Wallet|Smartphone|Weekdays|1 to 3 hours|Action, Comedy|Extraction 2|4|4|Good
2024-01-15|Male|26 - 33|Negeri Sembilan|RM3000 - RM4999|Have a wide variety of shows|Premium|Credit and Debit Cards|PCs & Laptops|Weekends|8 to 10 hours|Drama|Money Heist|5|5|Excellent
2024-01-16|Female|34 - 41|Johor|RM5000 - RM6999|Good recommendation system|Standard|Online Banking|Smart TV|Weekdays|4 to 6 hours|Comedy, Romance|The Crown|3|3|OK
2024-01-17|Male|42 - 49|Selangor|RM7000 - RM8999|Affordable pricing|Premium|Credit and Debit Cards|Smartphone|Weekends|1 to 3 hours|Action, Thriller|Extraction 2|4|5|Very good
2024-01-18|Female|18 - 25|Penang|RM1000 - RM2999|Have a wide variety of shows|Basic|E-Wallet|PCs & Laptops|Weekdays|8 to 10 hours|Horror|Wednesday|5|4|Great
2024-01-19|Male|26 - 33|Kuala Lumpur|RM3000 - RM4999|Good recommendation system|Standard|Online Banking|Smart TV|Weekends|4 to 6 hours|Drama, Thriller|Money Heist|4|4|Good
2024-01-20|Female|34 - 41|Negeri Sembilan|RM5000 - RM6999|Affordable,  Good video quality|Premium|Credit and Debit Cards|Smartphone|Weekdays|1 to 3 hours|Comedy|Our Planet|5|5|Excellent
2024-01-21|Male|18 - 25|Johor|RM1000 - RM2999|.|Basic|E-Wallet|PCs & Laptops|Weekends|More than 10 hours|Action, Adventure|Extraction 2|3|3|Fine
2024-01-22|Female|26 - 33|Selangor|RM3000 - RM4999|Have a wide variety of shows|Standard|Online Banking|Smart TV|Weekdays|4 to 6 hours|Romance, Drama|The Crown|4|4|Nice
2024-01-23|Male|34 - 41|Penang|RM5000 - RM6999|Good recommendation system|Premium|Credit and Debit Cards|Smartphone|Weekends|8 to 10 hours|Thriller|Money Heist|5|5|Love it
2024-01-24|Female|42 - 49|Kuala Lumpur|RM7000 - RM8999|Affordable,  Good video quality|Standard|E-Wallet|PCs & Laptops|Weekdays|1 to 3 hours|Comedy, Action|Wednesday|4|4|Good
;
run;

/* check all data */
proc print data=data;
run;

/* check contents of data */
proc contents data=data;
run;


/*DATA CLEANING*/
/* drop unuseful column */
data clean_data;
	set data;
	drop Timestamp feedback;
run;

proc print data=clean_data;
run;

/*Identify and remove missing values*/
	libname mydata "%sysfunc(pathname(work))";
run;

proc freq data=clean_data;
	tables _ALL_;
run;

/*  impute values. categorical with mode*/
data newdata;
	set clean_data;

	if missing(gender) then
		gender="Male";

	if missing(age) then
		age="18 - 25";

	if missing(state) then
		state="Negeri Sembilan";

	if missing(monthly_income) then
		monthly_income="RM0";

	if missing(subscription_reason) then
		subscription_reason="Have a wide variety of shows";

	if missing(subscription_plan) then
		subscription_plan="Premium";

	if missing(payment) then
		payment="Credit and Debit Cards (eg: Visa, MasterCard, American Express)";

	if missing(device) then
		device="PCs & Laptops";

	if missing(pref_time) then
		pref_time="Weekends";

	if missing(watch_duration) then
		watch_duration="1 to 3 hours";

	if missing(fav_genre) then
		fav_genre="Action, Adventure, Comedy";

	if missing(movie_recom) then
		movie_recom="Demon Slayer: Kimetsu no Yaiba - The Movie: Mugen Train";

	if missing(rating) then
		rating="4";

	if missing(netflix_recom) then
		netflix_recom="4";
run;


/*check if there's still any missing value*/
proc freq data=newdata;
	tables _all_;
run;

/*library of netflix data without missing values*/
libname mydata "%sysfunc(pathname(work))";
run;

data mydata.netflix;
	set newdata;
run;

/*Perform a chi-squared test*/
proc freq data=mydata.netflix;
   tables monthly_income * subscription_plan / chisq;
run;

proc freq data=mydata.netflix;
   tables watch_duration * subscription_reason / chisq;
run;

proc sql;
SELECT monthly_income, COUNT(*) AS subscription_plan_is_basic
FROM mydata.netflix
WHERE subscription_plan LIKE '%Basic%'
GROUP BY monthly_income
ORDER BY subscription_plan_is_basic DESC;
quit;

proc sql;
SELECT device, COUNT(*) AS watch_duration_more_than_10hours
FROM mydata.netflix
WHERE watch_duration LIKE '%More than 10 hours%'
GROUP BY device
ORDER BY watch_duration_more_than_10hours DESC;
quit;

proc ttest data=mydata.netflix alpha=0.15;
where watch_duration in ('8 to 10 hours', '1 to 3 hours');
class watch_duration;
var netflix_recom;
run;

proc ttest data=mydata.netflix alpha=0.15;
where subscription_reason in ('Good recommendation system', 'Affordable,  Good video quality');
var netflix_recom;
run;

proc sql;
SELECT subscription_reason, AVG(netflix_recom) AS average_netflix_recom
FROM mydata.netflix
GROUP BY subscription_reason
ORDER BY average_netflix_recom DESC;
quit;
