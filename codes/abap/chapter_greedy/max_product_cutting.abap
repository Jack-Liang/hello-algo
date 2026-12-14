" File: max_product_cutting.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_max_product_cutting.

" 最大切分乘积：贪心
CLASS lcl_max_product_cutting DEFINITION FINAL.

  PUBLIC SECTION.
    " 最大切分乘积：贪心
    CLASS-METHODS max_product_cutting
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.

  PRIVATE SECTION.
    " 计算 3 的幂（Python 版使用 int(math.pow(3, k)) ，这里用整数循环避免浮点误差）
    CLASS-METHODS pow3
      IMPORTING iv_k TYPE i
      RETURNING VALUE(rv_pow) TYPE i.
ENDCLASS.


CLASS lcl_max_product_cutting IMPLEMENTATION.

  METHOD pow3.
    " 计算 3 的幂
    rv_pow = 1.
    DO iv_k TIMES.
      rv_pow = rv_pow * 3.
    ENDDO.
  ENDMETHOD.

  METHOD max_product_cutting.
    DATA lv_a TYPE i.
    DATA lv_b TYPE i.
    " 最大切分乘积：贪心
    " 当 n <= 3 时，必须切分出一个 1
    IF iv_n <= 3.
      rv_res = 1 * ( iv_n - 1 ).
      RETURN.
    ENDIF.
    " 贪心地切分出 3 ，a 为 3 的个数，b 为余数
    lv_a = iv_n DIV 3.
    lv_b = iv_n MOD 3.
    IF lv_b = 1.
      " 当余数为 1 时，将一对 1 * 3 转化为 2 * 2
      rv_res = pow3( lv_a - 1 ) * 2 * 2.
      RETURN.
    ENDIF.
    IF lv_b = 2.
      " 当余数为 2 时，不做处理
      rv_res = pow3( lv_a ) * 2.
      RETURN.
    ENDIF.
    " 当余数为 0 时，不做处理
    rv_res = pow3( lv_a ).
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA(lv_n) = 58.

  " 贪心算法
  DATA(lv_res) = lcl_max_product_cutting=>max_product_cutting( lv_n ).
  WRITE / |最大切分乘积为 { lv_res }|.
