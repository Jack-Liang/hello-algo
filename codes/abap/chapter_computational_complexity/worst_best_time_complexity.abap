" File: worst_best_time_complexity.abap
" Created Time: 2026-12-14
" Author: Jack-Liang
" Compare: none（输出含随机数，不与 Python 版比对）

REPORT zha_worst_best_time_complexity.

CLASS lcl_worst_best_time_complexity DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 生成一个数组，元素为: 1, 2, ..., n ，顺序被打乱
    CLASS-METHODS random_numbers
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rt_nums) TYPE ty_ints.

    " 查找数组 nums 中数字 1 所在索引（下标从 1 开始），未找到则返回 0
    CLASS-METHODS find_one
      IMPORTING it_nums TYPE ty_ints
      RETURNING VALUE(rv_index) TYPE i.

  PRIVATE SECTION.
    " 随机打乱数组元素（Fisher–Yates 洗牌算法）
    CLASS-METHODS shuffle
      CHANGING ct_nums TYPE ty_ints.
ENDCLASS.


CLASS lcl_worst_best_time_complexity IMPLEMENTATION.

  METHOD random_numbers.
    " 生成数组 nums =: 1, 2, 3, ..., n
    rt_nums = VALUE ty_ints( FOR lv_i = 1 UNTIL lv_i > iv_n ( lv_i ) ).
    " 随机打乱数组元素
    shuffle( CHANGING ct_nums = rt_nums ).
  ENDMETHOD.

  METHOD find_one.
    rv_index = 0.
    LOOP AT it_nums INTO DATA(lv_num).
      " 当元素 1 在数组头部时，达到最佳时间复杂度 O(1)
      " 当元素 1 在数组尾部时，达到最差时间复杂度 O(n)
      IF lv_num = 1.
        rv_index = sy-tabix.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD shuffle.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_tmp TYPE i.
    " ABAP 数组下标从 1 开始
    lv_i = lines( ct_nums ).
    WHILE lv_i > 1.
      " 随机选取 [1, i] 中的一个下标，与第 i 个元素交换
      lv_j = cl_abap_random_int=>create( seed = cl_abap_random=>seed( ) min = 1 max = lv_i )->get_next( ).
      lv_tmp = ct_nums[ lv_i ].
      ct_nums[ lv_i ] = ct_nums[ lv_j ].
      ct_nums[ lv_j ] = lv_tmp.
      lv_i = lv_i - 1.
    ENDWHILE.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DO 10 TIMES.
    DATA(lv_n) = 100.
    DATA(lt_nums) = lcl_worst_best_time_complexity=>random_numbers( lv_n ).
    DATA(lv_index) = lcl_worst_best_time_complexity=>find_one( lt_nums ).
    DATA(lv_output) = |数组 [ 1, 2, ..., n ] 被打乱后 = | &&
                      zcl_hello_algo_print_util=>list_to_string( lt_nums ).
    SKIP 1.
    WRITE / lv_output.
    WRITE / |数字 1 的索引为 { lv_index }|.
  ENDDO.
