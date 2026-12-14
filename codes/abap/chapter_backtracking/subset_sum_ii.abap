" File: subset_sum_ii.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_subset_sum_ii.

" 子集和 II（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_subset_sum_ii DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_lists TYPE STANDARD TABLE OF ty_ints WITH EMPTY KEY.

    " 求解子集和 II
    CLASS-METHODS subset_sum_ii
      IMPORTING it_nums TYPE ty_ints
                iv_target TYPE i
      RETURNING VALUE(rt_res) TYPE ty_lists.

    " 将整数列表的列表转为字符串，格式与 Python 的 str(list[list]) 一致，如 [[1, 2], [3, 4]]
    CLASS-METHODS lists_to_string
      IMPORTING it_lists TYPE ty_lists
      RETURNING VALUE(rv_str) TYPE string.

  PRIVATE SECTION.
    " 回溯算法：子集和 II
    CLASS-METHODS backtrack
      IMPORTING iv_target TYPE i
                it_choices TYPE ty_ints
                iv_start TYPE i
      CHANGING ct_state TYPE ty_ints
               ct_res TYPE ty_lists.
ENDCLASS.


CLASS lcl_subset_sum_ii IMPLEMENTATION.

  METHOD backtrack.
    DATA lv_i TYPE i.
    " 回溯算法：子集和 II
    " 子集和等于 target 时，记录解
    IF iv_target = 0.
      APPEND ct_state TO ct_res.
      RETURN.
    ENDIF.
    " 遍历所有选择
    " 剪枝二：从 start 开始遍历，避免生成重复子集
    " 剪枝三：从 start 开始遍历，避免重复选择同一元素
    lv_i = iv_start.
    WHILE lv_i <= lines( it_choices ).
      " 剪枝一：若子集和超过 target ，则直接结束循环
      " 这是因为数组已排序，后边元素更大，子集和一定超过 target
      IF iv_target - it_choices[ lv_i ] < 0.
        EXIT.
      ENDIF.
      " 剪枝四：如果该元素与左边元素相等，说明该搜索分支重复，直接跳过
      IF lv_i > iv_start AND it_choices[ lv_i ] = it_choices[ lv_i - 1 ].
        lv_i = lv_i + 1.
        CONTINUE.
      ENDIF.
      " 尝试：做出选择，更新 target, start
      APPEND it_choices[ lv_i ] TO ct_state.
      " 进行下一轮选择
      backtrack( EXPORTING iv_target = iv_target - it_choices[ lv_i ] it_choices = it_choices iv_start = lv_i + 1
                 CHANGING ct_state = ct_state ct_res = ct_res ).
      " 回退：撤销选择，恢复到之前的状态
      DELETE ct_state INDEX lines( ct_state ).
      lv_i = lv_i + 1.
    ENDWHILE.
  ENDMETHOD.

  METHOD subset_sum_ii.
    DATA lt_nums TYPE ty_ints.
    DATA lt_state TYPE ty_ints.  " 状态（子集）
    " 求解子集和 II
    lt_nums = it_nums.
    " 对 nums 进行排序
    SORT lt_nums BY table_line.
    " 遍历起始点（数组下标从 1 开始）
    backtrack( EXPORTING iv_target = iv_target it_choices = lt_nums iv_start = 1
               CHANGING ct_state = lt_state ct_res = rt_res ).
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
  DATA lt_nums TYPE lcl_subset_sum_ii=>ty_ints.
  lt_nums = VALUE #( ( 4 ) ( 4 ) ( 5 ) ).
  DATA(lv_target) = 9.
  DATA(lt_res) = lcl_subset_sum_ii=>subset_sum_ii( it_nums = lt_nums iv_target = lv_target ).

  WRITE / |输入数组 nums = { zcl_hello_algo_print_util=>list_to_string( lt_nums ) }, target = { lv_target }|.
  WRITE / |所有和等于 { lv_target } 的子集 res = { lcl_subset_sum_ii=>lists_to_string( lt_res ) }|.
