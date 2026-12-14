" File: linear_search.abap
" Created Time: 2026-12-14
" Author: Jack-Liang
" Compare: index（数组下标从 1 开始，比对前将输出中“索引”的数值减 1）

REPORT zha_linear_search.

" 线性查找（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_linear_search DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 线性查找（数组）
    CLASS-METHODS linear_search_array
      IMPORTING it_nums TYPE ty_ints
                iv_target TYPE i
      RETURNING VALUE(rv_index) TYPE i.

    " 线性查找（链表）
    CLASS-METHODS linear_search_linkedlist
      IMPORTING io_head TYPE REF TO zcl_hello_algo_list_node
                iv_target TYPE i
      RETURNING VALUE(ro_node) TYPE REF TO zcl_hello_algo_list_node.
ENDCLASS.


CLASS lcl_linear_search IMPLEMENTATION.

  METHOD linear_search_array.
    DATA lv_i TYPE i.
    " 线性查找（数组）
    " 遍历数组
    DO lines( it_nums ) TIMES.
      lv_i = sy-index.
      IF it_nums[ lv_i ] = iv_target.  " 找到目标元素，返回其索引
        rv_index = lv_i.
        RETURN.
      ENDIF.
    ENDDO.
    " 未找到目标元素，返回 -1（-1 是“未找到”的标志值，不是数组下标）
    rv_index = -1.
  ENDMETHOD.

  METHOD linear_search_linkedlist.
    DATA lo_head TYPE REF TO zcl_hello_algo_list_node.
    " 线性查找（链表）
    " 遍历链表
    lo_head = io_head.
    WHILE lo_head IS BOUND.
      IF lo_head->val = iv_target.  " 找到目标节点，返回之
        ro_node = lo_head.
        RETURN.
      ENDIF.
      lo_head = lo_head->next.
    ENDWHILE.
    " 未找到目标节点，返回 None（空引用）
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lv_target TYPE i.
  lv_target = 3.
  DATA lt_nums TYPE zcl_hello_algo_list_node=>ty_ints.
  DATA lv_index TYPE i.
  DATA lo_node TYPE REF TO zcl_hello_algo_list_node.
  DATA lv_type TYPE string.

  " 在数组中执行线性查找
  lt_nums = VALUE #( ( 1 ) ( 5 ) ( 3 ) ( 2 ) ( 4 ) ( 7 ) ( 5 ) ( 9 ) ( 10 ) ( 8 ) ).
  lv_index = lcl_linear_search=>linear_search_array( it_nums = lt_nums iv_target = lv_target ).
  WRITE / |目标元素 3 的索引 = { lv_index }|.

  " 在链表中执行线性查找
  DATA(lo_head) = zcl_hello_algo_list_node=>list_to_linked_list( lt_nums ).
  lo_node = lcl_linear_search=>linear_search_linkedlist( io_head = lo_head iv_target = lv_target ).
  " ABAP 对象不能直接转为字符串，这里用 RTTI（运行时类型服务）取得对象的类名
  lv_type = cl_abap_typedescr=>describe_by_object_ref( lo_node )->get_relative_name( ).
  WRITE / |目标节点值 3 的对应节点对象为 <{ lv_type } object>|.
