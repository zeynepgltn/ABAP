*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZGZ_PP_VC_CFG...................................*
DATA:  BEGIN OF STATUS_ZGZ_PP_VC_CFG                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZGZ_PP_VC_CFG                 .
CONTROLS: TCTRL_ZGZ_PP_VC_CFG
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZGZ_PP_VC_CFG                 .
TABLES: ZGZ_PP_VC_CFG                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
