" File: min_path_sum.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_min_path_sum.

" 最小路径和（行列下标从 1 开始，Python 版的索引为 0 开始）
" ABAP 用大数 2000000000 表示 +∞
CLASS lcl_min_path_sum DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_row TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_grid TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.
    CONSTANTS c_inf TYPE i VALUE 2000000000.

    " 最小路径和：暴力搜索
    CLASS-METHODS min_path_sum_dfs
      IMPORTING it_grid TYPE ty_grid
                iv_i TYPE i
                iv_j TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 最小路径和：记忆化搜索
    CLASS-METHODS min_path_sum_dfs_mem
      IMPORTING it_grid TYPE ty_grid
                iv_i TYPE i
                iv_j TYPE i
      CHANGING ct_mem TYPE ty_grid
      RETURNING VALUE(rv_res) TYPE i.

    " 最小路径和：动态规划
    CLASS-METHODS min_path_sum_dp
      IMPORTING it_grid TYPE ty_grid
      RETURNING VALUE(rv_res) TYPE i.

    " 最小路径和：空间优化后的动态规划
    CLASS-METHODS min_path_sum_dp_comp
      IMPORTING it_grid TYPE ty_grid
      RETURNING VALUE(rv_res) TYPE i.

  PRIVATE SECTION.
    " 记忆化搜索辅助函数
    CLASS-METHODS dfs_mem
      IMPORTING it_grid TYPE ty_grid
                iv_i TYPE i
                iv_j TYPE i
      CHANGING ct_mem TYPE ty_grid
      RETURNING VALUE(rv_res) TYPE i.
ENDCLASS.


