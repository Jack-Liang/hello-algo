" File: array.abap
" Created Time: 2026-12-14
" Author: Jack-Liang
" Compare: none（随机访问的结果不固定；且下标从 1 开始，索引相关的输出与 Python 版不同）

REPORT zha_array.

" ABAP 的内表是动态数组，长度可以变化
" 为了方便学习，本程序将内表看作长度不可变的数组，下标从 1 开始
CLASS lcl_array DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 随机访问元素
    CLASS-METHODS random_access
      IMPORTING it_nums TYPE ty_ints
      RETURNING VALUE(rv_num) TYPE i.

    " 扩展数组长度
    CLASS-METHODS extend
      IMPORTING it_nums TYPE ty_ints
                iv_enlarge TYPE i
      RETURNING VALUE(rt_res) TYPE ty_ints.

    " 在数组的索引 index 处插入元素 num
    CLASS-METHODS insert
      IMPORTING iv_num TYPE i
                iv_index TYPE i
      CHANGING ct_nums TYPE ty_ints.

    " 删除索引 index 处的元素
    CLASS-METHODS remove
      IMPORTING iv_index TYPE i
      CHANGING ct_nums TYPE ty_ints.

    " 遍历数组
    CLASS-METHODS traverse
      IMPORTING it_nums TYPE ty_ints.

    " 在数组中查找指定元素，返回其索引（从 1 开始），未找到则返回 0
    CLASS-METHODS find
      IMPORTING it_nums TYPE ty_ints
                iv_target TYPE i
      RETURNING VALUE(rv_index) TYPE i.
ENDCLASS.


CLASS lcl_array IMPLEMENTATION.

  METHOD random_access.
    " 在区间 [1, len(nums)] 中随机抽取一个数字
    DATA(lv_random_index) = cl_abap_random_int=>create(
                                seed = cl_abap_random=>seed( )
                                min  = 1
                                max  = lines( it_nums ) )->get_next( ).
    " 获取并返回随机元素
    rv_num = it_nums[ lv_random_index ].
  ENDMETHOD.

  METHOD extend.
    " 初始化一个扩展长度后的数组
    rt_res = VALUE ty_ints( FOR lv_i = 1 UNTIL lv_i > lines( it_nums ) + iv_enlarge ( 0 ) ).
    " 将原数组中的所有元素复制到新数组
    LOOP AT it_nums INTO DATA(lv_num).
      rt_res[ sy-tabix ] = lv_num.
    ENDLOOP.
  ENDMETHOD.

  METHOD insert.
    DATA lv_i TYPE i.
    " 把索引 index 以及之后的所有元素向后移动一位
    lv_i = lines( ct_nums ).
    WHILE lv_i > iv_index.
      ct_nums[ lv_i ] = ct_nums[ lv_i - 1 ].
      lv_i = lv_i - 1.
    ENDWHILE.
    " 将 num 赋给 index 处的元素
    ct_nums[ iv_index ] = iv_num.
  ENDMETHOD.

  METHOD remove.
    DATA lv_i TYPE i.
    " 把索引 index 之后的所有元素向前移动一位
    lv_i = iv_index.
    WHILE lv_i < lines( ct_nums ).
      ct_nums[ lv_i ] = ct_nums[ lv_i + 1 ].
      lv_i = lv_i + 1.
    ENDWHILE.
  ENDMETHOD.

  METHOD traverse.
    DATA(lv_count) = 0.
    " 通过索引遍历数组
    DO lines( it_nums ) TIMES.
      lv_count = lv_count + it_nums[ sy-index ].
    ENDDO.
    " 直接遍历数组元素
    LOOP AT it_nums INTO DATA(lv_num).
      lv_count = lv_count + lv_num.
    ENDLOOP.
    " 同时遍历数据索引和元素
    LOOP AT it_nums INTO lv_num.
      lv_count = lv_count + it_nums[ sy-tabix ].
      lv_count = lv_count + lv_num.
    ENDLOOP.
  ENDMETHOD.

  METHOD find.
    rv_index = 0.
    LOOP AT it_nums INTO DATA(lv_num).
      IF lv_num = iv_target.
        rv_index = sy-tabix.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化数组
  DATA(lt_arr) = VALUE lcl_array=>ty_ints( FOR lv_i = 1 UNTIL lv_i > 5 ( 0 ) ).
  DATA(lv_str) = zcl_hello_algo_print_util=>list_to_string( lt_arr ).
  WRITE / |数组 arr = { lv_str }|.
  DATA(lt_nums) = VALUE lcl_array=>ty_ints( ( 1 ) ( 3 ) ( 2 ) ( 5 ) ( 4 ) ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lt_nums ).
  WRITE / |数组 nums = { lv_str }|.

  " 随机访问
  DATA(lv_random_num) = lcl_array=>random_access( lt_nums ).
  WRITE / |在 nums 中获取随机元素 { lv_random_num }|.

  " 长度扩展
  lt_nums = lcl_array=>extend( it_nums = lt_nums iv_enlarge = 3 ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lt_nums ).
  WRITE / |将数组长度扩展至 8 ，得到 nums = { lv_str }|.

  " 插入元素
  lcl_array=>insert( EXPORTING iv_num = 6 iv_index = 4 CHANGING ct_nums = lt_nums ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lt_nums ).
  WRITE / |在索引 4 处插入数字 6 ，得到 nums = { lv_str }|.

  " 删除元素
  lcl_array=>remove( EXPORTING iv_index = 3 CHANGING ct_nums = lt_nums ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lt_nums ).
  WRITE / |删除索引 3 处的元素，得到 nums = { lv_str }|.

  " 遍历数组
  lcl_array=>traverse( lt_nums ).

  " 查找元素
  DATA(lv_index) = lcl_array=>find( it_nums = lt_nums iv_target = 3 ).
  WRITE / |在 nums 中查找元素 3 ，得到索引 = { lv_index }|.
