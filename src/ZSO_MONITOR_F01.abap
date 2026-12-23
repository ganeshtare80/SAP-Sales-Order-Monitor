*&---------------------------------------------------------------------*
*&  Include           ZSO_MONITOR_F01
*&---------------------------------------------------------------------*

FORM fetch_data.

  CLEAR : lt_header,
          lt_item,
          lt_final.

  SELECT vbeln erdat ernam vbtyp FROM vbak INTO TABLE lt_header WHERE vbeln IN so_vbeln AND
                                                                      erdat IN so_date AND
                                                                      vbtyp = p_vbtyp.

  IF lt_header IS NOT INITIAL.
    SELECT vbeln posnr matnr kwmeng netwr FROM vbap INTO TABLE lt_item
                                          FOR ALL ENTRIES IN lt_header
                                          WHERE vbeln = lt_header-vbeln.

      IF lt_item IS INITIAL.
        MESSAGE 'No items found for selected sales orders' TYPE 'S' DISPLAY LIKE 'E'.
        RETURN.
      ENDIF.
  ELSE.
    MESSAGE 'No sales orders found for the selection' TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

ENDFORM.                    "fetch_data
*&---------------------------------------------------------------------*
*&      Form  CALCULATE_VALUES
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM calculate_values .

  CLEAR : lt_final, lt_order_total.

  LOOP AT lt_header INTO ls_header.
    LOOP AT lt_item INTO ls_item WHERE vbeln = ls_header-vbeln.

      ls_final-vbeln = ls_header-vbeln.
      ls_final-erdat = ls_header-erdat.
      ls_final-ernam = ls_header-ernam.
      ls_final-vbtyp = ls_header-vbtyp.

      ls_final-posnr = ls_item-posnr.
      ls_final-matnr = ls_item-matnr.
      ls_final-kwmeng = ls_item-kwmeng.
      ls_final-netwr = ls_item-netwr.

      ls_final-discount = ls_final-netwr * 10 / 100.

      ls_final-final_val = ls_final-netwr - ls_final-discount.

      IF ls_final-final_val > 50000.
        ls_final-value_cat = 'High value'.
      ELSEIF ls_final-final_val > 20000.
        ls_final-value_cat = 'Medium Value'.
      ELSE.
        ls_final-value_cat = 'Normal Value'.
      ENDIF.

      APPEND ls_final TO lt_final.
      CLEAR : ls_final.
    ENDLOOP.
  ENDLOOP.

  LOOP AT lt_final INTO ls_final.
    READ TABLE lt_order_total INTO ls_order_total WITH KEY vbeln = ls_final-vbeln.

    IF sy-subrc = 0.

      ls_order_total-total_val = ls_order_total-total_val + ls_final-final_val.

      MODIFY lt_order_total FROM ls_order_total INDEX sy-tabix.

    ELSE.
      CLEAR : ls_order_total.
      ls_order_total-vbeln = ls_final-vbeln.
      ls_order_total-total_val = ls_final-final_val.

      APPEND ls_order_total TO lt_order_total.
    ENDIF.
  ENDLOOP.

  IF p_minval > 0.
    LOOP AT lt_final INTO ls_final.

      DATA : lv_final_index TYPE i.
      lv_final_index = sy-tabix.

      READ TABLE lt_order_total INTO ls_order_total WITH KEY vbeln = ls_final-vbeln.

      IF sy-subrc = 0 AND ls_order_total-total_val < p_minval.
        DELETE lT_final INDEX lv_final_index.
      ENDIF.

    ENDLOOP.
  ENDIF.

