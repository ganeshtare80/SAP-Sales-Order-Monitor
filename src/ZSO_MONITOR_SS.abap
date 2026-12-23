*&---------------------------------------------------------------------*
*&  Include           ZSO_MONITOR_SS
*&---------------------------------------------------------------------*


SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE text-001.
 SELECTION-SCREEN COMMENT /1(70) text-002.
 SELECTION-SCREEN ULINE.
  SELECT-OPTIONS : so_vbeln FOR vbak-vbeln,
                   so_date FOR vbak-erdat.

  PARAMETERS : p_vbtyp TYPE vbak-vbtyp OBLIGATORY,
               p_minval TYPE p LENGTH 8 DECIMALS 2.

  SELECTION-SCREEN SKIP.

  SELECTION-SCREEN PUSHBUTTON /1(20) gv_help USER-COMMAND HELP.
  SELECTION-SCREEN PUSHBUTTON 23(20) gv_reset USER-COMMAND RESET.
  SELECTION-SCREEN PUSHBUTTON 45(20) gv_down USER-COMMAND DOWNL.
SELECTION-SCREEN END OF BLOCK b1.
