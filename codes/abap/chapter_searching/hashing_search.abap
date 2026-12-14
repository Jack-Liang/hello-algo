" File: hashing_search.abap
" Created Time: 2026-12-14
" Author: Jack-Liang
" Compare: index（数组下标从 1 开始，比对前将输出中“索引”的数值减 1）

REPORT zha_hashing_search.

" 哈希查找（数组下标从 1 开始，Python 版的索引为 0 开始）
CLASS lcl_hashing_search DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_map_entry,
             key TYPE i,
             val TYPE i,
           END OF ty_map_entry.
    TYPES ty_map TYPE STANDARD TABLE OF ty_map_entry WITH EMPTY KEY.
    TYPES: BEGIN OF ty_map_node_entry,
             key TYPE i,
             val TYPE REF TO zcl_hello_algo_list_node,
           END OF ty_map_node_entry.
    TYPES ty_map_node TYPE STANDARD TABLE OF ty_map_node_entry WITH EMPTY KEY.

    " 哈希查找（数组）
    CLASS-METHODS hashing_search_array
      IMPORTING it_hmap TYPE ty_map
                iv_target TYPE i
      RETURNING VALUE(rv_index) TYPE i.

    " 哈希查找（链表）
    CLASS-METHODS hashing_search_linkedlist
      IMPORTING it_hmap TYPE ty_map_node
                iv_target TYPE i
      RETURNING VALUE(ro_node) TYPE REF TO zcl_hello_algo_list_node.
ENDCLASS.


CLASS lcl_hashing_search IMPLEMENTATION.

  METHOD hashing_search_array.
    DATA ls_entry TYPE ty_map_entry.
    " 哈希查找（数组）
    " 哈希表的 key: 目标元素，value: 索引
    " 若哈希表中无此 key ，返回 -1（-1 是“未找到”的标志值，不是数组下标）
    rv_index = -1.
    LOOP AT it_hmap INTO ls_entry.
      IF ls_entry-key = iv_target.
        rv_index = ls_entry-val.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD hashing_search_linkedlist.
    DATA ls_entry TYPE ty_map_node_entry.
    " 哈希查找（链表）
    " 哈希表的 key: 目标元素，value: 节点对象
    " 若哈希表中无此 key ，返回 None（空引用）
    LOOP AT it_hmap INTO ls_entry.
      IF ls_entry-key = iv_target.
        ro_node = ls_entry-val.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lv_target TYPE i.
  lv_target = 3.
  DATA lt_nums TYPE zcl_hello_algo_list_node=>ty_ints.
  DATA lt_map0 TYPE lcl_hashing_search=>ty_map.
  DATA ls_entry TYPE lcl_hashing_search=>ty_map_entry.
  DATA lt_map1 TYPE lcl_hashing_search=>ty_map_node.
  DATA ls_node_entry TYPE lcl_hashing_search=>ty_map_node_entry.
  DATA lv_i TYPE i.
  DATA lv_found TYPE i.
  DATA lo_cur TYPE REF TO zcl_hello_algo_list_node.
  DATA lv_index TYPE i.
  DATA lo_node TYPE REF TO zcl_hello_algo_list_node.
  DATA lv_type TYPE string.

  " 哈希查找（数组）
  lt_nums = VALUE #( ( 1 ) ( 5 ) ( 3 ) ( 2 ) ( 4 ) ( 7 ) ( 5 ) ( 9 ) ( 10 ) ( 8 ) ).
  " 初始化哈希表（key: 元素，value: 索引，数组下标从 1 开始）
  " key 已存在时覆盖，与 Python 字典的赋值语义一致
  DO lines( lt_nums ) TIMES.
    lv_i = sy-index.
    lv_found = 0.
    LOOP AT lt_map0 INTO ls_entry.
      IF ls_entry-key = lt_nums[ lv_i ].
        lv_found = sy-tabix.
        EXIT.
      ENDIF.
    ENDLOOP.
    IF lv_found > 0.
      lt_map0[ lv_found ]-val = lv_i.
    ELSE.
      ls_entry-key = lt_nums[ lv_i ].
      ls_entry-val = lv_i.
      APPEND ls_entry TO lt_map0.
    ENDIF.
  ENDDO.
  lv_index = lcl_hashing_search=>hashing_search_array( it_hmap = lt_map0 iv_target = lv_target ).
  WRITE / |目标元素 3 的索引 = { lv_index }|.

  " 哈希查找（链表）
  DATA(lo_head) = zcl_hello_algo_list_node=>list_to_linked_list( lt_nums ).
  " 初始化哈希表（key: 节点值，value: 节点）
  " key 已存在时覆盖，与 Python 字典的赋值语义一致
  lo_cur = lo_head.
  WHILE lo_cur IS BOUND.
    lv_found = 0.
    LOOP AT lt_map1 INTO ls_node_entry.
      IF ls_node_entry-key = lo_cur->val.
        lv_found = sy-tabix.
        EXIT.
      ENDIF.
    ENDLOOP.
    IF lv_found > 0.
      lt_map1[ lv_found ]-val = lo_cur.
    ELSE.
      ls_node_entry-key = lo_cur->val.
      ls_node_entry-val = lo_cur.
      APPEND ls_node_entry TO lt_map1.
    ENDIF.
    lo_cur = lo_cur->next.
  ENDWHILE.
  lo_node = lcl_hashing_search=>hashing_search_linkedlist( it_hmap = lt_map1 iv_target = lv_target ).
  " ABAP 对象不能直接转为字符串，这里用 RTTI（运行时类型服务）取得对象的类名
  lv_type = cl_abap_typedescr=>describe_by_object_ref( lo_node )->get_relative_name( ).
  WRITE / |目标节点值 3 的对应节点对象为 <{ lv_type } object>|.
