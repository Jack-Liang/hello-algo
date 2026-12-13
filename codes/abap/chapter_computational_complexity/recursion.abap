" File: recursion.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_recursion.

CLASS lcl_recursion DEFINITION FINAL.

  PUBLIC SECTION.
    " 递归
    CLASS-METHODS recur
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 使用迭代模拟递归
    CLASS-METHODS for_loop_recur
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 尾递归
    CLASS-METHODS tail_recur
      IMPORTING iv_n TYPE i
                iv_res TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 斐波那契数列：递归
    CLASS-METHODS fib
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.
ENDCLASS.


CLASS lcl_recursion IMPLEMENTATION.

  METHOD recur.
    " 终止条件
    IF iv_n = 1.
      rv_res = 1.
      RETURN.
    ENDIF.
    " 递：递归调用
    rv_res = recur( iv_n - 1 ).
    " 归：返回结果
    rv_res = iv_n + rv_res.
  ENDMETHOD.

  METHOD for_loop_recur.
    " 使用一个显式的栈来模拟系统调用栈
    DATA lt_stack TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    DATA lv_i TYPE i.
    rv_res = 0.
    lv_i = iv_n.
    " 递：递归调用
    WHILE lv_i > 0.
      " 通过“入栈操作”模拟“递”
      APPEND lv_i TO lt_stack.
      lv_i = lv_i - 1.
    ENDWHILE.
    " 归：返回结果
    WHILE lt_stack IS NOT INITIAL.
      " 通过“出栈操作”模拟“归”
      rv_res = rv_res + lt_stack[ lines( lt_stack ) ].
      DELETE lt_stack INDEX lines( lt_stack ).
    ENDWHILE.
    " res = 1+2+3+...+n
  ENDMETHOD.

  METHOD tail_recur.
    " 终止条件
    IF iv_n = 0.
      rv_res = iv_res.
      RETURN.
    ENDIF.
    " 尾递归调用
    rv_res = tail_recur( iv_n = iv_n - 1 iv_res = iv_res + iv_n ).
  ENDMETHOD.

  METHOD fib.
    " 终止条件 f(1) = 0, f(2) = 1
    IF iv_n = 1 OR iv_n = 2.
      rv_res = iv_n - 1.
      RETURN.
    ENDIF.
    " 递归调用 f(n) = f(n-1) + f(n-2)
    rv_res = fib( iv_n - 1 ) + fib( iv_n - 2 ).
    " 返回结果 f(n)
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA(lv_n) = 5.
  DATA(lv_res) = lcl_recursion=>recur( lv_n ).
  SKIP 1.
  WRITE / |递归函数的求和结果 res = { lv_res }|.

  lv_res = lcl_recursion=>for_loop_recur( lv_n ).
  SKIP 1.
  WRITE / |使用迭代模拟递归求和结果 res = { lv_res }|.

  lv_res = lcl_recursion=>tail_recur( iv_n = lv_n iv_res = 0 ).
  SKIP 1.
  WRITE / |尾递归函数的求和结果 res = { lv_res }|.

  lv_res = lcl_recursion=>fib( lv_n ).
  SKIP 1.
  WRITE / |斐波那契数列的第 { lv_n } 项为 { lv_res }|.
