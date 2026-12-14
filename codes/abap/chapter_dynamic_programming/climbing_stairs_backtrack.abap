" File: climbing_stairs_backtrack.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_climbing_stairs_backtrack.

" 爬楼梯：回溯（从第 0 阶开始爬，与 Python 版一致）
CLASS lcl_climbing_stairs_backtrack DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 爬楼梯：回溯
    CLASS-METHODS climbing_stairs_backtrack
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.

  PRIVATE SECTION.
    " 回溯
    CLASS-METHODS backtrack
      IMPORTING it_choices TYPE ty_ints
                iv_state TYPE i
                iv_n TYPE i
      CHANGING cv_res TYPE i.
ENDCLASS.


CLASS lcl_climbing_stairs_backtrack IMPLEMENTATION.

  METHOD backtrack.
    DATA lv_choice TYPE i.
    " 回溯
    " 当爬到第 n 阶时，方案数量加 1
    IF iv_state = iv_n.
      cv_res = cv_res + 1.
    ENDIF.
    " 遍历所有选择
    LOOP AT it_choices INTO lv_choice.
      " 剪枝：不允许越过第 n 阶
      IF iv_state + lv_choice > iv_n.
        CONTINUE.
      ENDIF.
      " 尝试：做出选择，更新状态
      backtrack( EXPORTING it_choices = it_choices iv_state = iv_state + lv_choice iv_n = iv_n
                 CHANGING cv_res = cv_res ).
      " 回退
    ENDLOOP.
  ENDMETHOD.

  METHOD climbing_stairs_backtrack.
    DATA lt_choices TYPE ty_ints.  " 可选择向上爬 1 阶或 2 阶
    DATA lv_state TYPE i.          " 从第 0 阶开始爬
    " 爬楼梯：回溯
    APPEND 1 TO lt_choices.
    APPEND 2 TO lt_choices.
    backtrack( EXPORTING it_choices = lt_choices iv_state = lv_state iv_n = iv_n CHANGING cv_res = rv_res ).
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA(lv_n) = 9.

  DATA(lv_res) = lcl_climbing_stairs_backtrack=>climbing_stairs_backtrack( lv_n ).
  WRITE / |爬 { lv_n } 阶楼梯共有 { lv_res } 种方案|.
