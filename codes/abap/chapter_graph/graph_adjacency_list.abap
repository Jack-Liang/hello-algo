" File: graph_adjacency_list.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_graph_adjacency_list.

" 基于邻接表实现的无向图类
" ABAP 没有以对象引用为键的哈希表，这里用内表模拟：
" 每行保存一个顶点（按插入顺序）及其所有邻接顶点的值，等价于 Python 的 dict[Vertex, list[Vertex]]
CLASS lcl_graph_adj_list DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES: BEGIN OF ty_edge,
             vet1 TYPE REF TO zcl_hello_algo_vertex,
             vet2 TYPE REF TO zcl_hello_algo_vertex,
           END OF ty_edge.
    TYPES ty_edges TYPE STANDARD TABLE OF ty_edge WITH EMPTY KEY.
    TYPES: BEGIN OF ty_adj_entry,
             val TYPE i,
             " 该顶点的所有邻接顶点的值
             vals TYPE ty_ints,
           END OF ty_adj_entry.
    TYPES ty_adj TYPE STANDARD TABLE OF ty_adj_entry WITH EMPTY KEY.

    METHODS constructor
      IMPORTING it_edges TYPE ty_edges.

    " 获取顶点数量
    METHODS size
      RETURNING VALUE(rv_size) TYPE i.

    " 添加边
    METHODS add_edge
      IMPORTING io_vet1 TYPE REF TO zcl_hello_algo_vertex
                io_vet2 TYPE REF TO zcl_hello_algo_vertex.

    " 删除边
    METHODS remove_edge
      IMPORTING io_vet1 TYPE REF TO zcl_hello_algo_vertex
                io_vet2 TYPE REF TO zcl_hello_algo_vertex.

    " 添加顶点
    METHODS add_vertex
      IMPORTING io_vet TYPE REF TO zcl_hello_algo_vertex.

    " 删除顶点
    METHODS remove_vertex
      IMPORTING io_vet TYPE REF TO zcl_hello_algo_vertex.

    " 打印邻接表
    METHODS print.

  PRIVATE SECTION.
    DATA mt_adj TYPE ty_adj.  " 邻接表，key：顶点值，value：该顶点的所有邻接顶点的值

    " 按顶点值查找邻接表行号，找不到返回 0
    METHODS find
      IMPORTING iv_val TYPE i
      RETURNING VALUE(rv_index) TYPE i.
ENDCLASS.


