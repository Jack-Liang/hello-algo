" File: binary_search_edge.abap
" Created Time: 2026-12-14
" Author: Jack-Liang
" Compare: index（数组下标从 1 开始，比对前将输出中“索引”的数值减 1）

REPORT zha_binary_search_edge.

" 二分查找边界（数组下标从 1 开始，Python 版的索引为 0 开始）
" -1 是“未找到”的标志值，不是数组下标，输出时保持 -1 与 Python 版一致
CLASS lcl_binary_search_edge DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 二分查找最左一个 target
    CLASS-METHODS binary_search_left_edge
      IMPORTING it_nums TYPE ty_ints
                iv_target TYPE i
      RETURNING VALUE(rv_index) TYPE i.

    " 二分查找最右一个 target
    CLASS-METHODS binary_search_right_edge
      IMPORTING it_nums TYPE ty_ints
                iv_target TYPE i
      RETURNING VALUE(rv_index) TYPE i.

  PRIVATE SECTION.
    " 二分查找插入点（存在重复元素），与 binary_search_insertion 中的实现一致
    CLASS-METHODS binary_search_insertion
      IMPORTING it_nums TYPE ty_ints
                iv_target TYPE i
      RETURNING VALUE(rv_index) TYPE i.
ENDCLASS.


CLASS lcl_binary_search_edge IMPLEMENTATION.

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

  METHOD binary_search_left_edge.
    DATA lv_i TYPE i.
    " 二分查找最左一个 target
    " 等价于查找 target 的插入点
    lv_i = binary_search_insertion( it_nums = it_nums iv_target = iv_target ).
    " 未找到 target ，返回 -1（-1 是“未找到”的标志值，不是数组下标）
    IF lv_i > lines( it_nums ).
      rv_index = -1.
      RETURN.
    ENDIF.
    IF it_nums[ lv_i ] <> iv_target.
      rv_index = -1.
      RETURN.
    ENDIF.
    " 找到 target ，返回索引 i
    rv_index = lv_i.
  ENDMETHOD.

  METHOD binary_search_right_edge.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    " 二分查找最右一个 target
    " 转化为查找最左一个 target + 1
    lv_i = binary_search_insertion( it_nums = it_nums iv_target = iv_target + 1 ).
    " j 指向最右一个 target ，i 指向首个大于 target 的元素
    lv_j = lv_i - 1.
    " 未找到 target ，返回 -1（-1 是“未找到”的标志值，不是数组下标）
    IF lv_j = 0.
      rv_index = -1.
      RETURN.
    ENDIF.
    IF it_nums[ lv_j ] <> iv_target.
      rv_index = -1.
      RETURN.
    ENDIF.
    " 找到 target ，返回索引 j
    rv_index = lv_j.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_nums TYPE lcl_binary_search_edge=>ty_ints.
  DATA lv_index TYPE i.

  " 包含重复元素的数组
  lt_nums = VALUE #( ( 1 ) ( 3 ) ( 6 ) ( 6 ) ( 6 ) ( 6 ) ( 6 ) ( 10 ) ( 12 ) ( 15 ) ).
  SKIP 1.
  WRITE / |数组 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums ) }|.

  " 二分查找左边界和右边界
  lv_index = lcl_binary_search_edge=>binary_search_left_edge( it_nums = lt_nums iv_target = 6 ).
  WRITE / |最左一个元素 6 的索引为 { lv_index }|.
  lv_index = lcl_binary_search_edge=>binary_search_right_edge( it_nums = lt_nums iv_target = 6 ).
  WRITE / |最右一个元素 6 的索引为 { lv_index }|.
  lv_index = lcl_binary_search_edge=>binary_search_left_edge( it_nums = lt_nums iv_target = 7 ).
  WRITE / |最左一个元素 7 的索引为 { lv_index }|.
  lv_index = lcl_binary_search_edge=>binary_search_right_edge( it_nums = lt_nums iv_target = 7 ).
  WRITE / |最右一个元素 7 的索引为 { lv_index }|.
