" File: binary_search_tree.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_binary_search_tree.

" 二叉搜索树
CLASS lcl_binary_search_tree DEFINITION FINAL.

  PUBLIC SECTION.
    METHODS constructor.

    " 获取二叉树根节点
    METHODS get_root
      RETURNING VALUE(ro_root) TYPE REF TO zcl_hello_algo_tree_node.

    " 查找节点
    METHODS search
      IMPORTING iv_num TYPE i
      RETURNING VALUE(ro_node) TYPE REF TO zcl_hello_algo_tree_node.

    " 插入节点
    METHODS insert
      IMPORTING iv_num TYPE i.

    " 删除节点
    METHODS remove
      IMPORTING iv_num TYPE i.

  PRIVATE SECTION.
    DATA mo_root TYPE REF TO zcl_hello_algo_tree_node.
ENDCLASS.


CLASS lcl_binary_search_tree IMPLEMENTATION.

  METHOD constructor.
    " 构造方法：初始化空树
  ENDMETHOD.

  METHOD get_root.
    ro_root = me->mo_root.
  ENDMETHOD.

  METHOD search.
    DATA(lo_cur) = me->mo_root.
    " 循环查找，越过叶节点后跳出
    WHILE lo_cur IS BOUND.
      " 目标节点在 cur 的右子树中
      IF lo_cur->val < iv_num.
        lo_cur = lo_cur->right.
      " 目标节点在 cur 的左子树中
      ELSEIF lo_cur->val > iv_num.
        lo_cur = lo_cur->left.
      " 找到目标节点，跳出循环
      ELSE.
        EXIT.
      ENDIF.
    ENDWHILE.
    ro_node = lo_cur.
  ENDMETHOD.

  METHOD insert.
    DATA lo_pre TYPE REF TO zcl_hello_algo_tree_node.
    " 若树为空，则初始化根节点
    IF me->mo_root IS NOT BOUND.
      me->mo_root = NEW zcl_hello_algo_tree_node( iv_num ).
      RETURN.
    ENDIF.
    " 循环查找，越过叶节点后跳出
    DATA(lo_cur) = me->mo_root.
    WHILE lo_cur IS BOUND.
      " 找到重复节点，直接返回
      IF lo_cur->val = iv_num.
        RETURN.
      ENDIF.
      lo_pre = lo_cur.
      " 插入位置在 cur 的右子树中
      IF lo_cur->val < iv_num.
        lo_cur = lo_cur->right.
      " 插入位置在 cur 的左子树中
      ELSE.
        lo_cur = lo_cur->left.
      ENDIF.
    ENDWHILE.
    " 插入节点
    DATA(lo_node) = NEW zcl_hello_algo_tree_node( iv_num ).
    IF lo_pre->val < iv_num.
      lo_pre->right = lo_node.
    ELSE.
      lo_pre->left = lo_node.
    ENDIF.
  ENDMETHOD.

  METHOD remove.
    DATA lo_pre TYPE REF TO zcl_hello_algo_tree_node.
    " 若树为空，直接提前返回
    IF me->mo_root IS NOT BOUND.
      RETURN.
    ENDIF.
    " 循环查找，越过叶节点后跳出
    DATA(lo_cur) = me->mo_root.
    WHILE lo_cur IS BOUND.
      " 找到待删除节点，跳出循环
      IF lo_cur->val = iv_num.
        EXIT.
      ENDIF.
      lo_pre = lo_cur.
      " 待删除节点在 cur 的右子树中
      IF lo_cur->val < iv_num.
        lo_cur = lo_cur->right.
      " 待删除节点在 cur 的左子树中
      ELSE.
        lo_cur = lo_cur->left.
      ENDIF.
    ENDWHILE.
    " 若无待删除节点，则直接返回
    IF lo_cur IS NOT BOUND.
      RETURN.
    ENDIF.

    " 子节点数量 = 0 or 1
    IF lo_cur->left IS NOT BOUND OR lo_cur->right IS NOT BOUND.
      " 当子节点数量 = 0 / 1 时， child = 空引用 / 该子节点
      DATA(lo_child) = lo_cur->left.
      IF lo_child IS NOT BOUND.
        lo_child = lo_cur->right.
      ENDIF.
      " 删除节点 cur
      IF lo_cur <> me->mo_root.
        IF lo_pre->left = lo_cur.
          lo_pre->left = lo_child.
        ELSE.
          lo_pre->right = lo_child.
        ENDIF.
      ELSE.
        " 若删除节点为根节点，则重新指定根节点
        me->mo_root = lo_child.
      ENDIF.
    " 子节点数量 = 2
    ELSE.
      " 获取中序遍历中 cur 的下一个节点
      DATA(lo_tmp) = lo_cur->right.
      WHILE lo_tmp->left IS BOUND.
        lo_tmp = lo_tmp->left.
      ENDWHILE.
      " 递归删除节点 tmp
      me->remove( lo_tmp->val ).
      " 用 tmp 覆盖 cur
      lo_cur->val = lo_tmp->val.
    ENDIF.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化二叉搜索树
  DATA(lo_bst) = NEW lcl_binary_search_tree( ).
  DATA lt_nums TYPE zcl_hello_algo_print_util=>ty_ints.
  " 请注意，不同的插入顺序会生成不同的二叉树，该序列可以生成一个完美二叉树
  lt_nums = VALUE #( ( 8 ) ( 4 ) ( 12 ) ( 2 ) ( 6 ) ( 10 ) ( 14 ) ( 1 ) ( 3 ) ( 5 ) ( 7 ) ( 9 ) ( 11 ) ( 13 ) ( 15 ) ).
  LOOP AT lt_nums INTO DATA(lv_num).
    lo_bst->insert( lv_num ).
  ENDLOOP.
  SKIP 1.
  WRITE / `初始化的二叉树为`.
  SKIP 1.
  zcl_hello_algo_print_util=>print_tree( lo_bst->get_root( ) ).

  " 查找节点
  DATA(lo_node) = lo_bst->search( 7 ).
  " ABAP 对象不能直接转为字符串，这里用 RTTI（运行时类型服务）取得对象的类名
  DATA(lv_type) = cl_abap_typedescr=>describe_by_object_ref( lo_node )->get_relative_name( ).
  SKIP 1.
  WRITE / |查找到的节点对象为: <{ lv_type } object>，节点值 = { lo_node->val }|.

  " 插入节点
  lo_bst->insert( 16 ).
  SKIP 1.
  WRITE / `插入节点 16 后，二叉树为`.
  SKIP 1.
  zcl_hello_algo_print_util=>print_tree( lo_bst->get_root( ) ).

  " 删除节点
  lo_bst->remove( 1 ).
  SKIP 1.
  WRITE / `删除节点 1 后，二叉树为`.
  SKIP 1.
  zcl_hello_algo_print_util=>print_tree( lo_bst->get_root( ) ).

  lo_bst->remove( 2 ).
  SKIP 1.
  WRITE / `删除节点 2 后，二叉树为`.
  SKIP 1.
  zcl_hello_algo_print_util=>print_tree( lo_bst->get_root( ) ).

  lo_bst->remove( 4 ).
  SKIP 1.
  WRITE / `删除节点 4 后，二叉树为`.
  SKIP 1.
  zcl_hello_algo_print_util=>print_tree( lo_bst->get_root( ) ).
