" File: linkedlist_deque.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_linkedlist_deque.

" 双向链表节点
CLASS lcl_list_node DEFINITION FINAL.

  PUBLIC SECTION.
    DATA val TYPE i.                                  " 节点值
    DATA next TYPE REF TO lcl_list_node.              " 后继节点引用
    DATA prev TYPE REF TO lcl_list_node.              " 前驱节点引用

    METHODS constructor
      IMPORTING iv_val TYPE i.
ENDCLASS.


CLASS lcl_list_node IMPLEMENTATION.

  METHOD constructor.
    " 构造方法
    me->val = iv_val.
  ENDMETHOD.
ENDCLASS.


" 基于双向链表实现的双向队列
CLASS lcl_linkedlist_deque DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    METHODS constructor.

    " 获取双向队列的长度
    METHODS size
      RETURNING VALUE(rv_size) TYPE i.

    " 判断双向队列是否为空
    METHODS is_empty
      RETURNING VALUE(rv_is_empty) TYPE abap_bool.

    " 入队操作
    METHODS push
      IMPORTING iv_num TYPE i
                iv_is_front TYPE abap_bool.

    " 队首入队
    METHODS push_first
      IMPORTING iv_num TYPE i.

    " 队尾入队
    METHODS push_last
      IMPORTING iv_num TYPE i.

    " 出队操作
    METHODS pop
      IMPORTING iv_is_front TYPE abap_bool
      RETURNING VALUE(rv_val) TYPE i.

    " 队首出队
    METHODS pop_first
      RETURNING VALUE(rv_val) TYPE i.

    " 队尾出队
    METHODS pop_last
      RETURNING VALUE(rv_val) TYPE i.

    " 访问队首元素
    METHODS peek_first
      RETURNING VALUE(rv_val) TYPE i.

    " 访问队尾元素
    METHODS peek_last
      RETURNING VALUE(rv_val) TYPE i.

    " 返回数组用于打印
    METHODS to_array
      RETURNING VALUE(rt_res) TYPE ty_ints.

  PRIVATE SECTION.
    DATA mo_front TYPE REF TO lcl_list_node.  " 头节点 front
    DATA mo_rear TYPE REF TO lcl_list_node.   " 尾节点 rear
    DATA mv_size TYPE i.                      " 双向队列的长度
ENDCLASS.


CLASS lcl_linkedlist_deque IMPLEMENTATION.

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
    DATA(lo_node) = NEW lcl_list_node( iv_num ).
    " 若链表为空，则令 front 和 rear 都指向 node
    IF me->is_empty( ).
      me->mo_front = lo_node.
      me->mo_rear = lo_node.
    " 队首入队操作
    ELSEIF iv_is_front = abap_true.
      " 将 node 添加至链表头部
      me->mo_front->prev = lo_node.
      lo_node->next = me->mo_front.
      me->mo_front = lo_node.  " 更新头节点
    " 队尾入队操作
    ELSE.
      " 将 node 添加至链表尾部
      me->mo_rear->next = lo_node.
      lo_node->prev = me->mo_rear.
      me->mo_rear = lo_node.  " 更新尾节点
    ENDIF.
    me->mv_size = me->mv_size + 1.  " 更新队列长度
  ENDMETHOD.

  METHOD push_first.
    me->push( iv_num = iv_num iv_is_front = abap_true ).
  ENDMETHOD.

  METHOD push_last.
    me->push( iv_num = iv_num iv_is_front = abap_false ).
  ENDMETHOD.

  METHOD pop.
    DATA lv_val TYPE i.
    DATA lo_fnext TYPE REF TO lcl_list_node.
    DATA lo_rprev TYPE REF TO lcl_list_node.
    IF me->is_empty( ).
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `双向队列为空`.
    ENDIF.
    " 队首出队操作
    IF iv_is_front = abap_true.
      lv_val = me->mo_front->val.  " 暂存头节点值
      " 删除头节点
      lo_fnext = me->mo_front->next.
      IF lo_fnext IS BOUND.
        CLEAR lo_fnext->prev.
        CLEAR me->mo_front->next.
      ENDIF.
      me->mo_front = lo_fnext.  " 更新头节点
    " 队尾出队操作
    ELSE.
      lv_val = me->mo_rear->val.  " 暂存尾节点值
      " 删除尾节点
      lo_rprev = me->mo_rear->prev.
      IF lo_rprev IS BOUND.
        CLEAR lo_rprev->next.
        CLEAR me->mo_rear->prev.
      ENDIF.
      me->mo_rear = lo_rprev.  " 更新尾节点
    ENDIF.
    me->mv_size = me->mv_size - 1.  " 更新队列长度
    rv_val = lv_val.
  ENDMETHOD.

  METHOD pop_first.
    rv_val = me->pop( iv_is_front = abap_true ).
  ENDMETHOD.

  METHOD pop_last.
    rv_val = me->pop( iv_is_front = abap_false ).
  ENDMETHOD.

  METHOD peek_first.
    IF me->is_empty( ).
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `双向队列为空`.
    ENDIF.
    rv_val = me->mo_front->val.
  ENDMETHOD.

  METHOD peek_last.
    IF me->is_empty( ).
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `双向队列为空`.
    ENDIF.
    rv_val = me->mo_rear->val.
  ENDMETHOD.

  METHOD to_array.
    DATA(lo_node) = me->mo_front.
    DO me->mv_size TIMES.
      APPEND lo_node->val TO rt_res.
      lo_node = lo_node->next.
    ENDDO.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化双向队列
  DATA(lo_deque) = NEW lcl_linkedlist_deque( ).
  lo_deque->push_last( 3 ).
  lo_deque->push_last( 2 ).
  lo_deque->push_last( 5 ).
  DATA(lv_str) = zcl_hello_algo_print_util=>list_to_string( lo_deque->to_array( ) ).
  WRITE / |双向队列 deque = { lv_str }|.

  " 访问元素
  DATA(lv_peek_first) = lo_deque->peek_first( ).
  WRITE / |队首元素 peek_first = { lv_peek_first }|.
  DATA(lv_peek_last) = lo_deque->peek_last( ).
  WRITE / |队尾元素 peek_last = { lv_peek_last }|.

  " 元素入队
  lo_deque->push_last( 4 ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_deque->to_array( ) ).
  WRITE / |元素 4 队尾入队后 deque = { lv_str }|.
  lo_deque->push_first( 1 ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_deque->to_array( ) ).
  WRITE / |元素 1 队首入队后 deque = { lv_str }|.

  " 元素出队
  DATA(lv_pop_last) = lo_deque->pop_last( ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_deque->to_array( ) ).
  WRITE / |队尾出队元素 = { lv_pop_last } ，队尾出队后 deque = { lv_str }|.
  DATA(lv_pop_first) = lo_deque->pop_first( ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_deque->to_array( ) ).
  WRITE / |队首出队元素 = { lv_pop_first } ，队首出队后 deque = { lv_str }|.

  " 获取双向队列的长度
  DATA(lv_size) = lo_deque->size( ).
  WRITE / |双向队列长度 size = { lv_size }|.

  " 判断双向队列是否为空
  DATA(lv_is_empty) = lo_deque->is_empty( ).
  WRITE / |双向队列是否为空 = { zcl_hello_algo_print_util=>bool_to_string( lv_is_empty ) }|.
