" File: hash_map_chaining.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_hash_map_chaining.

" 键值对（与 array_hash_map 中的相同）
CLASS lcl_pair DEFINITION FINAL.

  PUBLIC SECTION.
    DATA key TYPE i.       " 键
    DATA val TYPE string.  " 值

    METHODS constructor
      IMPORTING iv_key TYPE i
                iv_val TYPE string.
ENDCLASS.


CLASS lcl_pair IMPLEMENTATION.

  METHOD constructor.
    " 构造方法
    me->key = iv_key.
    me->val = iv_val.
  ENDMETHOD.
ENDCLASS.


" 链式地址哈希表
CLASS lcl_hash_map_chaining DEFINITION FINAL.

  PUBLIC SECTION.
    " 桶：键值对列表
    TYPES ty_bucket TYPE STANDARD TABLE OF REF TO lcl_pair WITH EMPTY KEY.
    TYPES ty_strs TYPE STANDARD TABLE OF string WITH EMPTY KEY.

    METHODS constructor.

    " 哈希函数
    METHODS hash_func
      IMPORTING iv_key TYPE i
      RETURNING VALUE(rv_index) TYPE i.

    " 负载因子
    METHODS load_factor
      RETURNING VALUE(rv_load_factor) TYPE f.

    " 查询操作
    METHODS get
      IMPORTING iv_key TYPE i
      RETURNING VALUE(rv_val) TYPE string.

    " 添加操作
    METHODS put
      IMPORTING iv_key TYPE i
                iv_val TYPE string.

    " 删除操作
    METHODS remove
      IMPORTING iv_key TYPE i.

    " 扩容哈希表
    METHODS extend.

    " 打印哈希表
    METHODS print.

  PRIVATE SECTION.
    TYPES ty_buckets TYPE STANDARD TABLE OF ty_bucket WITH EMPTY KEY.

    DATA mv_size TYPE i.         " 键值对数量
    DATA mv_capacity TYPE i.     " 哈希表容量
    DATA mv_load_thres TYPE f.   " 触发扩容的负载因子阈值
    DATA mv_extend_ratio TYPE i. " 扩容倍数
    DATA mt_buckets TYPE ty_buckets.  " 桶数组
ENDCLASS.


CLASS lcl_hash_map_chaining IMPLEMENTATION.

  METHOD constructor.
    " 构造方法
    me->mv_size = 0.                                   " 键值对数量
    me->mv_capacity = 4.                               " 哈希表容量
    me->mv_load_thres = CONV f( 2 ) / CONV f( 3 ).     " 触发扩容的负载因子阈值 2/3
    me->mv_extend_ratio = 2.                           " 扩容倍数
    " 桶数组
    DO me->mv_capacity TIMES.
      APPEND VALUE ty_bucket( ) TO me->mt_buckets.
    ENDDO.
  ENDMETHOD.

  METHOD hash_func.
    " 哈希函数（内表下标从 1 开始，余数加 1 得到桶的索引）
    rv_index = iv_key MOD me->mv_capacity + 1.
  ENDMETHOD.

  METHOD load_factor.
    rv_load_factor = CONV f( me->mv_size ) / CONV f( me->mv_capacity ).
  ENDMETHOD.

  METHOD get.
    " index 对应的桶
    ASSIGN me->mt_buckets[ me->hash_func( iv_key ) ] TO FIELD-SYMBOL(<lt_bucket>).
    " 遍历桶，若找到 key ，则返回对应 val
    LOOP AT <lt_bucket> INTO DATA(lo_pair).
      IF lo_pair->key = iv_key.
        rv_val = lo_pair->val.
        RETURN.
      ENDIF.
    ENDLOOP.
    " 若未找到 key ，则返回初始值（空字符串）
  ENDMETHOD.

  METHOD put.
    " 当负载因子超过阈值时，执行扩容
    IF me->load_factor( ) > me->mv_load_thres.
      me->extend( ).
    ENDIF.
    " index 对应的桶
    ASSIGN me->mt_buckets[ me->hash_func( iv_key ) ] TO FIELD-SYMBOL(<lt_bucket>).
    " 遍历桶，若遇到指定 key ，则更新对应 val 并返回
    LOOP AT <lt_bucket> INTO DATA(lo_pair).
      IF lo_pair->key = iv_key.
        lo_pair->val = iv_val.
        RETURN.
      ENDIF.
    ENDLOOP.
    " 若无该 key ，则将键值对添加至尾部
    DATA(lo_new) = NEW lcl_pair( iv_key = iv_key iv_val = iv_val ).
    APPEND lo_new TO <lt_bucket>.
    me->mv_size = me->mv_size + 1.
  ENDMETHOD.

  METHOD remove.
    " index 对应的桶
    ASSIGN me->mt_buckets[ me->hash_func( iv_key ) ] TO FIELD-SYMBOL(<lt_bucket>).
    " 遍历桶，从中删除键值对
    LOOP AT <lt_bucket> INTO DATA(lo_pair).
      IF lo_pair->key = iv_key.
        DELETE <lt_bucket> INDEX sy-tabix.
        me->mv_size = me->mv_size - 1.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD extend.
    " 暂存原哈希表
    DATA(lt_buckets) = me->mt_buckets.
    " 初始化扩容后的新哈希表
    me->mv_capacity = me->mv_capacity * me->mv_extend_ratio.
    CLEAR me->mt_buckets.
    DO me->mv_capacity TIMES.
      APPEND VALUE ty_bucket( ) TO me->mt_buckets.
    ENDDO.
    me->mv_size = 0.
    " 将键值对从原哈希表搬运至新哈希表
    LOOP AT lt_buckets INTO DATA(lt_bucket).
      LOOP AT lt_bucket INTO DATA(lo_pair).
        me->put( iv_key = lo_pair->key iv_val = lo_pair->val ).
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD print.
    DATA lt_res TYPE ty_strs.
    LOOP AT me->mt_buckets INTO DATA(lt_bucket).
      CLEAR lt_res.
      LOOP AT lt_bucket INTO DATA(lo_pair).
        APPEND |{ lo_pair->key } -> { lo_pair->val }| TO lt_res.
      ENDLOOP.
      WRITE / zcl_hello_algo_print_util=>strs_to_string( lt_res ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化哈希表
  DATA(lo_hashmap) = NEW lcl_hash_map_chaining( ).

  " 添加操作
  " 在哈希表中添加键值对 (key, value)
  lo_hashmap->put( iv_key = 12836 iv_val = `小哈` ).
  lo_hashmap->put( iv_key = 15937 iv_val = `小啰` ).
  lo_hashmap->put( iv_key = 16750 iv_val = `小算` ).
  lo_hashmap->put( iv_key = 13276 iv_val = `小法` ).
  lo_hashmap->put( iv_key = 10583 iv_val = `小鸭` ).
  SKIP 1.
  WRITE / `添加完成后，哈希表为`.
  WRITE / `[Key1 -> Value1, Key2 -> Value2, ...]`.
  lo_hashmap->print( ).

  " 查询操作
  " 向哈希表中输入键 key ，得到值 value
  DATA(lv_name) = lo_hashmap->get( 13276 ).
  SKIP 1.
  WRITE / |输入学号 13276 ，查询到姓名 { lv_name }|.

  " 删除操作
  " 在哈希表中删除键值对 (key, value)
  lo_hashmap->remove( 12836 ).
  SKIP 1.
  WRITE / `删除 12836 后，哈希表为`.
  WRITE / `[Key1 -> Value1, Key2 -> Value2, ...]`.
  lo_hashmap->print( ).
