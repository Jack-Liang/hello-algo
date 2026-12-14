" File: insertion_sort.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_insertion_sort.

" 插入排序（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_insertion_sort DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 插入排序
    CLASS-METHODS insertion_sort
      CHANGING ct_nums TYPE ty_ints.
ENDCLASS.


CLASS lcl_insertion_sort IMPLEMENTATION.

  METHOD insertion_sort.
    DATA lv_base TYPE i.
    DATA lv_j TYPE i.
    " 插入排序
    " 外循环：已排序区间为 [1, i-1]
    DO lines( ct_nums ) - 1 TIMES.
      DATA(lv_i) = sy-index + 1.
      lv_base = ct_nums[ lv_i ].
      lv_j = lv_i - 1.
      " 内循环：将 base 插入到已排序区间 [1, i-1] 中的正确位置
      WHILE lv_j >= 1 AND ct_nums[ lv_j ] > lv_base.
        ct_nums[ lv_j + 1 ] = ct_nums[ lv_j ].  " 将 nums[j] 向右移动一位
        lv_j = lv_j - 1.
      ENDWHILE.
      ct_nums[ lv_j + 1 ] = lv_base.  " 将 base 赋值到正确位置
    ENDDO.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_nums TYPE lcl_insertion_sort=>ty_ints.
  lt_nums = VALUE #( ( 4 ) ( 1 ) ( 3 ) ( 1 ) ( 5 ) ( 2 ) ).
  lcl_insertion_sort=>insertion_sort( CHANGING ct_nums = lt_nums ).
  WRITE / |插入排序完成后 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums ) }|.
