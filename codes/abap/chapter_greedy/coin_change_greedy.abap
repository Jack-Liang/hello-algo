" File: coin_change_greedy.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_coin_change_greedy.

" 零钱兑换：贪心（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_coin_change_greedy DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 零钱兑换：贪心
    CLASS-METHODS coin_change_greedy
      IMPORTING it_coins TYPE ty_ints
                iv_amt TYPE i
      RETURNING VALUE(rv_res) TYPE i.
ENDCLASS.


CLASS lcl_coin_change_greedy IMPLEMENTATION.

  METHOD coin_change_greedy.
    DATA lv_i TYPE i.
    DATA lv_count TYPE i.
    DATA lv_amt TYPE i.
    " 零钱兑换：贪心
    " 假设 coins 列表有序
    lv_i = lines( it_coins ).
    lv_amt = iv_amt.
    " 循环进行贪心选择，直到无剩余金额
    WHILE lv_amt > 0.
      " 找到不超过剩余金额的最大面额
      WHILE lv_i > 1 AND it_coins[ lv_i ] > lv_amt.
        lv_i = lv_i - 1.
      ENDWHILE.
      " 选择 coins[i]
      lv_amt = lv_amt - it_coins[ lv_i ].
      lv_count = lv_count + 1.
    ENDWHILE.
    " 若未找到可行方案，则返回 -1
    IF lv_amt = 0.
      rv_res = lv_count.
    ELSE.
      rv_res = -1.
    ENDIF.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_coins TYPE lcl_coin_change_greedy=>ty_ints.
  DATA lv_res TYPE i.

  " 贪心：能够保证找到全局最优解
  lt_coins = VALUE #( ( 1 ) ( 5 ) ( 10 ) ( 20 ) ( 50 ) ( 100 ) ).
  DATA(lv_amt) = 186.
  lv_res = lcl_coin_change_greedy=>coin_change_greedy( it_coins = lt_coins iv_amt = lv_amt ).
  SKIP 1.
  WRITE / |coins = { zcl_hello_algo_print_util=>list_to_string( lt_coins ) }, amt = { lv_amt }|.
  WRITE / |凑到 { lv_amt } 所需的最少硬币数量为 { lv_res }|.

  " 贪心：无法保证找到全局最优解
  lt_coins = VALUE #( ( 1 ) ( 20 ) ( 50 ) ).
  lv_amt = 60.
  lv_res = lcl_coin_change_greedy=>coin_change_greedy( it_coins = lt_coins iv_amt = lv_amt ).
  SKIP 1.
  WRITE / |coins = { zcl_hello_algo_print_util=>list_to_string( lt_coins ) }, amt = { lv_amt }|.
  WRITE / |凑到 { lv_amt } 所需的最少硬币数量为 { lv_res }|.
  WRITE / |实际上需要的最少数量为 3 ，即 20 + 20 + 20|.

  " 贪心：无法保证找到全局最优解
  lt_coins = VALUE #( ( 1 ) ( 49 ) ( 50 ) ).
  lv_amt = 98.
  lv_res = lcl_coin_change_greedy=>coin_change_greedy( it_coins = lt_coins iv_amt = lv_amt ).
  SKIP 1.
  WRITE / |coins = { zcl_hello_algo_print_util=>list_to_string( lt_coins ) }, amt = { lv_amt }|.
  WRITE / |凑到 { lv_amt } 所需的最少硬币数量为 { lv_res }|.
  WRITE / |实际上需要的最少数量为 2 ，即 49 + 49|.
