" File: fractional_knapsack.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_fractional_knapsack.

" 分数背包：贪心（数组下标从 1 开始，Python 版的索引为 0 开始）
" 结果可能含小数，这里用 decfloat16 存储
CLASS lcl_fractional_knapsack DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES: BEGIN OF ty_item,
             w TYPE i,               " 物品重量
             v TYPE i,               " 物品价值
             ratio TYPE decfloat16,  " 单位价值 v / w
           END OF ty_item.
    TYPES ty_items TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY.

    " 分数背包：贪心
    CLASS-METHODS fractional_knapsack
      IMPORTING it_wgt TYPE ty_ints
                it_val TYPE ty_ints
                iv_cap TYPE i
      RETURNING VALUE(rv_res) TYPE decfloat16.
ENDCLASS.


CLASS lcl_fractional_knapsack IMPLEMENTATION.

  METHOD fractional_knapsack.
    DATA lt_items TYPE ty_items.
    DATA ls_item TYPE ty_item.
    DATA lv_cap TYPE i.
    DATA lv_i TYPE i.
    " 分数背包：贪心
    " 创建物品列表，包含两个属性：重量、价值
    DO lines( it_wgt ) TIMES.
      lv_i = sy-index.
      CLEAR ls_item.
      ls_item-w = it_wgt[ lv_i ].
      ls_item-v = it_val[ lv_i ].
      ls_item-ratio = CONV decfloat16( ls_item-v ) / ls_item-w.
      APPEND ls_item TO lt_items.
    ENDDO.
    " 按照单位价值 item.v / item.w 从高到低进行排序（稳定排序，与 Python 版一致）
    SORT lt_items STABLE BY ratio DESCENDING.
    " 循环贪心选择
    lv_cap = iv_cap.
    LOOP AT lt_items INTO ls_item.
      IF ls_item-w <= lv_cap.
        " 若剩余容量充足，则将当前物品整个装进背包
        rv_res = rv_res + ls_item-v.
        lv_cap = lv_cap - ls_item-w.
      ELSE.
        " 若剩余容量不足，则将当前物品的一部分装进背包
        rv_res = rv_res + ( CONV decfloat16( ls_item-v ) / ls_item-w ) * lv_cap.
        " 已无剩余容量，因此跳出循环
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_wgt TYPE lcl_fractional_knapsack=>ty_ints.
  lt_wgt = VALUE #( ( 10 ) ( 20 ) ( 30 ) ( 40 ) ( 50 ) ).
  DATA lt_val TYPE lcl_fractional_knapsack=>ty_ints.
  lt_val = VALUE #( ( 50 ) ( 120 ) ( 150 ) ( 210 ) ( 240 ) ).
  DATA(lv_cap) = 50.

  " 贪心算法
  DATA(lv_res) = lcl_fractional_knapsack=>fractional_knapsack( it_wgt = lt_wgt it_val = lt_val iv_cap = lv_cap ).
  WRITE / |不超过背包容量的最大物品价值为 { lv_res }|.
