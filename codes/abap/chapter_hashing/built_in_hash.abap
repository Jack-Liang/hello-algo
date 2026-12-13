" File: built_in_hash.abap
" Created Time: 2026-12-14
" Author: Jack-Liang
" Compare: none（ABAP 没有与 Python hash() 对应的通用哈希函数，输出无法与 Python 版比对）

REPORT zha_built_in_hash.

START-OF-SELECTION.
  " Driver Code
  " ABAP 没有像 Python 的 hash() 那样适用于任意类型的内置哈希函数：
  " 整数、布尔量、小数、对象都没有统一的“哈希值”，这些类型一般直接用关键的数值计算哈希值。
  " 字符串可以使用系统类 CL_ABAP_MESSAGE_DIGEST 计算摘要（如 MD5、SHA1），结果是十六进制字符串。

  " 字符串的哈希值
  DATA lv_str TYPE string VALUE `Hello 算法`.
  cl_abap_message_digest=>calculate_hash_for_char(
    EXPORTING if_algorithm = `MD5`
              if_data       = lv_str
    IMPORTING ef_hashstring = DATA(lv_hash_str) ).
  WRITE / |字符串 { lv_str } 的哈希值为 { lv_hash_str }|.

  " 多个值组合后再计算摘要，相当于对元组求哈希值
  DATA(lv_key) = 12836.
  DATA(lv_val) = `小哈`.
  cl_abap_message_digest=>calculate_hash_for_char(
    EXPORTING if_algorithm = `MD5`
              if_data       = |{ lv_key }, { lv_val }|
    IMPORTING ef_hashstring = DATA(lv_hash_tup) ).
  WRITE / |元组 ({ lv_key }, '{ lv_val }') 的哈希值为 { lv_hash_tup }|.

  " 对象没有内置哈希值，一般用对象的关键属性（如节点的值）计算
  DATA(lo_node) = NEW zcl_hello_algo_list_node( iv_val = 0 ).
  cl_abap_message_digest=>calculate_hash_for_char(
    EXPORTING if_algorithm = `MD5`
              if_data       = |{ lo_node->val }|
    IMPORTING ef_hashstring = DATA(lv_hash_obj) ).
  WRITE / |节点对象 { lo_node->val } 的哈希值为 { lv_hash_obj }|.
