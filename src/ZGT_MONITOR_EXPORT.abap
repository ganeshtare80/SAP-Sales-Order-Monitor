*&---------------------------------------------------------------------*
*& Report  ZGT_MONITOR_EXPORT
*&

REPORT  zgt_monitor_export.

INCLUDE zso_monitor_top.
INCLUDE zso_monitor_ss.
INCLUDE zso_monitor_f01.

INITIALIZATION.
  gv_help  = 'Help'.
  gv_reset = 'Reset'.
  gv_down  = 'Download File'.

AT SELECTION-SCREEN.
  CASE sy-ucomm.
    WHEN 'HELP'.
      MESSAGE 'Enter selection criteria and execute the report.' TYPE 'I'.
    WHEN 'RESET'.
      CLEAR : so_vbeln[],
              so_date[],
              p_vbtyp,
              p_minval.
    WHEN 'DOWNL'.
      PERFORM fetch_data.
      PERFORM calculate_values.
      PERFORM download_file.
  ENDCASE.

START-OF-SELECTION.

  PERFORM fetch_data.

  IF lt_header IS NOT INITIAL AND lt_item IS NOT INITIAL.
    PERFORM calculate_values.

    PERFORM display_report.
  ELSE.
    MESSAGE 'Data not Found' TYPE 'E'.
    RETURN.
  ENDIF.
