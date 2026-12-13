" File: array_deque.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_array_deque.

" 基于环形数组实现的双向队列（数组下标从 1 开始）
CLASS lcl_array_deque DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    METHODS constructor
      IMPORTING iv_capacity TYPE i.

    " 获取双向队列的容量
    METHODS capacity
      RETURNING VALUE(rv_capacity) TYPE i.

    " 获取双向队列的长度
    METHODS size
      RETURNING VALUE(rv_size) TYPE i.

    " 判断双向队列是否为空
    METHODS is_empty
      RETURNING VALUE(rv_is_empty) TYPE abap_bool.

    " 计算环形数组索引
    METHODS index
      IMPORTING iv_i TYPE i
      RETURNING VALUE(rv_index) TYPE i.

    " 队首入队
    METHODS push_first
      IMPORTING iv_num TYPE i.

    " 队尾入队
    METHODS push_last
      IMPORTING iv_num TYPE i.

    " 队首出队
    METHODS pop_first
      RETURNING VALUE(rv_num) TYPE i.

    " 队尾出队
    METHODS pop_last
      RETURNING VALUE(rv_num) TYPE i.

    " 访问队首元素
    METHODS peek_first
      RETURNING VALUE(rv_num) TYPE i.

    " 访问队尾元素
    METHODS peek_last
      RETURNING VALUE(rv_num) TYPE i.

    " 返回数组用于打印
    METHODS to_array
      RETURNING VALUE(rt_res) TYPE ty_ints.

  PRIVATE SECTION.
    DATA mt_nums TYPE ty_ints.  " 用于存储双向队列元素的数组
    DATA mv_front TYPE i.       " 队首指针
    DATA mv_size TYPE i.        " 双向队列的长度
ENDCLASS.


CLASS lcl_array_deque IMPLEMENTATION.

  METHOD constructor.
    " 构造方法
    me->mt_nums = VALUE ty_ints( FOR lv_i = 1 UNTIL lv_i > iv_capacity ( 0 ) ).
    me->mv_front = 1.
    me->mv_size = 0.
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

  METHOD index.
    " 通过取余操作实现数组首尾相连
    " 当 i 越过数组尾部后，回到头部
    " 当 i 越过数组头部后，回到尾部
    rv_index = ( iv_i - 1 + me->capacity( ) ) MOD me->capacity( ) + 1.
  ENDMETHOD.

  METHOD push_first.
    IF me->mv_size = me->capacity( ).
      WRITE / `双向队列已满`.
      RETURN.
    ENDIF.
    " 队首指针向左移动一位
    " 通过取余操作实现 front 越过数组头部后回到尾部
    me->mv_front = me->index( me->mv_front - 1 ).
    " 将 num 添加至队首
    me->mt_nums[ me->mv_front ] = iv_num.
    me->mv_size = me->mv_size + 1.
  ENDMETHOD.

  METHOD push_last.
    IF me->mv_size = me->capacity( ).
      WRITE / `双向队列已满`.
      RETURN.
    ENDIF.
    " 计算队尾指针，指向队尾索引 + 1
    DATA(lv_rear) = me->index( me->mv_front + me->mv_size ).
    " 将 num 添加至队尾
    me->mt_nums[ lv_rear ] = iv_num.
    me->mv_size = me->mv_size + 1.
  ENDMETHOD.

  METHOD pop_first.
    rv_num = me->peek_first( ).
    " 队首指针向后移动一位
    me->mv_front = me->index( me->mv_front + 1 ).
    me->mv_size = me->mv_size - 1.
  ENDMETHOD.

  METHOD pop_last.
    rv_num = me->peek_last( ).
    me->mv_size = me->mv_size - 1.
  ENDMETHOD.

  METHOD peek_first.
    IF me->is_empty( ).
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `双向队列为空`.
    ENDIF.
    rv_num = me->mt_nums[ me->mv_front ].
  ENDMETHOD.

  METHOD peek_last.
    IF me->is_empty( ).
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `双向队列为空`.
    ENDIF.
    " 计算尾元素索引
    DATA(lv_last) = me->index( me->mv_front + me->mv_size - 1 ).
    rv_num = me->mt_nums[ lv_last ].
  ENDMETHOD.

  METHOD to_array.
    " 仅转换有效长度范围内的列表元素
    DO me->mv_size TIMES.
      APPEND me->mt_nums[ me->index( me->mv_front + sy-index - 1 ) ] TO rt_res.
    ENDDO.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化双向队列
  DATA(lo_deque) = NEW lcl_array_deque( 10 ).
  lo_deque->push_last( 3 ).
  lo_deque->push_last( 2 ).
  lo_deque->push_last( 5 ).
  DATA(lv_str) = zcl_hello_algo_print_util=>list_to_string( lo_deque->to_array( ) ).
  WRITE / |双向队列 deque = { lv_str }|.

  " 访问元素
  DATA(lv_peek_first) = lo_deque->peek_first( ).
  WRITE / |队首元素 peek_first = { lv_peek_first }|.
  DATA(lv_peek_last) = lo_deque->peek_last( ).
  WRITE / |队尾元素 peek_last = { lv_peek_last }|.

  " 元素入队
  lo_deque->push_last( 4 ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_deque->to_array( ) ).
  WRITE / |元素 4 队尾入队后 deque = { lv_str }|.
  lo_deque->push_first( 1 ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_deque->to_array( ) ).
  WRITE / |元素 1 队首入队后 deque = { lv_str }|.

  " 元素出队
  DATA(lv_pop_last) = lo_deque->pop_last( ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_deque->to_array( ) ).
  WRITE / |队尾出队元素 = { lv_pop_last } ，队尾出队后 deque = { lv_str }|.
  DATA(lv_pop_first) = lo_deque->pop_first( ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_deque->to_array( ) ).
  WRITE / |队首出队元素 = { lv_pop_first } ，队首出队后 deque = { lv_str }|.

  " 获取双向队列的长度
  DATA(lv_size) = lo_deque->size( ).
  WRITE / |双向队列长度 size = { lv_size }|.

  " 判断双向队列是否为空
  DATA(lv_is_empty) = lo_deque->is_empty( ).
  WRITE / |双向队列是否为空 = { zcl_hello_algo_print_util=>bool_to_string( lv_is_empty ) }|.
