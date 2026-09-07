*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZGZ_TB_SIRKET...................................*
DATA:  BEGIN OF STATUS_ZGZ_TB_SIRKET                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZGZ_TB_SIRKET                 .
CONTROLS: TCTRL_ZGZ_TB_SIRKET
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZGZ_TB_SIRKET                 .
TABLES: ZGZ_TB_SIRKET                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
