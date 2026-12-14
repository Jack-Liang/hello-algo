" File: quick_sort.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_quick_sort.

" 快速排序类（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_quick_sort DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 哨兵划分
    METHODS partition
      IMPORTING iv_left TYPE i
                iv_right TYPE i
      CHANGING ct_nums TYPE ty_ints
      RETURNING VALUE(rv_pivot) TYPE i.

    " 快速排序
    METHODS quick_sort
      IMPORTING iv_left TYPE i
                iv_right TYPE i
      CHANGING ct_nums TYPE ty_ints.

  PRIVATE SECTION.
    " 交换元素
    METHODS swap
      IMPORTING iv_i TYPE i
                iv_j TYPE i
      CHANGING ct_nums TYPE ty_ints.
ENDCLASS.


CLASS lcl_quick_sort IMPLEMENTATION.

  METHOD swap.
    DATA lv_tmp TYPE i.
    lv_tmp = ct_nums[ iv_i ].
    ct_nums[ iv_i ] = ct_nums[ iv_j ].
    ct_nums[ iv_j ] = lv_tmp.
  ENDMETHOD.

  METHOD partition.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    " 哨兵划分
    " 以 nums[left] 为基准数
    lv_i = iv_left.
    lv_j = iv_right.
    WHILE lv_i < lv_j.
      WHILE lv_i < lv_j AND ct_nums[ lv_j ] >= ct_nums[ iv_left ].
        lv_j = lv_j - 1.  " 从右向左找首个小于基准数的元素
      ENDWHILE.
      WHILE lv_i < lv_j AND ct_nums[ lv_i ] <= ct_nums[ iv_left ].
        lv_i = lv_i + 1.  " 从左向右找首个大于基准数的元素
      ENDWHILE.
      " 元素交换
      me->swap( EXPORTING iv_i = lv_i iv_j = lv_j CHANGING ct_nums = ct_nums ).
    ENDWHILE.
    " 将基准数交换至两子数组的分界线
    me->swap( EXPORTING iv_i = lv_i iv_j = iv_left CHANGING ct_nums = ct_nums ).
    rv_pivot = lv_i.  " 返回基准数的索引
  ENDMETHOD.

  METHOD quick_sort.
    " 快速排序
    " 子数组长度为 1 时终止递归
    IF iv_left >= iv_right.
      RETURN.
    ENDIF.
    " 哨兵划分
    DATA(lv_pivot) = me->partition( EXPORTING iv_left = iv_left iv_right = iv_right CHANGING ct_nums = ct_nums ).
    " 递归左子数组、右子数组
    me->quick_sort( EXPORTING iv_left = iv_left iv_right = lv_pivot - 1 CHANGING ct_nums = ct_nums ).
    me->quick_sort( EXPORTING iv_left = lv_pivot + 1 iv_right = iv_right CHANGING ct_nums = ct_nums ).
  ENDMETHOD.
ENDCLASS.


" 快速排序类（中位基准数优化）
CLASS lcl_quick_sort_median DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 哨兵划分（三数取中值）
    METHODS partition
      IMPORTING iv_left TYPE i
                iv_right TYPE i
      CHANGING ct_nums TYPE ty_ints
      RETURNING VALUE(rv_pivot) TYPE i.

    " 快速排序
    METHODS quick_sort
      IMPORTING iv_left TYPE i
                iv_right TYPE i
      CHANGING ct_nums TYPE ty_ints.

  PRIVATE SECTION.
    " 选取三个候选元素的中位数
    METHODS median_three
      IMPORTING iv_left TYPE i
                iv_mid TYPE i
                iv_right TYPE i
      CHANGING ct_nums TYPE ty_ints
      RETURNING VALUE(rv_median) TYPE i.

    " 交换元素
    METHODS swap
      IMPORTING iv_i TYPE i
                iv_j TYPE i
      CHANGING ct_nums TYPE ty_ints.
ENDCLASS.


