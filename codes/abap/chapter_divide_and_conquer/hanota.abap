" File: hanota.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_hanota.

" 汉诺塔问题
CLASS lcl_hanota DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 求解汉诺塔问题
    CLASS-METHODS solve_hanota
      CHANGING ct_a TYPE ty_ints
               ct_b TYPE ty_ints
               ct_c TYPE ty_ints.

  PRIVATE SECTION.
    " 移动一个圆盘
    CLASS-METHODS move
      CHANGING ct_src TYPE ty_ints
               ct_tar TYPE ty_ints.

    " 求解汉诺塔问题 f(i)
    CLASS-METHODS dfs
      IMPORTING iv_i TYPE i
      CHANGING ct_src TYPE ty_ints
               ct_buf TYPE ty_ints
               ct_tar TYPE ty_ints.
ENDCLASS.


CLASS lcl_hanota IMPLEMENTATION.

  METHOD move.
    " 移动一个圆盘
    " 从 src 顶部拿出一个圆盘
    DATA lv_pan TYPE i.
    lv_pan = ct_src[ lines( ct_src ) ].
    DELETE ct_src INDEX lines( ct_src ).
    " 将圆盘放入 tar 顶部
    APPEND lv_pan TO ct_tar.
  ENDMETHOD.

  METHOD dfs.
    " 求解汉诺塔问题 f(i)
    " 若 src 只剩下一个圆盘，则直接将其移到 tar
    IF iv_i = 1.
      move( CHANGING ct_src = ct_src ct_tar = ct_tar ).
      RETURN.
    ENDIF.
    " 子问题 f(i-1) ：将 src 顶部 i-1 个圆盘借助 tar 移到 buf
    dfs( EXPORTING iv_i = iv_i - 1 CHANGING ct_src = ct_src ct_buf = ct_tar ct_tar = ct_buf ).
    " 子问题 f(1) ：将 src 剩余一个圆盘移到 tar
    move( CHANGING ct_src = ct_src ct_tar = ct_tar ).
    " 子问题 f(i-1) ：将 buf 顶部 i-1 个圆盘借助 src 移到 tar
    dfs( EXPORTING iv_i = iv_i - 1 CHANGING ct_src = ct_buf ct_buf = ct_src ct_tar = ct_tar ).
  ENDMETHOD.

  METHOD solve_hanota.
    " 求解汉诺塔问题
    " 将 A 顶部 n 个圆盘借助 B 移到 C
    dfs( EXPORTING iv_i = lines( ct_a ) CHANGING ct_src = ct_a ct_buf = ct_b ct_tar = ct_c ).
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 列表尾部是柱子顶部
  DATA lt_a TYPE lcl_hanota=>ty_ints.
  lt_a = VALUE #( ( 5 ) ( 4 ) ( 3 ) ( 2 ) ( 1 ) ).
  DATA lt_b TYPE lcl_hanota=>ty_ints.
  DATA lt_c TYPE lcl_hanota=>ty_ints.
  WRITE / `初始状态下：`.
  WRITE / |A = { zcl_hello_algo_print_util=>list_to_string( lt_a ) }|.
  WRITE / |B = { zcl_hello_algo_print_util=>list_to_string( lt_b ) }|.
  WRITE / |C = { zcl_hello_algo_print_util=>list_to_string( lt_c ) }|.

  lcl_hanota=>solve_hanota( CHANGING ct_a = lt_a ct_b = lt_b ct_c = lt_c ).

  WRITE / `圆盘移动完成后：`.
  WRITE / |A = { zcl_hello_algo_print_util=>list_to_string( lt_a ) }|.
  WRITE / |B = { zcl_hello_algo_print_util=>list_to_string( lt_b ) }|.
  WRITE / |C = { zcl_hello_algo_print_util=>list_to_string( lt_c ) }|.
