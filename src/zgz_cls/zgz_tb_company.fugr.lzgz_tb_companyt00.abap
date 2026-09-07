*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZGZ_TB_COMPANY..................................*
DATA:  BEGIN OF STATUS_ZGZ_TB_COMPANY                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZGZ_TB_COMPANY                .
CONTROLS: TCTRL_ZGZ_TB_COMPANY
            TYPE TABLEVIEW USING SCREEN '0100'.
*.........table declarations:.................................*
TABLES: *ZGZ_TB_COMPANY                .
TABLES: ZGZ_TB_COMPANY                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
