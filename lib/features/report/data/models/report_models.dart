import '../../../../core/enums/app_enums.dart';
import '../../../../core/network/json_reader.dart';
import '../../domain/entities/report.dart';

/// Chuyển JSON của `/reports/*` thành thực thể. BigDecimal của BE có thể là `500000` hoặc `500000.00`.
abstract final class ReportModels {
  static DashboardStats dashboard(Json json) => DashboardStats(
        todayRevenue: json.decimal('todayRevenue'),
        yesterdayRevenue: json.decimal('yesterdayRevenue'),
        monthRevenue: json.decimal('monthRevenue'),
        lastMonthSamePeriodRevenue: json.decimal('lastMonthSamePeriodRevenue'),
        monthGrossProfit: json.doubleOrNull('monthGrossProfit'),
        monthUncostedQuantity: json.integer('monthUncostedQuantity'),
        processingOrders: json.integer('processingOrders'),
        confirmedOrders: json.integer('confirmedOrders'),
        shippingOrders: json.integer('shippingOrders'),
        pendingReturns: json.intOrNull('pendingReturns'),
        unrepliedReviews: json.intOrNull('unrepliedReviews'),
        unansweredQuestions: json.intOrNull('unansweredQuestions'),
        suspendReason: json.strOrNull('suspendReason'),
        pendingViolations: json.intOrNull('pendingViolations'),
        completedOrders: json.integer('completedOrders'),
        todayOrders: json.integer('todayOrders'),
        lowStockVariants: json.intOrNull('lowStockVariants'),
        outOfStockVariants: json.intOrNull('outOfStockVariants'),
        last7Days: json.listOf('last7Days', point),
        monthTarget: json.doubleOrNull('monthTarget'),
        overdueOrders: json.intOrNull('overdueOrders'),
        overdueHours: json.intOrNull('overdueHours'),
        monthForecast: json.doubleOrNull('monthForecast'),
        daysLeftInMonth: json.intOrNull('daysLeftInMonth'),
        neededPerDay: json.doubleOrNull('neededPerDay'),
      );

  static SalesTimeCell salesCell(Json json) => SalesTimeCell(
        dayOfWeek: json.integer('dayOfWeek'),
        hour: json.integer('hour'),
        orders: json.integer('orders'),
        revenue: json.decimal('revenue'),
      );

  static SalesByTime salesByTime(Json json) {
    final peak = json.obj('peak');
    List<int> ints(String key) => [for (final v in (json[key] as List? ?? const [])) (v as num).toInt()];
    return SalesByTime(
      cells: json.listOf('cells', salesCell),
      byHour: ints('byHour'),
      byWeekday: ints('byWeekday'),
      totalOrders: json.integer('totalOrders'),
      peak: peak == null ? null : salesCell(peak),
      peakHour: json.intOrNull('peakHour'),
      peakWeekday: json.intOrNull('peakWeekday'),
    );
  }

  static RevenueSummary summary(Json json) {
    final previous = json.obj('previous');
    return RevenueSummary(
      from: json.date('from'),
      to: json.date('to'),
      ordersCount: json.integer('ordersCount'),
      grossRevenue: json.decimal('grossRevenue'),
      discountTotal: json.decimal('discountTotal'),
      netRevenue: json.decimal('netRevenue'),
      shippingTotal: json.decimal('shippingTotal'),
      coinsTotal: json.decimal('coinsTotal'),
      refundTotal: json.decimal('refundTotal'),
      refundCount: json.integer('refundCount'),
      averageOrderValue: json.decimal('averageOrderValue'),
      costOfGoods: json.decimal('costOfGoods'),
      grossProfit: json.doubleOrNull('grossProfit'),
      profitMargin: json.doubleOrNull('profitMargin'),
      uncostedQuantity: json.integer('uncostedQuantity'),
      previous: previous == null ? null : summary(previous),
      revenueGrowth: json.doubleOrNull('revenueGrowth'),
      ordersGrowth: json.doubleOrNull('ordersGrowth'),
      profitGrowth: json.doubleOrNull('profitGrowth'),
    );
  }

  static RevenueSlice slice(Json json) => RevenueSlice(
        key: json.str('key', 'OTHER'),
        ordersCount: json.integer('ordersCount'),
        revenue: json.decimal('revenue'),
        share: json.decimal('share'),
      );

  static RevenueBreakdown breakdown(Json json) => RevenueBreakdown(
        byPaymentMethod: json.listOf('byPaymentMethod', slice),
        byChannel: json.listOf('byChannel', slice),
      );

  static RevenuePoint point(Json json) => RevenuePoint(
        period: json.str('period'),
        ordersCount: json.integer('ordersCount'),
        netRevenue: json.decimal('netRevenue'),
      );

  static List<RevenuePoint> series(Json json) => json.listOf('points', point);

