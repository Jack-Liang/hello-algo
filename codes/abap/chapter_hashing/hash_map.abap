" File: hash_map.abap
" Created Time: 2026-12-14
" Author: Jack-Liang
" Compare: unordered（哈希表的遍历顺序由系统实现决定，不保证与插入顺序一致）

REPORT zha_hash_map.

" 键值对：学号 -> 姓名
TYPES: BEGIN OF ty_pair,
         key   TYPE i,       " 键
         value TYPE string,  " 值
       END OF ty_pair,
       ty_map TYPE HASHED TABLE OF ty_pair WITH UNIQUE KEY key.

START-OF-SELECTION.
  " Driver Code
  " 初始化哈希表
  " ABAP 内置的哈希表是带唯一键的哈希表（HASHED TABLE）：按键读写的时间复杂度为 O(1)
  " 注意：遍历顺序由系统实现决定，不保证与插入顺序一致
  DATA lt_hmap TYPE ty_map.

  " 添加操作
  " 在哈希表中添加键值对 (key, value)
  " 键已存在时 INSERT 不生效（sy-subrc = 4），更新已有键的值可用 MODIFY TABLE
  INSERT VALUE #( key = 12836 value = `小哈` ) INTO TABLE lt_hmap.
  INSERT VALUE #( key = 15937 value = `小啰` ) INTO TABLE lt_hmap.
  INSERT VALUE #( key = 16750 value = `小算` ) INTO TABLE lt_hmap.
  INSERT VALUE #( key = 13276 value = `小法` ) INTO TABLE lt_hmap.
  INSERT VALUE #( key = 10583 value = `小鸭` ) INTO TABLE lt_hmap.
  SKIP 1.
  WRITE / `添加完成后，哈希表为`.
  WRITE / `Key -> Value`.
  zcl_hello_algo_print_util=>print_dict( lt_hmap ).

  " 查询操作
  " 向哈希表中输入键 key ，得到值 value
  READ TABLE lt_hmap INTO DATA(ls_pair) WITH TABLE KEY key = 15937.
  DATA(lv_name) = ls_pair-value.
  SKIP 1.
  WRITE / |输入学号 15937 ，查询到姓名 { lv_name }|.

  " 删除操作
  " 在哈希表中删除键值对 (key, value)
  DELETE TABLE lt_hmap WITH TABLE KEY key = 10583.
  SKIP 1.
  WRITE / `删除 10583 后，哈希表为`.
  WRITE / `Key -> Value`.
  zcl_hello_algo_print_util=>print_dict( lt_hmap ).

  " 遍历哈希表
  SKIP 1.
  WRITE / `遍历键值对 Key->Value`.
  zcl_hello_algo_print_util=>print_dict( lt_hmap ).

  SKIP 1.
  WRITE / `单独遍历键 Key`.
  LOOP AT lt_hmap INTO ls_pair.
    WRITE / |{ ls_pair-key }|.
  ENDLOOP.

  SKIP 1.
  WRITE / `单独遍历值 Value`.
  LOOP AT lt_hmap INTO ls_pair.
    WRITE / ls_pair-value.
  ENDLOOP.
