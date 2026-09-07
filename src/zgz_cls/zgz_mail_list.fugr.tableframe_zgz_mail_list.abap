*---------------------------------------------------------------------*
*    program for:   TABLEFRAME_ZGZ_MAIL_LIST
*---------------------------------------------------------------------*
FUNCTION TABLEFRAME_ZGZ_MAIL_LIST      .

  PERFORM TABLEFRAME TABLES X_HEADER X_NAMTAB DBA_SELLIST DPL_SELLIST
                            EXCL_CUA_FUNCT
                     USING  CORR_NUMBER VIEW_ACTION VIEW_NAME.

ENDFUNCTION.
