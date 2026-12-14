" File: preorder_traversal_iii_compact.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_preorder_iii_compact.

" 前序遍历：例题三（在遍历中记录路径，并剪枝）
CLASS lcl_preorder_iii DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_vets TYPE STANDARD TABLE OF REF TO zcl_hello_algo_tree_node WITH EMPTY KEY.
    TYPES ty_vet_lists TYPE STANDARD TABLE OF ty_vets WITH EMPTY KEY.

    " 前序遍历：例题三
    METHODS pre_order
      IMPORTING io_root TYPE REF TO zcl_hello_algo_tree_node.

    " 获取记录的解
    METHODS get_res
      RETURNING VALUE(rt_res) TYPE ty_vet_lists.

  PRIVATE SECTION.
    DATA mt_path TYPE ty_vets.        " 路径（即状态）
    DATA mt_res TYPE ty_vet_lists.    " 记录解
ENDCLASS.


CLASS lcl_preorder_iii IMPLEMENTATION.

  METHOD pre_order.
    " 前序遍历：例题三
    " 剪枝
    IF io_root IS NOT BOUND.
      RETURN.
    ENDIF.
    IF io_root->val = 3.
      RETURN.
    ENDIF.
    " 尝试
    APPEND io_root TO me->mt_path.
    IF io_root->val = 7.
      " 记录解
      APPEND me->mt_path TO me->mt_res.
    ENDIF.
    me->pre_order( io_root->left ).
    me->pre_order( io_root->right ).
    " 回退
    DELETE me->mt_path INDEX lines( me->mt_path ).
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
  DATA(lo_solver) = NEW lcl_preorder_iii( ).
  lo_solver->pre_order( lo_root ).

  " 输出所有根节点到节点 7 的路径，路径中不包含值为 3 的节点
  DATA lt_res TYPE lcl_preorder_iii=>ty_vet_lists.
  DATA lt_path TYPE lcl_preorder_iii=>ty_vets.
  DATA lo_node TYPE REF TO zcl_hello_algo_tree_node.
  DATA lt_vals TYPE zcl_hello_algo_print_util=>ty_ints.
  lt_res = lo_solver->get_res( ).
  SKIP 1.
  WRITE / `输出所有根节点到节点 7 的路径，路径中不包含值为 3 的节点`.
  LOOP AT lt_res INTO lt_path.
    CLEAR lt_vals.
    LOOP AT lt_path INTO lo_node.
      APPEND lo_node->val TO lt_vals.
    ENDLOOP.
    WRITE / zcl_hello_algo_print_util=>list_to_string( lt_vals ).
  ENDLOOP.