CLASS lcl_quick_sort_median IMPLEMENTATION.

  METHOD median_three.
    DATA lv_l TYPE i.
    DATA lv_m TYPE i.
    DATA lv_r TYPE i.
    " 选取三个候选元素的中位数
    lv_l = ct_nums[ iv_left ].
    lv_m = ct_nums[ iv_mid ].
    lv_r = ct_nums[ iv_right ].
    IF ( lv_l <= lv_m AND lv_m <= lv_r ) OR ( lv_r <= lv_m AND lv_m <= lv_l ).
      rv_median = iv_mid.  " m 在 l 和 r 之间
      RETURN.
    ENDIF.
    IF ( lv_m <= lv_l AND lv_l <= lv_r ) OR ( lv_r <= lv_l AND lv_l <= lv_m ).
      rv_median = iv_left.  " l 在 m 和 r 之间
      RETURN.
    ENDIF.
    rv_median = iv_right.
  ENDMETHOD.

  METHOD swap.
    DATA lv_tmp TYPE i.
    lv_tmp = ct_nums[ iv_i ].
    ct_nums[ iv_i ] = ct_nums[ iv_j ].
    ct_nums[ iv_j ] = lv_tmp.
  ENDMETHOD.

  METHOD partition.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    " 哨兵划分（三数取中值）
    " 以 nums[left] 为基准数
    DATA lv_mid TYPE i.
    DATA lv_med TYPE i.
    lv_mid = ( iv_left + iv_right ) DIV 2.
    lv_med = me->median_three( EXPORTING iv_left = iv_left
                                         iv_mid = lv_mid
                                         iv_right = iv_right
                               CHANGING ct_nums = ct_nums ).
    " 将中位数交换至数组最左端
    me->swap( EXPORTING iv_i = iv_left iv_j = lv_med CHANGING ct_nums = ct_nums ).
    " 以 nums[left] 为基准数
    lv_i = iv_left.
    lv_j = iv_right.
    WHILE lv_i < lv_j.
      WHILE lv_i < lv_j AND ct_nums[ lv_j ] >= ct_nums[ iv_left ].
        lv_j = lv_j - 1.  " 从右向左找首个小于基准数的元素
      ENDWHILE.
      WHILE lv_i < lv_j AND ct_nums[ lv_i ] <= ct_nums[ iv_left ].
        lv_i = lv_i + 1.  " 从左向右找首个大于基准数的元素
      ENDWHILE.
      " 元素交换
      me->swap( EXPORTING iv_i = lv_i iv_j = lv_j CHANGING ct_nums = ct_nums ).
    ENDWHILE.
    " 将基准数交换至两子数组的分界线
    me->swap( EXPORTING iv_i = lv_i iv_j = iv_left CHANGING ct_nums = ct_nums ).
    rv_pivot = lv_i.  " 返回基准数的索引
  ENDMETHOD.

  METHOD quick_sort.
    " 快速排序
    " 子数组长度为 1 时终止递归
    IF iv_left >= iv_right.
      RETURN.
    ENDIF.
    " 哨兵划分
    DATA(lv_pivot) = me->partition( EXPORTING iv_left = iv_left iv_right = iv_right CHANGING ct_nums = ct_nums ).
    " 递归左子数组、右子数组
    me->quick_sort( EXPORTING iv_left = iv_left iv_right = lv_pivot - 1 CHANGING ct_nums = ct_nums ).
    me->quick_sort( EXPORTING iv_left = lv_pivot + 1 iv_right = iv_right CHANGING ct_nums = ct_nums ).
  ENDMETHOD.
ENDCLASS.


" 快速排序类（递归深度优化）
CLASS lcl_quick_sort_tail_call DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 哨兵划分
    METHODS partition
      IMPORTING iv_left TYPE i
                iv_right TYPE i
      CHANGING ct_nums TYPE ty_ints
      RETURNING VALUE(rv_pivot) TYPE i.

    " 快速排序（递归深度优化）
    METHODS quick_sort
      IMPORTING iv_left TYPE i
                iv_right TYPE i
      CHANGING ct_nums TYPE ty_ints.

  PRIVATE SECTION.
    " 交换元素
    METHODS swap
      IMPORTING iv_i TYPE i
                iv_j TYPE i
      CHANGING ct_nums TYPE ty_ints.
ENDCLASS.


