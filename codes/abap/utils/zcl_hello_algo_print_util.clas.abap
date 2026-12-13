"*----------------------------------------------------------------------*
"* File: zcl_hello_algo_print_util.clas.abap
"* Created Time: 2026-12-14
"* Author: Jack-Liang
"* Note: 二叉树的打印实现改自 TECHIE DELIGHT
"*       https://www.techiedelight.com/c-program-print-binary-tree/
"*       树干类 lcl_trunk 见同目录的 .clas.locals_imp.abap
"*----------------------------------------------------------------------*
CLASS zcl_hello_algo_print_util DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    " 整数列表，对应 Python 版的 list[int]
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    " 整数矩阵，对应 Python 版的 list[list[int]]
    TYPES ty_matrix TYPE STANDARD TABLE OF ty_ints WITH EMPTY KEY.
    " 字符串列表
    TYPES ty_strs TYPE STANDARD TABLE OF string WITH EMPTY KEY.

    " 将整数转为字符串（负号在左侧，与 Python 的 str() 一致）
    CLASS-METHODS int_to_string
      IMPORTING iv_num TYPE i
      RETURNING VALUE(rv_str) TYPE string.

    " 将布尔值转为字符串（与 Python 的 True / False 一致）
    CLASS-METHODS bool_to_string
      IMPORTING iv_bool TYPE abap_bool
      RETURNING VALUE(rv_str) TYPE string.

    " 将列表转为字符串，格式与 Python 的 str(nums) 一致，如 [1, 3, 2, 5, 4]
    CLASS-METHODS list_to_string
      IMPORTING it_list TYPE ty_ints
      RETURNING VALUE(rv_str) TYPE string.

    " 将可能为空位的整数转为字符串：空位（zcl_hello_algo_tree_node=>c_none）显示为 None
    CLASS-METHODS int_or_none_to_string
      IMPORTING iv_num TYPE i
      RETURNING VALUE(rv_str) TYPE string.

    " 将可能含空位的列表转为字符串，格式与 Python 的 str(list) 一致，如 [1, 2, None, 4]
    CLASS-METHODS list_or_none_to_string
      IMPORTING it_list TYPE ty_ints
      RETURNING VALUE(rv_str) TYPE string.

    " 将字符串列表转为字符串，格式与 Python 的 str(strs) 一致，如 ['a', 'b']
    CLASS-METHODS strs_to_string
      IMPORTING it_strs TYPE ty_strs
      RETURNING VALUE(rv_str) TYPE string.

    " 将矩阵转为字符串，格式与 Python 的 str(mat) 一致，如 [[1, 3], [2, 4]]
    CLASS-METHODS matrix_to_string
      IMPORTING it_mat TYPE ty_matrix
      RETURNING VALUE(rv_str) TYPE string.

    " 打印矩阵
    CLASS-METHODS print_matrix
      IMPORTING it_mat TYPE ty_matrix.

    " 打印链表
    CLASS-METHODS print_linked_list
      IMPORTING io_head TYPE REF TO zcl_hello_algo_list_node.

    " 打印二叉树
    CLASS-METHODS print_tree
      IMPORTING io_root TYPE REF TO zcl_hello_algo_tree_node.

    " 打印哈希表：逐行输出“键 -> 值”
    " 参数可以是任意内表，要求行结构含组件 key 与 value
    CLASS-METHODS print_dict
      IMPORTING it_map TYPE ANY TABLE.

    " 打印堆
    CLASS-METHODS print_heap
      IMPORTING it_heap TYPE ty_ints.

  PRIVATE SECTION.
    " 将列表中的整数用分隔符拼接
    CLASS-METHODS join_ints
      IMPORTING it_list TYPE ty_ints
                iv_sep TYPE string
      RETURNING VALUE(rv_str) TYPE string.

    " 打印二叉树：递归
    CLASS-METHODS print_tree_dfs
      IMPORTING io_root TYPE REF TO zcl_hello_algo_tree_node
                io_prev TYPE REF TO lcl_trunk OPTIONAL
                iv_is_right TYPE abap_bool DEFAULT abap_false.

    " 自底向上拼接树干（对应 Python 版的 show_trunks）
    CLASS-METHODS trunks_to_string
      IMPORTING io_trunk TYPE REF TO lcl_trunk
      RETURNING VALUE(rv_str) TYPE string.
ENDCLASS.


