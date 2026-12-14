" File: coin_change.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_coin_change.

" 零钱兑换：动态规划（硬币编号从 1 开始，Python 版的索引为 0 开始）
" i 代表“考虑前 i 个硬币”，与 Python 版一致；ABAP 中第 i 个硬币即第 i 行
CLASS lcl_coin_change DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_row TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_mat TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.

    " 零钱兑换：动态规划
    CLASS-METHODS coin_change_dp
      IMPORTING it_coins TYPE ty_ints
                iv_amt TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 零钱兑换：空间优化后的动态规划
    CLASS-METHODS coin_change_dp_comp
      IMPORTING it_coins TYPE ty_ints
                iv_amt TYPE i
      RETURNING VALUE(rv_res) TYPE i.
ENDCLASS.


CLASS lcl_coin_change IMPLEMENTATION.

  METHOD coin_change_dp.
    DATA lt_dp TYPE ty_mat.
    DATA lt_row TYPE ty_row.
    DATA lv_i TYPE i.
    DATA lv_a TYPE i.
    DATA(lv_n) = lines( it_coins ).
    DATA(lv_max) = iv_amt + 1.
    " 零钱兑换：动态规划
    " 初始化 dp 表
    DO lv_n + 1 TIMES.
      CLEAR lt_row.
      DO iv_amt + 1 TIMES.
        APPEND 0 TO lt_row.
      ENDDO.
      APPEND lt_row TO lt_dp.
    ENDDO.
    " 状态转移：首行首列
    lv_a = 1.
    WHILE lv_a <= iv_amt.
      lt_dp[ 1 ][ lv_a + 1 ] = lv_max.
      lv_a = lv_a + 1.
    ENDWHILE.
    " 状态转移：其余行和列
    lv_i = 1.
    WHILE lv_i <= lv_n.
      lv_a = 1.
      WHILE lv_a <= iv_amt.
        IF it_coins[ lv_i ] > lv_a.
          " 若超过目标金额，则不选硬币 i
          lt_dp[ lv_i + 1 ][ lv_a + 1 ] = lt_dp[ lv_i ][ lv_a + 1 ].
        ELSE.
          " 不选和选硬币 i 这两种方案的较小值
          IF lt_dp[ lv_i ][ lv_a + 1 ] < lt_dp[ lv_i + 1 ][ lv_a + 1 - it_coins[ lv_i ] ] + 1.
            lt_dp[ lv_i + 1 ][ lv_a + 1 ] = lt_dp[ lv_i ][ lv_a + 1 ].
          ELSE.
            lt_dp[ lv_i + 1 ][ lv_a + 1 ] = lt_dp[ lv_i + 1 ][ lv_a + 1 - it_coins[ lv_i ] ] + 1.
          ENDIF.
        ENDIF.
        lv_a = lv_a + 1.
      ENDWHILE.
      lv_i = lv_i + 1.
    ENDWHILE.
    IF lt_dp[ lv_n + 1 ][ iv_amt + 1 ] = lv_max.
      rv_res = -1.
    ELSE.
      rv_res = lt_dp[ lv_n + 1 ][ iv_amt + 1 ].
    ENDIF.
  ENDMETHOD.

  METHOD coin_change_dp_comp.
    DATA lt_dp TYPE ty_ints.
    DATA lv_i TYPE i.
    DATA lv_a TYPE i.
    DATA(lv_n) = lines( it_coins ).
    DATA(lv_max) = iv_amt + 1.
    " 零钱兑换：空间优化后的动态规划
    " 初始化 dp 表
    DO iv_amt + 1 TIMES.
      APPEND lv_max TO lt_dp.
    ENDDO.
    lt_dp[ 1 ] = 0.
    " 状态转移
    lv_i = 1.
    WHILE lv_i <= lv_n.
      " 正序遍历
      lv_a = 1.
      WHILE lv_a <= iv_amt.
        IF it_coins[ lv_i ] > lv_a.
          " 若超过目标金额，则不选硬币 i
          lt_dp[ lv_a + 1 ] = lt_dp[ lv_a + 1 ].
        ELSE.
          " 不选和选硬币 i 这两种方案的较小值
          IF lt_dp[ lv_a + 1 ] < lt_dp[ lv_a + 1 - it_coins[ lv_i ] ] + 1.
            lt_dp[ lv_a + 1 ] = lt_dp[ lv_a + 1 ].
          ELSE.
            lt_dp[ lv_a + 1 ] = lt_dp[ lv_a + 1 - it_coins[ lv_i ] ] + 1.
          ENDIF.
        ENDIF.
        lv_a = lv_a + 1.
      ENDWHILE.
      lv_i = lv_i + 1.
    ENDWHILE.
    IF lt_dp[ iv_amt + 1 ] = lv_max.
      rv_res = -1.
    ELSE.
      rv_res = lt_dp[ iv_amt + 1 ].
    ENDIF.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_coins TYPE lcl_coin_change=>ty_ints.
  lt_coins = VALUE #( ( 1 ) ( 2 ) ( 5 ) ).
  DATA(lv_amt) = 4.

  " 动态规划
  DATA(lv_res) = lcl_coin_change=>coin_change_dp( it_coins = lt_coins iv_amt = lv_amt ).
  WRITE / |凑到目标金额所需的最少硬币数量为 { lv_res }|.

  " 空间优化后的动态规划
  lv_res = lcl_coin_change=>coin_change_dp_comp( it_coins = lt_coins iv_amt = lv_amt ).
  WRITE / |凑到目标金额所需的最少硬币数量为 { lv_res }|.
