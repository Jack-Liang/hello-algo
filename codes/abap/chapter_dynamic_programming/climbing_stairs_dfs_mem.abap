" File: climbing_stairs_dfs_mem.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_climbing_stairs_dfs_mem.

" 爬楼梯：记忆化搜索（阶数从 1 开始，与 Python 版一致）
CLASS lcl_climbing_stairs_dfs_mem DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 爬楼梯：记忆化搜索
    CLASS-METHODS climbing_stairs_dfs_mem
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.

  PRIVATE SECTION.
    " 记忆化搜索
    CLASS-METHODS dfs
      IMPORTING iv_i TYPE i
      CHANGING ct_mem TYPE ty_ints
      RETURNING VALUE(rv_count) TYPE i.
ENDCLASS.


CLASS lcl_climbing_stairs_dfs_mem IMPLEMENTATION.

  METHOD dfs.
    " 记忆化搜索
    " 已知 dp[1] 和 dp[2] ，返回之
    IF iv_i = 1 OR iv_i = 2.
      rv_count = iv_i.
      RETURN.
    ENDIF.
    " 若存在记录 dp[i] ，则直接返回之
    IF ct_mem[ iv_i ] <> -1.
      rv_count = ct_mem[ iv_i ].
      RETURN.
    ENDIF.
    " dp[i] = dp[i-1] + dp[i-2]
    rv_count = dfs( EXPORTING iv_i = iv_i - 1 CHANGING ct_mem = ct_mem )
             + dfs( EXPORTING iv_i = iv_i - 2 CHANGING ct_mem = ct_mem ).
    " 记录 dp[i]
    ct_mem[ iv_i ] = rv_count.
  ENDMETHOD.

  METHOD climbing_stairs_dfs_mem.
    DATA lt_mem TYPE ty_ints.
    " 爬楼梯：记忆化搜索
    " mem[i] 记录爬到第 i 阶的方案总数，-1 代表无记录
    DO iv_n + 1 TIMES.
      APPEND -1 TO lt_mem.
    ENDDO.
    rv_res = dfs( EXPORTING iv_i = iv_n CHANGING ct_mem = lt_mem ).
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA(lv_n) = 9.

  DATA(lv_res) = lcl_climbing_stairs_dfs_mem=>climbing_stairs_dfs_mem( lv_n ).
  WRITE / |爬 { lv_n } 阶楼梯共有 { lv_res } 种方案|.
