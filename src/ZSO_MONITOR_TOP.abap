*&---------------------------------------------------------------------*
*&  Include           ZSO_MONITOR_TOP
*&---------------------------------------------------------------------*

TABLES : vbak.

TYPES : BEGIN OF ty_header,
         vbeln TYPE vbak-vbeln,
         erdat TYPE vbak-erdat,
         ernam TYPE vbak-ernam,
         vbtyp TYPE vbak-vbtyp,
        END OF ty_header.

TYPES : BEGIN OF ty_item,
         vbeln TYPE vbap-vbeln,
         posnr TYPE vbap-posnr,
         matnr TYPE vbap-matnr,
         kwmeng TYPE vbap-kwmeng,
         netwr TYPE vbap-netwr,
        END OF ty_item.

TYPES : BEGIN OF ty_final,
         vbeln  TYPE vbak-vbeln,
         erdat  TYPE vbak-erdat,
         ernam  TYPE vbak-ernam,
         vbtyp  TYPE vbak-vbtyp,
         posnr  TYPE vbap-posnr,
         matnr  TYPE vbap-matnr,
         kwmeng TYPE vbap-kwmeng,
         netwr  TYPE vbap-netwr,
         discount  TYPE p LENGTH 8 DECIMALS 2,
         final_val TYPE p LENGTH 8 DECIMALS 2,
         value_cat TYPE char15,
        END OF ty_final.

TYPES : BEGIN OF ty_order_total,
         vbeln  TYPE vbak-vbeln,
         total_val TYPE p LENGTH 15 DECIMALS 2,
       END OF ty_order_total.

DATA : lt_order_total TYPE STANDARD TABLE OF ty_order_total,
       ls_order_total TYPE ty_order_total,
       lv_final_total TYPE p DECIMALS 2.

DATA : lt_header TYPE STANDARD TABLE OF ty_header,
       ls_header TYPE ty_header,
       lt_item TYPE STANDARD TABLE OF ty_item,
       ls_item TYPE ty_item,
       lt_final TYPE STANDARD TABLE OF ty_final,
       ls_final TYPE ty_final.

DATA : lv_minval TYPE p LENGTH 8 DECIMALS 2,
       lv_discount TYPE p LENGTH 8 DECIMALS 2.

DATA : lt_fieldcat TYPE slis_t_fieldcat_alv,
       ls_fieldcat TYPE slis_fieldcat_alv,
       lv_layout TYPE slis_layout_alv,
       lt_head TYPE slis_t_listheader,
       ls_head TYPE slis_listheader,
       gv_vbeln TYPE vbak-vbeln,
       lv_date  TYPE char10.
