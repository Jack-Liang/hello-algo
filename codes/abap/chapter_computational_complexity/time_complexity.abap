" File: time_complexity.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_time_complexity.

CLASS lcl_time_complexity DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 常数阶
    CLASS-METHODS constant
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_count) TYPE i.

    " 线性阶
    CLASS-METHODS linear
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_count) TYPE i.

    " 线性阶（遍历数组）
    CLASS-METHODS array_traversal
      IMPORTING it_nums TYPE ty_ints
      RETURNING VALUE(rv_count) TYPE i.

    " 平方阶
    CLASS-METHODS quadratic
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_count) TYPE i.

    " 平方阶（冒泡排序）
    CLASS-METHODS bubble_sort
      CHANGING ct_nums TYPE ty_ints
      RETURNING VALUE(rv_count) TYPE i.

    " 指数阶（循环实现）
    CLASS-METHODS exponential
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_count) TYPE i.

    " 指数阶（递归实现）
    CLASS-METHODS exp_recur
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_count) TYPE i.

    " 对数阶（循环实现）
    CLASS-METHODS logarithmic
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_count) TYPE i.

    " 对数阶（递归实现）
    CLASS-METHODS log_recur
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_count) TYPE i.

    " 线性对数阶
    CLASS-METHODS linear_log_recur
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_count) TYPE i.

    " 阶乘阶（递归实现）
    CLASS-METHODS factorial_recur
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_count) TYPE i.
ENDCLASS.


