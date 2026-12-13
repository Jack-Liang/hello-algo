" File: binary_tree_dfs.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_binary_tree_dfs.

" 二叉树的深度优先遍历
CLASS lcl_binary_tree_dfs DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 前序遍历
    CLASS-METHODS pre_order
      IMPORTING io_root TYPE REF TO zcl_hello_algo_tree_node
      CHANGING ct_res TYPE ty_ints.

    " 中序遍历
    CLASS-METHODS in_order
      IMPORTING io_root TYPE REF TO zcl_hello_algo_tree_node
      CHANGING ct_res TYPE ty_ints.

    " 后序遍历
    CLASS-METHODS post_order
      IMPORTING io_root TYPE REF TO zcl_hello_algo_tree_node
      CHANGING ct_res TYPE ty_ints.
ENDCLASS.


CLASS lcl_binary_tree_dfs IMPLEMENTATION.

  METHOD pre_order.
    IF io_root IS NOT BOUND.
      RETURN.
    ENDIF.
    " 访问优先级：根节点 -> 左子树 -> 右子树
    APPEND io_root->val TO ct_res.
    pre_order( EXPORTING io_root = io_root->left CHANGING ct_res = ct_res ).
    pre_order( EXPORTING io_root = io_root->right CHANGING ct_res = ct_res ).
  ENDMETHOD.

  METHOD in_order.
    IF io_root IS NOT BOUND.
      RETURN.
    ENDIF.
    " 访问优先级：左子树 -> 根节点 -> 右子树
    in_order( EXPORTING io_root = io_root->left CHANGING ct_res = ct_res ).
    APPEND io_root->val TO ct_res.
    in_order( EXPORTING io_root = io_root->right CHANGING ct_res = ct_res ).
  ENDMETHOD.

  METHOD post_order.
    IF io_root IS NOT BOUND.
      RETURN.
    ENDIF.
    " 访问优先级：左子树 -> 右子树 -> 根节点
    post_order( EXPORTING io_root = io_root->left CHANGING ct_res = ct_res ).
    post_order( EXPORTING io_root = io_root->right CHANGING ct_res = ct_res ).
    APPEND io_root->val TO ct_res.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化二叉树
  " 这里借助了一个从数组直接生成二叉树的函数
  DATA(lo_root) = zcl_hello_algo_tree_node=>list_to_tree( VALUE #( ( 1 ) ( 2 ) ( 3 ) ( 4 ) ( 5 ) ( 6 ) ( 7 ) ) ).
  SKIP 1.
  WRITE / `初始化二叉树`.
  SKIP 1.
  zcl_hello_algo_print_util=>print_tree( lo_root ).

  " 前序遍历
  DATA lt_res TYPE lcl_binary_tree_dfs=>ty_ints.
  lcl_binary_tree_dfs=>pre_order( EXPORTING io_root = lo_root CHANGING ct_res = lt_res ).
  SKIP 1.
  WRITE / |前序遍历的节点打印序列 =  { zcl_hello_algo_print_util=>list_to_string( lt_res ) }|.

  " 中序遍历
  CLEAR lt_res.
  lcl_binary_tree_dfs=>in_order( EXPORTING io_root = lo_root CHANGING ct_res = lt_res ).
  SKIP 1.
  WRITE / |中序遍历的节点打印序列 =  { zcl_hello_algo_print_util=>list_to_string( lt_res ) }|.

  " 后序遍历
  CLEAR lt_res.
  lcl_binary_tree_dfs=>post_order( EXPORTING io_root = lo_root CHANGING ct_res = lt_res ).
  SKIP 1.
  WRITE / |后序遍历的节点打印序列 =  { zcl_hello_algo_print_util=>list_to_string( lt_res ) }|.
