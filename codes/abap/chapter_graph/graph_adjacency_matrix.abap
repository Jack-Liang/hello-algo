" File: graph_adjacency_matrix.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_graph_adjacency_matrix.

" 基于邻接矩阵实现的无向图类
" 顶点索引从 1 开始（Python 版从 0 开始）
CLASS lcl_graph_adj_mat DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_matrix TYPE STANDARD TABLE OF ty_ints WITH EMPTY KEY.

    METHODS constructor
      IMPORTING it_vertices TYPE ty_ints
                it_edges TYPE ty_matrix.

    " 获取顶点数量
    METHODS size
      RETURNING VALUE(rv_size) TYPE i.

    " 添加顶点
    METHODS add_vertex
      IMPORTING iv_val TYPE i.

    " 删除顶点
    METHODS remove_vertex
      IMPORTING iv_index TYPE i.

    " 添加边
    METHODS add_edge
      IMPORTING iv_i TYPE i
                iv_j TYPE i.

    " 删除边
    METHODS remove_edge
      IMPORTING iv_i TYPE i
                iv_j TYPE i.

    " 打印邻接矩阵
    METHODS print.

  PRIVATE SECTION.
    DATA mt_vertices TYPE ty_ints.  " 顶点列表，元素代表“顶点值”，索引代表“顶点索引”
    DATA mt_adj_mat TYPE ty_matrix.  " 邻接矩阵，行列索引对应“顶点索引”
ENDCLASS.


