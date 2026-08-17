/*************************************************************************************************************************/
/*  Jenner compatibility bundle -- derived from                                                                          */
/*  Epidemiology-Crosswalks-SDC-SAS-082821.sas, block:                                                                   */
/*  "Convert U.S. Census Bureau 1980 industry codes to U.S. Census Bureau 1990 industry codes."                         */
/*                                                                                                                       */
/*  This is the most structurally complex block in the repo: eTable 2 redistributes a single 1980                      */
/*  industry code across as many as SEVEN 1990 industry codes, so the nested IF/ELSE bounds ladder                     */
/*  is the deepest of any block in the file. The original block reads the user's dataset and eTable 2                  */
/*  via PROC IMPORT against DBMS=EXCEL and a hardcoded C:\Desktop\Data\ path. Those two PROC IMPORT                     */
/*  steps are replaced below with inline DATALINES reproducing the same column shapes; every other                     */
/*  statement -- the streaminit/rand("Uniform") draw (seed 143753, unchanged), both PROC SORTs, the                     */
/*  MERGE BY, and the full seven-way nested redistribution ladder -- is copied unmodified from the                      */
/*  author's block.                                                                                                     */
/*************************************************************************************************************************/

options formdlim="*";

/* Stand-in for: proc import out=USER.dataset_1 datafile="C:\Desktop\Data\dataset_1.xlsx" dbms=EXCEL ... */
/* code 10 = a single-target redistribution; code 30 = the seven-way ladder from eTable 2. */
data USER.dataset_1;
   input PersonID Census1980IndustryCode;
   datalines;
1 10
2 30
3 10
4 30
5 30
6 30
7 30
8 30
9 30
10 30
;
run;

/*2. Generate a random number between zero and one from a uniform distribution for each observation (e.g., person) in the users dataset and assign this random number to a new variable.*/

data USER.dataset_2;
   set USER.dataset_1;
   call streaminit(143753); /*143753 is a seed number. Users should replace the seed number each time they generate random numbers.*/
   randnum = rand("Uniform");
run;

/*3. Read into SAS eTable 2. Horizontal Crosswalk to convert U.S. Census Bureau 1980 to 1990 Industry Codes (i.e., tab "eTable 2-Ind-1980-1990-Horiz" in the Excel workbook that contains the crosswalks).*/

/* Stand-in for: proc import out=USER.Crosswalk_Ind_1980_1990_1 datafile="...Epidemiology-Crosswalks-SDC-Excel-072621.xlsx" dbms=EXCEL sheet="eTable 2-Ind-1980-1990-Horiz" ... */
data USER.Crosswalk_Ind_1980_1990_1;
   length Census1990IndustryTitle_1-Census1990IndustryTitle_7 $40;
   infile datalines dlm="|";
   input Census1980IndustryCode_1
         Census1990IndustryCode_1 Census1990IndustryTitle_1 $
         Census1980IndustryCode_2
         Census1990IndustryCode_2 Census1990IndustryTitle_2 $
         Census1980IndustryCode_3
         Census1990IndustryCode_3 Census1990IndustryTitle_3 $
         Census1980IndustryCode_4
         Census1990IndustryCode_4 Census1990IndustryTitle_4 $
         Census1980IndustryCode_5
         Census1990IndustryCode_5 Census1990IndustryTitle_5 $
         Census1980IndustryCode_6
         Census1990IndustryCode_6 Census1990IndustryTitle_6 $
         Census1980IndustryCode_7
         Census1990IndustryCode_7 Census1990IndustryTitle_7 $
         ConversionLowerBound_1 ConversionUpperBound_1
         ConversionLowerBound_2 ConversionUpperBound_2
         ConversionLowerBound_3 ConversionUpperBound_3
         ConversionLowerBound_4 ConversionUpperBound_4
         ConversionLowerBound_5 ConversionUpperBound_5
         ConversionLowerBound_6 ConversionUpperBound_6;
   datalines;
10|100|Crop production|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.
30|110|Forestry|30|111|Logging|30|112|Forestry services|30|120|Fishing|30|121|Hunting and trapping|30|122|Agricultural services|30|130|Support activities for mining|0.00|0.14|0.15|0.28|0.29|0.42|0.43|0.56|0.57|0.70|0.71|0.84
;
run;

/*4. Sort the users dataset by the U.S. Census Bureau 1980 industry codes.*/

proc sort data=USER.dataset_2;
   by Census1980IndustryCode;
run;

/*5. Sort eTable 2 by the U.S. Census Bureau 1980 industry codes.*/

