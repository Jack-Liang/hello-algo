" File: bubble_sort.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_bubble_sort.

" 冒泡排序（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_bubble_sort DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 冒泡排序
    CLASS-METHODS bubble_sort
      CHANGING ct_nums TYPE ty_ints.

    " 冒泡排序（标志优化）
    CLASS-METHODS bubble_sort_with_flag
      CHANGING ct_nums TYPE ty_ints.
ENDCLASS.


CLASS lcl_bubble_sort IMPLEMENTATION.

  METHOD bubble_sort.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_tmp TYPE i.
    DATA(lv_n) = lines( ct_nums ).
    " 冒泡排序
    " 外循环：未排序区间为 [1, i]
    lv_i = lv_n.
    WHILE lv_i >= 2.
      " 内循环：将未排序区间 [1, i] 中的最大元素交换至该区间的最右端
      lv_j = 1.
      WHILE lv_j < lv_i.
        IF ct_nums[ lv_j ] > ct_nums[ lv_j + 1 ].
          " 交换 nums[j] 与 nums[j + 1]
          lv_tmp = ct_nums[ lv_j ].
          ct_nums[ lv_j ] = ct_nums[ lv_j + 1 ].
          ct_nums[ lv_j + 1 ] = lv_tmp.
        ENDIF.
        lv_j = lv_j + 1.
      ENDWHILE.
      lv_i = lv_i - 1.
    ENDWHILE.
  ENDMETHOD.

  METHOD bubble_sort_with_flag.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_tmp TYPE i.
    DATA(lv_n) = lines( ct_nums ).
    " 冒泡排序（标志优化）
    " 外循环：未排序区间为 [1, i]
    lv_i = lv_n.
    WHILE lv_i >= 2.
      DATA(lv_flag) = abap_false.  " 初始化标志位
      " 内循环：将未排序区间 [1, i] 中的最大元素交换至该区间的最右端
      lv_j = 1.
      WHILE lv_j < lv_i.
        IF ct_nums[ lv_j ] > ct_nums[ lv_j + 1 ].
          " 交换 nums[j] 与 nums[j + 1]
          lv_tmp = ct_nums[ lv_j ].
          ct_nums[ lv_j ] = ct_nums[ lv_j + 1 ].
          ct_nums[ lv_j + 1 ] = lv_tmp.
          lv_flag = abap_true.  " 记录交换元素
        ENDIF.
        lv_j = lv_j + 1.
      ENDWHILE.
      IF lv_flag = abap_false.
        EXIT.  " 此轮“冒泡”未交换任何元素，直接跳出
      ENDIF.
      lv_i = lv_i - 1.
    ENDWHILE.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_nums TYPE lcl_bubble_sort=>ty_ints.
  lt_nums = VALUE #( ( 4 ) ( 1 ) ( 3 ) ( 1 ) ( 5 ) ( 2 ) ).
  lcl_bubble_sort=>bubble_sort( CHANGING ct_nums = lt_nums ).
  WRITE / |冒泡排序完成后 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums ) }|.

  DATA lt_nums1 TYPE lcl_bubble_sort=>ty_ints.
  lt_nums1 = VALUE #( ( 4 ) ( 1 ) ( 3 ) ( 1 ) ( 5 ) ( 2 ) ).
  lcl_bubble_sort=>bubble_sort_with_flag( CHANGING ct_nums = lt_nums1 ).
  WRITE / |冒泡排序完成后 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums1 ) }|.
