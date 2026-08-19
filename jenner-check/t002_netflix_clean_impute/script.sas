/* Adapted from Assignment (1).sas (TKM03/DV) for the Jenner compatibility
   bundle. This is the shorter draft script (import -> drop columns ->
   missing-value imputation -> write to a "clean" library) -- logic and
   variable names unchanged from the original; only the data source was
   swapped from PROC IMPORT of a hardcoded local CSV path to an inline
   pipe-delimited DATALINES step with synthetic rows shaped like the
   original survey, and the external LIBNAME "mydata" was swapped for WORK
   so the bundle is self-contained. */

/* synthetic stand-in for the original PROC IMPORT of the Netflix Malaysian
   Customer Review survey CSV -- columns and category values match the
   original script's fields; several rows carry missing values to exercise
   the imputation branch below. */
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
2024-02-01|Male|18 - 25|Selangor|RM1000 - RM2999|Have a wide variety of shows|Basic|E-Wallet|Smartphone|Weekdays|1 to 3 hours|Action, Comedy|Extraction 2|4|4|Good
2024-02-02|.|26 - 33|Johor|RM3000 - RM4999|Affordable pricing|Premium|Credit and Debit Cards|Smart TV|Weekends|4 to 6 hours|Drama|Money Heist|5|5|Excellent
2024-02-03|Female|34 - 41|Penang|.|Good recommendation system|Standard|Online Banking|PCs & Laptops|Weekdays|8 to 10 hours|Thriller, Horror|Wednesday|3|3|OK
2024-02-04|Male|18 - 25|.|RM5000 - RM6999|Have a wide variety of shows|Premium|Credit and Debit Cards|Smartphone|Weekends|1 to 3 hours|Comedy, Romance|Extraction 2|4|4|Good
2024-02-05|Female|42 - 49|Kuala Lumpur|RM7000 - RM8999|.|Basic|E-Wallet|Smart TV|Weekdays|More than 10 hours|Action, Adventure|Our Planet|5|5|Love it
2024-02-06|Male|26 - 33|Negeri Sembilan|RM3000 - RM4999|Good recommendation system|.|Credit and Debit Cards|PCs & Laptops|Weekends|4 to 6 hours|Drama, Romance|The Crown|4|4|Nice
2024-02-07|Female|34 - 41|Johor|RM5000 - RM6999|Affordable pricing|Premium|.|Smartphone|Weekdays|1 to 3 hours|Comedy|Extraction 2|3|3|Fine
2024-02-08|Male|18 - 25|Selangor|RM1000 - RM2999|Have a wide variety of shows|Standard|Online Banking|.|Weekends|8 to 10 hours|Horror, Thriller|Wednesday|5|4|Great
2024-02-09|Female|26 - 33|Penang|RM3000 - RM4999|Good recommendation system|Premium|Credit and Debit Cards|Smart TV|.|4 to 6 hours|Drama|Money Heist|4|5|Very good
2024-02-10|Male|34 - 41|Kuala Lumpur|RM5000 - RM6999|Affordable pricing|Basic|E-Wallet|Smartphone|Weekdays|.|Action, Comedy|Extraction 2|3|3|OK
2024-02-11|Female|18 - 25|Negeri Sembilan|RM1000 - RM2999|Have a wide variety of shows|Premium|Credit and Debit Cards|PCs & Laptops|Weekends|1 to 3 hours|.|Our Planet|5|5|Excellent
2024-02-12|Male|26 - 33|Johor|RM3000 - RM4999|Good recommendation system|Standard|Online Banking|Smart TV|Weekdays|4 to 6 hours|Drama, Thriller|.|4|4|Good
2024-02-13|Female|34 - 41|Selangor|RM5000 - RM6999|Affordable pricing|Premium|Credit and Debit Cards|Smartphone|Weekends|8 to 10 hours|Comedy, Action|Wednesday|.|4|Nice
2024-02-14|Male|18 - 25|Penang|RM1000 - RM2999|Have a wide variety of shows|Basic|E-Wallet|PCs & Laptops|Weekdays|1 to 3 hours|Action|Extraction 2|4|.|Good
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
