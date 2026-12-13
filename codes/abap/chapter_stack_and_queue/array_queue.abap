" File: array_queue.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_array_queue.

" 基于环形数组实现的队列（数组下标从 1 开始）
CLASS lcl_array_queue DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    METHODS constructor
      IMPORTING iv_size TYPE i.

    " 获取队列的容量
    METHODS capacity
      RETURNING VALUE(rv_capacity) TYPE i.

    " 获取队列的长度
    METHODS size
      RETURNING VALUE(rv_size) TYPE i.

    " 判断队列是否为空
    METHODS is_empty
      RETURNING VALUE(rv_is_empty) TYPE abap_bool.

    " 入队
    METHODS push
      IMPORTING iv_num TYPE i.

    " 出队
    METHODS pop
      RETURNING VALUE(rv_num) TYPE i.

    " 访问队首元素
    METHODS peek
      RETURNING VALUE(rv_num) TYPE i.

    " 返回列表用于打印
    METHODS to_list
      RETURNING VALUE(rt_res) TYPE ty_ints.

  PRIVATE SECTION.
    DATA mt_nums TYPE ty_ints.  " 用于存储队列元素的数组
    DATA mv_front TYPE i.       " 队首指针，指向队首元素
    DATA mv_size TYPE i.        " 队列长度
ENDCLASS.


CLASS lcl_array_queue IMPLEMENTATION.

  METHOD constructor.
    " 构造方法
    me->mt_nums = VALUE ty_ints( FOR lv_i = 1 UNTIL lv_i > iv_size ( 0 ) ).  " 用于存储队列元素的数组
    me->mv_front = 1.  " 队首指针，指向队首元素
    me->mv_size = 0.   " 队列长度
  ENDMETHOD.

  METHOD capacity.
    rv_capacity = lines( me->mt_nums ).
  ENDMETHOD.

  METHOD size.
    rv_size = me->mv_size.
  ENDMETHOD.

  METHOD is_empty.
    rv_is_empty = xsdbool( me->mv_size = 0 ).
  ENDMETHOD.

  METHOD push.
    IF me->mv_size = me->capacity( ).
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `队列已满`.
    ENDIF.
    " 计算队尾指针，指向队尾索引 + 1
    " 通过取余操作实现 rear 越过数组尾部后回到头部
    DATA(lv_rear) = ( me->mv_front - 1 + me->mv_size ) MOD me->capacity( ) + 1.
    " 将 num 添加至队尾
    me->mt_nums[ lv_rear ] = iv_num.
    me->mv_size = me->mv_size + 1.
  ENDMETHOD.

  METHOD pop.
    rv_num = me->peek( ).
    " 队首指针向后移动一位，若越过尾部，则返回到数组头部
    me->mv_front = me->mv_front MOD me->capacity( ) + 1.
    me->mv_size = me->mv_size - 1.
  ENDMETHOD.

  METHOD peek.
    IF me->is_empty( ).
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `队列为空`.
    ENDIF.
    rv_num = me->mt_nums[ me->mv_front ].
  ENDMETHOD.

  METHOD to_list.
    DATA lv_j TYPE i.
    lv_j = me->mv_front.
    DO me->mv_size TIMES.
      APPEND me->mt_nums[ lv_j ] TO rt_res.
      lv_j = lv_j MOD me->capacity( ) + 1.
    ENDDO.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化队列
  DATA(lo_queue) = NEW lcl_array_queue( 10 ).

  " 元素入队
  lo_queue->push( 1 ).
  lo_queue->push( 3 ).
  lo_queue->push( 2 ).
  lo_queue->push( 5 ).
  lo_queue->push( 4 ).
  DATA(lv_str) = zcl_hello_algo_print_util=>list_to_string( lo_queue->to_list( ) ).
  WRITE / |队列 queue = { lv_str }|.

  " 访问队首元素
  DATA(lv_peek) = lo_queue->peek( ).
  WRITE / |队首元素 peek = { lv_peek }|.

  " 元素出队
  DATA(lv_pop) = lo_queue->pop( ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_queue->to_list( ) ).
  WRITE / |出队元素 pop = { lv_pop }|.
  WRITE / |出队后 queue = { lv_str }|.

  " 获取队列的长度
  DATA(lv_size) = lo_queue->size( ).
  WRITE / |队列长度 size = { lv_size }|.

  " 判断队列是否为空
  DATA(lv_is_empty) = lo_queue->is_empty( ).
  WRITE / |队列是否为空 = { zcl_hello_algo_print_util=>bool_to_string( lv_is_empty ) }|.

  " 测试环形数组
  DO 10 TIMES.
    lo_queue->push( sy-index - 1 ).
    lo_queue->pop( ).
    lv_str = zcl_hello_algo_print_util=>list_to_string( lo_queue->to_list( ) ).
    WRITE / |第 { sy-index - 1 } 轮入队 + 出队后 queue =  { lv_str }|.
  ENDDO.
