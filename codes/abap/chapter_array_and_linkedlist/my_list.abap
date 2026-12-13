" File: my_list.abap
" Created Time: 2026-12-14
" Author: Jack-Liang
" Compare: index（下标从 1 开始，示例中的索引比 Python 版大 1）

REPORT zha_my_list.

CLASS lcl_my_list DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    METHODS constructor.

    " 获取列表长度（当前元素数量）
    METHODS size
      RETURNING VALUE(rv_size) TYPE i.

    " 获取列表容量
    METHODS capacity
      RETURNING VALUE(rv_capacity) TYPE i.

    " 访问元素（索引从 1 开始，下同）
    METHODS get
      IMPORTING iv_index TYPE i
      RETURNING VALUE(rv_num) TYPE i.

    " 更新元素
    METHODS set
      IMPORTING iv_num TYPE i
                iv_index TYPE i.

    " 在尾部添加元素
    METHODS add
      IMPORTING iv_num TYPE i.

    " 在中间插入元素
    METHODS insert
      IMPORTING iv_num TYPE i
                iv_index TYPE i.

    " 删除元素
    METHODS remove
      IMPORTING iv_index TYPE i
      RETURNING VALUE(rv_num) TYPE i.

    " 列表扩容
    METHODS extend_capacity.

    " 返回有效长度的列表
    METHODS to_array
      RETURNING VALUE(rt_res) TYPE ty_ints.

  PRIVATE SECTION.
    DATA mv_capacity TYPE i.      " 列表容量
    DATA mt_arr TYPE ty_ints.     " 数组（存储列表元素）
    DATA mv_size TYPE i.          " 列表长度（当前元素数量）
    CONSTANTS mc_extend_ratio TYPE i VALUE 2.  " 每次列表扩容的倍数
ENDCLASS.


CLASS lcl_my_list IMPLEMENTATION.

  METHOD constructor.
    " 构造方法
    me->mv_capacity = 10.  " 列表容量
    me->mt_arr = VALUE ty_ints( FOR lv_i = 1 UNTIL lv_i > me->mv_capacity ( 0 ) ).  " 数组（存储列表元素）
    me->mv_size = 0.  " 列表长度（当前元素数量）
  ENDMETHOD.

  METHOD size.
    rv_size = me->mv_size.
  ENDMETHOD.

  METHOD capacity.
    rv_capacity = me->mv_capacity.
  ENDMETHOD.

  METHOD get.
    " 索引如果越界，则抛出异常，下同
    IF iv_index < 1 OR iv_index > me->mv_size.
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `索引越界`.
    ENDIF.
    rv_num = me->mt_arr[ iv_index ].
  ENDMETHOD.

  METHOD set.
    IF iv_index < 1 OR iv_index > me->mv_size.
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `索引越界`.
    ENDIF.
    me->mt_arr[ iv_index ] = iv_num.
  ENDMETHOD.

  METHOD add.
    " 元素数量超出容量时，触发扩容机制
    IF me->size( ) = me->capacity( ).
      me->extend_capacity( ).
    ENDIF.
    me->mt_arr[ me->mv_size + 1 ] = iv_num.
    me->mv_size = me->mv_size + 1.
  ENDMETHOD.

  METHOD insert.
    DATA lv_j TYPE i.
    IF iv_index < 1 OR iv_index > me->mv_size.
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `索引越界`.
    ENDIF.
    " 元素数量超出容量时，触发扩容机制
    IF me->mv_size = me->capacity( ).
      me->extend_capacity( ).
    ENDIF.
    " 将索引 index 以及之后的元素都向后移动一位
    lv_j = me->mv_size.
    WHILE lv_j >= iv_index.
      me->mt_arr[ lv_j + 1 ] = me->mt_arr[ lv_j ].
      lv_j = lv_j - 1.
    ENDWHILE.
    me->mt_arr[ iv_index ] = iv_num.
    " 更新元素数量
    me->mv_size = me->mv_size + 1.
  ENDMETHOD.

  METHOD remove.
    DATA lv_j TYPE i.
    IF iv_index < 1 OR iv_index > me->mv_size.
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `索引越界`.
    ENDIF.
    rv_num = me->mt_arr[ iv_index ].
    " 将索引 index 之后的元素都向前移动一位
    lv_j = iv_index.
    WHILE lv_j <= me->mv_size - 1.
      me->mt_arr[ lv_j ] = me->mt_arr[ lv_j + 1 ].
      lv_j = lv_j + 1.
    ENDWHILE.
    " 更新元素数量
    me->mv_size = me->mv_size - 1.
  ENDMETHOD.

  METHOD extend_capacity.
    " 新建一个长度为原数组 mc_extend_ratio 倍的新数组，并将原数组复制到新数组
    DO me->mv_capacity * ( me->mc_extend_ratio - 1 ) TIMES.
      APPEND 0 TO me->mt_arr.
    ENDDO.
    " 更新列表容量
    me->mv_capacity = lines( me->mt_arr ).
  ENDMETHOD.

  METHOD to_array.
    rt_res = VALUE ty_ints( FOR lv_i = 1 UNTIL lv_i > me->mv_size ( me->mt_arr[ lv_i ] ) ).
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化列表
  DATA(lo_nums) = NEW lcl_my_list( ).
  " 在尾部添加元素
  lo_nums->add( 1 ).
  lo_nums->add( 3 ).
  lo_nums->add( 2 ).
  lo_nums->add( 5 ).
  lo_nums->add( 4 ).
  DATA(lv_str) = zcl_hello_algo_print_util=>list_to_string( lo_nums->to_array( ) ).
  WRITE / |列表 nums = { lv_str } ，容量 = { lo_nums->capacity( ) } ，长度 = { lo_nums->size( ) }|.

  " 在中间插入元素
  lo_nums->insert( iv_num = 6 iv_index = 4 ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_nums->to_array( ) ).
  WRITE / |在索引 4 处插入数字 6 ，得到 nums = { lv_str }|.

  " 删除元素
  lo_nums->remove( 4 ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_nums->to_array( ) ).
  WRITE / |删除索引 4 处的元素，得到 nums = { lv_str }|.

  " 访问元素
  DATA(lv_num) = lo_nums->get( 2 ).
  WRITE / |访问索引 2 处的元素，得到 num = { lv_num }|.

  " 更新元素
  lo_nums->set( iv_num = 0 iv_index = 2 ).
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_nums->to_array( ) ).
  WRITE / |将索引 2 处的元素更新为 0 ，得到 nums = { lv_str }|.

  " 测试扩容机制
  DO 10 TIMES.
    " 在 i = 6 时，列表长度将超出列表容量，此时触发扩容机制
    lo_nums->add( sy-index - 1 ).
  ENDDO.
  lv_str = zcl_hello_algo_print_util=>list_to_string( lo_nums->to_array( ) ).
  WRITE / |扩容后的列表 { lv_str } ，容量 = { lo_nums->capacity( ) } ，长度 = { lo_nums->size( ) }|.