CLASS zcl_hello_algo_print_util IMPLEMENTATION.

  METHOD int_to_string.
    IF iv_num < 0.
      rv_str = |-{ abs( iv_num ) }|.
    ELSE.
      rv_str = |{ iv_num }|.
    ENDIF.
  ENDMETHOD.

  METHOD bool_to_string.
    IF iv_bool = abap_true.
      rv_str = `True`.
    ELSE.
      rv_str = `False`.
    ENDIF.
  ENDMETHOD.

  METHOD join_ints.
    LOOP AT it_list INTO DATA(lv_a).
      IF sy-tabix > 1.
        rv_str = rv_str && iv_sep.
      ENDIF.
      rv_str = rv_str && int_to_string( lv_a ).
    ENDLOOP.
  ENDMETHOD.

  METHOD list_to_string.
    rv_str = `[` && join_ints( it_list = it_list iv_sep = `, ` ) && `]`.
  ENDMETHOD.

  METHOD matrix_to_string.
    rv_str = `[`.
    LOOP AT it_mat INTO DATA(lt_row).
      IF sy-tabix > 1.
        rv_str = rv_str && `, `.
      ENDIF.
      rv_str = rv_str && list_to_string( lt_row ).
    ENDLOOP.
    rv_str = rv_str && `]`.
  ENDMETHOD.

  METHOD print_matrix.
    WRITE / `[`.
    LOOP AT it_mat INTO DATA(lt_arr).
      DATA(lv_line) = `  ` && list_to_string( lt_arr ).
      IF sy-tabix < lines( it_mat ).
        lv_line = lv_line && `,`.
      ENDIF.
      WRITE / lv_line.
    ENDLOOP.
    WRITE / `]`.
  ENDMETHOD.

  METHOD print_linked_list.
    WRITE / join_ints( it_list = zcl_hello_algo_list_node=>linked_list_to_list( io_head )
                       iv_sep  = ` -> ` ).
  ENDMETHOD.

  METHOD print_tree.
    print_tree_dfs( io_root = io_root ).
  ENDMETHOD.

  METHOD print_tree_dfs.
    IF io_root IS NOT BOUND.
      RETURN.
    ENDIF.

    DATA(lv_prev_str) = `    `.
    DATA(lo_trunk) = NEW lcl_trunk( io_prev = io_prev iv_str = lv_prev_str ).
    print_tree_dfs( io_root = io_root->right io_prev = lo_trunk iv_is_right = abap_true ).

    IF io_prev IS NOT BOUND.
      lo_trunk->str = `———`.
    ELSEIF iv_is_right = abap_true.
      lo_trunk->str = `/———`.
      lv_prev_str = `   |`.
    ELSE.
      lo_trunk->str = `\———`.
      io_prev->str = lv_prev_str.
    ENDIF.

    WRITE / |{ trunks_to_string( lo_trunk ) } { io_root->val }|.

    IF io_prev IS BOUND.
      io_prev->str = lv_prev_str.
    ENDIF.
    lo_trunk->str = `   |`.
    print_tree_dfs( io_root = io_root->left io_prev = lo_trunk iv_is_right = abap_false ).
  ENDMETHOD.

  METHOD trunks_to_string.
    IF io_trunk IS BOUND.
      rv_str = trunks_to_string( io_trunk->prev ) && io_trunk->str.
    ENDIF.
  ENDMETHOD.

  METHOD int_or_none_to_string.
    IF iv_num = zcl_hello_algo_tree_node=>c_none.
      rv_str = `None`.
    ELSE.
      rv_str = int_to_string( iv_num ).
    ENDIF.
  ENDMETHOD.

  METHOD list_or_none_to_string.
    rv_str = `[`.
    LOOP AT it_list INTO DATA(lv_num).
      IF sy-tabix > 1.
        rv_str = rv_str && `, `.
      ENDIF.
      rv_str = rv_str && int_or_none_to_string( lv_num ).
    ENDLOOP.
    rv_str = rv_str && `]`.
  ENDMETHOD.

  METHOD strs_to_string.
    rv_str = `[`.
    LOOP AT it_strs INTO DATA(lv_item).
      IF sy-tabix > 1.
        rv_str = rv_str && `, `.
      ENDIF.
      rv_str = rv_str && `'` && lv_item && `'`.
    ENDLOOP.
    rv_str = rv_str && `]`.
  ENDMETHOD.

  METHOD print_dict.
    LOOP AT it_map ASSIGNING FIELD-SYMBOL(<ls_entry>).
      ASSIGN COMPONENT 'KEY' OF STRUCTURE <ls_entry> TO FIELD-SYMBOL(<lv_key>).
      ASSIGN COMPONENT 'VALUE' OF STRUCTURE <ls_entry> TO FIELD-SYMBOL(<lv_value>).
      WRITE / |{ <lv_key> } -> { <lv_value> }|.
    ENDLOOP.
  ENDMETHOD.

  METHOD print_heap.
    WRITE / |堆的数组表示： { list_to_string( it_heap ) }|.
    WRITE / `堆的树状表示：`.
    print_tree( zcl_hello_algo_tree_node=>list_to_tree( it_heap ) ).
  ENDMETHOD.
ENDCLASS.
