" File: min_cost_climbing_stairs_dp.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_min_cost_climb_stairs.

" 爬楼梯最小代价：动态规划（数组下标从 1 开始，Python 版的索引为 0 开始）
" Python 版的 cost[0] 为占位元素，对应 ABAP 列表的第 1 行
CLASS lcl_min_cost_climb_stairs DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 爬楼梯最小代价：动态规划
    CLASS-METHODS min_cost_climbing_stairs_dp
      IMPORTING it_cost TYPE ty_ints
      RETURNING VALUE(rv_res) TYPE i.

    " 爬楼梯最小代价：空间优化后的动态规划
    CLASS-METHODS min_cost_climb_stairs_dp_comp
      IMPORTING it_cost TYPE ty_ints
      RETURNING VALUE(rv_res) TYPE i.
ENDCLASS.


CLASS lcl_min_cost_climb_stairs IMPLEMENTATION.

  METHOD min_cost_climbing_stairs_dp.
    DATA lt_dp TYPE ty_ints.
    DATA lv_i TYPE i.
    " 爬楼梯最小代价：动态规划
    DATA(lv_n) = lines( it_cost ) - 1.
    IF lv_n = 1 OR lv_n = 2.
      rv_res = it_cost[ lv_n + 1 ].
      RETURN.
    ENDIF.
    " 初始化 dp 表，用于存储子问题的解
    DO lv_n + 1 TIMES.
      APPEND 0 TO lt_dp.
    ENDDO.
    " 初始状态：预设最小子问题的解
    lt_dp[ 1 ] = it_cost[ 2 ].
    lt_dp[ 2 ] = it_cost[ 3 ].
    " 状态转移：从较小子问题逐步求解较大子问题
    lv_i = 3.
    WHILE lv_i <= lv_n.
      IF lt_dp[ lv_i - 1 ] < lt_dp[ lv_i - 2 ].
        lt_dp[ lv_i ] = lt_dp[ lv_i - 1 ] + it_cost[ lv_i + 1 ].
      ELSE.
        lt_dp[ lv_i ] = lt_dp[ lv_i - 2 ] + it_cost[ lv_i + 1 ].
      ENDIF.
      lv_i = lv_i + 1.
    ENDWHILE.
    rv_res = lt_dp[ lv_n ].
  ENDMETHOD.

  METHOD min_cost_climb_stairs_dp_comp.
    DATA lv_a TYPE i.
    DATA lv_b TYPE i.
    DATA lv_tmp TYPE i.
    DATA lv_i TYPE i.
    " 爬楼梯最小代价：空间优化后的动态规划
    DATA(lv_n) = lines( it_cost ) - 1.
    IF lv_n = 1 OR lv_n = 2.
      rv_res = it_cost[ lv_n + 1 ].
      RETURN.
    ENDIF.
    lv_a = it_cost[ 2 ].
    lv_b = it_cost[ 3 ].
    lv_i = 3.
    WHILE lv_i <= lv_n.
      lv_tmp = lv_a.
      lv_a = lv_b.
      IF lv_tmp < lv_b.
        lv_b = lv_tmp + it_cost[ lv_i + 1 ].
      ELSE.
        lv_b = lv_b + it_cost[ lv_i + 1 ].
      ENDIF.
      lv_i = lv_i + 1.
    ENDWHILE.
    rv_res = lv_b.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_cost TYPE lcl_min_cost_climb_stairs=>ty_ints.
  lt_cost = VALUE #( ( 0 ) ( 1 ) ( 10 ) ( 1 ) ( 1 ) ( 1 ) ( 10 ) ( 1 ) ( 1 ) ( 10 ) ( 1 ) ).
  WRITE / |输入楼梯的代价列表为 { zcl_hello_algo_print_util=>list_to_string( lt_cost ) }|.

  DATA(lv_res) = lcl_min_cost_climb_stairs=>min_cost_climbing_stairs_dp( lt_cost ).
  WRITE / |爬完楼梯的最低代价为 { lv_res }|.

  lv_res = lcl_min_cost_climb_stairs=>min_cost_climb_stairs_dp_comp( lt_cost ).
  WRITE / |爬完楼梯的最低代价为 { lv_res }|.
