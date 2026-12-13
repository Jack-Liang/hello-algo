" File: complexity_exercises.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_complexity_exercises.

CLASS lcl_complexity_exercises DEFINITION FINAL.

  PUBLIC SECTION.
    " 迭代求和
    CLASS-METHODS sum_iter
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 递归求和
    CLASS-METHODS sum_recur
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 线性阶循环
    CLASS-METHODS linear_loop
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 平方阶循环
    CLASS-METHODS quadratic_loop
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 对数阶循环
    CLASS-METHODS logarithmic_loop
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.
ENDCLASS.


CLASS lcl_complexity_exercises IMPLEMENTATION.

  METHOD sum_iter.
    rv_res = 0.
    DO iv_n TIMES.
      rv_res = rv_res + sy-index.
    ENDDO.
  ENDMETHOD.

  METHOD sum_recur.
    IF iv_n = 1.
      rv_res = 1.
      RETURN.
    ENDIF.
    rv_res = iv_n + sum_recur( iv_n - 1 ).
  ENDMETHOD.

  METHOD linear_loop.
    DATA lv_i TYPE i.
    rv_res = 0.
    " i = 0, 1, ..., n-1
    WHILE lv_i < iv_n.
      rv_res = rv_res + lv_i.
      lv_i = lv_i + 1.
    ENDWHILE.
  ENDMETHOD.

  METHOD quadratic_loop.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    rv_res = 0.
    " 外层 i = 0, 1, ..., n-1；内层 j = i, i+1, ..., n-1
    WHILE lv_i < iv_n.
      lv_j = lv_i.
      WHILE lv_j < iv_n.
        rv_res = rv_res + lv_j.
        lv_j = lv_j + 1.
      ENDWHILE.
      lv_i = lv_i + 1.
    ENDWHILE.
  ENDMETHOD.

  METHOD logarithmic_loop.
    DATA(lv_n) = iv_n.
    WHILE lv_n > 1.
      lv_n = lv_n DIV 2.
    ENDWHILE.
    rv_res = lv_n.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  ASSERT lcl_complexity_exercises=>sum_iter( 1 ) = 1 AND lcl_complexity_exercises=>sum_recur( 1 ) = 1.
  ASSERT lcl_complexity_exercises=>sum_iter( 4 ) = 10 AND lcl_complexity_exercises=>sum_recur( 4 ) = 10.
  ASSERT lcl_complexity_exercises=>linear_loop( 4 ) = 6.
  ASSERT lcl_complexity_exercises=>quadratic_loop( 4 ) = 20.
  ASSERT lcl_complexity_exercises=>logarithmic_loop( 4 ) = 1 AND
         lcl_complexity_exercises=>logarithmic_loop( 5 ) = 1.
