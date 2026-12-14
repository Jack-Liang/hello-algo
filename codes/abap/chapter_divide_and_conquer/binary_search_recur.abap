" File: binary_search_recur.abap
" Created Time: 2026-12-14
" Author: Jack-Liang
" Compare: index（数组下标从 1 开始，比对前将输出中“索引”的数值减 1）

REPORT zha_binary_search_recur.

" 二分查找（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_binary_search_recur DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 二分查找
    CLASS-METHODS binary_search
      IMPORTING it_nums TYPE ty_ints
                iv_target TYPE i
      RETURNING VALUE(rv_index) TYPE i.

  PRIVATE SECTION.
    " 二分查找：问题 f(i, j)
    CLASS-METHODS dfs
      IMPORTING it_nums TYPE ty_ints
                iv_target TYPE i
                iv_i TYPE i
                iv_j TYPE i
      RETURNING VALUE(rv_index) TYPE i.
ENDCLASS.


CLASS lcl_binary_search_recur IMPLEMENTATION.

  METHOD dfs.
    DATA lv_m TYPE i.
    " 二分查找：问题 f(i, j)
    " 若区间为空，代表无目标元素，则返回 -1（-1 是“未找到”的标志值，不是数组下标）
    IF iv_i > iv_j.
      rv_index = -1.
      RETURN.
    ENDIF.
    " 计算中点索引 m
    lv_m = ( iv_i + iv_j ) DIV 2.
    IF it_nums[ lv_m ] < iv_target.
      " 递归子问题 f(m+1, j)
      rv_index = dfs( it_nums = it_nums iv_target = iv_target iv_i = lv_m + 1 iv_j = iv_j ).
    ELSEIF it_nums[ lv_m ] > iv_target.
      " 递归子问题 f(i, m-1)
      rv_index = dfs( it_nums = it_nums iv_target = iv_target iv_i = iv_i iv_j = lv_m - 1 ).
    ELSE.
      " 找到目标元素，返回其索引
      rv_index = lv_m.
    ENDIF.
  ENDMETHOD.

  METHOD binary_search.
    " 二分查找
    " 求解问题 f(1, n)
    rv_index = dfs( it_nums = it_nums iv_target = iv_target iv_i = 1 iv_j = lines( it_nums ) ).
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lv_target TYPE i.
  lv_target = 6.
  DATA lt_nums TYPE lcl_binary_search_recur=>ty_ints.
  lt_nums = VALUE #( ( 1 ) ( 3 ) ( 6 ) ( 8 ) ( 12 ) ( 15 ) ( 23 ) ( 26 ) ( 31 ) ( 35 ) ).

  " 二分查找（双闭区间）
  DATA(lv_index) = lcl_binary_search_recur=>binary_search( it_nums = lt_nums iv_target = lv_target ).
  WRITE / |目标元素 6 的索引 =  { lv_index }|.
