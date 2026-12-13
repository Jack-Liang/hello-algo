"*----------------------------------------------------------------------*
"* File: zcl_hello_algo_tree_node.clas.abap
"* Created Time: 2026-12-14
"* Author: Jack-Liang
"*----------------------------------------------------------------------*
CLASS zcl_hello_algo_tree_node DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    " 二叉树的数组表示中，空节点的占位值（对应 Python 版的 None）
    CONSTANTS c_none TYPE i VALUE 2147483647.

    " 二叉树的数组表示，对应 Python 版的 list[int]
    TYPES ty_tree TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    DATA val TYPE i.                                 " 节点值
    DATA height TYPE i.                              " 节点高度
    DATA left TYPE REF TO zcl_hello_algo_tree_node.  " 左子节点引用
    DATA right TYPE REF TO zcl_hello_algo_tree_node. " 右子节点引用

    " 序列化编码规则请参考：
    " https://www.hello-algo.com/chapter_tree/array_representation_of_tree/
    " 二叉树的数组表示：
    " [1, 2, 3, 4, None, 6, 7, 8, 9, None, None, 12, None, None, 15]
    " 二叉树的链表表示：
    "             /——— 15
    "         /——— 7
    "     /——— 3
    "    |    \——— 6
    "    |        \——— 12
    " ——— 1
    "     \——— 2
    "        |    /——— 9
    "         \——— 4
    "             \——— 8
    METHODS constructor IMPORTING iv_val TYPE i DEFAULT 0.

    " 将列表反序列化为二叉树：递归
    " 参数 i 为 0 起始的下标，访问内表时需要 +1
    CLASS-METHODS list_to_tree_dfs
      IMPORTING it_arr TYPE ty_tree
                iv_i TYPE i
      RETURNING VALUE(ro_root) TYPE REF TO zcl_hello_algo_tree_node.

    " 将列表反序列化为二叉树
    CLASS-METHODS list_to_tree
      IMPORTING it_arr TYPE ty_tree
      RETURNING VALUE(ro_root) TYPE REF TO zcl_hello_algo_tree_node.

    " 将二叉树序列化为列表：递归
    CLASS-METHODS tree_to_list_dfs
      IMPORTING io_root TYPE REF TO zcl_hello_algo_tree_node
                iv_i TYPE i
      CHANGING ct_res TYPE ty_tree.

    " 将二叉树序列化为列表
    CLASS-METHODS tree_to_list
      IMPORTING io_root TYPE REF TO zcl_hello_algo_tree_node
      RETURNING VALUE(rt_res) TYPE ty_tree.
ENDCLASS.


CLASS zcl_hello_algo_tree_node IMPLEMENTATION.

  METHOD constructor.
    me->val = iv_val.
  ENDMETHOD.

  METHOD list_to_tree_dfs.
    " 如果索引超出数组长度，或者对应的元素为 None ，则返回 None
    IF iv_i < 0 OR iv_i >= lines( it_arr ).
      RETURN.
    ENDIF.
    IF it_arr[ iv_i + 1 ] = c_none.
      RETURN.
    ENDIF.
    " 构建当前节点
    ro_root = NEW zcl_hello_algo_tree_node( it_arr[ iv_i + 1 ] ).
    " 递归构建左右子树
    ro_root->left = list_to_tree_dfs( it_arr = it_arr iv_i = 2 * iv_i + 1 ).
    ro_root->right = list_to_tree_dfs( it_arr = it_arr iv_i = 2 * iv_i + 2 ).
  ENDMETHOD.

  METHOD list_to_tree.
    ro_root = list_to_tree_dfs( it_arr = it_arr iv_i = 0 ).
  ENDMETHOD.

  METHOD tree_to_list_dfs.
    IF io_root IS NOT BOUND.
      RETURN.
    ENDIF.
    " 用占位值 None 将结果补齐到索引 i
    WHILE iv_i >= lines( ct_res ).
      APPEND c_none TO ct_res.
    ENDWHILE.
    ct_res[ iv_i + 1 ] = io_root->val.
    tree_to_list_dfs( EXPORTING io_root = io_root->left iv_i = 2 * iv_i + 1 CHANGING ct_res = ct_res ).
    tree_to_list_dfs( EXPORTING io_root = io_root->right iv_i = 2 * iv_i + 2 CHANGING ct_res = ct_res ).
  ENDMETHOD.

  METHOD tree_to_list.
    tree_to_list_dfs( EXPORTING io_root = io_root iv_i = 0 CHANGING ct_res = rt_res ).
  ENDMETHOD.
ENDCLASS.
