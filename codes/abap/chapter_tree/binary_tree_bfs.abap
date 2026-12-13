" File: binary_tree_bfs.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_binary_tree_bfs.

" 二叉树的层序遍历
CLASS lcl_binary_tree_bfs DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 层序遍历
    CLASS-METHODS level_order
      IMPORTING io_root TYPE REF TO zcl_hello_algo_tree_node
      RETURNING VALUE(rt_res) TYPE ty_ints.
ENDCLASS.


CLASS lcl_binary_tree_bfs IMPLEMENTATION.

  METHOD level_order.
    " 初始化队列，加入根节点
    " 初始化一个列表，用于保存遍历序列
    " ABAP 没有内置的队列，这里用内表模拟：队尾入队即追加，队首出队即删除第一行
    DATA lt_queue TYPE STANDARD TABLE OF REF TO zcl_hello_algo_tree_node WITH EMPTY KEY.
    DATA lo_node TYPE REF TO zcl_hello_algo_tree_node.  " 用于保存遍历序列
    APPEND io_root TO lt_queue.  " 根节点入队
    WHILE lt_queue IS NOT INITIAL.
      lo_node = lt_queue[ 1 ].  " 队列出队
      DELETE lt_queue INDEX 1.
      APPEND lo_node->val TO rt_res.  " 保存节点值
      IF lo_node->left IS BOUND.
        APPEND lo_node->left TO lt_queue.  " 左子节点入队
      ENDIF.
      IF lo_node->right IS BOUND.
        APPEND lo_node->right TO lt_queue.  " 右子节点入队
      ENDIF.
    ENDWHILE.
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

  " 层序遍历
  DATA(lt_res) = lcl_binary_tree_bfs=>level_order( lo_root ).
  SKIP 1.
  WRITE / |层序遍历的节点打印序列 =  { zcl_hello_algo_print_util=>list_to_string( lt_res ) }|.
