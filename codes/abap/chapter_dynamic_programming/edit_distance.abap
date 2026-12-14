" File: edit_distance.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_edit_distance.

" 编辑距离（i, j 为前缀长度，与 Python 版一致；字符串下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_edit_distance DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_row TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_mat TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.

    " 编辑距离：暴力搜索
    CLASS-METHODS edit_distance_dfs
      IMPORTING iv_s TYPE string
                iv_t TYPE string
                iv_i TYPE i
                iv_j TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 编辑距离：记忆化搜索
    CLASS-METHODS edit_distance_dfs_mem
      IMPORTING iv_s TYPE string
                iv_t TYPE string
                iv_i TYPE i
                iv_j TYPE i
      CHANGING ct_mem TYPE ty_mat
      RETURNING VALUE(rv_res) TYPE i.

    " 编辑距离：动态规划
    CLASS-METHODS edit_distance_dp
      IMPORTING iv_s TYPE string
                iv_t TYPE string
      RETURNING VALUE(rv_res) TYPE i.

    " 编辑距离：空间优化后的动态规划
    CLASS-METHODS edit_distance_dp_comp
      IMPORTING iv_s TYPE string
                iv_t TYPE string
      RETURNING VALUE(rv_res) TYPE i.

  PRIVATE SECTION.
    " 记忆化搜索辅助函数
    CLASS-METHODS dfs_mem
      IMPORTING iv_s TYPE string
                iv_t TYPE string
                iv_i TYPE i
                iv_j TYPE i
      CHANGING ct_mem TYPE ty_mat
      RETURNING VALUE(rv_res) TYPE i.

    " 取字符串第 k 个字符（数组下标从 1 开始）
    CLASS-METHODS char_at
      IMPORTING iv_str TYPE string
                iv_k TYPE i
      RETURNING VALUE(rv_char) TYPE string.
ENDCLASS.


