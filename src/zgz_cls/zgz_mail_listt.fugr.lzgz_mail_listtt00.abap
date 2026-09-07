*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZGZ_MAIL_LIST...................................*
DATA:  BEGIN OF STATUS_ZGZ_MAIL_LIST                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZGZ_MAIL_LIST                 .
CONTROLS: TCTRL_ZGZ_MAIL_LIST
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZGZ_MAIL_LIST                 .
TABLES: ZGZ_MAIL_LIST                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
