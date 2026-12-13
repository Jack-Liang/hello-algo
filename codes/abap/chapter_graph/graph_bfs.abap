" File: graph_bfs.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_graph_bfs.

" 基于邻接表实现的无向图类（与 graph_adjacency_list 中的实现一致，另含供遍历使用的访问方法）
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

    " 获取顶点值 iv_val 的所有邻接顶点的值
    METHODS adj_vals
      IMPORTING iv_val TYPE i
      RETURNING VALUE(rt_vals) TYPE ty_ints.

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

  METHOD adj_vals.
    " 获取顶点值 iv_val 的所有邻接顶点的值
    DATA lv_idx TYPE i.
    lv_idx = me->find( iv_val ).
    IF lv_idx > 0.
      rt_vals = me->mt_adj[ lv_idx ]-vals.
    ENDIF.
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


" 广度优先遍历
CLASS lcl_graph_bfs DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_vets TYPE STANDARD TABLE OF REF TO zcl_hello_algo_vertex WITH EMPTY KEY.
    TYPES ty_vals TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    CLASS-METHODS graph_bfs
      IMPORTING io_graph TYPE REF TO lcl_graph_adj_list
                io_start_vet TYPE REF TO zcl_hello_algo_vertex
      RETURNING VALUE(rt_res) TYPE ty_vets.

  PRIVATE SECTION.
    " 判断值列表中是否包含某个值（等价于 Python 的 set 成员判断）
    CLASS-METHODS contains
      IMPORTING it_vals TYPE ty_vals
                iv_val TYPE i
      RETURNING VALUE(rv_found) TYPE abap_bool.
ENDCLASS.


CLASS lcl_graph_bfs IMPLEMENTATION.

  METHOD graph_bfs.
    " 使用邻接表来表示图，以便获取指定顶点的所有邻接顶点
    " 顶点遍历序列
    " 哈希集合，用于记录已被访问过的顶点
    DATA lt_visited TYPE ty_vals.
    " 队列用于实现 BFS（ABAP 没有内置的队列，这里用内表模拟：队尾入队即追加，队首出队即删除第一行）
    DATA lt_queue TYPE ty_vets.
    DATA lo_vet TYPE REF TO zcl_hello_algo_vertex.
    DATA lt_adj_vals TYPE ty_vals.
    DATA lv_val TYPE i.
    " 以顶点 vet 为起点，循环直至访问完所有顶点
    APPEND io_start_vet->val TO lt_visited.
    APPEND io_start_vet TO lt_queue.
    WHILE lines( lt_queue ) > 0.
      " 队首顶点出队
      lo_vet = lt_queue[ 1 ].
      DELETE lt_queue INDEX 1.
      " 记录访问顶点
      APPEND lo_vet TO rt_res.
      " 遍历该顶点的所有邻接顶点
      CLEAR lt_adj_vals.
      lt_adj_vals = io_graph->adj_vals( lo_vet->val ).
      LOOP AT lt_adj_vals INTO lv_val.
        IF contains( it_vals = lt_visited iv_val = lv_val ) = abap_true.
          CONTINUE.  " 跳过已被访问的顶点
        ENDIF.
        " 只入队未访问的顶点，并标记该顶点已被访问
        DATA(lo_adj_vet) = NEW zcl_hello_algo_vertex( lv_val ).
        APPEND lo_adj_vet TO lt_queue.
        APPEND lv_val TO lt_visited.
      ENDLOOP.
    ENDWHILE.
    " 返回顶点遍历序列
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
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化无向图
  DATA lt_vals TYPE zcl_hello_algo_vertex=>ty_ints.
  lt_vals = VALUE #( ( 0 ) ( 1 ) ( 2 ) ( 3 ) ( 4 ) ( 5 ) ( 6 ) ( 7 ) ( 8 ) ( 9 ) ).
  DATA(lo_v) = zcl_hello_algo_vertex=>vals_to_vets( lt_vals ).
  DATA lt_edges TYPE lcl_graph_adj_list=>ty_edges.
  lt_edges = VALUE #( ( vet1 = lo_v[ 1 ] vet2 = lo_v[ 2 ] )
                      ( vet1 = lo_v[ 1 ] vet2 = lo_v[ 4 ] )
                      ( vet1 = lo_v[ 2 ] vet2 = lo_v[ 3 ] )
                      ( vet1 = lo_v[ 2 ] vet2 = lo_v[ 5 ] )
                      ( vet1 = lo_v[ 3 ] vet2 = lo_v[ 6 ] )
                      ( vet1 = lo_v[ 4 ] vet2 = lo_v[ 5 ] )
                      ( vet1 = lo_v[ 4 ] vet2 = lo_v[ 7 ] )
                      ( vet1 = lo_v[ 5 ] vet2 = lo_v[ 6 ] )
                      ( vet1 = lo_v[ 5 ] vet2 = lo_v[ 8 ] )
                      ( vet1 = lo_v[ 6 ] vet2 = lo_v[ 9 ] )
                      ( vet1 = lo_v[ 7 ] vet2 = lo_v[ 8 ] )
                      ( vet1 = lo_v[ 8 ] vet2 = lo_v[ 9 ] ) ).
  DATA(lo_graph) = NEW lcl_graph_adj_list( lt_edges ).
  SKIP 1.
  WRITE / `初始化后，图为`.
  lo_graph->print( ).

  " 广度优先遍历
  " 起始顶点 lo_v[1]（数组下标从 1 开始）
  DATA(lt_res) = lcl_graph_bfs=>graph_bfs( io_graph = lo_graph io_start_vet = lo_v[ 1 ] ).
  SKIP 1.
  WRITE / `广度优先遍历（BFS）顶点序列为`.
  WRITE / zcl_hello_algo_print_util=>list_to_string( zcl_hello_algo_vertex=>vets_to_vals( lt_res ) ).
