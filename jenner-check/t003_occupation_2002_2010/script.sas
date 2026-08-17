/*************************************************************************************************************************/
/*  Jenner compatibility bundle -- derived from                                                                          */
/*  Epidemiology-Crosswalks-SDC-SAS-082821.sas, block:                                                                   */
/*  "Convert U.S. Census Bureau 2002 occupation codes to U.S. Census Bureau 2010 occupation codes."                     */
/*                                                                                                                       */
/*  Unlike the industry blocks, this one crosswalks OCCUPATION codes (eTable 20), with a source code                    */
/*  redistributing across as many as six 2010 occupation codes. The original block reads the user's                     */
/*  dataset and eTable 20 via PROC IMPORT against DBMS=EXCEL and a hardcoded C:\Desktop\Data\ path.                     */
/*  Those two PROC IMPORT steps are replaced below with inline DATALINES reproducing the same column                    */
/*  shapes; every other statement -- the streaminit/rand("Uniform") draw (seed 694483, unchanged),                      */
/*  both PROC SORTs, the MERGE BY, and the full six-way nested redistribution ladder -- is copied                       */
/*  unmodified from the author's block.                                                                                 */
/*************************************************************************************************************************/

options formdlim="*";

/* Stand-in for: proc import out=USER.dataset_1 datafile="C:\Desktop\Data\dataset_1.xlsx" dbms=EXCEL ... */
/* code 20 = a single-target redistribution; code 40 = the six-way ladder from eTable 20. */
data USER.dataset_1;
   input PersonID Census2002OccupationCode;
   datalines;
1 20
2 40
3 20
4 40
5 40
6 40
7 40
8 40
9 40
10 40
;
run;

/*2. Generate a random number between zero and one from a uniform distribution for each observation (e.g., person) in the users dataset and assign this random number to a new variable.*/

data USER.dataset_2;
   set USER.dataset_1;
   call streaminit(694483); /*694483 is a seed number. Users should replace the seed number each time they generate random numbers.*/
   randnum = rand("Uniform");
run;

/*3. Read into SAS eTable 20. Horizontal Crosswalk to convert U.S. Census Bureau 2002 to 2010 Occupation Codes (i.e., tab "eTable 20-Occ-2002-2010-Horiz" in the Excel workbook that contains the crosswalks).*/

/* Stand-in for: proc import out=USER.Crosswalk_Occ_2002_2010_1 datafile="...Epidemiology-Crosswalks-SDC-Excel-072621.xlsx" dbms=EXCEL sheet="eTable 20-Occ-2002-2010-Horiz" ... */
data USER.Crosswalk_Occ_2002_2010_1;
   length Census2010OccupationTitle_1-Census2010OccupationTitle_6 $40;
   infile datalines dlm="|";
   input Census2002OccupationCode_1
         Census2010OccupationCode_1 Census2010OccupationTitle_1 $
         Census2002OccupationCode_2
         Census2010OccupationCode_2 Census2010OccupationTitle_2 $
         Census2002OccupationCode_3
         Census2010OccupationCode_3 Census2010OccupationTitle_3 $
         Census2002OccupationCode_4
         Census2010OccupationCode_4 Census2010OccupationTitle_4 $
         Census2002OccupationCode_5
         Census2010OccupationCode_5 Census2010OccupationTitle_5 $
         Census2002OccupationCode_6
         Census2010OccupationCode_6 Census2010OccupationTitle_6 $
         ConversionLowerBound_1 ConversionUpperBound_1
         ConversionLowerBound_2 ConversionUpperBound_2
         ConversionLowerBound_3 ConversionUpperBound_3
         ConversionLowerBound_4 ConversionUpperBound_4
         ConversionLowerBound_5 ConversionUpperBound_5;
   datalines;
20|200|Chief executives|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.|.
40|10|Chief executives|40|20|General and operations managers|40|40|Advertising and promotions managers|40|50|Marketing managers|40|60|Sales managers|40|100|Public relations managers|0.00|0.16|0.17|0.33|0.34|0.49|0.50|0.66|0.67|0.83
;
run;

/*4. Sort the users dataset by the U.S. Census Bureau 2002 occupation codes.*/

proc sort data=USER.dataset_2;
   by Census2002OccupationCode;
run;

/*5. Sort eTable 20 by the U.S. Census Bureau 2002 occupation codes.*/

proc sort data=USER.Crosswalk_Occ_2002_2010_1;
   by Census2002OccupationCode_1;
run;

/*6. Merge eTable 20 to the users dataset by the U.S. Census Bureau 2002 occupation codes.*/

data USER.dataset_3;
   merge USER.dataset_2 (rename = (Census2002OccupationCode = Census2002OccupationCode_1)) USER.Crosswalk_Occ_2002_2010_1;
   by Census2002OccupationCode_1;

