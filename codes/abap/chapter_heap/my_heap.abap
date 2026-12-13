" File: my_heap.abap
" Created Time: 2026-12-14
" Author: Jack-Liang

REPORT zha_my_heap.

" 大顶堆（数组下标从 1 开始：左子节点下标为 2i，右子节点下标为 2i + 1，父节点下标为 i DIV 2）
CLASS lcl_max_heap DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES ty_ints TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    METHODS constructor
      IMPORTING it_nums TYPE ty_ints.

    " 获取左子节点的索引
    METHODS left
      IMPORTING iv_i TYPE i
      RETURNING VALUE(rv_left) TYPE i.

    " 获取右子节点的索引
    METHODS right
      IMPORTING iv_i TYPE i
      RETURNING VALUE(rv_right) TYPE i.

    " 获取父节点的索引
    METHODS parent
      IMPORTING iv_i TYPE i
      RETURNING VALUE(rv_parent) TYPE i.

    " 交换元素
    METHODS swap
      IMPORTING iv_i TYPE i
                iv_j TYPE i.

    " 获取堆大小
    METHODS size
      RETURNING VALUE(rv_size) TYPE i.

    " 判断堆是否为空
    METHODS is_empty
      RETURNING VALUE(rv_empty) TYPE abap_bool.

    " 访问堆顶元素
    METHODS peek
      RETURNING VALUE(rv_val) TYPE i.

    " 元素入堆
    METHODS push
      IMPORTING iv_val TYPE i.

    " 元素出堆
    METHODS pop
      RETURNING VALUE(rv_val) TYPE i.

    " 打印堆（二叉树）
    METHODS print.

  PRIVATE SECTION.
    DATA mt_max_heap TYPE ty_ints.

    " 从节点 i 开始，从底至顶堆化
    METHODS sift_up
      IMPORTING iv_i TYPE i.

    " 从节点 i 开始，从顶至底堆化
    METHODS sift_down
      IMPORTING iv_i TYPE i.
ENDCLASS.