CLASS lcl_edit_distance IMPLEMENTATION.

  METHOD char_at.
    " 取字符串第 k 个字符
    DATA(lv_off) = iv_k - 1.
    rv_char = iv_str+lv_off(1).
  ENDMETHOD.

  METHOD edit_distance_dfs.
    DATA lv_insert TYPE i.
    DATA lv_delete TYPE i.
    DATA lv_replace TYPE i.
    " 编辑距离：暴力搜索
    " 若 s 和 t 都为空，则返回 0
    IF iv_i = 0 AND iv_j = 0.
      rv_res = 0.
      RETURN.
    ENDIF.
    " 若 s 为空，则返回 t 长度
    IF iv_i = 0.
      rv_res = iv_j.
      RETURN.
    ENDIF.
    " 若 t 为空，则返回 s 长度
    IF iv_j = 0.
      rv_res = iv_i.
      RETURN.
    ENDIF.
    " 若两字符相等，则直接跳过此两字符
    IF char_at( iv_str = iv_s iv_k = iv_i ) = char_at( iv_str = iv_t iv_k = iv_j ).
      rv_res = edit_distance_dfs( iv_s = iv_s iv_t = iv_t iv_i = iv_i - 1 iv_j = iv_j - 1 ).
      RETURN.
    ENDIF.
    " 最少编辑步数 = 插入、删除、替换这三种操作的最少编辑步数 + 1
    lv_insert = edit_distance_dfs( iv_s = iv_s iv_t = iv_t iv_i = iv_i iv_j = iv_j - 1 ).
    lv_delete = edit_distance_dfs( iv_s = iv_s iv_t = iv_t iv_i = iv_i - 1 iv_j = iv_j ).
    lv_replace = edit_distance_dfs( iv_s = iv_s iv_t = iv_t iv_i = iv_i - 1 iv_j = iv_j - 1 ).
    " 返回最少编辑步数
    IF lv_insert < lv_delete AND lv_insert < lv_replace.
      rv_res = lv_insert + 1.
    ELSEIF lv_delete < lv_replace.
      rv_res = lv_delete + 1.
    ELSE.
      rv_res = lv_replace + 1.
    ENDIF.
  ENDMETHOD.

  METHOD dfs_mem.
    DATA lv_insert TYPE i.
    DATA lv_delete TYPE i.
    DATA lv_replace TYPE i.
    " 记忆化搜索辅助函数
    " 若 s 和 t 都为空，则返回 0
    IF iv_i = 0 AND iv_j = 0.
      rv_res = 0.
      RETURN.
    ENDIF.
    " 若 s 为空，则返回 t 长度
    IF iv_i = 0.
      rv_res = iv_j.
      RETURN.
    ENDIF.
    " 若 t 为空，则返回 s 长度
    IF iv_j = 0.
      rv_res = iv_i.
      RETURN.
    ENDIF.
    " 若已有记录，则直接返回之
    IF ct_mem[ iv_i + 1 ][ iv_j + 1 ] <> -1.
      rv_res = ct_mem[ iv_i + 1 ][ iv_j + 1 ].
      RETURN.
    ENDIF.
    " 若两字符相等，则直接跳过此两字符
    IF char_at( iv_str = iv_s iv_k = iv_i ) = char_at( iv_str = iv_t iv_k = iv_j ).
      rv_res = dfs_mem( EXPORTING iv_s = iv_s iv_t = iv_t iv_i = iv_i - 1 iv_j = iv_j - 1 CHANGING ct_mem = ct_mem ).
      RETURN.
    ENDIF.
    " 最少编辑步数 = 插入、删除、替换这三种操作的最少编辑步数 + 1
    lv_insert = dfs_mem( EXPORTING iv_s = iv_s iv_t = iv_t iv_i = iv_i iv_j = iv_j - 1 CHANGING ct_mem = ct_mem ).
    lv_delete = dfs_mem( EXPORTING iv_s = iv_s iv_t = iv_t iv_i = iv_i - 1 iv_j = iv_j CHANGING ct_mem = ct_mem ).
    lv_replace = dfs_mem( EXPORTING iv_s = iv_s iv_t = iv_t iv_i = iv_i - 1 iv_j = iv_j - 1
                          CHANGING ct_mem = ct_mem ).
    " 记录并返回最少编辑步数
    IF lv_insert < lv_delete AND lv_insert < lv_replace.
      ct_mem[ iv_i + 1 ][ iv_j + 1 ] = lv_insert + 1.
    ELSEIF lv_delete < lv_replace.
      ct_mem[ iv_i + 1 ][ iv_j + 1 ] = lv_delete + 1.
    ELSE.
      ct_mem[ iv_i + 1 ][ iv_j + 1 ] = lv_replace + 1.
    ENDIF.
    rv_res = ct_mem[ iv_i + 1 ][ iv_j + 1 ].
  ENDMETHOD.

  METHOD edit_distance_dfs_mem.
    " 编辑距离：记忆化搜索
    rv_res = dfs_mem( EXPORTING iv_s = iv_s iv_t = iv_t iv_i = iv_i iv_j = iv_j CHANGING ct_mem = ct_mem ).
  ENDMETHOD.

  METHOD edit_distance_dp.
    DATA lt_dp TYPE ty_mat.
    DATA lt_row TYPE ty_row.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA(lv_n) = strlen( iv_s ).
    DATA(lv_m) = strlen( iv_t ).
    " 编辑距离：动态规划
    DO lv_n + 1 TIMES.
      CLEAR lt_row.
      DO lv_m + 1 TIMES.
        APPEND 0 TO lt_row.
      ENDDO.
      APPEND lt_row TO lt_dp.
    ENDDO.
    " 状态转移：首行首列
    lv_i = 1.
    WHILE lv_i <= lv_n.
      lt_dp[ lv_i + 1 ][ 1 ] = lv_i.
      lv_i = lv_i + 1.
    ENDWHILE.
    lv_j = 1.
    WHILE lv_j <= lv_m.
      lt_dp[ 1 ][ lv_j + 1 ] = lv_j.
      lv_j = lv_j + 1.
    ENDWHILE.
    " 状态转移：其余行和列
    lv_i = 1.
    WHILE lv_i <= lv_n.
      lv_j = 1.
      WHILE lv_j <= lv_m.
        IF char_at( iv_str = iv_s iv_k = lv_i ) = char_at( iv_str = iv_t iv_k = lv_j ).
          " 若两字符相等，则直接跳过此两字符
          lt_dp[ lv_i + 1 ][ lv_j + 1 ] = lt_dp[ lv_i ][ lv_j ].
        ELSE.
          " 最少编辑步数 = 插入、删除、替换这三种操作的最少编辑步数 + 1
          DATA(lv_a) = lt_dp[ lv_i + 1 ][ lv_j ].
          DATA(lv_b) = lt_dp[ lv_i ][ lv_j + 1 ].
          DATA(lv_c) = lt_dp[ lv_i ][ lv_j ].
          IF lv_a < lv_b AND lv_a < lv_c.
            lt_dp[ lv_i + 1 ][ lv_j + 1 ] = lv_a + 1.
          ELSEIF lv_b < lv_c.
            lt_dp[ lv_i + 1 ][ lv_j + 1 ] = lv_b + 1.
          ELSE.
            lt_dp[ lv_i + 1 ][ lv_j + 1 ] = lv_c + 1.
          ENDIF.
        ENDIF.
        lv_j = lv_j + 1.
      ENDWHILE.
      lv_i = lv_i + 1.
    ENDWHILE.
    rv_res = lt_dp[ lv_n + 1 ][ lv_m + 1 ].
  ENDMETHOD.

  METHOD edit_distance_dp_comp.
    DATA lt_dp TYPE ty_row.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_leftup TYPE i.
    DATA lv_temp TYPE i.
    DATA(lv_n) = strlen( iv_s ).
    DATA(lv_m) = strlen( iv_t ).
    " 编辑距离：空间优化后的动态规划
    DO lv_m + 1 TIMES.
      APPEND 0 TO lt_dp.
    ENDDO.
    " 状态转移：首行
    lv_j = 1.
    WHILE lv_j <= lv_m.
      lt_dp[ lv_j + 1 ] = lv_j.
      lv_j = lv_j + 1.
    ENDWHILE.
    " 状态转移：其余行
    lv_i = 1.
    WHILE lv_i <= lv_n.
      " 状态转移：首列
      lv_leftup = lt_dp[ 1 ].  " 暂存 dp[i-1, j-1]
      lt_dp[ 1 ] = lt_dp[ 1 ] + 1.
      " 状态转移：其余列
      lv_j = 1.
      WHILE lv_j <= lv_m.
        lv_temp = lt_dp[ lv_j + 1 ].
        IF char_at( iv_str = iv_s iv_k = lv_i ) = char_at( iv_str = iv_t iv_k = lv_j ).
          " 若两字符相等，则直接跳过此两字符
          lt_dp[ lv_j + 1 ] = lv_leftup.
        ELSE.
          " 最少编辑步数 = 插入、删除、替换这三种操作的最少编辑步数 + 1
          DATA(lv_a) = lt_dp[ lv_j ].
          DATA(lv_b) = lt_dp[ lv_j + 1 ].
          IF lv_a < lv_b AND lv_a < lv_leftup.
            lt_dp[ lv_j + 1 ] = lv_a + 1.
          ELSEIF lv_b < lv_leftup.
            lt_dp[ lv_j + 1 ] = lv_b + 1.
          ELSE.
            lt_dp[ lv_j + 1 ] = lv_leftup + 1.
          ENDIF.
        ENDIF.
        lv_leftup = lv_temp.  " 更新为下一轮的 dp[i-1, j-1]
        lv_j = lv_j + 1.
      ENDWHILE.
      lv_i = lv_i + 1.
    ENDWHILE.
    rv_res = lt_dp[ lv_m + 1 ].
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA(lv_s) = `bag`.
  DATA(lv_t) = `pack`.

  " 暴力搜索
  DATA(lv_res) = lcl_edit_distance=>edit_distance_dfs( iv_s = lv_s iv_t = lv_t
                                                       iv_i = strlen( lv_s ) iv_j = strlen( lv_t ) ).
  WRITE / |将 { lv_s } 更改为 { lv_t } 最少需要编辑 { lv_res } 步|.

  " 记忆化搜索
  DATA lt_mem TYPE lcl_edit_distance=>ty_mat.
  DATA lt_row TYPE lcl_edit_distance=>ty_row.
  DO strlen( lv_s ) + 1 TIMES.
    CLEAR lt_row.
    DO strlen( lv_t ) + 1 TIMES.
      APPEND -1 TO lt_row.
    ENDDO.
    APPEND lt_row TO lt_mem.
  ENDDO.
  lv_res = lcl_edit_distance=>edit_distance_dfs_mem( EXPORTING iv_s = lv_s iv_t = lv_t
                                                     iv_i = strlen( lv_s ) iv_j = strlen( lv_t )
                                                     CHANGING ct_mem = lt_mem ).
  WRITE / |将 { lv_s } 更改为 { lv_t } 最少需要编辑 { lv_res } 步|.

  " 动态规划
  lv_res = lcl_edit_distance=>edit_distance_dp( iv_s = lv_s iv_t = lv_t ).
  WRITE / |将 { lv_s } 更改为 { lv_t } 最少需要编辑 { lv_res } 步|.

  " 空间优化后的动态规划
  lv_res = lcl_edit_distance=>edit_distance_dp_comp( iv_s = lv_s iv_t = lv_t ).
  WRITE / |将 { lv_s } 更改为 { lv_t } 最少需要编辑 { lv_res } 步|.
