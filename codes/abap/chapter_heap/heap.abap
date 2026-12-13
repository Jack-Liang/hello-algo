" File: heap.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_heap.

" 堆的常用操作（ABAP 没有内置的 heapq 模块，这里用内表模拟小顶堆）
" 数组下标从 1 开始：左子节点下标为 2i，右子节点下标为 2i + 1，父节点下标为 i DIV 2
" 堆化实现与 Python heapq 保持一致，以保证输出结果一致
CLASS lcl_heapq DEFINITION FINAL.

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

    " 输入列表并建堆
    CLASS-METHODS heapify
      CHANGING ct_heap TYPE ty_ints.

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


CLASS lcl_heapq IMPLEMENTATION.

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

  METHOD heapify.
    " 从最后一个非叶节点开始，依次向上堆化，时间复杂度为 O(n) ，而非 O(nlogn)
    DATA lv_i TYPE i.
    lv_i = lines( ct_heap ) DIV 2.
    WHILE lv_i >= 1.
      sift_down( EXPORTING iv_i = lv_i CHANGING ct_heap = ct_heap ).
      lv_i = lv_i - 1.
    ENDWHILE.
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


" 测试入堆、出堆
CLASS lcl_heap_demo DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE lcl_heapq=>ty_ints.

    " 测试入堆：flag = 1 时对应小顶堆，flag = -1 时对应大顶堆
    CLASS-METHODS test_push
      IMPORTING iv_val TYPE i
                iv_flag TYPE i DEFAULT 1
      CHANGING ct_heap TYPE ty_ints.

    " 测试出堆：flag = 1 时对应小顶堆，flag = -1 时对应大顶堆
    CLASS-METHODS test_pop
      IMPORTING iv_flag TYPE i DEFAULT 1
      CHANGING ct_heap TYPE ty_ints.
ENDCLASS.


CLASS lcl_heap_demo IMPLEMENTATION.

  METHOD test_push.
    DATA lt_disp TYPE ty_ints.
    DATA lv_x TYPE i.
    DATA lv_y TYPE i.
    " 元素入堆（flag = -1 时将元素取负入堆）
    lcl_heapq=>heappush( EXPORTING iv_val = iv_flag * iv_val CHANGING ct_heap = ct_heap ).
    " 打印堆（flag = -1 时将元素取负还原为大顶堆的值）
    LOOP AT ct_heap INTO lv_x.
      lv_y = iv_flag * lv_x.
      APPEND lv_y TO lt_disp.
    ENDLOOP.
    SKIP 1.
    WRITE / |元素 { iv_val } 入堆后|.
    zcl_hello_algo_print_util=>print_heap( lt_disp ).
  ENDMETHOD.

  METHOD test_pop.
    DATA lt_disp TYPE ty_ints.
    DATA lv_x TYPE i.
    DATA lv_y TYPE i.
    DATA lv_val TYPE i.
    " 堆顶元素出堆（flag = -1 时取负还原）
    lv_val = lcl_heapq=>heappop( CHANGING ct_heap = ct_heap ).
    lv_val = iv_flag * lv_val.
    " 打印堆（flag = -1 时将元素取负还原为大顶堆的值）
    LOOP AT ct_heap INTO lv_x.
      lv_y = iv_flag * lv_x.
      APPEND lv_y TO lt_disp.
    ENDLOOP.
    SKIP 1.
    WRITE / |堆顶元素 { lv_val } 出堆后|.
    zcl_hello_algo_print_util=>print_heap( lt_disp ).
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化小顶堆
  DATA lt_min_heap TYPE lcl_heapq=>ty_ints.
  " 初始化大顶堆
  DATA lt_max_heap TYPE lcl_heapq=>ty_ints.
  " Python 的 heapq 模块默认实现小顶堆
  " 考虑将“元素取负”后再入堆，这样就可以将大小关系颠倒，从而实现大顶堆
  " 在本示例中，flag = 1 时对应小顶堆，flag = -1 时对应大顶堆
  DATA lv_flag TYPE i.
  lv_flag = 1.
  lv_flag = -1.
  DATA lv_peek TYPE i.
  DATA lv_size TYPE i.
  DATA lv_is_empty TYPE abap_bool.

  SKIP 1.
  WRITE / `以下测试样例为大顶堆`.

  " 元素入堆
  lcl_heap_demo=>test_push( EXPORTING iv_val = 1 iv_flag = lv_flag CHANGING ct_heap = lt_max_heap ).
  lcl_heap_demo=>test_push( EXPORTING iv_val = 3 iv_flag = lv_flag CHANGING ct_heap = lt_max_heap ).
  lcl_heap_demo=>test_push( EXPORTING iv_val = 2 iv_flag = lv_flag CHANGING ct_heap = lt_max_heap ).
  lcl_heap_demo=>test_push( EXPORTING iv_val = 5 iv_flag = lv_flag CHANGING ct_heap = lt_max_heap ).
  lcl_heap_demo=>test_push( EXPORTING iv_val = 4 iv_flag = lv_flag CHANGING ct_heap = lt_max_heap ).

  " 获取堆顶元素
  lv_peek = lv_flag * lt_max_heap[ 1 ].
  SKIP 1.
  WRITE / |堆顶元素为 { lv_peek }|.

  " 堆顶元素出堆
  lcl_heap_demo=>test_pop( EXPORTING iv_flag = lv_flag CHANGING ct_heap = lt_max_heap ).
  lcl_heap_demo=>test_pop( EXPORTING iv_flag = lv_flag CHANGING ct_heap = lt_max_heap ).
  lcl_heap_demo=>test_pop( EXPORTING iv_flag = lv_flag CHANGING ct_heap = lt_max_heap ).
  lcl_heap_demo=>test_pop( EXPORTING iv_flag = lv_flag CHANGING ct_heap = lt_max_heap ).
  lcl_heap_demo=>test_pop( EXPORTING iv_flag = lv_flag CHANGING ct_heap = lt_max_heap ).

  " 获取堆大小
  lv_size = lines( lt_max_heap ).
  SKIP 1.
  WRITE / |堆元素数量为 { lv_size }|.

  " 判断堆是否为空
  lv_is_empty = xsdbool( lt_max_heap IS INITIAL ).
  SKIP 1.
  WRITE / |堆是否为空 { zcl_hello_algo_print_util=>bool_to_string( lv_is_empty ) }|.

  " 输入列表并建堆
  " 时间复杂度为 O(n) ，而非 O(nlogn)
  lt_min_heap = VALUE #( ( 1 ) ( 3 ) ( 2 ) ( 5 ) ( 4 ) ).
  lcl_heapq=>heapify( CHANGING ct_heap = lt_min_heap ).
  SKIP 1.
  WRITE / `输入列表并建立小顶堆后`.
  zcl_hello_algo_print_util=>print_heap( lt_min_heap ).
