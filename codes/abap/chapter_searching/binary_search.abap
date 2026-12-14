" File: binary_search.abap
" Created Time: 2026-12-14
" Author: Jack-Liang
" Compare: index（数组下标从 1 开始，比对前将输出中“索引”的数值减 1）

REPORT zha_binary_search.

" 二分查找（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_binary_search DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 二分查找（双闭区间）
    CLASS-METHODS binary_search
      IMPORTING it_nums TYPE ty_ints
                iv_target TYPE i
      RETURNING VALUE(rv_index) TYPE i.

    " 二分查找（左闭右开区间）
    CLASS-METHODS binary_search_lcro
      IMPORTING it_nums TYPE ty_ints
                iv_target TYPE i
      RETURNING VALUE(rv_index) TYPE i.
ENDCLASS.


CLASS lcl_binary_search IMPLEMENTATION.

  METHOD binary_search.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_m TYPE i.
    " 二分查找（双闭区间）
    " 初始化双闭区间 [1, n] ，即 i, j 分别指向数组首元素、尾元素（数组下标从 1 开始）
    lv_i = 1.
    lv_j = lines( it_nums ).
    " 循环，当搜索区间为空时跳出（当 i > j 时为空）
    WHILE lv_i <= lv_j.
      " 计算中点索引 m
      lv_m = ( lv_i + lv_j ) DIV 2.
      IF it_nums[ lv_m ] < iv_target.
        lv_i = lv_m + 1.  " 此情况说明 target 在区间 [m+1, j] 中
      ELSEIF it_nums[ lv_m ] > iv_target.
        lv_j = lv_m - 1.  " 此情况说明 target 在区间 [i, m-1] 中
      ELSE.
        rv_index = lv_m.  " 找到目标元素，返回其索引
        RETURN.
      ENDIF.
    ENDWHILE.
    " 未找到目标元素，返回 -1（-1 是“未找到”的标志值，不是数组下标）
    rv_index = -1.
  ENDMETHOD.

  METHOD binary_search_lcro.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_m TYPE i.
    " 二分查找（左闭右开区间）
    " 初始化左闭右开区间 [1, n+1) ，即 i, j 分别指向数组首元素、尾元素+1（数组下标从 1 开始）
    lv_i = 1.
    lv_j = lines( it_nums ) + 1.
    " 循环，当搜索区间为空时跳出（当 i = j 时为空）
    WHILE lv_i < lv_j.
      " 计算中点索引 m
      lv_m = ( lv_i + lv_j ) DIV 2.
      IF it_nums[ lv_m ] < iv_target.
        lv_i = lv_m + 1.  " 此情况说明 target 在区间 [m+1, j) 中
      ELSEIF it_nums[ lv_m ] > iv_target.
        lv_j = lv_m.  " 此情况说明 target 在区间 [i, m) 中
      ELSE.
        rv_index = lv_m.  " 找到目标元素，返回其索引
        RETURN.
      ENDIF.
    ENDWHILE.
    " 未找到目标元素，返回 -1（-1 是“未找到”的标志值，不是数组下标）
    rv_index = -1.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_nums TYPE lcl_binary_search=>ty_ints.
  lt_nums = VALUE #( ( 1 ) ( 3 ) ( 6 ) ( 8 ) ( 12 ) ( 15 ) ( 23 ) ( 26 ) ( 31 ) ( 35 ) ).
  DATA lv_target TYPE i.
  lv_target = 6.
  DATA lv_index TYPE i.

  " 二分查找（双闭区间）
  lv_index = lcl_binary_search=>binary_search( it_nums = lt_nums iv_target = lv_target ).
  WRITE / |目标元素 6 的索引 =  { lv_index }|.

  " 二分查找（左闭右开区间）
  lv_index = lcl_binary_search=>binary_search_lcro( it_nums = lt_nums iv_target = lv_target ).
  WRITE / |目标元素 6 的索引 =  { lv_index }|.
