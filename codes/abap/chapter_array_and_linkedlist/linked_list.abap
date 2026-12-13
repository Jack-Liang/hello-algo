" File: linked_list.abap
" Created Time: 2026-12-14
" Author: Jack-Liang
" Compare: index（下标从 1 开始，示例中的索引比 Python 版大 1）

REPORT zha_linked_list.

CLASS lcl_linked_list DEFINITION FINAL.

  PUBLIC SECTION.
    " 在链表的节点 n0 之后插入节点 P
    CLASS-METHODS insert
      IMPORTING io_n0 TYPE REF TO zcl_hello_algo_list_node
                io_p TYPE REF TO zcl_hello_algo_list_node.

    " 删除链表的节点 n0 之后的首个节点
    CLASS-METHODS remove
      IMPORTING io_n0 TYPE REF TO zcl_hello_algo_list_node.

    " 访问链表中索引为 index 的节点（索引从 1 开始）
    CLASS-METHODS access
      IMPORTING io_head TYPE REF TO zcl_hello_algo_list_node
                iv_index TYPE i
      RETURNING VALUE(ro_node) TYPE REF TO zcl_hello_algo_list_node.

    " 在链表中查找值为 target 的首个节点，返回其索引（从 1 开始），未找到则返回 0
    CLASS-METHODS find
      IMPORTING io_head TYPE REF TO zcl_hello_algo_list_node
                iv_target TYPE i
      RETURNING VALUE(rv_index) TYPE i.
ENDCLASS.


CLASS lcl_linked_list IMPLEMENTATION.

  METHOD insert.
    DATA(lo_n1) = io_n0->next.
    io_p->next = lo_n1.
    io_n0->next = io_p.
  ENDMETHOD.

  METHOD remove.
    IF io_n0->next IS NOT BOUND.
      RETURN.
    ENDIF.
    " n0 -> P -> n1
    DATA(lo_p) = io_n0->next.
    DATA(lo_n1) = lo_p->next.
    io_n0->next = lo_n1.
  ENDMETHOD.

  METHOD access.
    DATA(lo_cur) = io_head.
    " 索引从 1 开始，向后移动 index - 1 次即可到达目标节点
    DO iv_index - 1 TIMES.
      IF lo_cur IS NOT BOUND.
        RETURN.
      ENDIF.
      lo_cur = lo_cur->next.
    ENDDO.
    ro_node = lo_cur.
  ENDMETHOD.

  METHOD find.
    DATA(lo_cur) = io_head.
    rv_index = 1.
    WHILE lo_cur IS BOUND.
      IF lo_cur->val = iv_target.
        RETURN.
      ENDIF.
      lo_cur = lo_cur->next.
      rv_index = rv_index + 1.
    ENDWHILE.
    rv_index = 0.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化链表
  " 初始化各个节点
  DATA(lo_n0) = NEW zcl_hello_algo_list_node( 1 ).
  DATA(lo_n1) = NEW zcl_hello_algo_list_node( 3 ).
  DATA(lo_n2) = NEW zcl_hello_algo_list_node( 2 ).
  DATA(lo_n3) = NEW zcl_hello_algo_list_node( 5 ).
  DATA(lo_n4) = NEW zcl_hello_algo_list_node( 4 ).
  " 构建节点之间的引用
  lo_n0->next = lo_n1.
  lo_n1->next = lo_n2.
  lo_n2->next = lo_n3.
  lo_n3->next = lo_n4.
  WRITE / `初始化的链表为`.
  zcl_hello_algo_print_util=>print_linked_list( lo_n0 ).

  " 插入节点
  DATA(lo_p) = NEW zcl_hello_algo_list_node( 0 ).
  lcl_linked_list=>insert( io_n0 = lo_n0 io_p = lo_p ).
  WRITE / `插入节点后的链表为`.
  zcl_hello_algo_print_util=>print_linked_list( lo_n0 ).

  " 删除节点
  lcl_linked_list=>remove( lo_n0 ).
  WRITE / `删除节点后的链表为`.
  zcl_hello_algo_print_util=>print_linked_list( lo_n0 ).

  " 访问节点
  DATA(lo_node) = lcl_linked_list=>access( io_head = lo_n0 iv_index = 4 ).
  WRITE / |链表中索引 4 处的节点的值 = { lo_node->val }|.

  " 查找节点
  DATA(lv_index) = lcl_linked_list=>find( io_head = lo_n0 iv_target = 2 ).
  WRITE / |链表中值为 2 的节点的索引 = { lv_index }|.
