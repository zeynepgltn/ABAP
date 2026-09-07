*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZGZ_T_MAIL_USER.................................*
DATA:  BEGIN OF STATUS_ZGZ_T_MAIL_USER               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZGZ_T_MAIL_USER               .
CONTROLS: TCTRL_ZGZ_T_MAIL_USER
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZGZ_T_MAIL_USER               .
TABLES: ZGZ_T_MAIL_USER                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
