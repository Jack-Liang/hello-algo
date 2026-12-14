" File: heap_sort.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_heap_sort.

" 堆排序（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_heap_sort DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 堆排序
    CLASS-METHODS heap_sort
      CHANGING ct_nums TYPE ty_ints.

  PRIVATE SECTION.
    " 堆的长度为 n ，从节点 i 开始，从顶至底堆化
    CLASS-METHODS sift_down
      IMPORTING iv_n TYPE i
                iv_i TYPE i
      CHANGING ct_nums TYPE ty_ints.

    " 交换元素
    CLASS-METHODS swap
      IMPORTING iv_i TYPE i
                iv_j TYPE i
      CHANGING ct_nums TYPE ty_ints.
ENDCLASS.


CLASS lcl_heap_sort IMPLEMENTATION.

  METHOD swap.
    DATA lv_tmp TYPE i.
    lv_tmp = ct_nums[ iv_i ].
    ct_nums[ iv_i ] = ct_nums[ iv_j ].
    ct_nums[ iv_j ] = lv_tmp.
  ENDMETHOD.

  METHOD sift_down.
    DATA lv_i TYPE i.
    DATA lv_l TYPE i.
    DATA lv_r TYPE i.
    DATA lv_ma TYPE i.
    lv_i = iv_i.
    " 堆的长度为 n ，从节点 i 开始，从顶至底堆化
    WHILE lv_i <= iv_n.
      " 判断节点 i, l, r 中值最大的节点，记为 ma
      " 数组下标从 1 开始，左子节点下标为 2i，右子节点下标为 2i + 1
      lv_l = 2 * lv_i.
      lv_r = 2 * lv_i + 1.
      lv_ma = lv_i.
      IF lv_l <= iv_n AND ct_nums[ lv_l ] > ct_nums[ lv_ma ].
        lv_ma = lv_l.
      ENDIF.
      IF lv_r <= iv_n AND ct_nums[ lv_r ] > ct_nums[ lv_ma ].
        lv_ma = lv_r.
      ENDIF.
      " 若节点 i 最大或索引 l, r 越界，则无须继续堆化，跳出
      IF lv_ma = lv_i.
        EXIT.
      ENDIF.
      " 交换两节点
      swap( EXPORTING iv_i = lv_i iv_j = lv_ma CHANGING ct_nums = ct_nums ).
      " 循环向下堆化
      lv_i = lv_ma.
    ENDWHILE.
  ENDMETHOD.

  METHOD heap_sort.
    DATA lv_i TYPE i.
    DATA(lv_n) = lines( ct_nums ).
    " 堆排序
    " 建堆操作：堆化除叶节点以外的其他所有节点
    lv_i = lv_n DIV 2.
    WHILE lv_i >= 1.
      sift_down( EXPORTING iv_n = lv_n iv_i = lv_i CHANGING ct_nums = ct_nums ).
      lv_i = lv_i - 1.
    ENDWHILE.
    " 从堆中提取最大元素，循环 n-1 轮
    lv_i = lv_n.
    WHILE lv_i >= 2.
      " 交换根节点与最右叶节点（交换首元素与尾元素）
      swap( EXPORTING iv_i = 1 iv_j = lv_i CHANGING ct_nums = ct_nums ).
      " 以根节点为起点，从顶至底进行堆化
      sift_down( EXPORTING iv_n = lv_i - 1 iv_i = 1 CHANGING ct_nums = ct_nums ).
      lv_i = lv_i - 1.
    ENDWHILE.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_nums TYPE lcl_heap_sort=>ty_ints.
  lt_nums = VALUE #( ( 4 ) ( 1 ) ( 3 ) ( 1 ) ( 5 ) ( 2 ) ).
  lcl_heap_sort=>heap_sort( CHANGING ct_nums = lt_nums ).
  WRITE / |堆排序完成后 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums ) }|.
