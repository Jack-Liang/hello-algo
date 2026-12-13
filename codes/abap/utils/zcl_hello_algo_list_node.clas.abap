"*----------------------------------------------------------------------*
"* File: zcl_hello_algo_list_node.clas.abap
"* Created Time: 2026-12-14
"* Author: Jack-Liang
"*----------------------------------------------------------------------*
CLASS zcl_hello_algo_list_node DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    " 整数列表，对应 Python 版的 list[int]
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    DATA val TYPE i.                                 " 节点值
    DATA next TYPE REF TO zcl_hello_algo_list_node.  " 后继节点引用

    METHODS constructor IMPORTING iv_val TYPE i.

    " 将列表反序列化为链表
    CLASS-METHODS list_to_linked_list
      IMPORTING it_arr TYPE ty_ints
      RETURNING VALUE(ro_head) TYPE REF TO zcl_hello_algo_list_node.

    " 将链表序列化为列表
    CLASS-METHODS linked_list_to_list
      IMPORTING io_head TYPE REF TO zcl_hello_algo_list_node
      RETURNING VALUE(rt_arr) TYPE ty_ints.
ENDCLASS.


CLASS zcl_hello_algo_list_node IMPLEMENTATION.

  METHOD constructor.
    me->val = iv_val.
  ENDMETHOD.

  METHOD list_to_linked_list.
    DATA(lo_dum) = NEW zcl_hello_algo_list_node( 0 ).
    DATA(lo_head) = lo_dum.
    LOOP AT it_arr INTO DATA(lv_a).
      DATA(lo_node) = NEW zcl_hello_algo_list_node( lv_a ).
      lo_head->next = lo_node.
      lo_head = lo_head->next.
    ENDLOOP.
    ro_head = lo_dum->next.
  ENDMETHOD.

  METHOD linked_list_to_list.
    DATA(lo_head) = io_head.
    WHILE lo_head IS BOUND.
      APPEND lo_head->val TO rt_arr.
      lo_head = lo_head->next.
    ENDWHILE.
  ENDMETHOD.
ENDCLASS.
