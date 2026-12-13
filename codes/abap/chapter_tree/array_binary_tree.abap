" File: array_binary_tree.abap
" Created Time: 2026-12-14
" Author: Jack-Liang
" Compare: index（数组下标从 1 开始，比对前将输出中“索引为 N”的数值减 1）

REPORT zha_array_binary_tree.

" 数组表示下的二叉树类（数组下标从 1 开始，空位用 zcl_hello_algo_tree_node=>c_none 表示）
CLASS lcl_array_binary_tree DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    METHODS constructor
      IMPORTING it_arr TYPE ty_ints.

    " 列表容量
    METHODS size
      RETURNING VALUE(rv_size) TYPE i.

    " 获取索引为 i 节点的值
    METHODS val
      IMPORTING iv_i TYPE i
      RETURNING VALUE(rv_val) TYPE i.

    " 获取索引为 i 节点的左子节点的索引
    METHODS left
      IMPORTING iv_i TYPE i
      RETURNING VALUE(rv_left) TYPE i.

    " 获取索引为 i 节点的右子节点的索引
    METHODS right
      IMPORTING iv_i TYPE i
      RETURNING VALUE(rv_right) TYPE i.

    " 获取索引为 i 节点的父节点的索引
    METHODS parent
      IMPORTING iv_i TYPE i
      RETURNING VALUE(rv_parent) TYPE i.

    " 层序遍历
    METHODS level_order
      RETURNING VALUE(rt_res) TYPE ty_ints.

    " 深度优先遍历
    METHODS dfs
      IMPORTING iv_i TYPE i
                iv_order TYPE string.

    " 前序遍历
    METHODS pre_order
      RETURNING VALUE(rt_res) TYPE ty_ints.

    " 中序遍历
    METHODS in_order
      RETURNING VALUE(rt_res) TYPE ty_ints.

    " 后序遍历
    METHODS post_order
      RETURNING VALUE(rt_res) TYPE ty_ints.

  PRIVATE SECTION.
    DATA mt_tree TYPE ty_ints.  " 完整二叉树的数组表示
    DATA mt_res TYPE ty_ints.   " 用于保存遍历序列
ENDCLASS.


