/*************************************************************************************************************************/
/*  Jenner compatibility bundle -- derived from                                                                          */
/*  Epidemiology-Crosswalks-SDC-SAS-082821.sas, block:                                                                   */
/*  "Convert U.S. Census Bureau 2007 industry codes to U.S. Census Bureau 2012 industry codes."                         */
/*                                                                                                                       */
/*  The original block reads the user's dataset and the crosswalk table via PROC IMPORT against                        */
/*  DBMS=EXCEL and a hardcoded C:\Desktop\Data\ path (eTable 10-Ind-2007-2012-Horiz, from                               */
/*  Epidemiology-Crosswalks-SDC-Excel-072621.xlsx). Those two PROC IMPORT steps are replaced below                      */
/*  with inline DATALINES that reproduce the exact column shapes the merge/redistribution logic                        */
/*  expects. Every other statement -- the streaminit/rand("Uniform") draw, the two PROC SORTs, the                     */
/*  MERGE BY, and the nested bounds-based redistribution IF/ELSE -- is copied unmodified from the                      */
/*  author's block, seed included (984769).                                                                            */
/*************************************************************************************************************************/

options formdlim="*";

/* Stand-in for: proc import out=USER.dataset_1 datafile="C:\Desktop\Data\dataset_1.xlsx" dbms=EXCEL ... */
/* 14 rows -- enough 8770 observations to land the randnum draw on both sides of the
   0.50 redistribution boundary, so the bundle exercises both branches of the crosswalk. */
data USER.dataset_1;
   input PersonID Census2007IndustryCode;
   datalines;
1 170
2 490
3 170
4 8770
5 490
6 8770
7 170
8 8770
9 490
10 170
11 8770
12 8770
13 8770
14 8770
;
run;

/*2. Generate a random number between zero and one from a uniform distribution for each observation (e.g., person) in the users dataset and assign this random number to a new variable.*/

data USER.dataset_2;
   set USER.dataset_1;
   call streaminit(984769); /*984769 is a seed number. Users should replace the seed number each time they generate random numbers.*/
   randnum = rand("Uniform");
run;

/*3. Read into SAS eTable 10. Horizontal Crosswalk to convert U.S. Census Bureau 2007 to 2012 Industry Codes (i.e., tab "eTable 10-Ind-2007-2012-Horiz" in the Excel workbook that contains the crosswalks).*/

/* Stand-in for: proc import out=USER.Crosswalk_Ind_2007_2012_1 datafile="...Epidemiology-Crosswalks-SDC-Excel-072621.xlsx" dbms=EXCEL sheet="eTable 10-Ind-2007-2012-Horiz" ... */
/* eTable 10 is a HORIZONTAL crosswalk: one row per 2007 source code, with _1/_2 suffixed
   columns for each possible 2012 target. Census2007IndustryCode_2 is populated (non-missing)
   only on rows that redistribute to a second target code -- that's exactly what the
   redistribution logic below branches on. */
data USER.Crosswalk_Ind_2007_2012_1;
   length Census2012IndustryTitle_1 Census2012IndustryTitle_2 $60;
   infile datalines dlm="|";
   input Census2007IndustryCode_1 Census2012IndustryCode_1 Census2012IndustryTitle_1 $
         Census2007IndustryCode_2 ConversionLowerBound_1 ConversionUpperBound_1
         Census2012IndustryCode_2 Census2012IndustryTitle_2 $;
   datalines;
170|180|Crop production|.|.|.|.|
490|570|Support activities for agriculture and forestry|.|.|.|.|
8770|8680|Legal services|8770|0.00|0.50|8590|Accounting, tax prep, bookkeeping, and payroll services
;
run;

/*4. Sort the users dataset by the U.S. Census Bureau 2007 industry codes.*/

proc sort data=USER.dataset_2;
   by Census2007IndustryCode;
run;

/*5. Sort eTable 10 by the U.S. Census Bureau 2007 industry codes.*/

proc sort data=USER.Crosswalk_Ind_2007_2012_1;
   by Census2007IndustryCode_1;
run;

/*6. Merge eTable 10 to the users dataset by the U.S. Census Bureau 2007 industry codes.*/

data USER.dataset_3;
   merge USER.dataset_2 (rename = (Census2007IndustryCode = Census2007IndustryCode_1)) USER.Crosswalk_Ind_2007_2012_1;
   by Census2007IndustryCode_1;

/*7. Compare the random number for a particular person (i.e., step 2) to the ConversionLowerBound and ConversionUpperBound variables in eTable 10 and assign the U.S. Census Bureau 2012 industry code that corresponds to the ConversionLowerBound and ConversionUpperBound variables that contain the random number. In other words, eTable 10 shows one U.S. Census Bureau 2007 industry code redistributes to between one and two U.S. Census Bureau 2012 industry codes.*/

   if Census2007IndustryCode_2 = . then do; /*One U.S. Census 2007 industry code maps/redistributes to one U.S. Census 2012 industry code.*/
      Census2012IndustryCode = Census2012IndustryCode_1;
      Census2012IndustryTitle = Census2012IndustryTitle_1;
   end;
   else do; /*One U.S. Census 2007 industry code maps/redistributes to two U.S. Census 2012 industry codes.*/
      if ConversionLowerBound_1 <= randnum <= ConversionUpperBound_1 then do;
         Census2012IndustryCode = Census2012IndustryCode_1;
         Census2012IndustryTitle = Census2012IndustryTitle_1;
      end;
      else do;
         Census2012IndustryCode = Census2012IndustryCode_2;
         Census2012IndustryTitle = Census2012IndustryTitle_2;
      end;
   end;
run;

proc print data=USER.dataset_3 noobs;
   var PersonID Census2007IndustryCode_1 randnum Census2012IndustryCode Census2012IndustryTitle;
   title "2007 -> 2012 industry code crosswalk (sample data)";
run;
