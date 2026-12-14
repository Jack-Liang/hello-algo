" File: climbing_stairs_dp.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_climbing_stairs_dp.

" 爬楼梯：动态规划（阶数从 1 开始，与 Python 版一致）
CLASS lcl_climbing_stairs_dp DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 爬楼梯：动态规划
    CLASS-METHODS climbing_stairs_dp
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 爬楼梯：空间优化后的动态规划
    CLASS-METHODS climbing_stairs_dp_comp
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.
ENDCLASS.


CLASS lcl_climbing_stairs_dp IMPLEMENTATION.

  METHOD climbing_stairs_dp.
    DATA lt_dp TYPE ty_ints.
    DATA lv_i TYPE i.
    " 爬楼梯：动态规划
    IF iv_n = 1 OR iv_n = 2.
      rv_res = iv_n.
      RETURN.
    ENDIF.
    " 初始化 dp 表，用于存储子问题的解
    DO iv_n + 1 TIMES.
      APPEND 0 TO lt_dp.
    ENDDO.
    " 初始状态：预设最小子问题的解
    lt_dp[ 1 ] = 1.
    lt_dp[ 2 ] = 2.
    " 状态转移：从较小子问题逐步求解较大子问题
    lv_i = 3.
    WHILE lv_i <= iv_n.
      lt_dp[ lv_i ] = lt_dp[ lv_i - 1 ] + lt_dp[ lv_i - 2 ].
      lv_i = lv_i + 1.
    ENDWHILE.
    rv_res = lt_dp[ iv_n ].
  ENDMETHOD.

  METHOD climbing_stairs_dp_comp.
    DATA lv_a TYPE i.
    DATA lv_b TYPE i.
    DATA lv_tmp TYPE i.
    " 爬楼梯：空间优化后的动态规划
    IF iv_n = 1 OR iv_n = 2.
      rv_res = iv_n.
      RETURN.
    ENDIF.
    lv_a = 1.
    lv_b = 2.
    DO iv_n - 2 TIMES.
      lv_tmp = lv_a.
      lv_a = lv_b.
      lv_b = lv_tmp + lv_b.
    ENDDO.
    rv_res = lv_b.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA(lv_n) = 9.

  DATA(lv_res) = lcl_climbing_stairs_dp=>climbing_stairs_dp( lv_n ).
  WRITE / |爬 { lv_n } 阶楼梯共有 { lv_res } 种方案|.

  lv_res = lcl_climbing_stairs_dp=>climbing_stairs_dp_comp( lv_n ).
  WRITE / |爬 { lv_n } 阶楼梯共有 { lv_res } 种方案|.
