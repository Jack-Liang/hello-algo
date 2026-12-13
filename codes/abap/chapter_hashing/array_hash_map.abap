" File: array_hash_map.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_array_hash_map.

" 键值对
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


" 基于数组实现的哈希表
CLASS lcl_array_hash_map DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_pairs TYPE STANDARD TABLE OF REF TO lcl_pair WITH EMPTY KEY.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_strs TYPE STANDARD TABLE OF string WITH EMPTY KEY.

    METHODS constructor.

    " 哈希函数
    METHODS hash_func
      IMPORTING iv_key TYPE i
      RETURNING VALUE(rv_index) TYPE i.

    " 查询操作
    METHODS get
      IMPORTING iv_key TYPE i
      RETURNING VALUE(rv_val) TYPE string.

    " 添加和更新操作
    METHODS put
      IMPORTING iv_key TYPE i
                iv_val TYPE string.

    " 删除操作
    METHODS remove
      IMPORTING iv_key TYPE i.

    " 获取所有键值对
    METHODS entry_set
      RETURNING VALUE(rt_result) TYPE ty_pairs.

    " 获取所有键
    METHODS key_set
      RETURNING VALUE(rt_result) TYPE ty_ints.

    " 获取所有值
    METHODS value_set
      RETURNING VALUE(rt_result) TYPE ty_strs.

    " 打印哈希表
    METHODS print.

  PRIVATE SECTION.
    DATA mt_buckets TYPE ty_pairs.  " 桶数组，空引用表示空桶
ENDCLASS.


CLASS lcl_array_hash_map IMPLEMENTATION.

  METHOD constructor.
    " 构造方法
    " 初始化数组，包含 100 个桶
    DO 100 TIMES.
      APPEND INITIAL LINE TO me->mt_buckets.
    ENDDO.
  ENDMETHOD.

  METHOD hash_func.
    " 哈希函数（内表下标从 1 开始，余数加 1 得到桶的索引）
    rv_index = iv_key MOD 100 + 1.
  ENDMETHOD.

  METHOD get.
    DATA(lv_index) = me->hash_func( iv_key ).
    " 桶为空，返回初始值（空字符串）表示未找到
    IF me->mt_buckets[ lv_index ] IS NOT BOUND.
      RETURN.
    ENDIF.
    rv_val = me->mt_buckets[ lv_index ]->val.
  ENDMETHOD.

  METHOD put.
    DATA(lo_pair) = NEW lcl_pair( iv_key = iv_key iv_val = iv_val ).
    me->mt_buckets[ me->hash_func( iv_key ) ] = lo_pair.
  ENDMETHOD.

  METHOD remove.
    " 置为空引用，代表删除
    CLEAR me->mt_buckets[ me->hash_func( iv_key ) ].
  ENDMETHOD.

  METHOD entry_set.
    LOOP AT me->mt_buckets INTO DATA(lo_pair).
      IF lo_pair IS BOUND.
        APPEND lo_pair TO rt_result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD key_set.
    LOOP AT me->mt_buckets INTO DATA(lo_pair).
      IF lo_pair IS BOUND.
        APPEND lo_pair->key TO rt_result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD value_set.
    LOOP AT me->mt_buckets INTO DATA(lo_pair).
      IF lo_pair IS BOUND.
        APPEND lo_pair->val TO rt_result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD print.
    LOOP AT me->mt_buckets INTO DATA(lo_pair).
      IF lo_pair IS BOUND.
        WRITE / |{ lo_pair->key } -> { lo_pair->val }|.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化哈希表
  DATA(lo_hmap) = NEW lcl_array_hash_map( ).

  " 添加操作
  " 在哈希表中添加键值对 (key, value)
  lo_hmap->put( iv_key = 12836 iv_val = `小哈` ).
  lo_hmap->put( iv_key = 15937 iv_val = `小啰` ).
  lo_hmap->put( iv_key = 16750 iv_val = `小算` ).
  lo_hmap->put( iv_key = 13276 iv_val = `小法` ).
  lo_hmap->put( iv_key = 10583 iv_val = `小鸭` ).
  SKIP 1.
  WRITE / `添加完成后，哈希表为`.
  WRITE / `Key -> Value`.
  lo_hmap->print( ).

  " 查询操作
  " 向哈希表中输入键 key ，得到值 value
  DATA(lv_name) = lo_hmap->get( 15937 ).
  SKIP 1.
  WRITE / |输入学号 15937 ，查询到姓名 { lv_name }|.

  " 删除操作
  " 在哈希表中删除键值对 (key, value)
  lo_hmap->remove( 10583 ).
  SKIP 1.
  WRITE / `删除 10583 后，哈希表为`.
  WRITE / `Key -> Value`.
  lo_hmap->print( ).

  " 遍历哈希表
  SKIP 1.
  WRITE / `遍历键值对 Key->Value`.
  LOOP AT lo_hmap->entry_set( ) INTO DATA(lo_pair).
    WRITE / |{ lo_pair->key } -> { lo_pair->val }|.
  ENDLOOP.

  SKIP 1.
  WRITE / `单独遍历键 Key`.
  LOOP AT lo_hmap->key_set( ) INTO DATA(lv_key).
    WRITE / |{ lv_key }|.
  ENDLOOP.

  SKIP 1.
  WRITE / `单独遍历值 Value`.
  LOOP AT lo_hmap->value_set( ) INTO DATA(lv_val).
    WRITE / lv_val.
  ENDLOOP.
