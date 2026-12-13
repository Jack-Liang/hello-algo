" File: avl_tree.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_avl_tree.

" AVL 树
CLASS lcl_avl_tree DEFINITION FINAL.

  PUBLIC SECTION.
    METHODS constructor.

    " 获取二叉树根节点
    METHODS get_root
      RETURNING VALUE(ro_root) TYPE REF TO zcl_hello_algo_tree_node.

    " 获取节点高度
    METHODS height
      IMPORTING io_node TYPE REF TO zcl_hello_algo_tree_node
      RETURNING VALUE(rv_height) TYPE i.

    " 更新节点高度
    METHODS update_height
      IMPORTING io_node TYPE REF TO zcl_hello_algo_tree_node.

    " 获取平衡因子
    METHODS balance_factor
      IMPORTING io_node TYPE REF TO zcl_hello_algo_tree_node
      RETURNING VALUE(rv_factor) TYPE i.

    " 右旋操作
    METHODS right_rotate
      IMPORTING io_node TYPE REF TO zcl_hello_algo_tree_node
      RETURNING VALUE(ro_child) TYPE REF TO zcl_hello_algo_tree_node.

    " 左旋操作
    METHODS left_rotate
      IMPORTING io_node TYPE REF TO zcl_hello_algo_tree_node
      RETURNING VALUE(ro_child) TYPE REF TO zcl_hello_algo_tree_node.

    " 执行旋转操作，使该子树重新恢复平衡
    METHODS rotate
      IMPORTING io_node TYPE REF TO zcl_hello_algo_tree_node
      RETURNING VALUE(ro_node) TYPE REF TO zcl_hello_algo_tree_node.

    " 插入节点
    METHODS insert
      IMPORTING iv_val TYPE i.

    " 递归插入节点（辅助方法）
    METHODS insert_helper
      IMPORTING io_node TYPE REF TO zcl_hello_algo_tree_node
                iv_val TYPE i
      RETURNING VALUE(ro_node) TYPE REF TO zcl_hello_algo_tree_node.

    " 删除节点
    METHODS remove
      IMPORTING iv_val TYPE i.

    " 递归删除节点（辅助方法）
    METHODS remove_helper
      IMPORTING io_node TYPE REF TO zcl_hello_algo_tree_node
                iv_val TYPE i
      RETURNING VALUE(ro_node) TYPE REF TO zcl_hello_algo_tree_node.

    " 查找节点
    METHODS search
      IMPORTING iv_val TYPE i
      RETURNING VALUE(ro_cur) TYPE REF TO zcl_hello_algo_tree_node.

  PRIVATE SECTION.
    DATA mo_root TYPE REF TO zcl_hello_algo_tree_node.
ENDCLASS.


