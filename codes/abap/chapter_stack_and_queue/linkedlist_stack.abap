" File: linkedlist_stack.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_linkedlist_stack.

" 基于链表实现的栈
CLASS lcl_linkedlist_stack DEFINITION FINAL.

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
      IMPORTING iv_val TYPE i.

    " 出栈
    METHODS pop
      RETURNING VALUE(rv_num) TYPE i.

    " 访问栈顶元素
    METHODS peek
      RETURNING VALUE(rv_num) TYPE i.

    " 转化为列表用于打印
    METHODS to_list
      RETURNING VALUE(rt_arr) TYPE ty_ints.

  PRIVATE SECTION.
    DATA mo_peek TYPE REF TO zcl_hello_algo_list_node.  " 栈顶节点
    DATA mv_size TYPE i.                               " 栈的长度
ENDCLASS.


CLASS lcl_linkedlist_stack IMPLEMENTATION.

  METHOD constructor.
    " 构造方法：栈顶节点为空，长度为 0
  ENDMETHOD.

  METHOD size.
    rv_size = me->mv_size.
  ENDMETHOD.

  METHOD is_empty.
    rv_is_empty = xsdbool( me->mv_size = 0 ).
  ENDMETHOD.

  METHOD push.
    DATA(lo_node) = NEW zcl_hello_algo_list_node( iv_val ).
    lo_node->next = me->mo_peek.
    me->mo_peek = lo_node.
    me->mv_size = me->mv_size + 1.
  ENDMETHOD.

  METHOD pop.
    rv_num = me->peek( ).
    me->mo_peek = me->mo_peek->next.
    me->mv_size = me->mv_size - 1.
  ENDMETHOD.

  METHOD peek.
    IF me->is_empty( ).
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `栈为空`.
    ENDIF.
    rv_num = me->mo_peek->val.
  ENDMETHOD.

  METHOD to_list.
    " 链表是从栈顶到栈底排列的，反转后得到栈的打印顺序
    DATA lt_arr TYPE ty_ints.
    DATA lv_i TYPE i.
    DATA(lo_node) = me->mo_peek.
    WHILE lo_node IS BOUND.
      APPEND lo_node->val TO lt_arr.
      lo_node = lo_node->next.
    ENDWHILE.
    DO lines( lt_arr ) TIMES.
      APPEND lt_arr[ lines( lt_arr ) - lv_i ] TO rt_arr.
      lv_i = lv_i + 1.
    ENDDO.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化栈
  DATA(lo_stack) = NEW lcl_linkedlist_stack( ).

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
