" File: climbing_stairs_dfs.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_climbing_stairs_dfs.

" 爬楼梯：搜索（阶数从 1 开始，与 Python 版一致）
CLASS lcl_climbing_stairs_dfs DEFINITION FINAL.

  PUBLIC SECTION.
    " 爬楼梯：搜索
    CLASS-METHODS climbing_stairs_dfs
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.

  PRIVATE SECTION.
    " 搜索
    CLASS-METHODS dfs
      IMPORTING iv_i TYPE i
      RETURNING VALUE(rv_count) TYPE i.
ENDCLASS.


CLASS lcl_climbing_stairs_dfs IMPLEMENTATION.

  METHOD dfs.
    " 搜索
    " 已知 dp[1] 和 dp[2] ，返回之
    IF iv_i = 1 OR iv_i = 2.
      rv_count = iv_i.
      RETURN.
    ENDIF.
    " dp[i] = dp[i-1] + dp[i-2]
    rv_count = dfs( iv_i = iv_i - 1 ) + dfs( iv_i = iv_i - 2 ).
  ENDMETHOD.

  METHOD climbing_stairs_dfs.
    " 爬楼梯：搜索
    rv_res = dfs( iv_i = iv_n ).
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA(lv_n) = 9.

  DATA(lv_res) = lcl_climbing_stairs_dfs=>climbing_stairs_dfs( lv_n ).
  WRITE / |爬 { lv_n } 阶楼梯共有 { lv_res } 种方案|.
