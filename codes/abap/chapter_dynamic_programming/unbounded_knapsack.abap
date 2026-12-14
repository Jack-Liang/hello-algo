" File: unbounded_knapsack.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_unbounded_knapsack.

" 完全背包（物品编号从 1 开始，Python 版的索引为 0 开始）
" i 代表“考虑前 i 个物品”，与 Python 版一致；ABAP 中第 i 个物品即第 i 行
CLASS lcl_unbounded_knapsack DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_row TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_mat TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.

    " 完全背包：动态规划
    CLASS-METHODS unbounded_knapsack_dp
      IMPORTING it_wgt TYPE ty_ints
                it_val TYPE ty_ints
                iv_cap TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 完全背包：空间优化后的动态规划
    CLASS-METHODS unbounded_knapsack_dp_comp
      IMPORTING it_wgt TYPE ty_ints
                it_val TYPE ty_ints
                iv_cap TYPE i
      RETURNING VALUE(rv_res) TYPE i.
ENDCLASS.


CLASS lcl_unbounded_knapsack IMPLEMENTATION.

  METHOD unbounded_knapsack_dp.
    DATA lt_dp TYPE ty_mat.
    DATA lt_row TYPE ty_row.
    DATA lv_i TYPE i.
    DATA lv_c TYPE i.
    DATA(lv_n) = lines( it_wgt ).
    " 完全背包：动态规划
    " 初始化 dp 表
    DO lv_n + 1 TIMES.
      CLEAR lt_row.
      DO iv_cap + 1 TIMES.
        APPEND 0 TO lt_row.
      ENDDO.
      APPEND lt_row TO lt_dp.
    ENDDO.
    " 状态转移
    lv_i = 1.
    WHILE lv_i <= lv_n.
      lv_c = 1.
      WHILE lv_c <= iv_cap.
        IF it_wgt[ lv_i ] > lv_c.
          " 若超过背包容量，则不选物品 i
          lt_dp[ lv_i + 1 ][ lv_c + 1 ] = lt_dp[ lv_i ][ lv_c + 1 ].
        ELSE.
          " 不选和选物品 i 这两种方案的较大值
          IF lt_dp[ lv_i ][ lv_c + 1 ] > lt_dp[ lv_i + 1 ][ lv_c + 1 - it_wgt[ lv_i ] ] + it_val[ lv_i ].
            lt_dp[ lv_i + 1 ][ lv_c + 1 ] = lt_dp[ lv_i ][ lv_c + 1 ].
          ELSE.
            lt_dp[ lv_i + 1 ][ lv_c + 1 ] = lt_dp[ lv_i + 1 ][ lv_c + 1 - it_wgt[ lv_i ] ] + it_val[ lv_i ].
          ENDIF.
        ENDIF.
        lv_c = lv_c + 1.
      ENDWHILE.
      lv_i = lv_i + 1.
    ENDWHILE.
    rv_res = lt_dp[ lv_n + 1 ][ iv_cap + 1 ].
  ENDMETHOD.

  METHOD unbounded_knapsack_dp_comp.
    DATA lt_dp TYPE ty_ints.
    DATA lv_i TYPE i.
    DATA lv_c TYPE i.
    DATA(lv_n) = lines( it_wgt ).
    " 完全背包：空间优化后的动态规划
    " 初始化 dp 表
    DO iv_cap + 1 TIMES.
      APPEND 0 TO lt_dp.
    ENDDO.
    " 状态转移
    lv_i = 1.
    WHILE lv_i <= lv_n.
      " 正序遍历
      lv_c = 1.
      WHILE lv_c <= iv_cap.
        IF it_wgt[ lv_i ] > lv_c.
          " 若超过背包容量，则不选物品 i
          lt_dp[ lv_c + 1 ] = lt_dp[ lv_c + 1 ].
        ELSE.
          " 不选和选物品 i 这两种方案的较大值
          IF lt_dp[ lv_c + 1 ] > lt_dp[ lv_c + 1 - it_wgt[ lv_i ] ] + it_val[ lv_i ].
            lt_dp[ lv_c + 1 ] = lt_dp[ lv_c + 1 ].
          ELSE.
            lt_dp[ lv_c + 1 ] = lt_dp[ lv_c + 1 - it_wgt[ lv_i ] ] + it_val[ lv_i ].
          ENDIF.
        ENDIF.
        lv_c = lv_c + 1.
      ENDWHILE.
      lv_i = lv_i + 1.
    ENDWHILE.
    rv_res = lt_dp[ iv_cap + 1 ].
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_wgt TYPE lcl_unbounded_knapsack=>ty_ints.
  lt_wgt = VALUE #( ( 1 ) ( 2 ) ( 3 ) ).
  DATA lt_val TYPE lcl_unbounded_knapsack=>ty_ints.
  lt_val = VALUE #( ( 5 ) ( 11 ) ( 15 ) ).
  DATA(lv_cap) = 4.

  " 动态规划
  DATA(lv_res) = lcl_unbounded_knapsack=>unbounded_knapsack_dp( it_wgt = lt_wgt it_val = lt_val iv_cap = lv_cap ).
  WRITE / |不超过背包容量的最大物品价值为 { lv_res }|.

  " 空间优化后的动态规划
  lv_res = lcl_unbounded_knapsack=>unbounded_knapsack_dp_comp( it_wgt = lt_wgt it_val = lt_val iv_cap = lv_cap ).
  WRITE / |不超过背包容量的最大物品价值为 { lv_res }|.
