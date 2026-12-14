" File: fast_power.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_fast_power.

" 快速幂
CLASS lcl_fast_power DEFINITION FINAL.

  PUBLIC SECTION.
    " 快速幂
    CLASS-METHODS fast_pow
      IMPORTING iv_x TYPE i
                iv_n TYPE i
      RETURNING VALUE(rv_result) TYPE i.
ENDCLASS.


CLASS lcl_fast_power IMPLEMENTATION.

  METHOD fast_pow.
    " 快速幂
    IF iv_n = 0.
      rv_result = 1.
      RETURN.
    ENDIF.
    DATA(lv_half) = fast_pow( iv_x = iv_x iv_n = iv_n DIV 2 ).
    IF iv_n MOD 2 = 0.
      rv_result = lv_half * lv_half.
      RETURN.
    ENDIF.
    rv_result = lv_half * lv_half * iv_x.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lv_result TYPE i.
  lv_result = lcl_fast_power=>fast_pow( iv_x = 7 iv_n = 0 ).
  IF lv_result <> 1.
    RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `断言失败`.
  ENDIF.
  lv_result = lcl_fast_power=>fast_pow( iv_x = 3 iv_n = 5 ).
  IF lv_result <> 243.
    RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `断言失败`.
  ENDIF.
  lv_result = lcl_fast_power=>fast_pow( iv_x = 2 iv_n = 6 ).
  IF lv_result <> 64.
    RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `断言失败`.
  ENDIF.
