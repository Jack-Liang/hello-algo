" File: two_sum.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_two_sum.

" 两数之和（数组下标从 1 开始，返回的索引为 1 基）
CLASS lcl_two_sum DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES: BEGIN OF ty_pair,
             key TYPE i,
             val TYPE i,
           END OF ty_pair.
    TYPES ty_pairs TYPE STANDARD TABLE OF ty_pair WITH EMPTY KEY.

    " 方法一：暴力枚举
    CLASS-METHODS two_sum_brute_force
      IMPORTING it_nums TYPE ty_ints
                iv_target TYPE i
      RETURNING VALUE(rt_res) TYPE ty_ints.

    " 方法二：辅助哈希表
    CLASS-METHODS two_sum_hash_table
      IMPORTING it_nums TYPE ty_ints
                iv_target TYPE i
      RETURNING VALUE(rt_res) TYPE ty_ints.
ENDCLASS.


CLASS lcl_two_sum IMPLEMENTATION.

  METHOD two_sum_brute_force.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    " 方法一：暴力枚举
    " 两层循环，时间复杂度为 O(n^2)
    " 数组下标从 1 开始，外层 i 对应 Python 版的索引 i - 1
    DO lines( it_nums ) - 1 TIMES.
      lv_i = sy-index.
      lv_j = lv_i + 1.
      WHILE lv_j <= lines( it_nums ).
        IF it_nums[ lv_i ] + it_nums[ lv_j ] = iv_target.
          APPEND lv_i TO rt_res.
          APPEND lv_j TO rt_res.
          RETURN.
        ENDIF.
        lv_j = lv_j + 1.
      ENDWHILE.
    ENDDO.
  ENDMETHOD.

  METHOD two_sum_hash_table.
    DATA lt_dic TYPE ty_pairs.
    DATA ls_pair TYPE ty_pair.
    DATA lv_i TYPE i.
    DATA lv_comp TYPE i.
    " 方法二：辅助哈希表
    " 辅助哈希表，空间复杂度为 O(n)（ABAP 没有内置的哈希表，这里用内表模拟，key: 元素，value: 索引）
    " 单层循环，时间复杂度为 O(n)
    " 数组下标从 1 开始，i 对应 Python 版的索引 i - 1
    DO lines( it_nums ) TIMES.
      lv_i = sy-index.
      lv_comp = iv_target - it_nums[ lv_i ].
      LOOP AT lt_dic INTO ls_pair.
        IF ls_pair-key = lv_comp.
          APPEND ls_pair-val TO rt_res.
          APPEND lv_i TO rt_res.
          RETURN.
        ENDIF.
      ENDLOOP.
      ls_pair-key = it_nums[ lv_i ].
      ls_pair-val = lv_i.
      APPEND ls_pair TO lt_dic.
    ENDDO.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " ======= Test Case =======
  DATA lt_nums TYPE lcl_two_sum=>ty_ints.
  lt_nums = VALUE #( ( 2 ) ( 7 ) ( 11 ) ( 15 ) ).
  DATA lv_target TYPE i.
  lv_target = 13.

  " ====== Driver Code ======
  " 方法一
  DATA lt_res TYPE lcl_two_sum=>ty_ints.
  DATA lt_disp TYPE lcl_two_sum=>ty_ints.
  DATA lv_x TYPE i.
  lt_res = lcl_two_sum=>two_sum_brute_force( it_nums = lt_nums iv_target = lv_target ).
  " 输出与 Python 版保持一致：返回的索引为 1 基，打印前减 1
  LOOP AT lt_res INTO lv_x.
    lv_x = lv_x - 1.
    APPEND lv_x TO lt_disp.
  ENDLOOP.
  WRITE / |方法一 res = { zcl_hello_algo_print_util=>list_to_string( lt_disp ) }|.
  CLEAR lt_disp.

  " 方法二
  lt_res = lcl_two_sum=>two_sum_hash_table( it_nums = lt_nums iv_target = lv_target ).
  LOOP AT lt_res INTO lv_x.
    lv_x = lv_x - 1.
    APPEND lv_x TO lt_disp.
  ENDLOOP.
  WRITE / |方法二 res = { zcl_hello_algo_print_util=>list_to_string( lt_disp ) }|.