proc sort data=USER.Crosswalk_Ind_1980_1990_1;
   by Census1980IndustryCode_1;
run;

/*6. Merge eTable 2 to the users dataset by the U.S. Census Bureau 1980 industry codes.*/

data USER.dataset_3;
   merge USER.dataset_2 (rename = (Census1980IndustryCode = Census1980IndustryCode_1)) USER.Crosswalk_Ind_1980_1990_1;
   by Census1980IndustryCode_1;

/*7. Compare the random number for a particular person (i.e., step 2) to the ConversionLowerBound and ConversionUpperBound variables in eTable 2 and assign the U.S. Census Bureau 1990 industry code that corresponds to the ConversionLowerBound and ConversionUpperBound variables that contain the random number. In other words, eTable 2 shows one U.S. Census Bureau 1980 industry code redistributes to between one and seven U.S. Census Bureau 1990 industry codes.*/

   if Census1980IndustryCode_2 = . then do; /*One U.S. Census 1980 industry code maps/redistributes to one U.S. Census 1990 industry code.*/
      Census1990IndustryCode = Census1990IndustryCode_1;
      Census1990IndustryTitle = Census1990IndustryTitle_1;
   end;
   else if Census1980IndustryCode_3 = . then do; /*One U.S. Census 1980 industry code maps/redistributes to two U.S. Census 1990 industry codes.*/
      if ConversionLowerBound_1 <= randnum <= ConversionUpperBound_1 then do;
         Census1990IndustryCode = Census1990IndustryCode_1;
         Census1990IndustryTitle = Census1990IndustryTitle_1;
      end;
      else do;
         Census1990IndustryCode = Census1990IndustryCode_2;
         Census1990IndustryTitle = Census1990IndustryTitle_2;
      end;
   end;
   else if Census1980IndustryCode_4 = . then do; /*One U.S. Census 1980 industry code maps/redistributes to three U.S. Census 1990 industry codes.*/
      if ConversionLowerBound_1 <= randnum <= ConversionUpperBound_1 then do;
         Census1990IndustryCode = Census1990IndustryCode_1;
         Census1990IndustryTitle = Census1990IndustryTitle_1;
      end;
      else if ConversionLowerBound_2 < randnum <= ConversionUpperBound_2 then do;
         Census1990IndustryCode = Census1990IndustryCode_2;
         Census1990IndustryTitle = Census1990IndustryTitle_2;
      end;
      else do;
         Census1990IndustryCode = Census1990IndustryCode_3;
         Census1990IndustryTitle = Census1990IndustryTitle_3;
      end;
   end;
   else do; /*One U.S. Census 1980 industry code maps/redistributes to seven U.S. Census 1990 industry codes.*/
      if ConversionLowerBound_1 <= randnum <= ConversionUpperBound_1 then do;
         Census1990IndustryCode = Census1990IndustryCode_1;
         Census1990IndustryTitle = Census1990IndustryTitle_1;
      end;
      else if ConversionLowerBound_2 < randnum <= ConversionUpperBound_2 then do;
         Census1990IndustryCode = Census1990IndustryCode_2;
         Census1990IndustryTitle = Census1990IndustryTitle_2;
      end;
      else if ConversionLowerBound_3 < randnum <= ConversionUpperBound_3 then do;
         Census1990IndustryCode = Census1990IndustryCode_3;
         Census1990IndustryTitle = Census1990IndustryTitle_3;
      end;
      else if ConversionLowerBound_4 < randnum <= ConversionUpperBound_4 then do;
         Census1990IndustryCode = Census1990IndustryCode_4;
         Census1990IndustryTitle = Census1990IndustryTitle_4;
      end;
      else if ConversionLowerBound_5 < randnum <= ConversionUpperBound_5 then do;
         Census1990IndustryCode = Census1990IndustryCode_5;
         Census1990IndustryTitle = Census1990IndustryTitle_5;
      end;
      else if ConversionLowerBound_6 < randnum <= ConversionUpperBound_6 then do;
         Census1990IndustryCode = Census1990IndustryCode_6;
         Census1990IndustryTitle = Census1990IndustryTitle_6;
      end;
      else do;
         Census1990IndustryCode = Census1990IndustryCode_7;
         Census1990IndustryTitle = Census1990IndustryTitle_7;
      end;
   end;
run;

proc print data=USER.dataset_3 noobs;
   var PersonID Census1980IndustryCode_1 randnum Census1990IndustryCode Census1990IndustryTitle;
   title "1980 -> 1990 industry code crosswalk (sample data, seven-way redistribution)";
run;
