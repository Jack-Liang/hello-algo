" File: binary_search_insertion.abap
" Created Time: 2026-12-14
" Author: Jack-Liang
" Compare: index（数组下标从 1 开始，比对前将输出中“索引”的数值减 1）

REPORT zha_binary_search_insert.

" 二分查找插入点（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_binary_search_insertion DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 二分查找插入点（无重复元素）
    CLASS-METHODS binary_search_insertion_simple
      IMPORTING it_nums TYPE ty_ints
                iv_target TYPE i
      RETURNING VALUE(rv_index) TYPE i.

    " 二分查找插入点（存在重复元素）
    CLASS-METHODS binary_search_insertion
      IMPORTING it_nums TYPE ty_ints
                iv_target TYPE i
      RETURNING VALUE(rv_index) TYPE i.
ENDCLASS.


CLASS lcl_binary_search_insertion IMPLEMENTATION.

  METHOD binary_search_insertion_simple.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_m TYPE i.
    " 二分查找插入点（无重复元素）
    " 初始化双闭区间 [1, n]（数组下标从 1 开始）
    lv_i = 1.
    lv_j = lines( it_nums ).
    WHILE lv_i <= lv_j.
      " 计算中点索引 m
      lv_m = ( lv_i + lv_j ) DIV 2.
      IF it_nums[ lv_m ] < iv_target.
        lv_i = lv_m + 1.  " target 在区间 [m+1, j] 中
      ELSEIF it_nums[ lv_m ] > iv_target.
        lv_j = lv_m - 1.  " target 在区间 [i, m-1] 中
      ELSE.
        rv_index = lv_m.  " 找到 target ，返回插入点 m
        RETURN.
      ENDIF.
    ENDWHILE.
    " 未找到 target ，返回插入点 i
    rv_index = lv_i.
  ENDMETHOD.

  METHOD binary_search_insertion.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_m TYPE i.
    " 二分查找插入点（存在重复元素）
    " 初始化双闭区间 [1, n]（数组下标从 1 开始）
    lv_i = 1.
    lv_j = lines( it_nums ).
    WHILE lv_i <= lv_j.
      " 计算中点索引 m
      lv_m = ( lv_i + lv_j ) DIV 2.
      IF it_nums[ lv_m ] < iv_target.
        lv_i = lv_m + 1.  " target 在区间 [m+1, j] 中
      ELSEIF it_nums[ lv_m ] > iv_target.
        lv_j = lv_m - 1.  " target 在区间 [i, m-1] 中
      ELSE.
        lv_j = lv_m - 1.  " 最右一个小于 target 的元素在区间 [i, m-1] 中
      ENDIF.
    ENDWHILE.
    " 返回插入点 i
    rv_index = lv_i.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_nums TYPE lcl_binary_search_insertion=>ty_ints.
  DATA lv_index TYPE i.

  " 无重复元素的数组
  lt_nums = VALUE #( ( 1 ) ( 3 ) ( 6 ) ( 8 ) ( 12 ) ( 15 ) ( 23 ) ( 26 ) ( 31 ) ( 35 ) ).
  SKIP 1.
  WRITE / |数组 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums ) }|.
  " 二分查找插入点
  lv_index = lcl_binary_search_insertion=>binary_search_insertion_simple( it_nums = lt_nums iv_target = 6 ).
  WRITE / |元素 6 的插入点的索引为 { lv_index }|.
  lv_index = lcl_binary_search_insertion=>binary_search_insertion_simple( it_nums = lt_nums iv_target = 9 ).
  WRITE / |元素 9 的插入点的索引为 { lv_index }|.

  " 包含重复元素的数组
  lt_nums = VALUE #( ( 1 ) ( 3 ) ( 6 ) ( 6 ) ( 6 ) ( 6 ) ( 6 ) ( 10 ) ( 12 ) ( 15 ) ).
  SKIP 1.
  WRITE / |数组 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums ) }|.
  " 二分查找插入点
  lv_index = lcl_binary_search_insertion=>binary_search_insertion( it_nums = lt_nums iv_target = 2 ).
  WRITE / |元素 2 的插入点的索引为 { lv_index }|.
  lv_index = lcl_binary_search_insertion=>binary_search_insertion( it_nums = lt_nums iv_target = 6 ).
  WRITE / |元素 6 的插入点的索引为 { lv_index }|.
  lv_index = lcl_binary_search_insertion=>binary_search_insertion( it_nums = lt_nums iv_target = 20 ).
  WRITE / |元素 20 的插入点的索引为 { lv_index }|.
