" File: selection_sort.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_selection_sort.

" 选择排序（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_selection_sort DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 选择排序
    CLASS-METHODS selection_sort
      CHANGING ct_nums TYPE ty_ints.
ENDCLASS.


CLASS lcl_selection_sort IMPLEMENTATION.

  METHOD selection_sort.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_k TYPE i.
    DATA lv_tmp TYPE i.
    DATA(lv_n) = lines( ct_nums ).
    " 选择排序
    " 外循环：未排序区间为 [i, n]
    DO lv_n - 1 TIMES.
      lv_i = sy-index.
      " 内循环：找到未排序区间内的最小元素
      lv_k = lv_i.
      lv_j = lv_i + 1.
      WHILE lv_j <= lv_n.
        IF ct_nums[ lv_j ] < ct_nums[ lv_k ].
          lv_k = lv_j.  " 记录最小元素的索引
        ENDIF.
        lv_j = lv_j + 1.
      ENDWHILE.
      " 将该最小元素与未排序区间的首个元素交换
      lv_tmp = ct_nums[ lv_i ].
      ct_nums[ lv_i ] = ct_nums[ lv_k ].
      ct_nums[ lv_k ] = lv_tmp.
    ENDDO.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_nums TYPE lcl_selection_sort=>ty_ints.
  lt_nums = VALUE #( ( 4 ) ( 1 ) ( 3 ) ( 1 ) ( 5 ) ( 2 ) ).
  lcl_selection_sort=>selection_sort( CHANGING ct_nums = lt_nums ).
  WRITE / |选择排序完成后 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums ) }|.
