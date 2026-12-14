" File: climbing_stairs_constraint_dp.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_climb_stairs_constraint.

" 带约束爬楼梯：动态规划（阶数从 1 开始，与 Python 版一致）
" dp 的第 i 行第 1 列代表“最后一步爬了 1 阶”的方案数，第 2 列代表“最后一步爬了 2 阶”的方案数
CLASS lcl_climb_stairs_constraint DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_row TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_dp TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.

    " 带约束爬楼梯：动态规划
    CLASS-METHODS climbing_stairs_constraint_dp
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.
ENDCLASS.


CLASS lcl_climb_stairs_constraint IMPLEMENTATION.

  METHOD climbing_stairs_constraint_dp.
    DATA lt_dp TYPE ty_dp.
    DATA lv_i TYPE i.
    " 带约束爬楼梯：动态规划
    IF iv_n = 1 OR iv_n = 2.
      rv_res = 1.
      RETURN.
    ENDIF.
    " 初始化 dp 表，用于存储子问题的解
    DO iv_n + 1 TIMES.
      APPEND VALUE ty_row( ( 0 ) ( 0 ) ( 0 ) ) TO lt_dp.
    ENDDO.
    " 初始状态：预设最小子问题的解
    lt_dp[ 1 ][ 1 ] = 1.
    lt_dp[ 1 ][ 2 ] = 0.
    lt_dp[ 2 ][ 1 ] = 0.
    lt_dp[ 2 ][ 2 ] = 1.
    " 状态转移：从较小子问题逐步求解较大子问题
    lv_i = 3.
    WHILE lv_i <= iv_n.
      lt_dp[ lv_i ][ 1 ] = lt_dp[ lv_i - 1 ][ 2 ].
      lt_dp[ lv_i ][ 2 ] = lt_dp[ lv_i - 2 ][ 1 ] + lt_dp[ lv_i - 2 ][ 2 ].
      lv_i = lv_i + 1.
    ENDWHILE.
    rv_res = lt_dp[ iv_n ][ 1 ] + lt_dp[ iv_n ][ 2 ].
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA(lv_n) = 9.

  DATA(lv_res) = lcl_climb_stairs_constraint=>climbing_stairs_constraint_dp( lv_n ).
  WRITE / |爬 { lv_n } 阶楼梯共有 { lv_res } 种方案|.