/*7. Compare the random number for a particular person (i.e., step 2) to the ConversionLowerBound and ConversionUpperBound variables in eTable 20 and assign the U.S. Census Bureau 2010 occupation code that corresponds to the ConversionLowerBound and ConversionUpperBound variables that contain the random number. In other words, eTable 20 shows one U.S. Census Bureau 2002 occupation code redistributes to between one and six U.S. Census Bureau 2010 occupation codes.*/

   if Census2002OccupationCode_2 = . then do; /*One U.S. Census 2002 occupation code maps/redistributes to one U.S. Census 2010 occupation code.*/
      Census2010OccupationCode = Census2010OccupationCode_1;
      Census2010OccupationTitle = Census2010OccupationTitle_1;
   end;
   else if Census2002OccupationCode_3 = . then do; /*One U.S. Census 2002 occupation code maps/redistributes to two U.S. Census 2010 occupation codes.*/
      if ConversionLowerBound_1 <= randnum <= ConversionUpperBound_1 then do;
         Census2010OccupationCode = Census2010OccupationCode_1;
         Census2010OccupationTitle = Census2010OccupationTitle_1;
      end;
      else do;
         Census2010OccupationCode = Census2010OccupationCode_2;
         Census2010OccupationTitle = Census2010OccupationTitle_2;
      end;
   end;
   else if Census2002OccupationCode_4 = . then do; /*One U.S. Census 2002 occupation code maps/redistributes to three U.S. Census 2010 occupation codes.*/
      if ConversionLowerBound_1 <= randnum <= ConversionUpperBound_1 then do;
         Census2010OccupationCode = Census2010OccupationCode_1;
         Census2010OccupationTitle = Census2010OccupationTitle_1;
      end;
      else if ConversionLowerBound_2 <= randnum <= ConversionUpperBound_2 then do;
         Census2010OccupationCode = Census2010OccupationCode_2;
         Census2010OccupationTitle = Census2010OccupationTitle_2;
      end;
      else do;
         Census2010OccupationCode = Census2010OccupationCode_3;
         Census2010OccupationTitle = Census2010OccupationTitle_3;
      end;
   end;
   else if Census2002OccupationCode_5 = . then do; /*One U.S. Census 2002 occupation code maps/redistributes to four U.S. Census 2010 occupation codes.*/
      if ConversionLowerBound_1 <= randnum <= ConversionUpperBound_1 then do;
         Census2010OccupationCode = Census2010OccupationCode_1;
         Census2010OccupationTitle = Census2010OccupationTitle_1;
      end;
      else if ConversionLowerBound_2 <= randnum <= ConversionUpperBound_2 then do;
         Census2010OccupationCode = Census2010OccupationCode_2;
         Census2010OccupationTitle = Census2010OccupationTitle_2;
      end;
      else if ConversionLowerBound_3 <= randnum <= ConversionUpperBound_3 then do;
         Census2010OccupationCode = Census2010OccupationCode_3;
         Census2010OccupationTitle = Census2010OccupationTitle_3;
      end;
      else do;
         Census2010OccupationCode = Census2010OccupationCode_4;
         Census2010OccupationTitle = Census2010OccupationTitle_4;
      end;
   end;
   else if Census2002OccupationCode_6 = . then do; /*One U.S. Census 2002 occupation code maps/redistributes to five U.S. Census 2010 occupation codes.*/
      if ConversionLowerBound_1 <= randnum <= ConversionUpperBound_1 then do;
         Census2010OccupationCode = Census2010OccupationCode_1;
         Census2010OccupationTitle = Census2010OccupationTitle_1;
      end;
      else if ConversionLowerBound_2 <= randnum <= ConversionUpperBound_2 then do;
         Census2010OccupationCode = Census2010OccupationCode_2;
         Census2010OccupationTitle = Census2010OccupationTitle_2;
      end;
      else if ConversionLowerBound_3 <= randnum <= ConversionUpperBound_3 then do;
         Census2010OccupationCode = Census2010OccupationCode_3;
         Census2010OccupationTitle = Census2010OccupationTitle_3;
      end;
      else if ConversionLowerBound_4 <= randnum <= ConversionUpperBound_4 then do;
         Census2010OccupationCode = Census2010OccupationCode_4;
         Census2010OccupationTitle = Census2010OccupationTitle_4;
      end;
      else do;
         Census2010OccupationCode = Census2010OccupationCode_5;
         Census2010OccupationTitle = Census2010OccupationTitle_5;
      end;
   end;
   else do; /*One U.S. Census 2002 occupation code maps/redistributes to six U.S. Census 2010 occupation codes.*/
      if ConversionLowerBound_1 <= randnum <= ConversionUpperBound_1 then do;
         Census2010OccupationCode = Census2010OccupationCode_1;
         Census2010OccupationTitle = Census2010OccupationTitle_1;
      end;
      else if ConversionLowerBound_2 <= randnum <= ConversionUpperBound_2 then do;
         Census2010OccupationCode = Census2010OccupationCode_2;
         Census2010OccupationTitle = Census2010OccupationTitle_2;
      end;
      else if ConversionLowerBound_3 <= randnum <= ConversionUpperBound_3 then do;
         Census2010OccupationCode = Census2010OccupationCode_3;
         Census2010OccupationTitle = Census2010OccupationTitle_3;
      end;
      else if ConversionLowerBound_4 <= randnum <= ConversionUpperBound_4 then do;
         Census2010OccupationCode = Census2010OccupationCode_4;
         Census2010OccupationTitle = Census2010OccupationTitle_4;
      end;
      else if ConversionLowerBound_5 <= randnum <= ConversionUpperBound_5 then do;
         Census2010OccupationCode = Census2010OccupationCode_5;
         Census2010OccupationTitle = Census2010OccupationTitle_5;
      end;
      else do;
         Census2010OccupationCode = Census2010OccupationCode_6;
         Census2010OccupationTitle = Census2010OccupationTitle_6;
      end;
   end;
run;

proc print data=USER.dataset_3 noobs;
   var PersonID Census2002OccupationCode_1 randnum Census2010OccupationCode Census2010OccupationTitle;
   title "2002 -> 2010 occupation code crosswalk (sample data, six-way redistribution)";
run;
