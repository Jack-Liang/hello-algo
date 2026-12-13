" File: hash_map_open_addressing.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_hash_map_open_addressing.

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


" 开放寻址哈希表
CLASS lcl_hash_map_open_addressing DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_buckets TYPE STANDARD TABLE OF REF TO lcl_pair WITH EMPTY KEY.

    METHODS constructor.

    " 哈希函数
    METHODS hash_func
      IMPORTING iv_key TYPE i
      RETURNING VALUE(rv_index) TYPE i.

    " 负载因子
    METHODS load_factor
      RETURNING VALUE(rv_load_factor) TYPE f.

    " 搜索 key 对应的桶索引
    METHODS find_bucket
      IMPORTING iv_key TYPE i
      RETURNING VALUE(rv_index) TYPE i.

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
    DATA mv_size TYPE i.         " 键值对数量
    DATA mv_capacity TYPE i.     " 哈希表容量
    DATA mv_load_thres TYPE f.   " 触发扩容的负载因子阈值
    DATA mv_extend_ratio TYPE i. " 扩容倍数
    DATA mt_buckets TYPE ty_buckets.  " 桶数组，空引用表示空桶
    DATA mo_tombstone TYPE REF TO lcl_pair.  " 删除标记
ENDCLASS.


CLASS lcl_hash_map_open_addressing IMPLEMENTATION.

  METHOD constructor.
    " 构造方法
    me->mv_size = 0.                                   " 键值对数量
    me->mv_capacity = 4.                               " 哈希表容量
    me->mv_load_thres = CONV f( 2 ) / CONV f( 3 ).     " 触发扩容的负载因子阈值 2/3
    me->mv_extend_ratio = 2.                           " 扩容倍数
    " 桶数组
    DO me->mv_capacity TIMES.
      APPEND INITIAL LINE TO me->mt_buckets.
    ENDDO.
    me->mo_tombstone = NEW lcl_pair( iv_key = -1 iv_val = `-1` ).  " 删除标记
  ENDMETHOD.

  METHOD hash_func.
    " 哈希函数（内表下标从 1 开始，余数加 1 得到桶的索引）
    rv_index = iv_key MOD me->mv_capacity + 1.
  ENDMETHOD.

  METHOD load_factor.
    rv_load_factor = CONV f( me->mv_size ) / CONV f( me->mv_capacity ).
  ENDMETHOD.

  METHOD find_bucket.
    " 搜索 key 对应的桶索引
    DATA lv_index TYPE i.
    DATA lv_first_tombstone TYPE i.  " 首个删除标记的索引，0 表示尚未遇到
    lv_index = me->hash_func( iv_key ).
    DO me->mv_capacity TIMES.
      " 遇到空桶，查找结束
      IF me->mt_buckets[ lv_index ] IS NOT BOUND.
        EXIT.
      ENDIF.
      " 记录遇到的首个删除标记
      IF me->mt_buckets[ lv_index ] = me->mo_tombstone.
        IF lv_first_tombstone = 0.
          lv_first_tombstone = lv_index.
        ENDIF.
      " 若遇到 key ，返回对应的桶索引
      ELSEIF me->mt_buckets[ lv_index ]->key = iv_key.
        " 若之前遇到了删除标记，则将键值对移动至该索引处
        IF lv_first_tombstone <> 0.
          me->mt_buckets[ lv_first_tombstone ] = me->mt_buckets[ lv_index ].
          me->mt_buckets[ lv_index ] = me->mo_tombstone.
          rv_index = lv_first_tombstone.  " 返回移动后的桶索引
          RETURN.
        ENDIF.
        rv_index = lv_index.  " 返回桶索引
        RETURN.
      ENDIF.
      " 计算桶索引，越过尾部则返回头部
      lv_index = lv_index MOD me->mv_capacity + 1.
    ENDDO.
    " 若 key 不存在，则返回添加点的索引
    IF lv_first_tombstone = 0.
      rv_index = lv_index.
    ELSE.
      rv_index = lv_first_tombstone.
    ENDIF.
  ENDMETHOD.

  METHOD get.
    " 搜索 key 对应的桶索引
    DATA(lv_index) = me->find_bucket( iv_key ).
    " 若找到键值对，则返回对应 val
    IF me->mt_buckets[ lv_index ] IS BOUND AND me->mt_buckets[ lv_index ] <> me->mo_tombstone.
      rv_val = me->mt_buckets[ lv_index ]->val.
      RETURN.
    ENDIF.
    " 若键值对不存在，则返回初始值（空字符串）
  ENDMETHOD.

  METHOD put.
    " 当负载因子超过阈值时，执行扩容
    IF me->load_factor( ) > me->mv_load_thres.
      me->extend( ).
    ENDIF.
    " 搜索 key 对应的桶索引
    DATA(lv_index) = me->find_bucket( iv_key ).
    " 若找到键值对，则覆盖 val 并返回
    IF me->mt_buckets[ lv_index ] IS BOUND AND me->mt_buckets[ lv_index ] <> me->mo_tombstone.
      me->mt_buckets[ lv_index ]->val = iv_val.
      RETURN.
    ENDIF.
    " 若键值对不存在，则添加该键值对
    me->mt_buckets[ lv_index ] = NEW lcl_pair( iv_key = iv_key iv_val = iv_val ).
    me->mv_size = me->mv_size + 1.
  ENDMETHOD.

  METHOD remove.
    " 搜索 key 对应的桶索引
    DATA(lv_index) = me->find_bucket( iv_key ).
    " 若找到键值对，则用删除标记覆盖它
    IF me->mt_buckets[ lv_index ] IS BOUND AND me->mt_buckets[ lv_index ] <> me->mo_tombstone.
      me->mt_buckets[ lv_index ] = me->mo_tombstone.
      me->mv_size = me->mv_size - 1.
    ENDIF.
  ENDMETHOD.

  METHOD extend.
    " 暂存原哈希表
    DATA(lt_buckets_tmp) = me->mt_buckets.
    " 初始化扩容后的新哈希表
    me->mv_capacity = me->mv_capacity * me->mv_extend_ratio.
    CLEAR me->mt_buckets.
    DO me->mv_capacity TIMES.
      APPEND INITIAL LINE TO me->mt_buckets.
    ENDDO.
    me->mv_size = 0.
    " 将键值对从原哈希表搬运至新哈希表
    LOOP AT lt_buckets_tmp INTO DATA(lo_pair).
      IF lo_pair IS BOUND AND lo_pair <> me->mo_tombstone.
        me->put( iv_key = lo_pair->key iv_val = lo_pair->val ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD print.
    LOOP AT me->mt_buckets INTO DATA(lo_pair).
      IF lo_pair IS NOT BOUND.
        WRITE / `None`.
      ELSEIF lo_pair = me->mo_tombstone.
        WRITE / `TOMBSTONE`.
      ELSE.
        WRITE / |{ lo_pair->key } -> { lo_pair->val }|.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化哈希表
  DATA(lo_hashmap) = NEW lcl_hash_map_open_addressing( ).

  " 添加操作
  " 在哈希表中添加键值对 (key, val)
  lo_hashmap->put( iv_key = 12836 iv_val = `小哈` ).
  lo_hashmap->put( iv_key = 15937 iv_val = `小啰` ).
  lo_hashmap->put( iv_key = 16750 iv_val = `小算` ).
  lo_hashmap->put( iv_key = 13276 iv_val = `小法` ).
  lo_hashmap->put( iv_key = 10583 iv_val = `小鸭` ).
  SKIP 1.
  WRITE / `添加完成后，哈希表为`.
  WRITE / `Key -> Value`.
  lo_hashmap->print( ).

  " 查询操作
  " 向哈希表中输入键 key ，得到值 val
  DATA(lv_name) = lo_hashmap->get( 13276 ).
  SKIP 1.
  WRITE / |输入学号 13276 ，查询到姓名 { lv_name }|.

  " 删除操作
  " 在哈希表中删除键值对 (key, val)
  lo_hashmap->remove( 16750 ).
  SKIP 1.
  WRITE / `删除 16750 后，哈希表为`.
  WRITE / `Key -> Value`.
  lo_hashmap->print( ).
