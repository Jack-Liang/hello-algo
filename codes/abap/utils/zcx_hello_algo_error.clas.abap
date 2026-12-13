"*----------------------------------------------------------------------*
"* File: zcx_hello_algo_error.clas.abap
"* Created Time: 2026-12-14
"* Author: Jack-Liang
"*----------------------------------------------------------------------*
" 示例代码统一使用的异常类，携带一段说明文字
" 对应 Python 版的 raise IndexError("索引越界") 等写法；
" 继承自 cx_no_check ，方法无需逐层声明 RAISING ，与 Python 的异常一样可以随时抛出
CLASS zcx_hello_algo_error DEFINITION PUBLIC INHERITING FROM cx_no_check CREATE PUBLIC FINAL.

  PUBLIC SECTION.
    METHODS constructor
      IMPORTING io_previous TYPE REF TO cx_root OPTIONAL
                iv_text TYPE string OPTIONAL.

    DATA mv_text TYPE string READ-ONLY.  " 说明文字
ENDCLASS.


CLASS zcx_hello_algo_error IMPLEMENTATION.

  METHOD constructor.
    super->constructor( previous = io_previous ).
    mv_text = iv_text.
  ENDMETHOD.
ENDCLASS.
