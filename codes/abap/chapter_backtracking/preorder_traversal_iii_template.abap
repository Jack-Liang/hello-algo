" File: preorder_traversal_iii_template.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_preorder_iii_template.

" 回溯算法的框架例题
CLASS lcl_backtrack_template DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_vets TYPE STANDARD TABLE OF REF TO zcl_hello_algo_tree_node WITH EMPTY KEY.
    TYPES ty_vet_lists TYPE STANDARD TABLE OF ty_vets WITH EMPTY KEY.

    " 判断当前状态是否为解
    CLASS-METHODS is_solution
      IMPORTING it_state TYPE ty_vets
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    " 记录解
    CLASS-METHODS record_solution
      IMPORTING it_state TYPE ty_vets
      CHANGING ct_res TYPE ty_vet_lists.

    " 判断在当前状态下，该选择是否合法
    CLASS-METHODS is_valid
      IMPORTING it_state TYPE ty_vets
                iv_choice TYPE REF TO zcl_hello_algo_tree_node
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    " 更新状态
    CLASS-METHODS make_choice
      IMPORTING iv_choice TYPE REF TO zcl_hello_algo_tree_node
      CHANGING ct_state TYPE ty_vets.

    " 恢复状态
    CLASS-METHODS undo_choice
      CHANGING ct_state TYPE ty_vets.

    " 回溯算法：例题三
    CLASS-METHODS backtrack
      IMPORTING it_choices TYPE ty_vets
      CHANGING ct_state TYPE ty_vets
               ct_res TYPE ty_vet_lists.
ENDCLASS.


CLASS lcl_backtrack_template IMPLEMENTATION.

  METHOD is_solution.
    " 判断当前状态是否为解
    IF lines( it_state ) > 0 AND it_state[ lines( it_state ) ]->val = 7.
      rv_ok = abap_true.
    ELSE.
      rv_ok = abap_false.
    ENDIF.
  ENDMETHOD.

  METHOD record_solution.
    " 记录解
    APPEND it_state TO ct_res.
  ENDMETHOD.

  METHOD is_valid.
    " 判断在当前状态下，该选择是否合法
    rv_ok = abap_false.
    IF iv_choice IS BOUND AND iv_choice->val <> 3.
      rv_ok = abap_true.
    ENDIF.
  ENDMETHOD.

  METHOD make_choice.
    " 更新状态
    APPEND iv_choice TO ct_state.
  ENDMETHOD.

  METHOD undo_choice.
    " 恢复状态
    DELETE ct_state INDEX lines( ct_state ).
  ENDMETHOD.

  METHOD backtrack.
    DATA lt_next TYPE ty_vets.
    DATA lo_choice TYPE REF TO zcl_hello_algo_tree_node.
    " 回溯算法：例题三
    " 检查是否为解
    IF is_solution( it_state = ct_state ) = abap_true.
      " 记录解
      record_solution( EXPORTING it_state = ct_state CHANGING ct_res = ct_res ).
    ENDIF.
    " 遍历所有选择
    LOOP AT it_choices INTO lo_choice.
      " 剪枝：检查选择是否合法
      IF is_valid( it_state = ct_state iv_choice = lo_choice ) = abap_true.
        " 尝试：做出选择，更新状态
        make_choice( EXPORTING iv_choice = lo_choice CHANGING ct_state = ct_state ).
        " 进行下一轮选择
        CLEAR lt_next.
        APPEND lo_choice->left TO lt_next.
        APPEND lo_choice->right TO lt_next.
        backtrack( EXPORTING it_choices = lt_next CHANGING ct_state = ct_state ct_res = ct_res ).
        " 回退：撤销选择，恢复到之前的状态
        undo_choice( CHANGING ct_state = ct_state ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA(lo_root) = zcl_hello_algo_tree_node=>list_to_tree( VALUE #( ( 1 ) ( 7 ) ( 3 ) ( 4 ) ( 5 ) ( 6 ) ( 7 ) ) ).
  SKIP 1.
  WRITE / `初始化二叉树`.
  SKIP 1.
  zcl_hello_algo_print_util=>print_tree( lo_root ).

  " 回溯算法
  DATA lt_state TYPE lcl_backtrack_template=>ty_vets.
  DATA lt_res TYPE lcl_backtrack_template=>ty_vet_lists.
  DATA lt_choices TYPE lcl_backtrack_template=>ty_vets.
  DATA lt_path TYPE lcl_backtrack_template=>ty_vets.
  DATA lo_node TYPE REF TO zcl_hello_algo_tree_node.
  DATA lt_vals TYPE zcl_hello_algo_print_util=>ty_ints.
  APPEND lo_root TO lt_choices.
  lcl_backtrack_template=>backtrack( EXPORTING it_choices = lt_choices CHANGING ct_state = lt_state ct_res = lt_res ).

  " 输出所有根节点到节点 7 的路径，要求路径中不包含值为 3 的节点
  SKIP 1.
  WRITE / `输出所有根节点到节点 7 的路径，要求路径中不包含值为 3 的节点`.
  LOOP AT lt_res INTO lt_path.
    CLEAR lt_vals.
    LOOP AT lt_path INTO lo_node.
      APPEND lo_node->val TO lt_vals.
    ENDLOOP.
    WRITE / zcl_hello_algo_print_util=>list_to_string( lt_vals ).
  ENDLOOP.