CLASS lcl_max_heap IMPLEMENTATION.

  METHOD constructor.
    DATA lv_i TYPE i.
    " 构造方法，根据输入列表建堆
    " 将列表元素原封不动添加进堆
    me->mt_max_heap = it_nums.
    " 堆化除叶节点以外的其他所有节点
    " 数组下标从 1 开始，最后一个节点的父节点下标为 size DIV 2
    lv_i = me->parent( me->size( ) ).
    WHILE lv_i >= 1.
      me->sift_down( lv_i ).
      lv_i = lv_i - 1.
    ENDWHILE.
  ENDMETHOD.

  METHOD left.
    " 数组下标从 1 开始，左子节点下标为 2i
    rv_left = 2 * iv_i.
  ENDMETHOD.

  METHOD right.
    " 数组下标从 1 开始，右子节点下标为 2i + 1
    rv_right = 2 * iv_i + 1.
  ENDMETHOD.

  METHOD parent.
    " 数组下标从 1 开始，父节点下标为 i DIV 2（向下整除）
    rv_parent = iv_i DIV 2.
  ENDMETHOD.

  METHOD swap.
    DATA lv_tmp TYPE i.
    lv_tmp = me->mt_max_heap[ iv_i ].
    me->mt_max_heap[ iv_i ] = me->mt_max_heap[ iv_j ].
    me->mt_max_heap[ iv_j ] = lv_tmp.
  ENDMETHOD.

  METHOD size.
    rv_size = lines( me->mt_max_heap ).
  ENDMETHOD.

  METHOD is_empty.
    rv_empty = xsdbool( me->size( ) = 0 ).
  ENDMETHOD.

  METHOD peek.
    " 访问堆顶元素
    rv_val = me->mt_max_heap[ 1 ].
  ENDMETHOD.

  METHOD push.
    " 添加节点
    APPEND iv_val TO me->mt_max_heap.
    " 从底至顶堆化
    me->sift_up( me->size( ) ).
  ENDMETHOD.

  METHOD sift_up.
    DATA lv_i TYPE i.
    DATA lv_p TYPE i.
    lv_i = iv_i.
    " 当未越过根节点时循环
    WHILE lv_i > 1.
      " 获取节点 i 的父节点
      lv_p = me->parent( lv_i ).
      " 当“节点无须修复”时，结束堆化
      IF me->mt_max_heap[ lv_i ] <= me->mt_max_heap[ lv_p ].
        EXIT.
      ENDIF.
      " 交换两节点
      me->swap( iv_i = lv_i iv_j = lv_p ).
      " 循环向上堆化
      lv_i = lv_p.
    ENDWHILE.
  ENDMETHOD.

  METHOD pop.
    DATA lv_val TYPE i.
    " 判空处理
    IF me->is_empty( ) = abap_true.
      RAISE EXCEPTION TYPE zcx_hello_algo_error EXPORTING iv_text = `堆为空`.
    ENDIF.
    " 交换根节点与最右叶节点（交换首元素与尾元素）
    me->swap( iv_i = 1 iv_j = me->size( ) ).
    " 删除节点
    lv_val = me->mt_max_heap[ me->size( ) ].
    DELETE me->mt_max_heap INDEX me->size( ).
    " 从顶至底堆化
    me->sift_down( 1 ).
    " 返回堆顶元素
    rv_val = lv_val.
  ENDMETHOD.

  METHOD sift_down.
    DATA lv_i TYPE i.
    DATA lv_l TYPE i.
    DATA lv_r TYPE i.
    DATA lv_ma TYPE i.
    lv_i = iv_i.
    " 判断节点 i, l, r 中值最大的节点，记为 ma
    WHILE lv_i <= me->size( ).
      lv_l = me->left( lv_i ).
      lv_r = me->right( lv_i ).
      lv_ma = lv_i.
      IF lv_l <= me->size( ) AND me->mt_max_heap[ lv_l ] > me->mt_max_heap[ lv_ma ].
        lv_ma = lv_l.
      ENDIF.
      IF lv_r <= me->size( ) AND me->mt_max_heap[ lv_r ] > me->mt_max_heap[ lv_ma ].
        lv_ma = lv_r.
      ENDIF.
      " 若节点 i 最大或索引 l, r 越界，则无须继续堆化，跳出
      IF lv_ma = lv_i.
        EXIT.
      ENDIF.
      " 交换两节点
      me->swap( iv_i = lv_i iv_j = lv_ma ).
      " 循环向下堆化
      lv_i = lv_ma.
    ENDWHILE.
  ENDMETHOD.

  METHOD print.
    " 打印堆（二叉树）
    zcl_hello_algo_print_util=>print_heap( me->mt_max_heap ).
  ENDMETHOD.
ENDCLASS.


START-OF-SELECTION.
  " Driver Code
  " 初始化大顶堆
  DATA lt_nums TYPE lcl_max_heap=>ty_ints.
  lt_nums = VALUE #( ( 9 ) ( 8 ) ( 6 ) ( 6 ) ( 7 ) ( 5 ) ( 2 ) ( 1 ) ( 4 ) ( 3 ) ( 6 ) ( 2 ) ).
  DATA(lo_max_heap) = NEW lcl_max_heap( lt_nums ).
  SKIP 1.
  WRITE / `输入列表并建堆后`.
  lo_max_heap->print( ).

  " 获取堆顶元素
  DATA(lv_peek) = lo_max_heap->peek( ).
  SKIP 1.
  WRITE / |堆顶元素为 { lv_peek }|.

  " 元素入堆
  DATA(lv_val) = 7.
  lo_max_heap->push( lv_val ).
  SKIP 1.
  WRITE / |元素 { lv_val } 入堆后|.
  lo_max_heap->print( ).

  " 堆顶元素出堆
  lv_peek = lo_max_heap->pop( ).
  SKIP 1.
  WRITE / |堆顶元素 { lv_peek } 出堆后|.
  lo_max_heap->print( ).

  " 获取堆大小
  DATA(lv_size) = lo_max_heap->size( ).
  SKIP 1.
  WRITE / |堆元素数量为 { lv_size }|.

  " 判断堆是否为空
  DATA(lv_is_empty) = lo_max_heap->is_empty( ).
  SKIP 1.
  WRITE / |堆是否为空 { zcl_hello_algo_print_util=>bool_to_string( lv_is_empty ) }|.
