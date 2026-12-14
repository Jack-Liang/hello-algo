" File: build_tree.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_build_tree.

" 构建二叉树（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_build_tree DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES: BEGIN OF ty_pair,
             key TYPE i,
             val TYPE i,
           END OF ty_pair.
    TYPES ty_pairs TYPE STANDARD TABLE OF ty_pair WITH EMPTY KEY.

    " 构建二叉树
    CLASS-METHODS build_tree
      IMPORTING it_preorder TYPE ty_ints
                it_inorder TYPE ty_ints
      RETURNING VALUE(ro_root) TYPE REF TO zcl_hello_algo_tree_node.

  PRIVATE SECTION.
    " 构建二叉树：分治
    CLASS-METHODS dfs
      IMPORTING it_preorder TYPE ty_ints
                it_inorder_map TYPE ty_pairs
                iv_i TYPE i
                iv_l TYPE i
                iv_r TYPE i
      RETURNING VALUE(ro_root) TYPE REF TO zcl_hello_algo_tree_node.

    " 从映射中查询元素对应的索引（等价于 Python 的 inorder_map[val]）
    CLASS-METHODS map_get
      IMPORTING it_map TYPE ty_pairs
                iv_val TYPE i
      RETURNING VALUE(rv_index) TYPE i.
ENDCLASS.


CLASS lcl_build_tree IMPLEMENTATION.

  METHOD dfs.
    DATA lv_m TYPE i.
    " 构建二叉树：分治
    " 子树区间为空时终止
    IF iv_r - iv_l < 0.
      RETURN.  " 返回 None（空引用）
    ENDIF.
    " 初始化根节点
    ro_root = NEW zcl_hello_algo_tree_node( it_preorder[ iv_i ] ).
    " 查询 m ，从而划分左右子树
    lv_m = map_get( it_map = it_inorder_map iv_val = it_preorder[ iv_i ] ).
    " 子问题：构建左子树
    ro_root->left = dfs( it_preorder = it_preorder it_inorder_map = it_inorder_map
                         iv_i = iv_i + 1 iv_l = iv_l iv_r = lv_m - 1 ).
    " 子问题：构建右子树
    ro_root->right = dfs( it_preorder = it_preorder it_inorder_map = it_inorder_map
                          iv_i = iv_i + 1 + lv_m - iv_l iv_l = lv_m + 1 iv_r = iv_r ).
    " 返回根节点
  ENDMETHOD.

  METHOD map_get.
    " 从映射中查询元素对应的索引
    DATA ls_pair TYPE ty_pair.
    LOOP AT it_map INTO ls_pair.
      IF ls_pair-key = iv_val.
        rv_index = ls_pair-val.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD build_tree.
    DATA lt_map TYPE ty_pairs.
    DATA ls_pair TYPE ty_pair.
    DATA lv_i TYPE i.
    " 构建二叉树
    " 初始化哈希表，存储 inorder 元素到索引的映射（数组下标从 1 开始）
    DO lines( it_inorder ) TIMES.
      lv_i = sy-index.
      ls_pair-key = it_inorder[ lv_i ].
      ls_pair-val = lv_i.
      APPEND ls_pair TO lt_map.
    ENDDO.
    ro_root = dfs( it_preorder = it_preorder it_inorder_map = lt_map
                   iv_i = 1 iv_l = 1 iv_r = lines( it_inorder ) ).
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_preorder TYPE lcl_build_tree=>ty_ints.
  lt_preorder = VALUE #( ( 3 ) ( 9 ) ( 2 ) ( 1 ) ( 7 ) ).
  DATA lt_inorder TYPE lcl_build_tree=>ty_ints.
  lt_inorder = VALUE #( ( 9 ) ( 3 ) ( 1 ) ( 2 ) ( 7 ) ).
  WRITE / |前序遍历 = { zcl_hello_algo_print_util=>list_to_string( lt_preorder ) }|.
  WRITE / |中序遍历 = { zcl_hello_algo_print_util=>list_to_string( lt_inorder ) }|.

  DATA(lo_root) = lcl_build_tree=>build_tree( it_preorder = lt_preorder it_inorder = lt_inorder ).
  WRITE / `构建的二叉树为：`.
  zcl_hello_algo_print_util=>print_tree( lo_root ).