CLASS lcl_quick_sort_tail_call IMPLEMENTATION.

  METHOD swap.
    DATA lv_tmp TYPE i.
    lv_tmp = ct_nums[ iv_i ].
    ct_nums[ iv_i ] = ct_nums[ iv_j ].
    ct_nums[ iv_j ] = lv_tmp.
  ENDMETHOD.

  METHOD partition.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    " 哨兵划分
    " 以 nums[left] 为基准数
    lv_i = iv_left.
    lv_j = iv_right.
    WHILE lv_i < lv_j.
      WHILE lv_i < lv_j AND ct_nums[ lv_j ] >= ct_nums[ iv_left ].
        lv_j = lv_j - 1.  " 从右向左找首个小于基准数的元素
      ENDWHILE.
      WHILE lv_i < lv_j AND ct_nums[ lv_i ] <= ct_nums[ iv_left ].
        lv_i = lv_i + 1.  " 从左向右找首个大于基准数的元素
      ENDWHILE.
      " 元素交换
      me->swap( EXPORTING iv_i = lv_i iv_j = lv_j CHANGING ct_nums = ct_nums ).
    ENDWHILE.
    " 将基准数交换至两子数组的分界线
    me->swap( EXPORTING iv_i = lv_i iv_j = iv_left CHANGING ct_nums = ct_nums ).
    rv_pivot = lv_i.  " 返回基准数的索引
  ENDMETHOD.

  METHOD quick_sort.
    DATA lv_left TYPE i.
    DATA lv_right TYPE i.
    " 快速排序（递归深度优化）
    " 子数组长度为 1 时终止
    lv_left = iv_left.
    lv_right = iv_right.
    WHILE lv_left < lv_right.
      " 哨兵划分操作
      DATA(lv_pivot) = me->partition( EXPORTING iv_left = lv_left iv_right = lv_right CHANGING ct_nums = ct_nums ).
      " 对两个子数组中较短的那个执行快速排序
      IF lv_pivot - lv_left < lv_right - lv_pivot.
        me->quick_sort( EXPORTING iv_left = lv_left iv_right = lv_pivot - 1 CHANGING ct_nums = ct_nums ).  " 递归排序左子数组
        lv_left = lv_pivot + 1.  " 剩余未排序区间为 [pivot + 1, right]
      ELSE.
        me->quick_sort( EXPORTING iv_left = lv_pivot + 1 iv_right = lv_right CHANGING ct_nums = ct_nums ).  " 递归排序右子数组
        lv_right = lv_pivot - 1.  " 剩余未排序区间为 [left, pivot - 1]
      ENDIF.
    ENDWHILE.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 快速排序
  DATA lt_nums TYPE lcl_quick_sort=>ty_ints.
  lt_nums = VALUE #( ( 2 ) ( 4 ) ( 1 ) ( 0 ) ( 3 ) ( 5 ) ).
  DATA(lo_qs) = NEW lcl_quick_sort( ).
  lo_qs->quick_sort( EXPORTING iv_left = 1 iv_right = lines( lt_nums ) CHANGING ct_nums = lt_nums ).
  WRITE / |快速排序完成后 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums ) }|.

  " 快速排序（中位基准数优化）
  DATA lt_nums1 TYPE lcl_quick_sort_median=>ty_ints.
  lt_nums1 = VALUE #( ( 2 ) ( 4 ) ( 1 ) ( 0 ) ( 3 ) ( 5 ) ).
  DATA(lo_qs_median) = NEW lcl_quick_sort_median( ).
  lo_qs_median->quick_sort( EXPORTING iv_left = 1 iv_right = lines( lt_nums1 ) CHANGING ct_nums = lt_nums1 ).
  WRITE / |快速排序（中位基准数优化）完成后 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums1 ) }|.

  " 快速排序（递归深度优化）
  DATA lt_nums2 TYPE lcl_quick_sort_tail_call=>ty_ints.
  lt_nums2 = VALUE #( ( 2 ) ( 4 ) ( 1 ) ( 0 ) ( 3 ) ( 5 ) ).
  DATA(lo_qs_tail) = NEW lcl_quick_sort_tail_call( ).
  lo_qs_tail->quick_sort( EXPORTING iv_left = 1 iv_right = lines( lt_nums2 ) CHANGING ct_nums = lt_nums2 ).
  WRITE / |快速排序（递归深度优化）完成后 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums2 ) }|.
