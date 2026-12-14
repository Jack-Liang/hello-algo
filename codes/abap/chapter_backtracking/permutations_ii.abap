" File: permutations_ii.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_permutations_ii.

" 全排列 II（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_permutations_ii DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_bools TYPE STANDARD TABLE OF abap_bool WITH EMPTY KEY.
    TYPES ty_lists TYPE STANDARD TABLE OF ty_ints WITH EMPTY KEY.

    " 全排列 II
    CLASS-METHODS permutations_ii
      IMPORTING it_nums TYPE ty_ints
      RETURNING VALUE(rt_res) TYPE ty_lists.

    " 将整数列表的列表转为字符串，格式与 Python 的 str(list[list]) 一致，如 [[1, 2], [3, 4]]
    CLASS-METHODS lists_to_string
      IMPORTING it_lists TYPE ty_lists
      RETURNING VALUE(rv_str) TYPE string.

  PRIVATE SECTION.
    " 回溯算法：全排列 II
    CLASS-METHODS backtrack
      IMPORTING it_choices TYPE ty_ints
      CHANGING ct_state TYPE ty_ints
               ct_selected TYPE ty_bools
               ct_res TYPE ty_lists.

    " 判断值列表中是否包含某个值（等价于 Python 的 set 成员判断）
    CLASS-METHODS contains
      IMPORTING it_vals TYPE ty_ints
                iv_val TYPE i
      RETURNING VALUE(rv_found) TYPE abap_bool.
ENDCLASS.


CLASS lcl_permutations_ii IMPLEMENTATION.

  METHOD backtrack.
    DATA lv_i TYPE i.
    DATA lt_duplicated TYPE ty_ints.
    " 回溯算法：全排列 II
    " 当状态长度等于元素数量时，记录解
    IF lines( ct_state ) = lines( it_choices ).
      APPEND ct_state TO ct_res.
      RETURN.
    ENDIF.
    " 遍历所有选择
    DO lines( it_choices ) TIMES.
      lv_i = sy-index.
      " 剪枝：不允许重复选择元素 且 不允许重复选择相等元素
      IF ct_selected[ lv_i ] = abap_false
         AND contains( it_vals = lt_duplicated iv_val = it_choices[ lv_i ] ) = abap_false.
        " 尝试：做出选择，更新状态
        APPEND it_choices[ lv_i ] TO lt_duplicated.  " 记录选择过的元素值
        ct_selected[ lv_i ] = abap_true.
        APPEND it_choices[ lv_i ] TO ct_state.
        " 进行下一轮选择
        backtrack( EXPORTING it_choices = it_choices
                   CHANGING ct_state = ct_state ct_selected = ct_selected ct_res = ct_res ).
        " 回退：撤销选择，恢复到之前的状态
        ct_selected[ lv_i ] = abap_false.
        DELETE ct_state INDEX lines( ct_state ).
      ENDIF.
    ENDDO.
  ENDMETHOD.

  METHOD contains.
    " 判断值列表中是否包含某个值
    DATA lv_x TYPE i.
    rv_found = abap_false.
    LOOP AT it_vals INTO lv_x.
      IF lv_x = iv_val.
        rv_found = abap_true.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD permutations_ii.
    DATA lt_state TYPE ty_ints.
    DATA lt_selected TYPE ty_bools.
    " 全排列 II
    " 初始化 selected 标志位
    DO lines( it_nums ) TIMES.
      APPEND abap_false TO lt_selected.
    ENDDO.
    backtrack( EXPORTING it_choices = it_nums CHANGING ct_state = lt_state ct_selected = lt_selected ct_res = rt_res ).
  ENDMETHOD.

  METHOD lists_to_string.
    DATA lt_list TYPE ty_ints.
    rv_str = `[`.
    LOOP AT it_lists INTO lt_list.
      IF sy-tabix > 1.
        rv_str = rv_str && `, `.
      ENDIF.
      rv_str = rv_str && zcl_hello_algo_print_util=>list_to_string( lt_list ).
    ENDLOOP.
    rv_str = rv_str && `]`.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_nums TYPE lcl_permutations_ii=>ty_ints.
  lt_nums = VALUE #( ( 1 ) ( 2 ) ( 2 ) ).

  DATA(lt_res) = lcl_permutations_ii=>permutations_ii( lt_nums ).

  WRITE / |输入数组 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums ) }|.
  WRITE / |所有排列 res = { lcl_permutations_ii=>lists_to_string( lt_res ) }|.
