# Phase IV Screenshot Evidence

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Project:** Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System

This folder is reserved for screenshots captured from the local Oracle SQL*Plus session. Evidence should retain the visible SQL command and result; include `SHOW USER;` and `SHOW CON_NAME;` in the evidence session where possible.

## Evidence currently recovered from the conversation

The following eight screenshots were packaged for transfer into this folder:

1. `Task_3_01_Table_Creation_Execution.webp` — table-creation script execution.
2. `Task_3_02_Table_Count_11.webp` — 11 tables verified in `MS_DATA`.
3. `Task_3_05_Primary_Key_Test.webp` — duplicate primary key rejected.
4. `Task_4_01_Foreign_Key_Delete_Rules.webp` — all 11 FK delete rules.
5. `Task_4_02_No_Action_Delete_Test.webp` — NO ACTION deletion rejected.
6. `Task_5_01_Indexes_Before_Migration.webp` — initial 15 constraint indexes in `MS_DATA`.
7. `Task_5_02_Indexes_After_Creation.webp` — 25 valid indexes in `MS_IDX`.
8. `Task_5_03_Execution_Plan_After_Indexing.webp` — after-index plan using `IDX_CLAIM_ENROLL_DATE`.

## Evidence still to add

The conversation showed further Task 3 test screenshots (UNIQUE, NOT NULL, CHECK, FOREIGN KEY rejection, DEFAULT, and constraint-status details), but their original image files could not be recovered into the transfer package. Add those screenshots when available.

Task 4 CASCADE and SET NULL tests were reported completed, but screenshots of those outputs were not provided. Capture and add those two screenshots.

Task 5 also requires the before-index execution plan. The after-index plan is available; add the baseline plan screenshot if retained.

## Naming

Use descriptive filenames such as `Task_3_06_Unique_Constraint_Test.webp` and `Task_4_03_Cascade_Test.webp`. Do not include database passwords or other secrets in screenshots.
