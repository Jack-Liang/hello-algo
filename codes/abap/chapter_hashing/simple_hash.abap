" File: simple_hash.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_simple_hash.

" 简单哈希函数
CLASS lcl_simple_hash DEFINITION FINAL.

  PUBLIC SECTION.
    " 加法哈希
    CLASS-METHODS add_hash
      IMPORTING iv_key TYPE string
      RETURNING VALUE(rv_hash) TYPE i.

    " 乘法哈希
    CLASS-METHODS mul_hash
      IMPORTING iv_key TYPE string
      RETURNING VALUE(rv_hash) TYPE int8.

    " 异或哈希
    CLASS-METHODS xor_hash
      IMPORTING iv_key TYPE string
      RETURNING VALUE(rv_hash) TYPE i.

    " 旋转哈希
    CLASS-METHODS rot_hash
      IMPORTING iv_key TYPE string
      RETURNING VALUE(rv_hash) TYPE int8.

  PRIVATE SECTION.
    " 大质数，用于取模
    CONSTANTS mc_modulus TYPE int8 VALUE 1000000007.

    " 按位异或：ABAP 的位运算符只能用于十六进制类型（x、xstring），
    " 因此先把两个整数各转为 8 字节十六进制，异或后再转回整数
    CLASS-METHODS bit_xor
      IMPORTING iv_a TYPE int8
                iv_b TYPE int8
      RETURNING VALUE(rv_res) TYPE int8.
ENDCLASS.


CLASS lcl_simple_hash IMPLEMENTATION.

  METHOD bit_xor.
    DATA lv_a TYPE x LENGTH 8.
    DATA lv_b TYPE x LENGTH 8.
    lv_a = iv_a.
    lv_b = iv_b.
    lv_a = lv_a BIT-XOR lv_b.
    rv_res = lv_a.
  ENDMETHOD.

  METHOD add_hash.
    DATA lv_hash TYPE int8.
    DATA lv_off TYPE i.
    DATA lv_char TYPE c LENGTH 1.
    " 遍历字符串的每个字符，累加其编码值（码点；超出基本多文种平面的字符由两个码元组成，此处不处理）
    DO strlen( iv_key ) TIMES.
      lv_off = sy-index - 1.
      lv_char = substring( val = iv_key off = lv_off len = 1 ).
      lv_hash = lv_hash + cl_abap_conv_out_ce=>uccpi( lv_char ).
    ENDDO.
    rv_hash = lv_hash MOD mc_modulus.
  ENDMETHOD.

  METHOD mul_hash.
    " 中间结果会超出 4 字节整数的范围，因此使用 int8
    DATA lv_hash TYPE int8.
    DATA lv_off TYPE i.
    DATA lv_char TYPE c LENGTH 1.
    DO strlen( iv_key ) TIMES.
      lv_off = sy-index - 1.
      lv_char = substring( val = iv_key off = lv_off len = 1 ).
      lv_hash = 31 * lv_hash + cl_abap_conv_out_ce=>uccpi( lv_char ).
    ENDDO.
    rv_hash = lv_hash MOD mc_modulus.
  ENDMETHOD.

  METHOD xor_hash.
    DATA lv_hash TYPE int8.
    DATA lv_code TYPE int8.
    DATA lv_off TYPE i.
    DATA lv_char TYPE c LENGTH 1.
    DO strlen( iv_key ) TIMES.
      lv_off = sy-index - 1.
      lv_char = substring( val = iv_key off = lv_off len = 1 ).
      lv_code = cl_abap_conv_out_ce=>uccpi( lv_char ).
      lv_hash = bit_xor( iv_a = lv_hash iv_b = lv_code ).
    ENDDO.
    rv_hash = lv_hash MOD mc_modulus.
  ENDMETHOD.

  METHOD rot_hash.
    " 中间结果会超出 4 字节整数的范围，因此使用 int8
    DATA lv_hash TYPE int8.
    DATA lv_code TYPE int8.
    DATA lv_left TYPE int8.   " 左移结果
    DATA lv_right TYPE int8.  " 右移结果
    DATA lv_off TYPE i.
    DATA lv_char TYPE c LENGTH 1.
    DO strlen( iv_key ) TIMES.
      lv_off = sy-index - 1.
      lv_char = substring( val = iv_key off = lv_off len = 1 ).
      lv_code = cl_abap_conv_out_ce=>uccpi( lv_char ).
      " 左移 4 位即乘以 16，右移 28 位即整除 2 的 28 次方（268435456）
      lv_left = lv_hash * 16.
      lv_right = lv_hash DIV 268435456.
      lv_hash = bit_xor( iv_a = bit_xor( iv_a = lv_left iv_b = lv_right ) iv_b = lv_code ).
    ENDDO.
    rv_hash = lv_hash MOD mc_modulus.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA(lv_key) = `Hello 算法`.

  DATA(lv_hash) = lcl_simple_hash=>add_hash( lv_key ).
  WRITE / |加法哈希值为 { lv_hash }|.

  lv_hash = lcl_simple_hash=>mul_hash( lv_key ).
  WRITE / |乘法哈希值为 { lv_hash }|.

  lv_hash = lcl_simple_hash=>xor_hash( lv_key ).
  WRITE / |异或哈希值为 { lv_hash }|.

  lv_hash = lcl_simple_hash=>rot_hash( lv_key ).
  WRITE / |旋转哈希值为 { lv_hash }|.
