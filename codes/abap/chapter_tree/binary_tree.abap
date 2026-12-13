" File: binary_tree.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_binary_tree.

START-OF-SELECTION.
  " Driver Code
  " 初始化二叉树
  " 初始化节点
  DATA(lo_n1) = NEW zcl_hello_algo_tree_node( iv_val = 1 ).
  DATA(lo_n2) = NEW zcl_hello_algo_tree_node( iv_val = 2 ).
  DATA(lo_n3) = NEW zcl_hello_algo_tree_node( iv_val = 3 ).
  DATA(lo_n4) = NEW zcl_hello_algo_tree_node( iv_val = 4 ).
  DATA(lo_n5) = NEW zcl_hello_algo_tree_node( iv_val = 5 ).
  " 构建节点之间的引用（指针）
  lo_n1->left = lo_n2.
  lo_n1->right = lo_n3.
  lo_n2->left = lo_n4.
  lo_n2->right = lo_n5.
  SKIP 1.
  WRITE / `初始化二叉树`.
  SKIP 1.
  zcl_hello_algo_print_util=>print_tree( lo_n1 ).

  " 插入与删除节点
  DATA(lo_p) = NEW zcl_hello_algo_tree_node( iv_val = 0 ).
  " 在 n1 -> n2 中间插入节点 P
  lo_n1->left = lo_p.
  lo_p->left = lo_n2.
  SKIP 1.
  WRITE / `插入节点 P 后`.
  SKIP 1.
  zcl_hello_algo_print_util=>print_tree( lo_n1 ).
  " 删除节点
  lo_n1->left = lo_n2.
  SKIP 1.
  WRITE / `删除节点 P 后`.
  SKIP 1.
  zcl_hello_algo_print_util=>print_tree( lo_n1 ).
