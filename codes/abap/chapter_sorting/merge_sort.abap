" File: merge_sort.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_merge_sort.

" 归并排序（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_merge_sort DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 合并左子数组和右子数组
    CLASS-METHODS merge
      IMPORTING iv_left TYPE i
                iv_mid TYPE i
                iv_right TYPE i
      CHANGING ct_nums TYPE ty_ints.

    " 归并排序
    CLASS-METHODS merge_sort
      IMPORTING iv_left TYPE i
                iv_right TYPE i
      CHANGING ct_nums TYPE ty_ints.
ENDCLASS.


CLASS lcl_merge_sort IMPLEMENTATION.

  METHOD merge.
    DATA lt_tmp TYPE ty_ints.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_k TYPE i.
    " 合并左子数组和右子数组
    " 左子数组区间为 [left, mid], 右子数组区间为 [mid+1, right]
    " 创建一个临时数组 tmp ，用于存放合并后的结果
    DO iv_right - iv_left + 1 TIMES.
      APPEND 0 TO lt_tmp.
    ENDDO.
    " 初始化左子数组和右子数组的起始索引
    lv_i = iv_left.
    lv_j = iv_mid + 1.
    lv_k = 1.
    " 当左右子数组都还有元素时，进行比较并将较小的元素复制到临时数组中
    WHILE lv_i <= iv_mid AND lv_j <= iv_right.
      IF ct_nums[ lv_i ] <= ct_nums[ lv_j ].
        lt_tmp[ lv_k ] = ct_nums[ lv_i ].
        lv_i = lv_i + 1.
      ELSE.
        lt_tmp[ lv_k ] = ct_nums[ lv_j ].
        lv_j = lv_j + 1.
      ENDIF.
      lv_k = lv_k + 1.
    ENDWHILE.
    " 将左子数组和右子数组的剩余元素复制到临时数组中
    WHILE lv_i <= iv_mid.
      lt_tmp[ lv_k ] = ct_nums[ lv_i ].
      lv_i = lv_i + 1.
      lv_k = lv_k + 1.
    ENDWHILE.
    WHILE lv_j <= iv_right.
      lt_tmp[ lv_k ] = ct_nums[ lv_j ].
      lv_j = lv_j + 1.
      lv_k = lv_k + 1.
    ENDWHILE.
    " 将临时数组 tmp 中的元素复制回原数组 nums 的对应区间
    DO lines( lt_tmp ) TIMES.
      ct_nums[ iv_left + sy-index - 1 ] = lt_tmp[ sy-index ].
    ENDDO.
  ENDMETHOD.

  METHOD merge_sort.
    " 归并排序
    " 终止条件
    IF iv_left >= iv_right.
      RETURN.  " 当子数组长度为 1 时终止递归
    ENDIF.
    " 划分阶段
    DATA(lv_mid) = ( iv_left + iv_right ) DIV 2.  " 计算中点
    merge_sort( EXPORTING iv_left = iv_left iv_right = lv_mid CHANGING ct_nums = ct_nums ).  " 递归左子数组
    merge_sort( EXPORTING iv_left = lv_mid + 1 iv_right = iv_right CHANGING ct_nums = ct_nums ).  " 递归右子数组
    " 合并阶段
    merge( EXPORTING iv_left = iv_left iv_mid = lv_mid iv_right = iv_right CHANGING ct_nums = ct_nums ).
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_nums TYPE lcl_merge_sort=>ty_ints.
  lt_nums = VALUE #( ( 7 ) ( 3 ) ( 2 ) ( 6 ) ( 0 ) ( 1 ) ( 5 ) ( 4 ) ).
  lcl_merge_sort=>merge_sort( EXPORTING iv_left = 1 iv_right = lines( lt_nums ) CHANGING ct_nums = lt_nums ).
  WRITE / |归并排序完成后 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums ) }|.
