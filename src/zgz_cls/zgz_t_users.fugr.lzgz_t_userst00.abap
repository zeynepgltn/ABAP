*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZGZ_T_USERS.....................................*
DATA:  BEGIN OF STATUS_ZGZ_T_USERS                   .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZGZ_T_USERS                   .
CONTROLS: TCTRL_ZGZ_T_USERS
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZGZ_T_USERS                   .
TABLES: ZGZ_T_USERS                    .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
