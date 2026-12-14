" File: bucket_sort.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_bucket_sort.

" 桶排序（数组下标从 1 开始，Python 版的索引为 0 开始）
" ABAP 示例用整数 ×100 模拟两位小数的浮点数，输入数据范围为 [0, 1)
CLASS lcl_bucket_sort DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_buckets TYPE STANDARD TABLE OF ty_ints WITH EMPTY KEY.

    " 桶排序
    CLASS-METHODS bucket_sort
      CHANGING ct_nums TYPE ty_ints.

    " 将整数 ×100 的列表转为字符串，格式与 Python 的 str(list[float]) 一致，如 [0.49, 0.96]
    CLASS-METHODS ints_to_floats_string
      IMPORTING it_nums TYPE ty_ints
      RETURNING VALUE(rv_str) TYPE string.
ENDCLASS.


CLASS lcl_bucket_sort IMPLEMENTATION.

  METHOD bucket_sort.
    DATA lt_buckets TYPE ty_buckets.
    DATA lt_bucket TYPE ty_ints.
    DATA lv_k TYPE i.
    DATA lv_i TYPE i.
    DATA lv_num TYPE i.
    " 桶排序
    " 初始化 k = n/2 个桶，预期向每个桶分配 2 个元素
    lv_k = lines( ct_nums ) DIV 2.
    DO lv_k TIMES.
      APPEND lt_bucket TO lt_buckets.
    ENDDO.
    " 1. 将数组元素分配到各个桶中
    LOOP AT ct_nums INTO lv_num.
      " 输入数据范围为 [0, 1)，使用 num * k 映射到索引范围 [1, k]
      lv_i = lv_num * lv_k DIV 100 + 1.
      " 将 num 添加进桶 i
      lt_bucket = lt_buckets[ lv_i ].
      APPEND lv_num TO lt_bucket.
      lt_buckets[ lv_i ] = lt_bucket.
    ENDLOOP.
    " 2. 对各个桶执行排序
    LOOP AT lt_buckets INTO lt_bucket.
      " 使用内置排序函数，也可以替换成其他排序算法
      SORT lt_bucket BY table_line.
      lt_buckets[ sy-tabix ] = lt_bucket.
    ENDLOOP.
    " 3. 遍历桶合并结果
    lv_i = 1.
    LOOP AT lt_buckets INTO lt_bucket.
      LOOP AT lt_bucket INTO lv_num.
        ct_nums[ lv_i ] = lv_num.
        lv_i = lv_i + 1.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD ints_to_floats_string.
    DATA lv_num TYPE i.
    DATA lv_item TYPE string.
    rv_str = `[`.
    LOOP AT it_nums INTO lv_num.
      IF sy-tabix > 1.
        rv_str = rv_str && `, `.
      ENDIF.
      " 整数 ×100 转回两位小数，如 9 转为 0.09
      lv_item = |{ lv_num DIV 100 }.|.
      IF lv_num MOD 100 < 10.
        lv_item = lv_item && |0{ lv_num MOD 100 }|.
      ELSE.
        lv_item = lv_item && |{ lv_num MOD 100 }|.
      ENDIF.
      rv_str = rv_str && lv_item.
    ENDLOOP.
    rv_str = rv_str && `]`.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 设输入数据为浮点数，范围为 [0, 1)（这里用整数 ×100 表示，如 0.49 表示为 49）
  DATA lt_nums TYPE lcl_bucket_sort=>ty_ints.
  lt_nums = VALUE #( ( 49 ) ( 96 ) ( 82 ) ( 9 ) ( 57 ) ( 43 ) ( 91 ) ( 75 ) ( 15 ) ( 37 ) ).
  lcl_bucket_sort=>bucket_sort( CHANGING ct_nums = lt_nums ).
  WRITE / |桶排序完成后 nums = { lcl_bucket_sort=>ints_to_floats_string( lt_nums ) }|.
