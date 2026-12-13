" File: list.abap
" Created Time: 2026-12-14
" Author: Jack-Liang
" Compare: index（下标从 1 开始，示例中的索引比 Python 版大 1）

" ABAP 中的“列表”是内表：长度可以动态变化，下标从 1 开始
REPORT zha_list.

TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

START-OF-SELECTION.
  " Driver Code
  " 初始化列表
  DATA(lt_nums) = VALUE ty_ints( ( 1 ) ( 3 ) ( 2 ) ( 5 ) ( 4 ) ).
  DATA(lv_str) = zcl_hello_algo_print_util=>list_to_string( lt_nums ).
  SKIP 1.
  WRITE / |列表 nums = { lv_str }|.

  " 访问元素
  DATA(lv_x) = lt_nums[ 2 ].
  SKIP 1.
  WRITE / |访问索引 2 处的元素，得到 x = { lv_x }|.

  " 更新元素
  lt_nums[ 2 ] = 0.
  lv_str = zcl_hello_algo_print_util=>list_to_string( lt_nums ).
  SKIP 1.
  WRITE / |将索引 2 处的元素更新为 0 ，得到 nums = { lv_str }|.

  " 清空列表
  CLEAR lt_nums.
  lv_str = zcl_hello_algo_print_util=>list_to_string( lt_nums ).
  SKIP 1.
  WRITE / |清空列表后 nums = { lv_str }|.

  " 在尾部添加元素
  APPEND 1 TO lt_nums.
  APPEND 3 TO lt_nums.
  APPEND 2 TO lt_nums.
  APPEND 5 TO lt_nums.
  APPEND 4 TO lt_nums.
  lv_str = zcl_hello_algo_print_util=>list_to_string( lt_nums ).
  SKIP 1.
  WRITE / |添加元素后 nums = { lv_str }|.

  " 在中间插入元素
  INSERT 6 INTO lt_nums INDEX 4.
  lv_str = zcl_hello_algo_print_util=>list_to_string( lt_nums ).
  SKIP 1.
  WRITE / |在索引 4 处插入数字 6 ，得到 nums = { lv_str }|.

  " 删除元素
  DELETE lt_nums INDEX 4.
  lv_str = zcl_hello_algo_print_util=>list_to_string( lt_nums ).
  SKIP 1.
  WRITE / |删除索引 4 处的元素，得到 nums = { lv_str }|.

  " 通过索引遍历列表
  DATA(lv_count) = 0.
  DO lines( lt_nums ) TIMES.
    lv_count = lv_count + lt_nums[ sy-index ].
  ENDDO.
  " 直接遍历列表元素
  LOOP AT lt_nums INTO DATA(lv_num).
    lv_count = lv_count + lv_num.
  ENDLOOP.

  " 拼接两个列表
  DATA(lt_nums1) = VALUE ty_ints( ( 6 ) ( 8 ) ( 7 ) ( 10 ) ( 9 ) ).
  APPEND LINES OF lt_nums1 TO lt_nums.
  lv_str = zcl_hello_algo_print_util=>list_to_string( lt_nums ).
  SKIP 1.
  WRITE / |将列表 nums1 拼接到 nums 之后，得到 nums = { lv_str }|.

  " 排序列表（内表没有主键时需指定按行排序）
  SORT lt_nums BY table_line.
  lv_str = zcl_hello_algo_print_util=>list_to_string( lt_nums ).
  SKIP 1.
  WRITE / |排序列表后 nums = { lv_str }|.