CLASS lcl_graph_adj_list IMPLEMENTATION.

  METHOD constructor.
    DATA ls_edge TYPE ty_edge.
    " 构造方法
    " 添加所有顶点和边
    LOOP AT it_edges INTO ls_edge.
      me->add_vertex( ls_edge-vet1 ).
      me->add_vertex( ls_edge-vet2 ).
      me->add_edge( io_vet1 = ls_edge-vet1 io_vet2 = ls_edge-vet2 ).
    ENDLOOP.
  ENDMETHOD.

  METHOD size.
    " 获取顶点数量
    rv_size = lines( me->mt_adj ).
  ENDMETHOD.

  METHOD add_edge.
    DATA ls_entry TYPE ty_adj_entry.
    DATA lv_idx TYPE i.
    " 添加边
    " 示例中顶点值唯一，这里用顶点值判断顶点是否存在
    IF me->find( io_vet1->val ) = 0 OR me->find( io_vet2->val ) = 0 OR io_vet1->val = io_vet2->val.
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `顶点不存在`.
    ENDIF.
    " 添加边 vet1 - vet2
    lv_idx = me->find( io_vet1->val ).
    ls_entry = me->mt_adj[ lv_idx ].
    APPEND io_vet2->val TO ls_entry-vals.
    me->mt_adj[ lv_idx ] = ls_entry.
    lv_idx = me->find( io_vet2->val ).
    ls_entry = me->mt_adj[ lv_idx ].
    APPEND io_vet1->val TO ls_entry-vals.
    me->mt_adj[ lv_idx ] = ls_entry.
  ENDMETHOD.

  METHOD remove_edge.
    DATA ls_entry TYPE ty_adj_entry.
    DATA lv_idx TYPE i.
    " 删除边
    IF me->find( io_vet1->val ) = 0 OR me->find( io_vet2->val ) = 0 OR io_vet1->val = io_vet2->val.
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `顶点不存在`.
    ENDIF.
    " 删除边 vet1 - vet2
    lv_idx = me->find( io_vet1->val ).
    ls_entry = me->mt_adj[ lv_idx ].
    DELETE ls_entry-vals WHERE table_line = io_vet2->val.
    me->mt_adj[ lv_idx ] = ls_entry.
    lv_idx = me->find( io_vet2->val ).
    ls_entry = me->mt_adj[ lv_idx ].
    DELETE ls_entry-vals WHERE table_line = io_vet1->val.
    me->mt_adj[ lv_idx ] = ls_entry.
  ENDMETHOD.

  METHOD add_vertex.
    DATA ls_entry TYPE ty_adj_entry.
    " 添加顶点
    IF me->find( io_vet->val ) > 0.
      RETURN.
    ENDIF.
    " 在邻接表中添加一个新链表
    ls_entry-val = io_vet->val.
    APPEND ls_entry TO me->mt_adj.
  ENDMETHOD.

  METHOD remove_vertex.
    DATA ls_entry TYPE ty_adj_entry.
    DATA lv_idx TYPE i.
    " 删除顶点
    lv_idx = me->find( io_vet->val ).
    IF lv_idx = 0.
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `顶点不存在`.
    ENDIF.
    " 在邻接表中删除顶点 vet 对应的链表
    DELETE me->mt_adj INDEX lv_idx.
    " 遍历其他顶点的链表，删除所有包含 vet 的边
    DO lines( me->mt_adj ) TIMES.
      lv_idx = sy-index.
      ls_entry = me->mt_adj[ lv_idx ].
      DELETE ls_entry-vals WHERE table_line = io_vet->val.
      me->mt_adj[ lv_idx ] = ls_entry.
    ENDDO.
  ENDMETHOD.

  METHOD print.
    DATA ls_entry TYPE ty_adj_entry.
    " 打印邻接表
    WRITE / `邻接表 =`.
    LOOP AT me->mt_adj INTO ls_entry.
      WRITE / |{ ls_entry-val }: { zcl_hello_algo_print_util=>list_to_string( ls_entry-vals ) },|.
    ENDLOOP.
  ENDMETHOD.

  METHOD find.
    " 按顶点值查找邻接表行号，找不到返回 0
    rv_index = 0.
    LOOP AT me->mt_adj TRANSPORTING NO FIELDS WHERE val = iv_val.
      rv_index = sy-tabix.
      EXIT.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化无向图
  DATA lt_vals TYPE zcl_hello_algo_vertex=>ty_ints.
  lt_vals = VALUE #( ( 1 ) ( 3 ) ( 2 ) ( 5 ) ( 4 ) ).
  DATA(lo_v) = zcl_hello_algo_vertex=>vals_to_vets( lt_vals ).
  DATA lt_edges TYPE lcl_graph_adj_list=>ty_edges.
  lt_edges = VALUE #( ( vet1 = lo_v[ 1 ] vet2 = lo_v[ 2 ] )
                      ( vet1 = lo_v[ 1 ] vet2 = lo_v[ 4 ] )
                      ( vet1 = lo_v[ 2 ] vet2 = lo_v[ 3 ] )
                      ( vet1 = lo_v[ 3 ] vet2 = lo_v[ 4 ] )
                      ( vet1 = lo_v[ 3 ] vet2 = lo_v[ 5 ] )
                      ( vet1 = lo_v[ 4 ] vet2 = lo_v[ 5 ] ) ).
  DATA(lo_graph) = NEW lcl_graph_adj_list( lt_edges ).
  SKIP 1.
  WRITE / `初始化后，图为`.
  lo_graph->print( ).

  " 添加边
  " 顶点 1, 2 即 lo_v[1], lo_v[3]（数组下标从 1 开始）
  lo_graph->add_edge( io_vet1 = lo_v[ 1 ] io_vet2 = lo_v[ 3 ] ).
  SKIP 1.
  WRITE / `添加边 1-2 后，图为`.
  lo_graph->print( ).

  " 删除边
  " 顶点 1, 3 即 lo_v[1], lo_v[2]（数组下标从 1 开始）
  lo_graph->remove_edge( io_vet1 = lo_v[ 1 ] io_vet2 = lo_v[ 2 ] ).
  SKIP 1.
  WRITE / `删除边 1-3 后，图为`.
  lo_graph->print( ).

  " 添加顶点
  DATA(lo_v5) = NEW zcl_hello_algo_vertex( 6 ).
  lo_graph->add_vertex( lo_v5 ).
  SKIP 1.
  WRITE / `添加顶点 6 后，图为`.
  lo_graph->print( ).

  " 删除顶点
  " 顶点 3 即 lo_v[2]（数组下标从 1 开始）
  lo_graph->remove_vertex( lo_v[ 2 ] ).
  SKIP 1.
  WRITE / `删除顶点 3 后，图为`.
  lo_graph->print( ).