ENDFORM.                    " CALCULATE_VALUES
*&---------------------------------------------------------------------*
*&      Form  DISPLAY_REPORT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM display_report .

  CLEAR : ls_fieldcat.
  ls_fieldcat-fieldname = 'VBELN'.
  ls_fieldcat-seltext_l = 'Sales Document No'.
  ls_fieldcat-seltext_m = 'Sales Doc No'.
  ls_fieldcat-seltext_s = 'Sales Doc No'.
  ls_fieldcat-hotspot  = abap_true.
  APPEND ls_fieldcat TO lt_fieldcat.

  CLEAR : ls_fieldcat.
  ls_fieldcat-fieldname = 'ERDAT'.
  ls_fieldcat-seltext_l = 'Created On'.
  ls_fieldcat-seltext_m = 'Created On'.
  ls_fieldcat-seltext_s = 'Created On'.
  APPEND ls_fieldcat TO lt_fieldcat.

  CLEAR : ls_fieldcat.
  ls_fieldcat-fieldname = 'ERNAM'.
  ls_fieldcat-seltext_l = 'Created By'.
  ls_fieldcat-seltext_m = 'Creat By'.
  ls_fieldcat-seltext_s = 'Creat By'.
  APPEND ls_fieldcat TO lt_fieldcat.

  CLEAR : ls_fieldcat.
  ls_fieldcat-fieldname = 'VBTYP'.
  ls_fieldcat-seltext_l = 'Sales Document Category'.
  ls_fieldcat-seltext_m = 'Sales Doc Cat'.
  ls_fieldcat-seltext_s = 'Doc Cat'.
  APPEND ls_fieldcat TO lt_fieldcat.

  CLEAR : ls_fieldcat.
  ls_fieldcat-fieldname = 'POSNR'.
  ls_fieldcat-seltext_l = 'Item'.
  ls_fieldcat-seltext_m = 'Item'.
  ls_fieldcat-seltext_s = 'Item'.
  APPEND ls_fieldcat TO lt_fieldcat.

  CLEAR : ls_fieldcat.
  ls_fieldcat-fieldname = 'MATNR'.
  ls_fieldcat-seltext_l = 'Material'.
  ls_fieldcat-seltext_m = 'Material'.
  ls_fieldcat-seltext_s = 'Material'.
  APPEND ls_fieldcat TO lt_fieldcat.

  CLEAR : ls_fieldcat.
  ls_fieldcat-fieldname = 'KWMENG'.
  ls_fieldcat-seltext_l = 'Order Quantity'.
  ls_fieldcat-seltext_m = 'Order qty.'.
  ls_fieldcat-seltext_s = 'Order Qty'.
  APPEND ls_fieldcat TO lt_fieldcat.

  CLEAR : ls_fieldcat.
  ls_fieldcat-fieldname = 'NETWR'.
  ls_fieldcat-seltext_l = 'Net Value'.
  ls_fieldcat-seltext_m = 'Net Value'.
  ls_fieldcat-seltext_s = 'Net Value'.
  APPEND ls_fieldcat TO lt_fieldcat.

  CLEAR : ls_fieldcat.
  ls_fieldcat-fieldname = 'DISCOUNT'.
  ls_fieldcat-seltext_l = 'Discount Amount'.
  ls_fieldcat-seltext_m = 'Disc Amount'.
  ls_fieldcat-seltext_s = 'Disc Amt'.
  APPEND ls_fieldcat TO lt_fieldcat.

  CLEAR : ls_fieldcat.
  ls_fieldcat-fieldname = 'FINAL_VAL'.
  ls_fieldcat-seltext_l = 'Final Item Value'.
  ls_fieldcat-seltext_m = 'Final Value'.
  ls_fieldcat-seltext_s = 'Final Value'.
  APPEND ls_fieldcat TO lt_fieldcat.

  CLEAR : ls_fieldcat.
  ls_fieldcat-fieldname = 'VALUE_CAT'.
  ls_fieldcat-seltext_l = 'Value Category'.
  ls_fieldcat-seltext_m = 'Value Cat'.
  ls_fieldcat-seltext_s = 'Val Cat'.
  APPEND ls_fieldcat TO lt_fieldcat.

  lv_layout-zebra = abap_true.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program      = sy-cprog    " Name of the calling program
      i_callback_user_command = 'USER_COMMAND'    " EXIT routine for command handling
      i_callback_top_of_page  = 'TOP_OF_PAGE'    " EXIT routine for handling TOP-OF-PAGE
      is_layout               = lv_layout   " List layout specifications
      it_fieldcat             = lt_fieldcat   " Field catalog with field descriptions
    TABLES
      t_outtab                = lt_final    " Table with data to be displayed
    EXCEPTIONS
      program_error           = 1
      OTHERS                  = 2.

  IF sy-subrc <> 0.
*    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
*               WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    " DISPLAY_REPORT

*&---------------------------------------------------------------------*
*&      Form  top_of_page
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM top_of_page.

  WRITE sy-datum TO lv_date.

  REFRESH : lt_head.
  CLEAR : ls_head.
  ls_head-typ = 'H'.
  ls_head-info = 'Sales Order Monitor Report'.
  APPEND ls_head TO lt_head.

  CLEAR : ls_head.
  ls_head-typ = 'S'.
  ls_head-key = 'Report Date :'.
  ls_head-info = lv_date.
  APPEND ls_head TO lt_head.

  CLEAR : ls_head.
  ls_head-typ = 'S'.
  ls_head-key = 'Document Cat : '.
  ls_head-info = p_vbtyp.
  APPEND ls_head TO lt_head.

  CALL FUNCTION 'REUSE_ALV_COMMENTARY_WRITE'
    EXPORTING
      it_list_commentary = lt_head.    " Comment block
