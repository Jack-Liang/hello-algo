" File: radix_sort.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_radix_sort.

" 基数排序（数组下标从 1 开始，Python 版的索引为 0 开始）
" counter 的第 d + 1 行代表数字 d 的出现次数
CLASS lcl_radix_sort DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 基数排序
    CLASS-METHODS radix_sort
      CHANGING ct_nums TYPE ty_ints.

  PRIVATE SECTION.
    " 获取元素 num 的第 k 位，其中 exp = 10^(k-1)
    " 传入 exp 而非 k 可以避免在此重复执行昂贵的次方计算
    CLASS-METHODS digit
      IMPORTING iv_num TYPE i
                iv_exp TYPE i
      RETURNING VALUE(rv_digit) TYPE i.

    " 计数排序（根据 nums 第 k 位排序）
    CLASS-METHODS counting_sort_digit
      IMPORTING iv_exp TYPE i
      CHANGING ct_nums TYPE ty_ints.
ENDCLASS.


CLASS lcl_radix_sort IMPLEMENTATION.

  METHOD digit.
    " 获取元素 num 的第 k 位，其中 exp = 10^(k-1)
    rv_digit = ( iv_num DIV iv_exp ) MOD 10.
  ENDMETHOD.

  METHOD counting_sort_digit.
    DATA lt_counter TYPE ty_ints.
    DATA lt_res TYPE ty_ints.
    DATA lv_d TYPE i.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA(lv_n) = lines( ct_nums ).
    " 计数排序（根据 nums 第 k 位排序）
    " 十进制的位范围为 0~9 ，因此需要长度为 10 的桶数组
    DO 10 TIMES.
      APPEND 0 TO lt_counter.
    ENDDO.
    " 统计 0~9 各数字的出现次数
    DO lv_n TIMES.
      lv_i = sy-index.
      lv_d = digit( iv_num = ct_nums[ lv_i ] iv_exp = iv_exp ).  " 获取 nums[i] 第 k 位，记为 d
      lt_counter[ lv_d + 1 ] = lt_counter[ lv_d + 1 ] + 1.  " 统计数字 d 的出现次数
    ENDDO.
    " 求前缀和，将“出现个数”转换为“数组位置”
    DO 9 TIMES.
      lt_counter[ sy-index + 1 ] = lt_counter[ sy-index + 1 ] + lt_counter[ sy-index ].
    ENDDO.
    " 倒序遍历，根据桶内统计结果，将各元素填入 res
    DO lv_n TIMES.
      APPEND 0 TO lt_res.
    ENDDO.
    lv_i = lv_n.
    WHILE lv_i >= 1.
      lv_d = digit( iv_num = ct_nums[ lv_i ] iv_exp = iv_exp ).
      lv_j = lt_counter[ lv_d + 1 ].  " 获取 d 在数组中的位置 j
      lt_res[ lv_j ] = ct_nums[ lv_i ].  " 将当前元素填入位置 j
      lt_counter[ lv_d + 1 ] = lt_counter[ lv_d + 1 ] - 1.  " 将 d 的数量减 1
      lv_i = lv_i - 1.
    ENDWHILE.
    " 使用结果覆盖原数组 nums
    DO lv_n TIMES.
      lv_i = sy-index.
      ct_nums[ lv_i ] = lt_res[ lv_i ].
    ENDDO.
  ENDMETHOD.

  METHOD radix_sort.
    DATA lv_exp TYPE i.
    " 基数排序
    " 获取数组的最大元素，用于判断最大位数
    DATA(lv_m) = 0.
    DATA lv_num TYPE i.
    LOOP AT ct_nums INTO lv_num.
      IF lv_num > lv_m.
        lv_m = lv_num.
      ENDIF.
    ENDLOOP.
    " 按照从低位到高位的顺序遍历
    lv_exp = 1.
    WHILE lv_exp <= lv_m.
      " 对数组元素的第 k 位执行计数排序
      " k = 1 -> exp = 1
      " k = 2 -> exp = 10
      " 即 exp = 10^(k-1)
      counting_sort_digit( EXPORTING iv_exp = lv_exp CHANGING ct_nums = ct_nums ).
      lv_exp = lv_exp * 10.
    ENDWHILE.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 基数排序
  DATA lt_nums TYPE lcl_radix_sort=>ty_ints.
  lt_nums = VALUE #( ( 10546151 )
                     ( 35663510 )
                     ( 42865989 )
                     ( 34862445 )
                     ( 81883077 )
                     ( 88906420 )
                     ( 72429244 )
                     ( 30524779 )
                     ( 82060337 )
                     ( 63832996 ) ).
  lcl_radix_sort=>radix_sort( CHANGING ct_nums = lt_nums ).
  WRITE / |基数排序完成后 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums ) }|.
