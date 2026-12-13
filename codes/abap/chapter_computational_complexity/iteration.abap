" File: iteration.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_iteration.

CLASS lcl_iteration DEFINITION FINAL.

  PUBLIC SECTION.
    " for 循环
    CLASS-METHODS for_loop
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " while 循环
    CLASS-METHODS while_loop
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " while 循环（两次更新）
    CLASS-METHODS while_loop_ii
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 双层 for 循环
    CLASS-METHODS nested_for_loop
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE string.
ENDCLASS.


CLASS lcl_iteration IMPLEMENTATION.

  METHOD for_loop.
    rv_res = 0.
    " 循环求和 1, 2, ..., n-1, n
    DO iv_n TIMES.
      rv_res = rv_res + sy-index.
    ENDDO.
  ENDMETHOD.

  METHOD while_loop.
    rv_res = 0.
    DATA(lv_i) = 1.  " 初始化条件变量
    " 循环求和 1, 2, ..., n-1, n
    WHILE lv_i <= iv_n.
      rv_res = rv_res + lv_i.
      lv_i = lv_i + 1.  " 更新条件变量
    ENDWHILE.
  ENDMETHOD.

  METHOD while_loop_ii.
    rv_res = 0.
    DATA(lv_i) = 1.  " 初始化条件变量
    " 循环求和 1, 4, 10, ...
    WHILE lv_i <= iv_n.
      rv_res = rv_res + lv_i.
      " 更新条件变量
      lv_i = lv_i + 1.
      lv_i = lv_i * 2.
    ENDWHILE.
  ENDMETHOD.

  METHOD nested_for_loop.
    rv_res = ``.
    " 循环 i = 1, 2, ..., n-1, n
    DO iv_n TIMES.
      DATA(lv_i) = sy-index.
      " 循环 j = 1, 2, ..., n-1, n
      DO iv_n TIMES.
        rv_res = rv_res && |({ lv_i }, { sy-index }), |.
      ENDDO.
    ENDDO.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA(lv_n) = 5.
  DATA(lv_res) = lcl_iteration=>for_loop( lv_n ).
  SKIP 1.
  WRITE / |for 循环的求和结果 res = { lv_res }|.

  lv_res = lcl_iteration=>while_loop( lv_n ).
  SKIP 1.
  WRITE / |while 循环的求和结果 res = { lv_res }|.

  lv_res = lcl_iteration=>while_loop_ii( lv_n ).
  SKIP 1.
  WRITE / |while 循环（两次更新）求和结果 res = { lv_res }|.

  WRITE / |双层 for 循环的遍历结果 { lcl_iteration=>nested_for_loop( lv_n ) }|.
