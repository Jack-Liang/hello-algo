" File: top_k.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_top_k.

" 小顶堆（ABAP 没有内置的 heapq 模块，这里用内表模拟）
" 数组下标从 1 开始：左子节点下标为 2i，右子节点下标为 2i + 1，父节点下标为 i DIV 2
" 堆化实现与 Python heapq 保持一致，以保证输出结果一致
CLASS lcl_min_heap DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    " 元素入堆
    CLASS-METHODS heappush
      IMPORTING iv_val TYPE i
      CHANGING ct_heap TYPE ty_ints.

    " 堆顶元素出堆
    CLASS-METHODS heappop
      CHANGING ct_heap TYPE ty_ints
      RETURNING VALUE(rv_val) TYPE i.

  PRIVATE SECTION.
    " 交换元素
    CLASS-METHODS swap
      IMPORTING iv_i TYPE i
                iv_j TYPE i
      CHANGING ct_heap TYPE ty_ints.

    " 从节点 i 开始，从底至顶堆化
    CLASS-METHODS sift_up
      IMPORTING iv_i TYPE i
      CHANGING ct_heap TYPE ty_ints.

    " 从节点 i 开始，从顶至底堆化（先将节点一路下移到叶节点，再将原值上浮）
    CLASS-METHODS sift_down
      IMPORTING iv_i TYPE i
      CHANGING ct_heap TYPE ty_ints.
ENDCLASS.


CLASS lcl_min_heap IMPLEMENTATION.

  METHOD heappush.
    " 添加节点
    APPEND iv_val TO ct_heap.
    " 从底至顶堆化
    sift_up( EXPORTING iv_i = lines( ct_heap ) CHANGING ct_heap = ct_heap ).
  ENDMETHOD.

  METHOD heappop.
    " 交换根节点与最右叶节点（交换首元素与尾元素）
    swap( EXPORTING iv_i = 1 iv_j = lines( ct_heap ) CHANGING ct_heap = ct_heap ).
    " 删除节点
    rv_val = ct_heap[ lines( ct_heap ) ].
    DELETE ct_heap INDEX lines( ct_heap ).
    " 从顶至底堆化
    IF lines( ct_heap ) > 0.
      sift_down( EXPORTING iv_i = 1 CHANGING ct_heap = ct_heap ).
    ENDIF.
  ENDMETHOD.

  METHOD swap.
    DATA lv_tmp TYPE i.
    lv_tmp = ct_heap[ iv_i ].
    ct_heap[ iv_i ] = ct_heap[ iv_j ].
    ct_heap[ iv_j ] = lv_tmp.
  ENDMETHOD.

  METHOD sift_up.
    DATA lv_i TYPE i.
    DATA lv_p TYPE i.
    lv_i = iv_i.
    " 当未越过根节点且父节点更大时，交换并继续上浮
    WHILE lv_i > 1.
      lv_p = lv_i DIV 2.
      IF ct_heap[ lv_p ] <= ct_heap[ lv_i ].
        EXIT.
      ENDIF.
      swap( EXPORTING iv_i = lv_i iv_j = lv_p CHANGING ct_heap = ct_heap ).
      lv_i = lv_p.
    ENDWHILE.
  ENDMETHOD.

  METHOD sift_down.
    DATA lv_i TYPE i.
    DATA lv_val TYPE i.
    DATA lv_child TYPE i.
    DATA lv_p TYPE i.
    DATA lv_start TYPE i.
    lv_val = ct_heap[ iv_i ].
    " 下移至叶节点：将值较小的子节点依次上移
    lv_start = iv_i.
    lv_i = iv_i.
    WHILE 2 * lv_i <= lines( ct_heap ).
      lv_child = 2 * lv_i.
      " 取值较小的子节点（与 heapq 一致：相等时取右子节点）
      IF lv_child + 1 <= lines( ct_heap ) AND ct_heap[ lv_child ] >= ct_heap[ lv_child + 1 ].
        lv_child = lv_child + 1.
      ENDIF.
      ct_heap[ lv_i ] = ct_heap[ lv_child ].
      lv_i = lv_child.
    ENDWHILE.
    ct_heap[ lv_i ] = lv_val.
    " 将原值上浮到合适位置
    WHILE lv_i > lv_start.
      lv_p = lv_i DIV 2.
      IF ct_heap[ lv_p ] <= ct_heap[ lv_i ].
        EXIT.
      ENDIF.
      swap( EXPORTING iv_i = lv_i iv_j = lv_p CHANGING ct_heap = ct_heap ).
      lv_i = lv_p.
    ENDWHILE.
  ENDMETHOD.
ENDCLASS.


" 基于堆查找数组中最大的 k 个元素
CLASS lcl_top_k DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    CLASS-METHODS top_k_heap
      IMPORTING it_nums TYPE ty_ints
                iv_k TYPE i
      RETURNING VALUE(rt_heap) TYPE ty_ints.
ENDCLASS.


CLASS lcl_top_k IMPLEMENTATION.

  METHOD top_k_heap.
    DATA lt_heap TYPE lcl_min_heap=>ty_ints.
    DATA lv_i TYPE i.
    " 初始化小顶堆
    " 将数组的前 k 个元素入堆（数组下标从 1 开始）
    lv_i = 1.
    WHILE lv_i <= iv_k.
      lcl_min_heap=>heappush( EXPORTING iv_val = it_nums[ lv_i ] CHANGING ct_heap = lt_heap ).
      lv_i = lv_i + 1.
    ENDWHILE.
    " 从第 k+1 个元素开始，保持堆的长度为 k
    WHILE lv_i <= lines( it_nums ).
      " 若当前元素大于堆顶元素，则将堆顶元素出堆、当前元素入堆
      IF it_nums[ lv_i ] > lt_heap[ 1 ].
        lcl_min_heap=>heappop( CHANGING ct_heap = lt_heap ).
        lcl_min_heap=>heappush( EXPORTING iv_val = it_nums[ lv_i ] CHANGING ct_heap = lt_heap ).
      ENDIF.
      lv_i = lv_i + 1.
    ENDWHILE.
    rt_heap = lt_heap.
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  DATA lt_nums TYPE lcl_top_k=>ty_ints.
  lt_nums = VALUE #( ( 1 ) ( 7 ) ( 6 ) ( 3 ) ( 2 ) ).
  DATA(lv_k) = 3.

  DATA(lt_res) = lcl_top_k=>top_k_heap( it_nums = lt_nums iv_k = lv_k ).
  WRITE / |最大的 { lv_k } 个元素为|.
  zcl_hello_algo_print_util=>print_heap( lt_res ).