CLASS lcl_time_complexity IMPLEMENTATION.

  METHOD constant.
    rv_count = 0.
    DATA(lv_size) = 100000.
    DO lv_size TIMES.
      rv_count = rv_count + 1.
    ENDDO.
  ENDMETHOD.

  METHOD linear.
    rv_count = 0.
    DO iv_n TIMES.
      rv_count = rv_count + 1.
    ENDDO.
  ENDMETHOD.

  METHOD array_traversal.
    rv_count = 0.
    " 循环次数与数组长度成正比
    LOOP AT it_nums INTO DATA(lv_num) ##NEEDED.
      rv_count = rv_count + 1.
    ENDLOOP.
  ENDMETHOD.

  METHOD quadratic.
    rv_count = 0.
    " 循环次数与数据大小 n 成平方关系
    DO iv_n TIMES.
      DO iv_n TIMES.
        rv_count = rv_count + 1.
      ENDDO.
    ENDDO.
  ENDMETHOD.

  METHOD bubble_sort.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_tmp TYPE i.
    rv_count = 0.  " 计数器
    " 外循环：未排序区间为 [1, i]（ABAP 的数组下标从 1 开始）
    lv_i = lines( ct_nums ) - 1.
    WHILE lv_i > 0.
      " 内循环：将未排序区间 [1, i] 中的最大元素交换至该区间的最右端
      lv_j = 1.
      WHILE lv_j <= lv_i.
        IF ct_nums[ lv_j ] > ct_nums[ lv_j + 1 ].
          " 交换 nums[j] 与 nums[j + 1]
          lv_tmp = ct_nums[ lv_j ].
          ct_nums[ lv_j ] = ct_nums[ lv_j + 1 ].
          ct_nums[ lv_j + 1 ] = lv_tmp.
          rv_count = rv_count + 3.  " 元素交换包含 3 个单元操作
        ENDIF.
        lv_j = lv_j + 1.
      ENDWHILE.
      lv_i = lv_i - 1.
    ENDWHILE.
  ENDMETHOD.

  METHOD exponential.
    rv_count = 0.
    DATA(lv_base) = 1.
    " 细胞每轮一分为二，形成数列 1, 2, 4, 8, ..., 2^(n-1)
    DO iv_n TIMES.
      DO lv_base TIMES.
        rv_count = rv_count + 1.
      ENDDO.
      lv_base = lv_base * 2.
    ENDDO.
    " count = 1 + 2 + 4 + 8 + .. + 2^(n-1) = 2^n - 1
  ENDMETHOD.

  METHOD exp_recur.
    IF iv_n = 1.
      rv_count = 1.
      RETURN.
    ENDIF.
    rv_count = exp_recur( iv_n - 1 ) + exp_recur( iv_n - 1 ) + 1.
  ENDMETHOD.

  METHOD logarithmic.
    rv_count = 0.
    DATA(lv_n) = iv_n.
    WHILE lv_n > 1.
      lv_n = lv_n DIV 2.
      rv_count = rv_count + 1.
    ENDWHILE.
  ENDMETHOD.

  METHOD log_recur.
    IF iv_n <= 1.
      rv_count = 0.
      RETURN.
    ENDIF.
    rv_count = log_recur( iv_n DIV 2 ) + 1.
  ENDMETHOD.

  METHOD linear_log_recur.
    IF iv_n <= 1.
      rv_count = 1.
      RETURN.
    ENDIF.
    " 一分为二，子问题的规模减小一半
    DATA(lv_count) = linear_log_recur( iv_n DIV 2 ) + linear_log_recur( iv_n DIV 2 ).
    " 当前子问题包含 n 个操作
    DO iv_n TIMES.
      lv_count = lv_count + 1.
    ENDDO.
    rv_count = lv_count.
  ENDMETHOD.

  METHOD factorial_recur.
    DATA lv_count TYPE i.
    IF iv_n = 0.
      rv_count = 1.
      RETURN.
    ENDIF.
    " 从 1 个分裂出 n 个
    DO iv_n TIMES.
      lv_count = lv_count + factorial_recur( iv_n - 1 ).
    ENDDO.
    rv_count = lv_count.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 可以修改 n 运行，体会一下各种复杂度的操作数量变化趋势
  DATA(lv_n) = 8.
  WRITE / |输入数据大小 n = { lv_n }|.

  DATA(lv_count) = lcl_time_complexity=>constant( lv_n ).
  WRITE / |常数阶的操作数量 = { lv_count }|.

  lv_count = lcl_time_complexity=>linear( lv_n ).
  WRITE / |线性阶的操作数量 = { lv_count }|.
  lv_count = lcl_time_complexity=>array_traversal(
               VALUE #( FOR lv_i = 1 UNTIL lv_i > lv_n ( 0 ) ) ).
  WRITE / |线性阶（遍历数组）的操作数量 = { lv_count }|.

  lv_count = lcl_time_complexity=>quadratic( lv_n ).
  WRITE / |平方阶的操作数量 = { lv_count }|.
  " [n, n-1, ..., 2, 1]
  DATA(lt_nums) = VALUE lcl_time_complexity=>ty_ints( FOR lv_i = lv_n THEN lv_i - 1 WHILE lv_i >= 1 ( lv_i ) ).
  lv_count = lcl_time_complexity=>bubble_sort( CHANGING ct_nums = lt_nums ).
  WRITE / |平方阶（冒泡排序）的操作数量 = { lv_count }|.

  lv_count = lcl_time_complexity=>exponential( lv_n ).
  WRITE / |指数阶（循环实现）的操作数量 = { lv_count }|.
  lv_count = lcl_time_complexity=>exp_recur( lv_n ).
  WRITE / |指数阶（递归实现）的操作数量 = { lv_count }|.

  lv_count = lcl_time_complexity=>logarithmic( lv_n ).
  WRITE / |对数阶（循环实现）的操作数量 = { lv_count }|.
  lv_count = lcl_time_complexity=>log_recur( lv_n ).
  WRITE / |对数阶（递归实现）的操作数量 = { lv_count }|.

  lv_count = lcl_time_complexity=>linear_log_recur( lv_n ).
  WRITE / |线性对数阶（递归实现）的操作数量 = { lv_count }|.

  lv_count = lcl_time_complexity=>factorial_recur( lv_n ).
  WRITE / |阶乘阶（递归实现）的操作数量 = { lv_count }|.
