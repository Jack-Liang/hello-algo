" File: knapsack.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_knapsack.

" 0-1 背包（物品编号从 1 开始，Python 版的索引为 0 开始）
" i 代表“考虑前 i 个物品”，与 Python 版一致；ABAP 中第 i 个物品即第 i 行
CLASS lcl_knapsack DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_row TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_mat TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.

    " 0-1 背包：暴力搜索
    CLASS-METHODS knapsack_dfs
      IMPORTING it_wgt TYPE ty_ints
                it_val TYPE ty_ints
                iv_i TYPE i
                iv_c TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 0-1 背包：记忆化搜索
    CLASS-METHODS knapsack_dfs_mem
      IMPORTING it_wgt TYPE ty_ints
                it_val TYPE ty_ints
                iv_i TYPE i
                iv_c TYPE i
      CHANGING ct_mem TYPE ty_mat
      RETURNING VALUE(rv_res) TYPE i.

    " 0-1 背包：动态规划
    CLASS-METHODS knapsack_dp
      IMPORTING it_wgt TYPE ty_ints
                it_val TYPE ty_ints
                iv_cap TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 0-1 背包：空间优化后的动态规划
    CLASS-METHODS knapsack_dp_comp
      IMPORTING it_wgt TYPE ty_ints
                it_val TYPE ty_ints
                iv_cap TYPE i
      RETURNING VALUE(rv_res) TYPE i.

  PRIVATE SECTION.
    " 记忆化搜索辅助函数
    CLASS-METHODS dfs_mem
      IMPORTING it_wgt TYPE ty_ints
                it_val TYPE ty_ints
                iv_i TYPE i
                iv_c TYPE i
      CHANGING ct_mem TYPE ty_mat
      RETURNING VALUE(rv_res) TYPE i.
ENDCLASS.


