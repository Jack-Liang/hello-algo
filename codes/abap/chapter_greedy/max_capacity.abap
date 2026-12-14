" File: max_capacity.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_max_capacity.

" 最大容量：贪心（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_max_capacity DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 最大容量：贪心
    CLASS-METHODS max_capacity
      IMPORTING it_ht TYPE ty_ints
      RETURNING VALUE(rv_res) TYPE i.
ENDCLASS.


CLASS lcl_max_capacity IMPLEMENTATION.

  METHOD max_capacity.
    DATA lv_i TYPE i.
    DATA lv_j TYPE i.
    DATA lv_cap TYPE i.
    " 最大容量：贪心
    " 初始化 i, j，使其分列数组两端
    lv_i = 1.
    lv_j = lines( it_ht ).
    " 初始最大容量为 0
    rv_res = 0.
    " 循环贪心选择，直至两板相遇
    WHILE lv_i < lv_j.
      " 更新最大容量
      IF it_ht[ lv_i ] < it_ht[ lv_j ].
        lv_cap = it_ht[ lv_i ] * ( lv_j - lv_i ).
      ELSE.
        lv_cap = it_ht[ lv_j ] * ( lv_j - lv_i ).
      ENDIF.
      IF rv_res < lv_cap.
        rv_res = lv_cap.
      ENDIF.
      " 向内移动短板
      IF it_ht[ lv_i ] < it_ht[ lv_j ].
        lv_i = lv_i + 1.
      ELSE.
        lv_j = lv_j - 1.
      ENDIF.
    ENDWHILE.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_ht TYPE lcl_max_capacity=>ty_ints.
  lt_ht = VALUE #( ( 3 ) ( 8 ) ( 5 ) ( 2 ) ( 7 ) ( 7 ) ( 3 ) ( 4 ) ).

  " 贪心算法
  DATA(lv_res) = lcl_max_capacity=>max_capacity( lt_ht ).
  WRITE / |最大容量为 { lv_res }|.