CLASS lcl_avl_tree IMPLEMENTATION.

  METHOD constructor.
    " 构造方法：初始化空树
  ENDMETHOD.

  METHOD get_root.
    ro_root = me->mo_root.
  ENDMETHOD.

  METHOD height.
    " 空节点高度为 -1 ，叶节点高度为 0
    IF io_node IS BOUND.
      rv_height = io_node->height.
    ELSE.
      rv_height = -1.
    ENDIF.
  ENDMETHOD.

  METHOD update_height.
    " 节点高度等于最高子树高度 + 1
    DATA(lv_left_height) = me->height( io_node->left ).
    DATA(lv_right_height) = me->height( io_node->right ).
    IF lv_left_height > lv_right_height.
      io_node->height = lv_left_height + 1.
    ELSE.
      io_node->height = lv_right_height + 1.
    ENDIF.
  ENDMETHOD.

  METHOD balance_factor.
    " 空节点平衡因子为 0
    IF io_node IS NOT BOUND.
      rv_factor = 0.
      RETURN.
    ENDIF.
    " 节点平衡因子 = 左子树高度 - 右子树高度
    rv_factor = me->height( io_node->left ) - me->height( io_node->right ).
  ENDMETHOD.

  METHOD right_rotate.
    DATA(lo_child) = io_node->left.
    DATA(lo_grand_child) = lo_child->right.
    " 以 child 为原点，将 node 向右旋转
    lo_child->right = io_node.
    io_node->left = lo_grand_child.
    " 更新节点高度
    me->update_height( io_node ).
    me->update_height( lo_child ).
    " 返回旋转后子树的根节点
    ro_child = lo_child.
  ENDMETHOD.

  METHOD left_rotate.
    DATA(lo_child) = io_node->right.
    DATA(lo_grand_child) = lo_child->left.
    " 以 child 为原点，将 node 向左旋转
    lo_child->left = io_node.
    io_node->right = lo_grand_child.
    " 更新节点高度
    me->update_height( io_node ).
    me->update_height( lo_child ).
    " 返回旋转后子树的根节点
    ro_child = lo_child.
  ENDMETHOD.

  METHOD rotate.
    " 获取节点 node 的平衡因子
    DATA(lv_balance_factor) = me->balance_factor( io_node ).
    " 左偏树
    IF lv_balance_factor > 1.
      IF me->balance_factor( io_node->left ) >= 0.
        " 右旋
        ro_node = me->right_rotate( io_node ).
      ELSE.
        " 先左旋后右旋
        io_node->left = me->left_rotate( io_node->left ).
        ro_node = me->right_rotate( io_node ).
      ENDIF.
    " 右偏树
    ELSEIF lv_balance_factor < -1.
      IF me->balance_factor( io_node->right ) <= 0.
        " 左旋
        ro_node = me->left_rotate( io_node ).
      ELSE.
        " 先右旋后左旋
        io_node->right = me->right_rotate( io_node->right ).
        ro_node = me->left_rotate( io_node ).
      ENDIF.
    " 平衡树，无须旋转，直接返回
    ELSE.
      ro_node = io_node.
    ENDIF.
  ENDMETHOD.

  METHOD insert.
    me->mo_root = me->insert_helper( io_node = me->mo_root iv_val = iv_val ).
  ENDMETHOD.

  METHOD insert_helper.
    IF io_node IS NOT BOUND.
      ro_node = NEW zcl_hello_algo_tree_node( iv_val ).
      RETURN.
    ENDIF.
    " 1. 查找插入位置并插入节点
    IF iv_val < io_node->val.
      io_node->left = me->insert_helper( io_node = io_node->left iv_val = iv_val ).
    ELSEIF iv_val > io_node->val.
      io_node->right = me->insert_helper( io_node = io_node->right iv_val = iv_val ).
    ELSE.
      " 重复节点不插入，直接返回
      ro_node = io_node.
      RETURN.
    ENDIF.
    " 更新节点高度
    me->update_height( io_node ).
    " 2. 执行旋转操作，使该子树重新恢复平衡
    ro_node = me->rotate( io_node ).
  ENDMETHOD.

  METHOD remove.
    me->mo_root = me->remove_helper( io_node = me->mo_root iv_val = iv_val ).
  ENDMETHOD.

  METHOD remove_helper.
    DATA lo_node TYPE REF TO zcl_hello_algo_tree_node.
    DATA lo_child TYPE REF TO zcl_hello_algo_tree_node.
    DATA lo_temp TYPE REF TO zcl_hello_algo_tree_node.
    IF io_node IS NOT BOUND.
      RETURN.
    ENDIF.
    lo_node = io_node.
    " 1. 查找节点并删除
    IF iv_val < lo_node->val.
      lo_node->left = me->remove_helper( io_node = lo_node->left iv_val = iv_val ).
    ELSEIF iv_val > lo_node->val.
      lo_node->right = me->remove_helper( io_node = lo_node->right iv_val = iv_val ).
    ELSE.
      IF lo_node->left IS NOT BOUND OR lo_node->right IS NOT BOUND.
        " child = 左子节点，没有则取右子节点
        lo_child = lo_node->left.
        IF lo_child IS NOT BOUND.
          lo_child = lo_node->right.
        ENDIF.
        " 子节点数量 = 0 ，直接删除 node 并返回
        IF lo_child IS NOT BOUND.
          RETURN.
        " 子节点数量 = 1 ，直接删除 node
        ELSE.
          lo_node = lo_child.
        ENDIF.
      ELSE.
        " 子节点数量 = 2 ，则将中序遍历的下个节点删除，并用该节点替换当前节点
        lo_temp = lo_node->right.
        WHILE lo_temp->left IS BOUND.
          lo_temp = lo_temp->left.
        ENDWHILE.
        lo_node->right = me->remove_helper( io_node = lo_node->right iv_val = lo_temp->val ).
        lo_node->val = lo_temp->val.
      ENDIF.
    ENDIF.
    " 更新节点高度
    me->update_height( lo_node ).
    " 2. 执行旋转操作，使该子树重新恢复平衡
    ro_node = me->rotate( lo_node ).
  ENDMETHOD.

  METHOD search.
    DATA(lo_cur) = me->mo_root.
    " 循环查找，越过叶节点后跳出
    WHILE lo_cur IS BOUND.
      " 目标节点在 cur 的右子树中
      IF lo_cur->val < iv_val.
        lo_cur = lo_cur->right.
      " 目标节点在 cur 的左子树中
      ELSEIF lo_cur->val > iv_val.
        lo_cur = lo_cur->left.
      " 找到目标节点，跳出循环
      ELSE.
        EXIT.
      ENDIF.
    ENDWHILE.
    " 返回目标节点
    ro_cur = lo_cur.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化空 AVL 树
  DATA(lo_avl_tree) = NEW lcl_avl_tree( ).

  " 插入节点
  " 请关注插入节点后，AVL 树是如何保持平衡的
  LOOP AT VALUE zcl_hello_algo_print_util=>ty_ints( ( 1 ) ( 2 ) ( 3 ) ( 4 ) ( 5 ) ( 8 ) ( 7 ) ( 9 ) ( 10 ) ( 6 ) )
       INTO DATA(lv_val).
    lo_avl_tree->insert( lv_val ).
    SKIP 1.
    WRITE / |插入节点 { lv_val } 后，AVL 树为|.
    zcl_hello_algo_print_util=>print_tree( lo_avl_tree->get_root( ) ).
  ENDLOOP.

  " 插入重复节点
  lo_avl_tree->insert( 7 ).
  SKIP 1.
  WRITE / `插入节点 7 后，AVL 树为`.
  zcl_hello_algo_print_util=>print_tree( lo_avl_tree->get_root( ) ).

  " 删除节点
  " 请关注删除节点后，AVL 树是如何保持平衡的
  LOOP AT VALUE zcl_hello_algo_print_util=>ty_ints( ( 8 ) ( 5 ) ( 4 ) ) INTO DATA(lv_val_remove).
    lo_avl_tree->remove( lv_val_remove ).
    SKIP 1.
    WRITE / |删除节点 { lv_val_remove } 后，AVL 树为|.
    zcl_hello_algo_print_util=>print_tree( lo_avl_tree->get_root( ) ).
  ENDLOOP.

  DATA(lo_result_node) = lo_avl_tree->search( 7 ).
  " ABAP 对象不能直接转为字符串，这里用 RTTI（运行时类型服务）取得对象的类名
  DATA(lv_type) = cl_abap_typedescr=>describe_by_object_ref( lo_result_node )->get_relative_name( ).
  SKIP 1.
  WRITE / |查找到的节点对象为 <{ lv_type } object>，节点值 = { lo_result_node->val }|.
