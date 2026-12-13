" File: array_stack.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_array_stack.

" 基于数组（内表）实现的栈
CLASS lcl_array_stack DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    METHODS constructor.

    " 获取栈的长度
    METHODS size
      RETURNING VALUE(rv_size) TYPE i.

    " 判断栈是否为空
    METHODS is_empty
      RETURNING VALUE(rv_is_empty) TYPE abap_bool.

    " 入栈
    METHODS push
      IMPORTING iv_item TYPE i.

    " 出栈
    METHODS pop
      RETURNING VALUE(rv_num) TYPE i.

    " 访问栈顶元素
    METHODS peek
      RETURNING VALUE(rv_num) TYPE i.

    " 返回列表用于打印
    METHODS to_list
      RETURNING VALUE(rt_list) TYPE ty_ints.

  PRIVATE SECTION.
    DATA mt_stack TYPE ty_ints.  " 用于存储栈元素的内表
ENDCLASS.


CLASS lcl_array_stack IMPLEMENTATION.

  METHOD constructor.
    " 构造方法：内表初始为空
  ENDMETHOD.

  METHOD size.
    rv_size = lines( me->mt_stack ).
  ENDMETHOD.

  METHOD is_empty.
    rv_is_empty = xsdbool( me->size( ) = 0 ).
  ENDMETHOD.

  METHOD push.
    APPEND iv_item TO me->mt_stack.
  ENDMETHOD.

  METHOD pop.
    IF me->is_empty( ).
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `栈为空`.
    ENDIF.
    rv_num = me->mt_stack[ lines( me->mt_stack ) ].
    DELETE me->mt_stack INDEX lines( me->mt_stack ).
  ENDMETHOD.

  METHOD peek.
    IF me->is_empty( ).
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `栈为空`.
    ENDIF.
    rv_num = me->mt_stack[ lines( me->mt_stack ) ].
  ENDMETHOD.

  METHOD to_list.
    rt_list = me->mt_stack.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化栈
  DATA(lo_stack) = NEW lcl_array_stack( ).

  " 元素入栈
  lo_stack->push( 1 ).
  lo_stack->push( 3 ).
  lo_stack->push( 2 ).
  lo_stack->push( 5 ).
  lo_stack->push( 4 ).
  DATA(lv_str) = zcl_hello_algo_print_util=>list_to_string( lo_stack->to_list( ) ).
  WRITE / |栈 stack = { lv_str }|.

  " 访问栈顶元素
  DATA(lv_peek) = lo_stack->peek( ).
  WRITE / |栈顶元素 peek = { lv_peek }|.

  " 元素出栈
  DATA(lv_pop) = lo_stack->pop( ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_stack->to_list( ) ).
  WRITE / |出栈元素 pop = { lv_pop }|.
  WRITE / |出栈后 stack = { lv_str }|.

  " 获取栈的长度
  DATA(lv_size) = lo_stack->size( ).
  WRITE / |栈的长度 size = { lv_size }|.

  " 判断是否为空
  DATA(lv_is_empty) = lo_stack->is_empty( ).
  WRITE / |栈是否为空 = { zcl_hello_algo_print_util=>bool_to_string( lv_is_empty ) }|.