ENDFORM.                    "top_of_page

*&---------------------------------------------------------------------*
*&      Form  USER_COMMAND
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM user_command USING r_ucomm LIKE sy-ucomm
                        rs_selfield TYPE slis_selfield.

  DATA : lt_table TYPE STANDARD TABLE OF ty_final,
         ls_table TYPE ty_final.


  IF r_ucomm = '&IC1'.
    READ TABLE lt_final INTO ls_final INDEX rs_selfield-tabindex.
    IF sy-subrc = 0.
      gv_vbeln = ls_final-vbeln.

      LOOP AT lt_order_total INTO ls_order_total WHERE vbeln = gv_vbeln.
        lv_final_total = ls_order_total-total_val.
      ENDLOOP.

      LOOP AT lt_final INTO ls_table WHERE vbeln = gv_vbeln.
        APPEND ls_table TO lt_table.
      ENDLOOP.

      IF lt_table IS NOT INITIAL.

        REFRESH : lt_fieldcat.
        CLEAR : ls_fieldcat.
        ls_fieldcat-fieldname = 'VBELN'.
        ls_fieldcat-seltext_l = 'Sales Doc No'.
        ls_fieldcat-seltext_m = 'Sales Doc No'.
        ls_fieldcat-seltext_s = 'Sales Doc No'.
        APPEND ls_fieldcat TO lt_fieldcat.

        CLEAR : ls_fieldcat.
        ls_fieldcat-fieldname = 'POSNR'.
        ls_fieldcat-seltext_l = 'Item'.
        ls_fieldcat-seltext_m = 'Item'.
        ls_fieldcat-seltext_s = 'Item'.
        APPEND ls_fieldcat TO lt_fieldcat.

        CLEAR : ls_fieldcat.
        ls_fieldcat-fieldname = 'MATNR'.
        ls_fieldcat-seltext_l = 'Material'.
        ls_fieldcat-seltext_m = 'Material'.
        ls_fieldcat-seltext_s = 'Material'.
        APPEND ls_fieldcat TO lt_fieldcat.

        CLEAR : ls_fieldcat.
        ls_fieldcat-fieldname = 'NETWR'.
        ls_fieldcat-seltext_l = 'Net Value'.
        ls_fieldcat-seltext_m = 'Net Value'.
        ls_fieldcat-seltext_s = 'Net Value'.
        APPEND ls_fieldcat TO lt_fieldcat.

        CLEAR : ls_fieldcat.
        ls_fieldcat-fieldname = 'FINAL_VAL'.
        ls_fieldcat-seltext_l = 'Final Value'.
        ls_fieldcat-seltext_m = 'Final Value'.
        ls_fieldcat-seltext_s = 'Final Value'.
        APPEND ls_fieldcat TO lt_fieldcat.

        lv_layout-zebra = abap_true.

        CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
          EXPORTING
            i_callback_program      = sy-cprog    " Name of the calling program
            i_callback_top_of_page  = 'TOP_OF_PAGE2'    " EXIT routine for handling TOP-OF-PAGE
            is_layout               = lv_layout   " List layout specifications
            it_fieldcat             = lt_fieldcat   " Field catalog with field descriptions
          TABLES
            t_outtab                = lt_table    " Table with data to be displayed
          EXCEPTIONS
            program_error           = 1
            OTHERS                  = 2.

        IF sy-subrc <> 0.
*          MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
*                     WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
        ENDIF.
      ELSE.
        MESSAGE 'No item details Found' TYPE 'I'.
      ENDIF.
    ENDIF.

  ENDIF.

ENDFORM.                    "USER_COMMAND

