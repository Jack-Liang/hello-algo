" File: deque.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_deque.

TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

START-OF-SELECTION.
  " Driver Code
  " 初始化双向队列
  " ABAP 没有内置的双向队列类，可以把内表当作双向队列来使用
  " 注意队首入队、出队需要移动元素，时间复杂度为 O(n)
  DATA lt_deq TYPE ty_ints.

  " 元素入队
  APPEND 2 TO lt_deq.  " 添加至队尾
  APPEND 5 TO lt_deq.
  APPEND 4 TO lt_deq.
  INSERT 3 INTO lt_deq INDEX 1.  " 添加至队首
  INSERT 1 INTO lt_deq INDEX 1.
  DATA(lv_str) = zcl_hello_algo_print_util=>list_to_string( lt_deq ).
  WRITE / |双向队列 deque = { lv_str }|.

  " 访问元素
  DATA(lv_front) = lt_deq[ 1 ].                    " 队首元素
  WRITE / |队首元素 front = { lv_front }|.
  DATA(lv_rear) = lt_deq[ lines( lt_deq ) ].       " 队尾元素
  WRITE / |队尾元素 rear = { lv_rear }|.

  " 元素出队
  DATA(lv_pop_front) = lt_deq[ 1 ].  " 队首元素出队
  DELETE lt_deq INDEX 1.
  lv_str = zcl_hello_algo_print_util=>list_to_string( lt_deq ).
  WRITE / |队首出队元素  pop_front = { lv_pop_front }|.
  WRITE / |队首出队后 deque = { lv_str }|.
  DATA(lv_pop_rear) = lt_deq[ lines( lt_deq ) ].  " 队尾元素出队
  DELETE lt_deq INDEX lines( lt_deq ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lt_deq ).
  WRITE / |队尾出队元素  pop_rear = { lv_pop_rear }|.
  WRITE / |队尾出队后 deque = { lv_str }|.

  " 获取双向队列的长度
  DATA(lv_size) = lines( lt_deq ).
  WRITE / |双向队列长度 size = { lv_size }|.

  " 判断双向队列是否为空
  DATA(lv_is_empty) = xsdbool( lt_deq IS INITIAL ).
  WRITE / |双向队列是否为空 = { zcl_hello_algo_print_util=>bool_to_string( lv_is_empty ) }|.
