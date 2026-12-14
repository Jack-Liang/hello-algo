" File: subset_sum_i_naive.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_subset_sum_i_naive.

" 子集和 I 的简单实现（包含重复子集）
CLASS lcl_subset_sum_naive DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_lists TYPE STANDARD TABLE OF ty_ints WITH EMPTY KEY.

    " 求解子集和 I（包含重复子集）
    CLASS-METHODS subset_sum_i_naive
      IMPORTING it_nums TYPE ty_ints
                iv_target TYPE i
      RETURNING VALUE(rt_res) TYPE ty_lists.

    " 将整数列表的列表转为字符串，格式与 Python 的 str(list[list]) 一致，如 [[1, 2], [3, 4]]
    CLASS-METHODS lists_to_string
      IMPORTING it_lists TYPE ty_lists
      RETURNING VALUE(rv_str) TYPE string.

  PRIVATE SECTION.
    " 回溯算法：子集和 I
    CLASS-METHODS backtrack
      IMPORTING iv_target TYPE i
                it_choices TYPE ty_ints
      CHANGING ct_state TYPE ty_ints
               cv_total TYPE i
               ct_res TYPE ty_lists.
ENDCLASS.


CLASS lcl_subset_sum_naive IMPLEMENTATION.

  METHOD backtrack.
    DATA lv_i TYPE i.
    DATA lv_next_total TYPE i.
    " 回溯算法：子集和 I
    " 子集和等于 target 时，记录解
    IF cv_total = iv_target.
      APPEND ct_state TO ct_res.
      RETURN.
    ENDIF.
    " 遍历所有选择
    DO lines( it_choices ) TIMES.
      lv_i = sy-index.
      " 剪枝：若子集和超过 target ，则跳过该选择
      IF cv_total + it_choices[ lv_i ] > iv_target.
        CONTINUE.
      ENDIF.
      " 尝试：做出选择，更新元素和 total
      APPEND it_choices[ lv_i ] TO ct_state.
      " 进行下一轮选择
      lv_next_total = cv_total + it_choices[ lv_i ].
      backtrack( EXPORTING iv_target = iv_target it_choices = it_choices
                 CHANGING ct_state = ct_state cv_total = lv_next_total ct_res = ct_res ).
      " 回退：撤销选择，恢复到之前的状态
      DELETE ct_state INDEX lines( ct_state ).
    ENDDO.
  ENDMETHOD.

  METHOD subset_sum_i_naive.
    DATA lt_state TYPE ty_ints.  " 状态（子集）
    DATA lv_total TYPE i.        " 子集和
    " 求解子集和 I（包含重复子集）
    backtrack( EXPORTING iv_target = iv_target it_choices = it_nums
               CHANGING ct_state = lt_state cv_total = lv_total ct_res = rt_res ).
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
  DATA lt_nums TYPE lcl_subset_sum_naive=>ty_ints.
  lt_nums = VALUE #( ( 3 ) ( 4 ) ( 5 ) ).
  DATA(lv_target) = 9.
  DATA(lt_res) = lcl_subset_sum_naive=>subset_sum_i_naive( it_nums = lt_nums iv_target = lv_target ).

  WRITE / |输入数组 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums ) }, target = { lv_target }|.
  WRITE / |所有和等于 { lv_target } 的子集 res = { lcl_subset_sum_naive=>lists_to_string( lt_res ) }|.
  WRITE / |请注意，该方法输出的结果包含重复集合|.
