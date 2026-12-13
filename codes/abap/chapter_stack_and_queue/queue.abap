" File: queue.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_queue.

TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

START-OF-SELECTION.
  " Driver Code
  " 初始化队列
  " ABAP 没有内置的队列类，可以把内表当作队列来使用
  " 注意队首出队需要删除第一行，时间复杂度为 O(n)
  DATA lt_que TYPE ty_ints.

  " 元素入队
  APPEND 1 TO lt_que.
  APPEND 3 TO lt_que.
  APPEND 2 TO lt_que.
  APPEND 5 TO lt_que.
  APPEND 4 TO lt_que.
  DATA(lv_str) = zcl_hello_algo_print_util=>list_to_string( lt_que ).
  WRITE / |队列 que = { lv_str }|.

  " 访问队首元素（内表下标从 1 开始）
  DATA(lv_front) = lt_que[ 1 ].
  WRITE / |队首元素 front = { lv_front }|.

  " 元素出队
  DATA(lv_pop) = lt_que[ 1 ].
  DELETE lt_que INDEX 1.
  lv_str = zcl_hello_algo_print_util=>list_to_string( lt_que ).
  WRITE / |出队元素 pop = { lv_pop }|.
  WRITE / |出队后 que = { lv_str }|.

  " 获取队列的长度
  DATA(lv_size) = lines( lt_que ).
  WRITE / |队列长度 size = { lv_size }|.

  " 判断队列是否为空
  DATA(lv_is_empty) = xsdbool( lt_que IS INITIAL ).
  WRITE / |队列是否为空 = { zcl_hello_algo_print_util=>bool_to_string( lv_is_empty ) }|.
