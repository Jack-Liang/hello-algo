" File: counting_sort.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_counting_sort.

" 计数排序（数组下标从 1 开始，Python 版的索引为 0 开始）
" counter 的第 num + 1 行代表数字 num 的出现次数
CLASS lcl_counting_sort DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 计数排序（简单实现，无法用于排序对象）
    CLASS-METHODS counting_sort_naive
      CHANGING ct_nums TYPE ty_ints.

    " 计数排序（完整实现，可排序对象，并且是稳定排序）
    CLASS-METHODS counting_sort
      CHANGING ct_nums TYPE ty_ints.
ENDCLASS.


CLASS lcl_counting_sort IMPLEMENTATION.

  METHOD counting_sort_naive.
    DATA lt_counter TYPE ty_ints.
    DATA lv_num TYPE i.
    DATA lv_i TYPE i.
    " 计数排序
    " 简单实现，无法用于排序对象
    " 1. 统计数组最大元素 m
    DATA(lv_m) = 0.
    LOOP AT ct_nums INTO lv_num.
      IF lv_num > lv_m.
        lv_m = lv_num.
      ENDIF.
    ENDLOOP.
    " 2. 统计各数字的出现次数
    " counter 的第 num + 1 行代表 num 的出现次数
    DO lv_m + 1 TIMES.
      APPEND 0 TO lt_counter.
    ENDDO.
    LOOP AT ct_nums INTO lv_num.
      lt_counter[ lv_num + 1 ] = lt_counter[ lv_num + 1 ] + 1.
    ENDLOOP.
    " 3. 遍历 counter ，将各元素填入原数组 nums
    lv_i = 1.
    DO lv_m + 1 TIMES.
      lv_num = sy-index - 1.
      DO lt_counter[ sy-index ] TIMES.
        ct_nums[ lv_i ] = lv_num.
        lv_i = lv_i + 1.
      ENDDO.
    ENDDO.
  ENDMETHOD.

  METHOD counting_sort.
    DATA lt_counter TYPE ty_ints.
    DATA lt_res TYPE ty_ints.
    DATA lv_num TYPE i.
    DATA lv_i TYPE i.
    " 计数排序
    " 完整实现，可排序对象，并且是稳定排序
    " 1. 统计数组最大元素 m
    DATA(lv_m) = 0.
    LOOP AT ct_nums INTO lv_num.
      IF lv_num > lv_m.
        lv_m = lv_num.
      ENDIF.
    ENDLOOP.
    " 2. 统计各数字的出现次数
    " counter 的第 num + 1 行代表 num 的出现次数
    DO lv_m + 1 TIMES.
      APPEND 0 TO lt_counter.
    ENDDO.
    LOOP AT ct_nums INTO lv_num.
      lt_counter[ lv_num + 1 ] = lt_counter[ lv_num + 1 ] + 1.
    ENDLOOP.
    " 3. 求 counter 的前缀和，将“出现次数”转换为“尾索引”
    " 即 counter 的第 num + 1 行的值是 num 在 res 中最后一次出现的位置
    DO lv_m TIMES.
      lt_counter[ sy-index + 1 ] = lt_counter[ sy-index + 1 ] + lt_counter[ sy-index ].
    ENDDO.
    " 4. 倒序遍历 nums ，将各元素填入结果数组 res
    " 初始化数组 res 用于记录结果
    DATA(lv_n) = lines( ct_nums ).
    DO lv_n TIMES.
      APPEND 0 TO lt_res.
    ENDDO.
    lv_i = lv_n.
    WHILE lv_i >= 1.
      lv_num = ct_nums[ lv_i ].
      lt_res[ lt_counter[ lv_num + 1 ] ] = lv_num.  " 将 num 放置到对应位置
      lt_counter[ lv_num + 1 ] = lt_counter[ lv_num + 1 ] - 1.  " 令前缀和自减 1 ，得到下次放置 num 的位置
      lv_i = lv_i - 1.
    ENDWHILE.
    " 使用结果数组 res 覆盖原数组 nums
    DO lv_n TIMES.
      lv_i = sy-index.
      ct_nums[ lv_i ] = lt_res[ lv_i ].
    ENDDO.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_nums TYPE lcl_counting_sort=>ty_ints.
  lt_nums = VALUE #( ( 1 ) ( 0 ) ( 1 ) ( 2 ) ( 0 ) ( 4 ) ( 0 ) ( 2 ) ( 2 ) ( 4 ) ).

  lcl_counting_sort=>counting_sort_naive( CHANGING ct_nums = lt_nums ).
  WRITE / |计数排序（无法排序对象）完成后 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums ) }|.

  DATA lt_nums1 TYPE lcl_counting_sort=>ty_ints.
  lt_nums1 = VALUE #( ( 1 ) ( 0 ) ( 1 ) ( 2 ) ( 0 ) ( 4 ) ( 0 ) ( 2 ) ( 2 ) ( 4 ) ).
  lcl_counting_sort=>counting_sort( CHANGING ct_nums = lt_nums1 ).
  WRITE / |计数排序完成后 nums1 = { zcl_hello_algo_print_util=>list_to_string( lt_nums1 ) }|.