CLASS lcl_min_path_sum IMPLEMENTATION.

  METHOD min_path_sum_dfs.
    DATA lv_up TYPE i.
    DATA lv_left TYPE i.
    " 最小路径和：暴力搜索
    " 若为左上角单元格，则终止搜索
    IF iv_i = 1 AND iv_j = 1.
      rv_res = it_grid[ 1 ][ 1 ].
      RETURN.
    ENDIF.
    " 若行列索引越界，则返回 +∞ 代价
    IF iv_i < 1 OR iv_j < 1.
      rv_res = c_inf.
      RETURN.
    ENDIF.
    " 计算从左上角到 (i-1, j) 和 (i, j-1) 的最小路径代价
    lv_up = min_path_sum_dfs( it_grid = it_grid iv_i = iv_i - 1 iv_j = iv_j ).
    lv_left = min_path_sum_dfs( it_grid = it_grid iv_i = iv_i iv_j = iv_j - 1 ).
    " 返回从左上角到 (i, j) 的最小路径代价
    IF lv_up < lv_left.
      rv_res = lv_up + it_grid[ iv_i ][ iv_j ].
    ELSE.
      rv_res = lv_left + it_grid[ iv_i ][ iv_j ].
    ENDIF.
  ENDMETHOD.

  METHOD dfs_mem.
    DATA lv_up TYPE i.
    DATA lv_left TYPE i.
    " 记忆化搜索辅助函数
    " 若为左上角单元格，则终止搜索
    IF iv_i = 1 AND iv_j = 1.
      rv_res = it_grid[ 1 ][ 1 ].
      RETURN.
    ENDIF.
    " 若行列索引越界，则返回 +∞ 代价
    IF iv_i < 1 OR iv_j < 1.
      rv_res = c_inf.
      RETURN.
    ENDIF.
    " 若已有记录，则直接返回
    IF ct_mem[ iv_i ][ iv_j ] <> -1.
      rv_res = ct_mem[ iv_i ][ iv_j ].
      RETURN.
    ENDIF.
    " 左边和上边单元格的最小路径代价
    lv_up = dfs_mem( EXPORTING it_grid = it_grid iv_i = iv_i - 1 iv_j = iv_j CHANGING ct_mem = ct_mem ).
    lv_left = dfs_mem( EXPORTING it_grid = it_grid iv_i = iv_i iv_j = iv_j - 1 CHANGING ct_mem = ct_mem ).
    " 记录并返回左上角到 (i, j) 的最小路径代价
    IF lv_up < lv_left.
      ct_mem[ iv_i ][ iv_j ] = lv_up + it_grid[ iv_i ][ iv_j ].
    ELSE.
      ct_mem[ iv_i ][ iv_j ] = lv_left + it_grid[ iv_i ][ iv_j ].
    ENDIF.
    rv_res = ct_mem[ iv_i ][ iv_j ].
  ENDMETHOD.

  METHOD min_path_sum_dfs_mem.
    " 最小路径和：记忆化搜索
    rv_res = dfs_mem( EXPORTING it_grid = it_grid iv_i = iv_i iv_j = iv_j CHANGING ct_mem = ct_mem ).
  ENDMETHOD.

  METHOD min_path_sum_dp.
    DATA lt_dp TYPE ty_grid.
    DATA lt_row TYPE ty_row.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_n TYPE i.
    DATA lv_m TYPE i.
    " 最小路径和：动态规划
    lv_n = lines( it_grid ).
    lv_m = lines( it_grid[ 1 ] ).
    " 初始化 dp 表
    DO lv_n TIMES.
      CLEAR lt_row.
      DO lv_m TIMES.
        APPEND 0 TO lt_row.
      ENDDO.
      APPEND lt_row TO lt_dp.
    ENDDO.
    lt_dp[ 1 ][ 1 ] = it_grid[ 1 ][ 1 ].
    " 状态转移：首行
    lv_j = 2.
    WHILE lv_j <= lv_m.
      lt_dp[ 1 ][ lv_j ] = lt_dp[ 1 ][ lv_j - 1 ] + it_grid[ 1 ][ lv_j ].
      lv_j = lv_j + 1.
    ENDWHILE.
    " 状态转移：首列
    lv_i = 2.
    WHILE lv_i <= lv_n.
      lt_dp[ lv_i ][ 1 ] = lt_dp[ lv_i - 1 ][ 1 ] + it_grid[ lv_i ][ 1 ].
      lv_i = lv_i + 1.
    ENDWHILE.
    " 状态转移：其余行和列
    lv_i = 2.
    WHILE lv_i <= lv_n.
      lv_j = 2.
      WHILE lv_j <= lv_m.
        IF lt_dp[ lv_i ][ lv_j - 1 ] < lt_dp[ lv_i - 1 ][ lv_j ].
          lt_dp[ lv_i ][ lv_j ] = lt_dp[ lv_i ][ lv_j - 1 ] + it_grid[ lv_i ][ lv_j ].
        ELSE.
          lt_dp[ lv_i ][ lv_j ] = lt_dp[ lv_i - 1 ][ lv_j ] + it_grid[ lv_i ][ lv_j ].
        ENDIF.
        lv_j = lv_j + 1.
      ENDWHILE.
      lv_i = lv_i + 1.
    ENDWHILE.
    rv_res = lt_dp[ lv_n ][ lv_m ].
  ENDMETHOD.

  METHOD min_path_sum_dp_comp.
    DATA lt_dp TYPE ty_row.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_n TYPE i.
    DATA lv_m TYPE i.
    " 最小路径和：空间优化后的动态规划
    lv_n = lines( it_grid ).
    lv_m = lines( it_grid[ 1 ] ).
    " 初始化 dp 表
    DO lv_m TIMES.
      APPEND 0 TO lt_dp.
    ENDDO.
    " 状态转移：首行
    lt_dp[ 1 ] = it_grid[ 1 ][ 1 ].
    lv_j = 2.
    WHILE lv_j <= lv_m.
      lt_dp[ lv_j ] = lt_dp[ lv_j - 1 ] + it_grid[ 1 ][ lv_j ].
      lv_j = lv_j + 1.
    ENDWHILE.
    " 状态转移：其余行
    lv_i = 2.
    WHILE lv_i <= lv_n.
      " 状态转移：首列
      lt_dp[ 1 ] = lt_dp[ 1 ] + it_grid[ lv_i ][ 1 ].
      " 状态转移：其余列
      lv_j = 2.
      WHILE lv_j <= lv_m.
        IF lt_dp[ lv_j - 1 ] < lt_dp[ lv_j ].
          lt_dp[ lv_j ] = lt_dp[ lv_j - 1 ] + it_grid[ lv_i ][ lv_j ].
        ELSE.
          lt_dp[ lv_j ] = lt_dp[ lv_j ] + it_grid[ lv_i ][ lv_j ].
        ENDIF.
        lv_j = lv_j + 1.
      ENDWHILE.
      lv_i = lv_i + 1.
    ENDWHILE.
    rv_res = lt_dp[ lv_m ].
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_grid TYPE lcl_min_path_sum=>ty_grid.
  lt_grid = VALUE #( ( VALUE #( ( 1 ) ( 3 ) ( 1 ) ( 5 ) ) )
                     ( VALUE #( ( 2 ) ( 2 ) ( 4 ) ( 2 ) ) )
                     ( VALUE #( ( 5 ) ( 3 ) ( 2 ) ( 1 ) ) )
                     ( VALUE #( ( 4 ) ( 3 ) ( 5 ) ( 2 ) ) ) ).
  DATA(lv_n) = lines( lt_grid ).
  DATA(lv_m) = lines( lt_grid[ 1 ] ).

  " 暴力搜索
  DATA(lv_res) = lcl_min_path_sum=>min_path_sum_dfs( it_grid = lt_grid iv_i = lv_n iv_j = lv_m ).
  WRITE / |从左上角到右下角的最小路径和为 { lv_res }|.

  " 记忆化搜索
  DATA lt_mem TYPE lcl_min_path_sum=>ty_grid.
  DATA lt_row TYPE lcl_min_path_sum=>ty_row.
  DO lv_n TIMES.
    CLEAR lt_row.
    DO lv_m TIMES.
      APPEND -1 TO lt_row.
    ENDDO.
    APPEND lt_row TO lt_mem.
  ENDDO.
  lv_res = lcl_min_path_sum=>min_path_sum_dfs_mem( EXPORTING it_grid = lt_grid iv_i = lv_n iv_j = lv_m
                                                   CHANGING ct_mem = lt_mem ).
  WRITE / |从左上角到右下角的最小路径和为 { lv_res }|.

  " 动态规划
  lv_res = lcl_min_path_sum=>min_path_sum_dp( lt_grid ).
  WRITE / |从左上角到右下角的最小路径和为 { lv_res }|.

  " 空间优化后的动态规划
  lv_res = lcl_min_path_sum=>min_path_sum_dp_comp( lt_grid ).
  WRITE / |从左上角到右下角的最小路径和为 { lv_res }|.
