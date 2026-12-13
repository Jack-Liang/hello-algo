" File: space_complexity.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_space_complexity.

CLASS lcl_space_complexity DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    " 二维列表
    TYPES ty_matrix TYPE STANDARD TABLE OF ty_ints WITH EMPTY KEY.
    " 哈希表：键为整数，值为字符串
    TYPES: BEGIN OF ty_entry,
             key   TYPE i,
             value TYPE string,
           END OF ty_entry,
           ty_map TYPE HASHED TABLE OF ty_entry WITH UNIQUE KEY key.

    " 函数
    CLASS-METHODS function
      RETURNING VALUE(rv_res) TYPE i.

    " 常数阶
    CLASS-METHODS constant
      IMPORTING iv_n TYPE i.

    " 线性阶
    CLASS-METHODS linear
      IMPORTING iv_n TYPE i.

    " 线性阶（递归实现）
    CLASS-METHODS linear_recur
      IMPORTING iv_n TYPE i.

    " 平方阶
    CLASS-METHODS quadratic
      IMPORTING iv_n TYPE i.

    " 平方阶（递归实现）
    CLASS-METHODS quadratic_recur
      IMPORTING iv_n TYPE i
      RETURNING VALUE(rv_res) TYPE i.

    " 指数阶（建立满二叉树）
    CLASS-METHODS build_tree
      IMPORTING iv_n TYPE i
      RETURNING VALUE(ro_root) TYPE REF TO zcl_hello_algo_tree_node.
ENDCLASS.


CLASS lcl_space_complexity IMPLEMENTATION.

  METHOD function.
    " 执行某些操作
    rv_res = 0.
  ENDMETHOD.

  METHOD constant.
    " 常量、变量、对象占用 O(1) 空间
    DATA lv_a TYPE i ##NEEDED.
    DATA(lt_nums) = VALUE ty_ints( FOR lv_i = 1 UNTIL lv_i > 10000 ( 0 ) ) ##NEEDED.
    DATA(lo_node) = NEW zcl_hello_algo_list_node( 0 ) ##NEEDED.
    " 循环中的变量占用 O(1) 空间
    DO iv_n TIMES.
      DATA(lv_c) = 0 ##NEEDED.
    ENDDO.
    " 循环中的函数占用 O(1) 空间
    DO iv_n TIMES.
      function( ).
    ENDDO.
  ENDMETHOD.

  METHOD linear.
    " 长度为 n 的列表占用 O(n) 空间
    DATA(lt_nums) = VALUE ty_ints( FOR lv_i = 1 UNTIL lv_i > iv_n ( 0 ) ) ##NEEDED.
    " 长度为 n 的哈希表占用 O(n) 空间
    DATA lt_hmap TYPE ty_map ##NEEDED.
    DO iv_n TIMES.
      INSERT VALUE #( key = sy-index value = |{ sy-index }| ) INTO TABLE lt_hmap.
    ENDDO.
  ENDMETHOD.

  METHOD linear_recur.
    WRITE / |递归 n = { iv_n }|.
    IF iv_n = 1.
      RETURN.
    ENDIF.
    linear_recur( iv_n - 1 ).
  ENDMETHOD.

  METHOD quadratic.
    " 二维列表占用 O(n^2) 空间
    DATA lt_num_matrix TYPE ty_matrix ##NEEDED.
    DO iv_n TIMES.
      APPEND VALUE ty_ints( FOR lv_j = 1 UNTIL lv_j > iv_n ( 0 ) ) TO lt_num_matrix.
    ENDDO.
  ENDMETHOD.

  METHOD quadratic_recur.
    IF iv_n <= 0.
      rv_res = 0.
      RETURN.
    ENDIF.
    " 数组 nums 长度为 n, n-1, ..., 2, 1
    DATA(lt_nums) = VALUE ty_ints( FOR lv_i = 1 UNTIL lv_i > iv_n ( 0 ) ) ##NEEDED.
    rv_res = quadratic_recur( iv_n - 1 ).
  ENDMETHOD.

  METHOD build_tree.
    IF iv_n = 0.
      RETURN.
    ENDIF.
    ro_root = NEW zcl_hello_algo_tree_node( 0 ).
    ro_root->left = build_tree( iv_n - 1 ).
    ro_root->right = build_tree( iv_n - 1 ).
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA(lv_n) = 5.
  " 常数阶
  lcl_space_complexity=>constant( lv_n ).
  " 线性阶
  lcl_space_complexity=>linear( lv_n ).
  lcl_space_complexity=>linear_recur( lv_n ).
  " 平方阶
  lcl_space_complexity=>quadratic( lv_n ).
  lcl_space_complexity=>quadratic_recur( lv_n ).
  " 指数阶
  DATA(lo_root) = lcl_space_complexity=>build_tree( lv_n ).
  zcl_hello_algo_print_util=>print_tree( lo_root ).
