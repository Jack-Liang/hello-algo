" File: stack.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_stack.

TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

START-OF-SELECTION.
  " Driver Code
  " 初始化栈
  " ABAP 没有内置的栈类，可以把内表当作栈来使用
  DATA lt_stack TYPE ty_ints.

  " 元素入栈
  APPEND 1 TO lt_stack.
  APPEND 3 TO lt_stack.
  APPEND 2 TO lt_stack.
  APPEND 5 TO lt_stack.
  APPEND 4 TO lt_stack.
  DATA(lv_str) = zcl_hello_algo_print_util=>list_to_string( lt_stack ).
  WRITE / |栈 stack = { lv_str }|.

  " 访问栈顶元素（内表下标从 1 开始）
  DATA(lv_peek) = lt_stack[ lines( lt_stack ) ].
  WRITE / |栈顶元素 peek = { lv_peek }|.

  " 元素出栈
  DATA(lv_pop) = lt_stack[ lines( lt_stack ) ].
  DELETE lt_stack INDEX lines( lt_stack ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lt_stack ).
  WRITE / |出栈元素 pop = { lv_pop }|.
  WRITE / |出栈后 stack = { lv_str }|.

  " 获取栈的长度
  DATA(lv_size) = lines( lt_stack ).
  WRITE / |栈的长度 size = { lv_size }|.

  " 判断是否为空
  DATA(lv_is_empty) = xsdbool( lt_stack IS INITIAL ).
  WRITE / |栈是否为空 = { zcl_hello_algo_print_util=>bool_to_string( lv_is_empty ) }|.
