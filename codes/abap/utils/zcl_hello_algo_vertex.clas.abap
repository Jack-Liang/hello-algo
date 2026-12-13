"*----------------------------------------------------------------------*
"* File: zcl_hello_algo_vertex.clas.abap
"* Created Time: 2026-12-14
"* Author: Jack-Liang
"*----------------------------------------------------------------------*
CLASS zcl_hello_algo_vertex DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    " 整数列表，对应 Python 版的 list[int]
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    " 顶点列表，对应 Python 版的 list[Vertex]
    TYPES ty_vets TYPE STANDARD TABLE OF REF TO zcl_hello_algo_vertex WITH EMPTY KEY.

    DATA val TYPE i.

    METHODS constructor IMPORTING iv_val TYPE i.

    " 输入值列表 vals ，返回顶点列表 vets
    CLASS-METHODS vals_to_vets
      IMPORTING it_vals TYPE ty_ints
      RETURNING VALUE(rt_vets) TYPE ty_vets.

    " 输入顶点列表 vets ，返回值列表 vals
    CLASS-METHODS vets_to_vals
      IMPORTING it_vets TYPE ty_vets
      RETURNING VALUE(rt_vals) TYPE ty_ints.
ENDCLASS.


CLASS zcl_hello_algo_vertex IMPLEMENTATION.

  METHOD constructor.
    me->val = iv_val.
  ENDMETHOD.

  METHOD vals_to_vets.
    LOOP AT it_vals INTO DATA(lv_val).
      APPEND NEW zcl_hello_algo_vertex( lv_val ) TO rt_vets.
    ENDLOOP.
  ENDMETHOD.

  METHOD vets_to_vals.
    LOOP AT it_vets INTO DATA(lo_vet).
      APPEND lo_vet->val TO rt_vals.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
