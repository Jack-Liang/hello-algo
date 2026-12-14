" File: n_queens.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_n_queens.

" n 皇后（行列下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_n_queens DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_cells TYPE STANDARD TABLE OF string WITH EMPTY KEY.
    TYPES ty_board TYPE STANDARD TABLE OF ty_cells WITH EMPTY KEY.
    TYPES ty_boards TYPE STANDARD TABLE OF ty_board WITH EMPTY KEY.
    TYPES ty_bools TYPE STANDARD TABLE OF abap_bool WITH EMPTY KEY.

    " 求解 n 皇后
    CLASS-METHODS n_queens
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rt_res) TYPE ty_boards.

  PRIVATE SECTION.
    " 回溯算法：n 皇后
    CLASS-METHODS backtrack
      IMPORTING iv_row TYPE i
                iv_n TYPE i
      CHANGING ct_state TYPE ty_board
               ct_res TYPE ty_boards
               ct_cols TYPE ty_bools
               ct_diags1 TYPE ty_bools
               ct_diags2 TYPE ty_bools.
ENDCLASS.


CLASS lcl_n_queens IMPLEMENTATION.

  METHOD backtrack.
    DATA lv_col TYPE i.
    DATA lv_diag1 TYPE i.
    DATA lv_diag2 TYPE i.
    DATA lt_row TYPE ty_cells.
    " 回溯算法：n 皇后
    " 当放置完所有行时，记录解
    IF iv_row > iv_n.
      APPEND ct_state TO ct_res.
      RETURN.
    ENDIF.
    " 遍历所有列
    DO iv_n TIMES.
      lv_col = sy-index.
      " 计算该格子对应的主对角线和次对角线（数组下标从 1 开始）
      lv_diag1 = iv_row - lv_col + iv_n.
      lv_diag2 = iv_row + lv_col - 1.
      " 剪枝：不允许该格子所在列、主对角线、次对角线上存在皇后
      IF ct_cols[ lv_col ] = abap_false AND ct_diags1[ lv_diag1 ] = abap_false AND ct_diags2[ lv_diag2 ] = abap_false.
        " 尝试：将皇后放置在该格子
        lt_row = ct_state[ iv_row ].
        lt_row[ lv_col ] = `Q`.
        ct_state[ iv_row ] = lt_row.
        ct_cols[ lv_col ] = abap_true.
        ct_diags1[ lv_diag1 ] = abap_true.
        ct_diags2[ lv_diag2 ] = abap_true.
        " 放置下一行
        backtrack( EXPORTING iv_row = iv_row + 1 iv_n = iv_n
                   CHANGING ct_state = ct_state ct_res = ct_res
                            ct_cols = ct_cols ct_diags1 = ct_diags1 ct_diags2 = ct_diags2 ).
        " 回退：将该格子恢复为空位
        lt_row = ct_state[ iv_row ].
        lt_row[ lv_col ] = `#`.
        ct_state[ iv_row ] = lt_row.
        ct_cols[ lv_col ] = abap_false.
        ct_diags1[ lv_diag1 ] = abap_false.
        ct_diags2[ lv_diag2 ] = abap_false.
      ENDIF.
    ENDDO.
  ENDMETHOD.

  METHOD n_queens.
    DATA lt_state TYPE ty_board.
    DATA lt_row TYPE ty_cells.
    DATA lv_i TYPE i.
    DATA lt_cols TYPE ty_bools.      " 记录列是否有皇后
    DATA lt_diags1 TYPE ty_bools.    " 记录主对角线上是否有皇后
    DATA lt_diags2 TYPE ty_bools.    " 记录次对角线上是否有皇后
    " 求解 n 皇后
    " 初始化 n*n 大小的棋盘，其中 'Q' 代表皇后，'#' 代表空位
    DO iv_n TIMES.
      CLEAR lt_row.
      DO iv_n TIMES.
        APPEND `#` TO lt_row.
      ENDDO.
      APPEND lt_row TO lt_state.
    ENDDO.
    DO iv_n TIMES.
      APPEND abap_false TO lt_cols.
    ENDDO.
    DO 2 * iv_n - 1 TIMES.
      APPEND abap_false TO lt_diags1.
      APPEND abap_false TO lt_diags2.
    ENDDO.
    backtrack( EXPORTING iv_row = 1 iv_n = iv_n
               CHANGING ct_state = lt_state ct_res = rt_res
                        ct_cols = lt_cols ct_diags1 = lt_diags1 ct_diags2 = lt_diags2 ).
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA(lv_n) = 4.
  DATA(lt_res) = lcl_n_queens=>n_queens( lv_n ).

  WRITE / |输入棋盘长宽为 { lv_n }|.
  WRITE / |皇后放置方案共有 { lines( lt_res ) } 种|.
  DATA lt_board TYPE lcl_n_queens=>ty_board.
  DATA lt_row TYPE lcl_n_queens=>ty_cells.
  LOOP AT lt_res INTO lt_board.
    WRITE / `--------------------`.
    LOOP AT lt_board INTO lt_row.
      WRITE / zcl_hello_algo_print_util=>strs_to_string( lt_row ).
    ENDLOOP.
  ENDLOOP.