CLASS lcl_array_binary_tree IMPLEMENTATION.

  METHOD constructor.
    " 构造方法
    me->mt_tree = it_arr.
  ENDMETHOD.

  METHOD size.
    rv_size = lines( me->mt_tree ).
  ENDMETHOD.

  METHOD val.
    " 若索引越界，则返回空位
    IF iv_i < 1 OR iv_i > me->size( ).
      rv_val = zcl_hello_algo_tree_node=>c_none.
      RETURN.
    ENDIF.
    rv_val = me->mt_tree[ iv_i ].
  ENDMETHOD.

  METHOD left.
    " 数组下标从 1 开始，左子节点下标为 2i
    rv_left = 2 * iv_i.
  ENDMETHOD.

  METHOD right.
    " 数组下标从 1 开始，右子节点下标为 2i + 1
    rv_right = 2 * iv_i + 1.
  ENDMETHOD.

  METHOD parent.
    " 数组下标从 1 开始，父节点下标为 i DIV 2（向下取整）
    rv_parent = iv_i DIV 2.
  ENDMETHOD.

  METHOD level_order.
    CLEAR me->mt_res.
    " 直接遍历数组
    DO me->size( ) TIMES.
      IF me->val( sy-index ) <> zcl_hello_algo_tree_node=>c_none.
        APPEND me->val( sy-index ) TO me->mt_res.
      ENDIF.
    ENDDO.
    rt_res = me->mt_res.
  ENDMETHOD.

  METHOD dfs.
    IF me->val( iv_i ) = zcl_hello_algo_tree_node=>c_none.
      RETURN.
    ENDIF.
    " 前序遍历
    IF iv_order = `pre`.
      APPEND me->val( iv_i ) TO me->mt_res.
    ENDIF.
    me->dfs( iv_i = me->left( iv_i ) iv_order = iv_order ).
    " 中序遍历
    IF iv_order = `in`.
      APPEND me->val( iv_i ) TO me->mt_res.
    ENDIF.
    me->dfs( iv_i = me->right( iv_i ) iv_order = iv_order ).
    " 后序遍历
    IF iv_order = `post`.
      APPEND me->val( iv_i ) TO me->mt_res.
    ENDIF.
  ENDMETHOD.

  METHOD pre_order.
    CLEAR me->mt_res.
    me->dfs( iv_i = 1 iv_order = `pre` ).
    rt_res = me->mt_res.
  ENDMETHOD.

  METHOD in_order.
    CLEAR me->mt_res.
    me->dfs( iv_i = 1 iv_order = `in` ).
    rt_res = me->mt_res.
  ENDMETHOD.

  METHOD post_order.
    CLEAR me->mt_res.
    me->dfs( iv_i = 1 iv_order = `post` ).
    rt_res = me->mt_res.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化二叉树
  " 这里借助了一个从数组直接生成二叉树的函数
  DATA lt_arr TYPE zcl_hello_algo_print_util=>ty_ints.
  lt_arr = VALUE #( ( 1 ) ( 2 ) ( 3 ) ( 4 ) ( zcl_hello_algo_tree_node=>c_none ) ( 6 ) ( 7 ) ( 8 ) ( 9 )
                    ( zcl_hello_algo_tree_node=>c_none ) ( zcl_hello_algo_tree_node=>c_none ) ( 12 )
                    ( zcl_hello_algo_tree_node=>c_none ) ( zcl_hello_algo_tree_node=>c_none ) ( 15 ) ).
  DATA(lo_root) = zcl_hello_algo_tree_node=>list_to_tree( lt_arr ).
  SKIP 1.
  WRITE / `初始化二叉树`.
  SKIP 1.
  WRITE / `二叉树的数组表示：`.
  WRITE / zcl_hello_algo_print_util=>list_or_none_to_string( lt_arr ).
  WRITE / `二叉树的链表表示：`.
  zcl_hello_algo_print_util=>print_tree( lo_root ).

  " 数组表示下的二叉树类
  DATA(lo_abt) = NEW lcl_array_binary_tree( lt_arr ).

  " 访问节点
  " 数组下标从 1 开始，因此取 2（对应 Python 版的索引 1）
  DATA(lv_i) = 2.
  DATA(lv_l) = lo_abt->left( lv_i ).
  DATA(lv_r) = lo_abt->right( lv_i ).
  DATA(lv_p) = lo_abt->parent( lv_i ).
  SKIP 1.
  WRITE / |当前节点的索引为 { lv_i } ，值为 { zcl_hello_algo_print_util=>int_or_none_to_string( lo_abt->val( lv_i ) ) }|.
  WRITE / |其左子节点的索引为 { lv_l } ，值为 { zcl_hello_algo_print_util=>int_or_none_to_string( lo_abt->val( lv_l ) ) }|.
  WRITE / |其右子节点的索引为 { lv_r } ，值为 { zcl_hello_algo_print_util=>int_or_none_to_string( lo_abt->val( lv_r ) ) }|.
  WRITE / |其父节点的索引为 { lv_p } ，值为 { zcl_hello_algo_print_util=>int_or_none_to_string( lo_abt->val( lv_p ) ) }|.

  " 遍历树
  DATA(lv_str) = zcl_hello_algo_print_util=>list_to_string( lo_abt->level_order( ) ).
  SKIP 1.
  WRITE / |层序遍历为： { lv_str }|.
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_abt->pre_order( ) ).
  WRITE / |前序遍历为： { lv_str }|.
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_abt->in_order( ) ).
  WRITE / |中序遍历为： { lv_str }|.
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_abt->post_order( ) ).
  WRITE / |后序遍历为： { lv_str }|.
