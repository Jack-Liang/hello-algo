"*----------------------------------------------------------------------*
"* File: zcl_hello_algo_print_util.clas.locals_imp.abap
"* Created Time: 2026-12-14
"* Author: Jack-Liang
"* Note: 局部类位于全局类的“本地类型”（Local Types）中，仅类内部可见
"*----------------------------------------------------------------------*

" 树形打印使用的“树干”类
CLASS lcl_trunk DEFINITION FINAL.

  PUBLIC SECTION.
    DATA prev TYPE REF TO lcl_trunk.  " 指向前一个树干
    DATA str TYPE string.             " 树干符号

    METHODS constructor IMPORTING io_prev TYPE REF TO lcl_trunk OPTIONAL
                                  iv_str TYPE string OPTIONAL.
ENDCLASS.


CLASS lcl_trunk IMPLEMENTATION.

  METHOD constructor.
    me->prev = io_prev.
    me->str = iv_str.
  ENDMETHOD.
ENDCLASS.
