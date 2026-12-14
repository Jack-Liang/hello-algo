" File: preorder_traversal_i_compact.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_preorder_i_compact.

" 前序遍历：例题一（在遍历中记录解）
CLASS lcl_preorder_i DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_vets TYPE STANDARD TABLE OF REF TO zcl_hello_algo_tree_node WITH EMPTY KEY.

    " 前序遍历：例题一
    METHODS pre_order
      IMPORTING io_root TYPE REF TO zcl_hello_algo_tree_node.

    " 获取记录的解
    METHODS get_res
      RETURNING VALUE(rt_res) TYPE ty_vets.

  PRIVATE SECTION.
    DATA mt_res TYPE ty_vets.  " 记录解
ENDCLASS.


CLASS lcl_preorder_i IMPLEMENTATION.

  METHOD pre_order.
    " 前序遍历：例题一
    IF io_root IS NOT BOUND.
      RETURN.
    ENDIF.
    IF io_root->val = 7.
      " 记录解
      APPEND io_root TO me->mt_res.
    ENDIF.
    me->pre_order( io_root->left ).
    me->pre_order( io_root->right ).
  ENDMETHOD.

  METHOD get_res.
    rt_res = me->mt_res.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA(lo_root) = zcl_hello_algo_tree_node=>list_to_tree( VALUE #( ( 1 ) ( 7 ) ( 3 ) ( 4 ) ( 5 ) ( 6 ) ( 7 ) ) ).
  SKIP 1.
  WRITE / `初始化二叉树`.
  SKIP 1.
  zcl_hello_algo_print_util=>print_tree( lo_root ).

  " 前序遍历
  DATA(lo_solver) = NEW lcl_preorder_i( ).
  lo_solver->pre_order( lo_root ).

  " 输出所有值为 7 的节点
  DATA lt_res TYPE lcl_preorder_i=>ty_vets.
  DATA lo_node TYPE REF TO zcl_hello_algo_tree_node.
  DATA lt_vals TYPE zcl_hello_algo_print_util=>ty_ints.
  lt_res = lo_solver->get_res( ).
  LOOP AT lt_res INTO lo_node.
    APPEND lo_node->val TO lt_vals.
  ENDLOOP.
  SKIP 1.
  WRITE / `输出所有值为 7 的节点`.
  WRITE / zcl_hello_algo_print_util=>list_to_string( lt_vals ).