  static ProductRevenue productRevenue(Json json) => ProductRevenue(
        productVariantId: json.integer('productVariantId'),
        productName: json.str('productName'),
        imageUrl: json.strOrNull('imageUrl'),
        quantitySold: json.integer('quantitySold'),
        revenue: json.decimal('revenue'),
        profit: json.doubleOrNull('profit'),
      );

  static CategoryRevenue categoryRevenue(Json json) => CategoryRevenue(
        categoryId: json.integer('categoryId'),
        categoryName: json.str('categoryName', 'Chưa phân loại'),
        quantitySold: json.integer('quantitySold'),
        revenue: json.decimal('revenue'),
      );

  static TopCustomer topCustomer(Json json) => TopCustomer(
        customerId: json.integer('customerId'),
        name: json.str('name', 'Khách lẻ'),
        phone: json.strOrNull('phone'),
        ordersCount: json.integer('ordersCount'),
        totalSpent: json.decimal('totalSpent'),
      );

  static StaffPerformance staff(Json json) => StaffPerformance(
        userId: json.integer('userId'),
        name: json.str('name'),
        role: Role.fromString(json.strOrNull('role')),
        ordersCount: json.integer('ordersCount'),
        revenue: json.decimal('revenue'),
      );

  static CancellationRate cancellation(Json json) => CancellationRate(
        totalOrders: json.integer('totalOrders'),
        cancelledOrders: json.integer('cancelledOrders'),
        // BE trả tỷ lệ dạng phân số (1/3 = 0.333…); app hiển thị phần trăm.
        rate: json.decimal('rate') * 100,
      );

  static ProductViewStat productView(Json json) => ProductViewStat(
        productId: json.integer('productId'),
        productName: json.str('productName', 'Sản phẩm'),
        imageUrl: json.strOrNull('imageUrl'),
        views: json.integer('views'),
        orders: json.integer('orders'),
        unitsSold: json.integer('unitsSold'),
        // BE trả tỷ lệ dạng phân số; app hiển thị phần trăm.
        conversionRate: json.decimal('conversionRate') * 100,
      );

  static StoreRanking storeRanking(Json json) => StoreRanking(
        rank: json.integer('rank'),
        storeId: json.integer('storeId'),
        name: json.str('name', 'Cửa hàng'),
        imageUrl: json.strOrNull('imageUrl'),
        paused: json.flag('paused'),
        suspended: json.flag('suspended'),
        revenue: json.decimal('revenue'),
        // BE trả tỷ lệ dạng phân số; app hiển thị phần trăm.
        revenueShare: json.decimal('revenueShare') * 100,
        completedOrders: json.integer('completedOrders'),
        placedOrders: json.integer('placedOrders'),
        cancelledOrders: json.integer('cancelledOrders'),
        cancelRate: json.decimal('cancelRate') * 100,
        ratingAverage: json.doubleOrNull('ratingAverage'),
        ratingCount: json.integer('ratingCount'),
      );

  static SlowMover slowMover(Json json) => SlowMover(
        productId: json.intOrNull('productId'),
        productVariantId: json.integer('productVariantId'),
        productName: json.str('productName', 'Sản phẩm'),
        color: json.strOrNull('color'),
        size: json.strOrNull('size'),
        sku: json.strOrNull('sku'),
        quantity: json.integer('quantity'),
        stockValue: json.decimal('stockValue'),
        lastSoldAt: json.dateTime('lastSoldAt'),
        daysSinceLastSale: json.intOrNull('daysSinceLastSale'),
        hidden: json.flag('hidden'),
      );

  static CustomerMix customerMix(Json json) => CustomerMix(
        newCustomers: json.integer('newCustomers'),
        returningCustomers: json.integer('returningCustomers'),
        newRevenue: json.decimal('newRevenue'),
        returningRevenue: json.decimal('returningRevenue'),
        newShare: json.doubleOrNull('newShare'),
        guestOrders: json.integer('guestOrders'),
      );

  static RestockSuggestion restock(Json json) => RestockSuggestion(
        productId: json.intOrNull('productId'),
        productVariantId: json.integer('productVariantId'),
        productName: json.str('productName', 'Sản phẩm'),
        color: json.strOrNull('color'),
        size: json.strOrNull('size'),
        quantity: json.integer('quantity'),
        soldInWindow: json.integer('soldInWindow'),
        perDay: json.decimal('perDay'),
        daysLeft: json.integer('daysLeft'),
        suggestedQuantity: json.integer('suggestedQuantity'),
        estimatedCost: json.doubleOrNull('estimatedCost'),
      );

  static LowStockItem lowStock(Json json) => LowStockItem(
        productVariantId: json.integer('productVariantId'),
        productName: json.str('productName'),
        color: json.strOrNull('color'),
        size: json.strOrNull('size'),
        sku: json.strOrNull('sku'),
        quantity: json.integer('quantity'),
        minQuantity: json.integer('minQuantity'),
      );
}