CLASS lcl_graph_adj_mat IMPLEMENTATION.

  METHOD constructor.
    DATA ls_edge TYPE ty_ints.
    DATA lv_val TYPE i.
    " 构造方法
    " 添加顶点
    LOOP AT it_vertices INTO lv_val.
      me->add_vertex( lv_val ).
    ENDLOOP.
    " 添加边
    " 请注意，edges 元素代表顶点索引，即对应 vertices 元素索引
    LOOP AT it_edges INTO ls_edge.
      me->add_edge( iv_i = ls_edge[ 1 ] iv_j = ls_edge[ 2 ] ).
    ENDLOOP.
  ENDMETHOD.

  METHOD size.
    " 获取顶点数量
    rv_size = lines( me->mt_vertices ).
  ENDMETHOD.

  METHOD add_vertex.
    DATA lt_new_row TYPE ty_ints.
    DATA lt_row TYPE ty_ints.
    DATA lv_i TYPE i.
    " 添加顶点
    " 向顶点列表中添加新顶点的值
    APPEND iv_val TO me->mt_vertices.
    " 在邻接矩阵中添加一行
    DO me->size( ) - 1 TIMES.
      APPEND 0 TO lt_new_row.
    ENDDO.
    APPEND lt_new_row TO me->mt_adj_mat.
    " 在邻接矩阵中添加一列
    DO lines( me->mt_adj_mat ) TIMES.
      lv_i = sy-index.
      lt_row = me->mt_adj_mat[ lv_i ].
      APPEND 0 TO lt_row.
      me->mt_adj_mat[ lv_i ] = lt_row.
    ENDDO.
  ENDMETHOD.

  METHOD remove_vertex.
    DATA lt_row TYPE ty_ints.
    DATA lv_i TYPE i.
    " 删除顶点
    IF iv_index > me->size( ).
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `索引越界`.
    ENDIF.
    " 在顶点列表中移除索引 iv_index 的顶点
    DELETE me->mt_vertices INDEX iv_index.
    " 在邻接矩阵中删除索引 iv_index 的行
    DELETE me->mt_adj_mat INDEX iv_index.
    " 在邻接矩阵中删除索引 iv_index 的列
    DO lines( me->mt_adj_mat ) TIMES.
      lv_i = sy-index.
      lt_row = me->mt_adj_mat[ lv_i ].
      DELETE lt_row INDEX iv_index.
      me->mt_adj_mat[ lv_i ] = lt_row.
    ENDDO.
  ENDMETHOD.

  METHOD add_edge.
    DATA lt_row TYPE ty_ints.
    " 添加边
    " 参数 iv_i, iv_j 对应 vertices 元素索引
    " 索引越界与相等处理
    IF iv_i < 1 OR iv_j < 1 OR iv_i > me->size( ) OR iv_j > me->size( ) OR iv_i = iv_j.
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `索引越界`.
    ENDIF.
    " 在无向图中，邻接矩阵关于主对角线对称，即满足 (i, j) == (j, i)
    lt_row = me->mt_adj_mat[ iv_i ].
    lt_row[ iv_j ] = 1.
    me->mt_adj_mat[ iv_i ] = lt_row.
    lt_row = me->mt_adj_mat[ iv_j ].
    lt_row[ iv_i ] = 1.
    me->mt_adj_mat[ iv_j ] = lt_row.
  ENDMETHOD.

  METHOD remove_edge.
    DATA lt_row TYPE ty_ints.
    " 删除边
    " 参数 iv_i, iv_j 对应 vertices 元素索引
    " 索引越界与相等处理
    IF iv_i < 1 OR iv_j < 1 OR iv_i > me->size( ) OR iv_j > me->size( ) OR iv_i = iv_j.
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `索引越界`.
    ENDIF.
    lt_row = me->mt_adj_mat[ iv_i ].
    lt_row[ iv_j ] = 0.
    me->mt_adj_mat[ iv_i ] = lt_row.
    lt_row = me->mt_adj_mat[ iv_j ].
    lt_row[ iv_i ] = 0.
    me->mt_adj_mat[ iv_j ] = lt_row.
  ENDMETHOD.

  METHOD print.
    " 打印邻接矩阵
    WRITE / |顶点列表 = { zcl_hello_algo_print_util=>list_to_string( me->mt_vertices ) }|.
    WRITE / `邻接矩阵 =`.
    zcl_hello_algo_print_util=>print_matrix( me->mt_adj_mat ).
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化无向图
  " 请注意，edges 元素代表顶点索引，即对应 vertices 元素索引（数组下标从 1 开始）
  DATA lt_vertices TYPE lcl_graph_adj_mat=>ty_ints.
  lt_vertices = VALUE #( ( 1 ) ( 3 ) ( 2 ) ( 5 ) ( 4 ) ).
  DATA lt_edges TYPE lcl_graph_adj_mat=>ty_matrix.
  lt_edges = VALUE #( ( VALUE #( ( 1 ) ( 2 ) ) )
                      ( VALUE #( ( 1 ) ( 4 ) ) )
                      ( VALUE #( ( 2 ) ( 3 ) ) )
                      ( VALUE #( ( 3 ) ( 4 ) ) )
                      ( VALUE #( ( 3 ) ( 5 ) ) )
                      ( VALUE #( ( 4 ) ( 5 ) ) ) ).
  DATA(lo_graph) = NEW lcl_graph_adj_mat( it_vertices = lt_vertices it_edges = lt_edges ).
  SKIP 1.
  WRITE / `初始化后，图为`.
  lo_graph->print( ).

  " 添加边
  " 顶点 1, 2 的索引分别为 1, 3（数组下标从 1 开始）
  lo_graph->add_edge( iv_i = 1 iv_j = 3 ).
  SKIP 1.
  WRITE / `添加边 1-2 后，图为`.
  lo_graph->print( ).

  " 删除边
  " 顶点 1, 3 的索引分别为 1, 2（数组下标从 1 开始）
  lo_graph->remove_edge( iv_i = 1 iv_j = 2 ).
  SKIP 1.
  WRITE / `删除边 1-3 后，图为`.
  lo_graph->print( ).

  " 添加顶点
  lo_graph->add_vertex( 6 ).
  SKIP 1.
  WRITE / `添加顶点 6 后，图为`.
  lo_graph->print( ).

  " 删除顶点
  " 顶点 3 的索引为 2（数组下标从 1 开始）
  lo_graph->remove_vertex( 2 ).
  SKIP 1.
  WRITE / `删除顶点 3 后，图为`.
  lo_graph->print( ).
