" File: linkedlist_queue.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_linkedlist_queue.

" 基于链表实现的队列
CLASS lcl_linkedlist_queue DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    METHODS constructor.

    " 获取队列的长度
    METHODS size
      RETURNING VALUE(rv_size) TYPE i.

    " 判断队列是否为空
    METHODS is_empty
      RETURNING VALUE(rv_is_empty) TYPE abap_bool.

    " 入队
    METHODS push
      IMPORTING iv_num TYPE i.

    " 出队
    METHODS pop
      RETURNING VALUE(rv_num) TYPE i.

    " 访问队首元素
    METHODS peek
      RETURNING VALUE(rv_num) TYPE i.

    " 转化为列表用于打印
    METHODS to_list
      RETURNING VALUE(rt_queue) TYPE ty_ints.

  PRIVATE SECTION.
    DATA mo_front TYPE REF TO zcl_hello_algo_list_node.  " 头节点 front
    DATA mo_rear TYPE REF TO zcl_hello_algo_list_node.   " 尾节点 rear
    DATA mv_size TYPE i.                                " 队列的长度
ENDCLASS.


CLASS lcl_linkedlist_queue IMPLEMENTATION.

  METHOD constructor.
    " 构造方法：头、尾节点为空，长度为 0
  ENDMETHOD.

  METHOD size.
    rv_size = me->mv_size.
  ENDMETHOD.

  METHOD is_empty.
    rv_is_empty = xsdbool( me->mv_size = 0 ).
  ENDMETHOD.

  METHOD push.
    " 在尾节点后添加 num
    DATA(lo_node) = NEW zcl_hello_algo_list_node( iv_num ).
    " 如果队列为空，则令头、尾节点都指向该节点
    IF me->mo_front IS NOT BOUND.
      me->mo_front = lo_node.
      me->mo_rear = lo_node.
    " 如果队列不为空，则将该节点添加到尾节点后
    ELSE.
      me->mo_rear->next = lo_node.
      me->mo_rear = lo_node.
    ENDIF.
    me->mv_size = me->mv_size + 1.
  ENDMETHOD.

  METHOD pop.
    rv_num = me->peek( ).
    " 删除头节点
    me->mo_front = me->mo_front->next.
    me->mv_size = me->mv_size - 1.
  ENDMETHOD.

  METHOD peek.
    IF me->is_empty( ).
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `队列为空`.
    ENDIF.
    rv_num = me->mo_front->val.
  ENDMETHOD.

  METHOD to_list.
    DATA(lo_temp) = me->mo_front.
    WHILE lo_temp IS BOUND.
      APPEND lo_temp->val TO rt_queue.
      lo_temp = lo_temp->next.
    ENDWHILE.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化队列
  DATA(lo_queue) = NEW lcl_linkedlist_queue( ).

  " 元素入队
  lo_queue->push( 1 ).
  lo_queue->push( 3 ).
  lo_queue->push( 2 ).
  lo_queue->push( 5 ).
  lo_queue->push( 4 ).
  DATA(lv_str) = zcl_hello_algo_print_util=>list_to_string( lo_queue->to_list( ) ).
  WRITE / |队列 queue = { lv_str }|.

  " 访问队首元素
  DATA(lv_peek) = lo_queue->peek( ).
  WRITE / |队首元素 front = { lv_peek }|.

  " 元素出队
  DATA(lv_pop_front) = lo_queue->pop( ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_queue->to_list( ) ).
  WRITE / |出队元素 pop = { lv_pop_front }|.
  WRITE / |出队后 queue = { lv_str }|.

  " 获取队列的长度
  DATA(lv_size) = lo_queue->size( ).
  WRITE / |队列长度 size = { lv_size }|.

  " 判断队列是否为空
  DATA(lv_is_empty) = lo_queue->is_empty( ).
  WRITE / |队列是否为空 = { zcl_hello_algo_print_util=>bool_to_string( lv_is_empty ) }|.