FORM top_of_page2.

  REFRESH : lt_head.
  CLEAR : ls_head.
  ls_head-typ = 'H'.
  ls_head-info = 'Sales Order Item Details'.
  APPEND ls_head TO lt_head.

  CLEAR : ls_head.
  ls_head-typ = 'S'.
  ls_head-key = 'Sales No :'.
  ls_head-info = gv_vbeln.
  APPEND ls_head TO lt_head.

  CLEAR : ls_head.
  ls_head-typ = 'S'.
  ls_head-key = 'Totals of Final Values:    '.
  ls_head-info = lv_final_total.
  APPEND ls_head TO lt_head.

  CLEAR : ls_head.
  ls_head-typ = 'S'.
  ls_head-key = 'Min-Value :'.
  ls_head-info = p_minval.
  APPEND ls_head TO lt_head.

  CLEAR : ls_head.

  CALL FUNCTION 'REUSE_ALV_COMMENTARY_WRITE'
    EXPORTING
      it_list_commentary = lt_head.    " Comment block
ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  DOWNLOAD_FILE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
form DOWNLOAD_FILE .

  TYPES : BEGIN OF ty_heading,
            name TYPE char30,
          END OF ty_heading.

  DATA : lt_heading TYPE STANDARD TABLE OF ty_heading,
         ls_heading TYPE ty_heading.

  DATA : lv_filename TYPE string,
         lv_path     TYPE string,
         lv_fullpath TYPE string,
         lv_user_action TYPE i.

  IF lt_final IS INITIAL.
    MESSAGE 'No Data Available to Download' TYPE 'I'.
  ENDIF.

  CLEAR : ls_heading.
  ls_heading-name = 'Sales Document No'.
  APPEND ls_heading TO lt_heading.

  CLEAR : ls_heading.
  ls_heading-name = 'Created On'.
  APPEND ls_heading TO lt_heading.

  CLEAR : ls_heading.
  ls_heading-name = 'Created By'.
  APPEND ls_heading TO lt_heading.

  CLEAR : ls_heading.
  ls_heading-name = 'Sales Document Category'.
  APPEND ls_heading TO lt_heading.

  CLEAR : ls_heading.
  ls_heading-name = 'Item'.
  APPEND ls_heading TO lt_heading.

  CLEAR : ls_heading.
  ls_heading-name = 'Material'.
  APPEND ls_heading TO lt_heading.

  CLEAR : ls_heading.
  ls_heading-name = 'Order Quantity'.
  APPEND ls_heading TO lt_heading.

  CLEAR : ls_heading.
  ls_heading-name = 'Net Value'.
  APPEND ls_heading TO lt_heading.

  CLEAR : ls_heading.
  ls_heading-name = 'Discount Amount'.
  APPEND ls_heading TO lt_heading.

  CLEAR : ls_heading.
  ls_heading-name = 'Final Item Value'.
  APPEND ls_heading TO lt_heading.

  CLEAR : ls_heading.
  ls_heading-name = 'Value Category'.
  APPEND ls_heading TO lt_heading.

  CALL METHOD cl_gui_frontend_services=>file_save_dialog
    EXPORTING
      window_title         = 'Download Sales Order Report'    " Window Title
      default_extension    = 'XLS'    " Default Extension
      default_file_name    = 'Sales Order Monitor Data.xls'   " Default File Name
*      with_encoding        =
*      file_filter          =     " File Type Filter Table
*      initial_directory    =     " Initial Directory
*      prompt_on_overwrite  = 'X'
    CHANGING
      filename             = lv_filename    " File Name to Save
      path                 = lv_path    " Path to File
      fullpath             = lv_fullpath    " Path + File Name
*      user_action          =     " User Action (C Class Const ACTION_OK, ACTION_OVERWRITE etc)
*      file_encoding        =
    EXCEPTIONS
      cntl_error           = 1
      error_no_gui         = 2
      not_supported_by_gui = 3
      others               = 4.

  IF sy-subrc <> 0.
    MESSAGE 'Unable to Open Save Dialog' TYPE 'E'.
  ENDIF.

  IF lv_user_action = cl_gui_frontend_services=>action_cancel OR lv_fullpath IS INITIAL.
    MESSAGE 'Download Cancelled' TYPE 'S'.
    RETURN.
  ENDIF.

  CALL FUNCTION 'GUI_DOWNLOAD'
    EXPORTING
      bin_filesize              = ''    " File length for binary files
      filename                  = lv_fullpath    " Name of file
      filetype                  = 'DAT'    " File Type (ASC or BIN)
    TABLES
      data_tab                  = lt_final    " Transfer table
      fieldnames                = lt_heading    " Field Names for the 'DBF' File Type
    EXCEPTIONS
      file_write_error          = 1
      no_batch                  = 2
      gui_refuse_filetransfer   = 3
      invalid_type              = 4
      no_authority              = 5
      unknown_error             = 6
      header_not_allowed        = 7
      separator_not_allowed     = 8
      filesize_not_allowed      = 9
      header_too_long           = 10
      dp_error_create           = 11
      dp_error_send             = 12
      dp_error_write            = 13
      unknown_dp_error          = 14
      access_denied             = 15
      dp_out_of_memory          = 16
      disk_full                 = 17
      dp_timeout                = 18
      file_not_found            = 19
      dataprovider_exception    = 20
      control_flush_error       = 21
      others                    = 22.

  IF sy-subrc <> 0.
   MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.
    MESSAGE 'Report Downloaded Successfully' TYPE 'S'.
  ENDIF.

endform.                    " DOWNLOAD_FILE