CLASS lcl_knapsack IMPLEMENTATION.

  METHOD knapsack_dfs.
    DATA lv_no TYPE i.
    DATA lv_yes TYPE i.
    " 0-1 背包：暴力搜索
    " 若已选完所有物品或背包无剩余容量，则返回价值 0
    IF iv_i = 0 OR iv_c = 0.
      rv_res = 0.
      RETURN.
    ENDIF.
    " 若超过背包容量，则只能选择不放入背包
    IF it_wgt[ iv_i ] > iv_c.
      rv_res = knapsack_dfs( it_wgt = it_wgt it_val = it_val iv_i = iv_i - 1 iv_c = iv_c ).
      RETURN.
    ENDIF.
    " 计算不放入和放入物品 i 的最大价值
    lv_no = knapsack_dfs( it_wgt = it_wgt it_val = it_val iv_i = iv_i - 1 iv_c = iv_c ).
    lv_yes = knapsack_dfs( it_wgt = it_wgt it_val = it_val iv_i = iv_i - 1 iv_c = iv_c - it_wgt[ iv_i ] )
           + it_val[ iv_i ].
    " 返回两种方案中价值更大的那一个
    IF lv_no > lv_yes.
      rv_res = lv_no.
    ELSE.
      rv_res = lv_yes.
    ENDIF.
  ENDMETHOD.

  METHOD dfs_mem.
    DATA lv_no TYPE i.
    DATA lv_yes TYPE i.
    " 记忆化搜索辅助函数
    " 若已选完所有物品或背包无剩余容量，则返回价值 0
    IF iv_i = 0 OR iv_c = 0.
      rv_res = 0.
      RETURN.
    ENDIF.
    " 若已有记录，则直接返回
    IF ct_mem[ iv_i + 1 ][ iv_c + 1 ] <> -1.
      rv_res = ct_mem[ iv_i + 1 ][ iv_c + 1 ].
      RETURN.
    ENDIF.
    " 若超过背包容量，则只能选择不放入背包
    IF it_wgt[ iv_i ] > iv_c.
      rv_res = dfs_mem( EXPORTING it_wgt = it_wgt it_val = it_val iv_i = iv_i - 1 iv_c = iv_c
                        CHANGING ct_mem = ct_mem ).
      RETURN.
    ENDIF.
    " 计算不放入和放入物品 i 的最大价值
    lv_no = dfs_mem( EXPORTING it_wgt = it_wgt it_val = it_val iv_i = iv_i - 1 iv_c = iv_c CHANGING ct_mem = ct_mem ).
    lv_yes = dfs_mem( EXPORTING it_wgt = it_wgt it_val = it_val iv_i = iv_i - 1 iv_c = iv_c - it_wgt[ iv_i ]
                      CHANGING ct_mem = ct_mem ) + it_val[ iv_i ].
    " 记录并返回两种方案中价值更大的那一个
    IF lv_no > lv_yes.
      ct_mem[ iv_i + 1 ][ iv_c + 1 ] = lv_no.
    ELSE.
      ct_mem[ iv_i + 1 ][ iv_c + 1 ] = lv_yes.
    ENDIF.
    rv_res = ct_mem[ iv_i + 1 ][ iv_c + 1 ].
  ENDMETHOD.

  METHOD knapsack_dfs_mem.
    " 0-1 背包：记忆化搜索
    rv_res = dfs_mem( EXPORTING it_wgt = it_wgt it_val = it_val iv_i = iv_i iv_c = iv_c CHANGING ct_mem = ct_mem ).
  ENDMETHOD.

  METHOD knapsack_dp.
    DATA lt_dp TYPE ty_mat.
    DATA lt_row TYPE ty_row.
    DATA lv_i TYPE i.
    DATA lv_c TYPE i.
    DATA(lv_n) = lines( it_wgt ).
    " 0-1 背包：动态规划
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
          IF lt_dp[ lv_i ][ lv_c + 1 ] > lt_dp[ lv_i ][ lv_c + 1 - it_wgt[ lv_i ] ] + it_val[ lv_i ].
            lt_dp[ lv_i + 1 ][ lv_c + 1 ] = lt_dp[ lv_i ][ lv_c + 1 ].
          ELSE.
            lt_dp[ lv_i + 1 ][ lv_c + 1 ] = lt_dp[ lv_i ][ lv_c + 1 - it_wgt[ lv_i ] ] + it_val[ lv_i ].
          ENDIF.
        ENDIF.
        lv_c = lv_c + 1.
      ENDWHILE.
      lv_i = lv_i + 1.
    ENDWHILE.
    rv_res = lt_dp[ lv_n + 1 ][ iv_cap + 1 ].
  ENDMETHOD.

  METHOD knapsack_dp_comp.
    DATA lt_dp TYPE ty_ints.
    DATA lv_i TYPE i.
    DATA lv_c TYPE i.
    DATA(lv_n) = lines( it_wgt ).
    " 0-1 背包：空间优化后的动态规划
    " 初始化 dp 表
    DO iv_cap + 1 TIMES.
      APPEND 0 TO lt_dp.
    ENDDO.
    " 状态转移
    lv_i = 1.
    WHILE lv_i <= lv_n.
      " 倒序遍历
      lv_c = iv_cap.
      WHILE lv_c >= 1.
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
        lv_c = lv_c - 1.
      ENDWHILE.
      lv_i = lv_i + 1.
    ENDWHILE.
    rv_res = lt_dp[ iv_cap + 1 ].
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_wgt TYPE lcl_knapsack=>ty_ints.
  lt_wgt = VALUE #( ( 10 ) ( 20 ) ( 30 ) ( 40 ) ( 50 ) ).
  DATA lt_val TYPE lcl_knapsack=>ty_ints.
  lt_val = VALUE #( ( 50 ) ( 120 ) ( 150 ) ( 210 ) ( 240 ) ).
  DATA(lv_cap) = 50.
  DATA(lv_n) = lines( lt_wgt ).

  " 暴力搜索
  DATA(lv_res) = lcl_knapsack=>knapsack_dfs( it_wgt = lt_wgt it_val = lt_val iv_i = lv_n iv_c = lv_cap ).
  WRITE / |不超过背包容量的最大物品价值为 { lv_res }|.

  " 记忆化搜索
  DATA lt_mem TYPE lcl_knapsack=>ty_mat.
  DATA lt_row TYPE lcl_knapsack=>ty_row.
  DO lv_n + 1 TIMES.
    CLEAR lt_row.
    DO lv_cap + 1 TIMES.
      APPEND -1 TO lt_row.
    ENDDO.
    APPEND lt_row TO lt_mem.
  ENDDO.
  lv_res = lcl_knapsack=>knapsack_dfs_mem( EXPORTING it_wgt = lt_wgt it_val = lt_val iv_i = lv_n iv_c = lv_cap
                                           CHANGING ct_mem = lt_mem ).
  WRITE / |不超过背包容量的最大物品价值为 { lv_res }|.

  " 动态规划
  lv_res = lcl_knapsack=>knapsack_dp( it_wgt = lt_wgt it_val = lt_val iv_cap = lv_cap ).
  WRITE / |不超过背包容量的最大物品价值为 { lv_res }|.

  " 空间优化后的动态规划
  lv_res = lcl_knapsack=>knapsack_dp_comp( it_wgt = lt_wgt it_val = lt_val iv_cap = lv_cap ).
  WRITE / |不超过背包容量的最大物品价值为 { lv_res }|.
