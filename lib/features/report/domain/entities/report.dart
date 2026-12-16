import '../../../../core/enums/app_enums.dart';

/// Mốc gộp của biểu đồ doanh thu — khớp `constant/RevenueGroupBy` của BE.
enum ReportGroupBy {
  day('DAY', 'Ngày'),
  week('WEEK', 'Tuần'),
  month('MONTH', 'Tháng'),
  year('YEAR', 'Năm');

  const ReportGroupBy(this.value, this.label);

  final String value;
  final String label;
}

/// Phần trăm thay đổi của [current] so với [previous]; `null` khi kỳ trước bằng 0 (không so được).
double? percentChange(double current, double previous) {
  if (previous == 0) return null;
  return (current - previous) / previous.abs() * 100;
}

/// Số liệu nhanh trên trang tổng quan. Doanh thu chỉ tính đơn hoàn thành, ghi nhận vào ngày hoàn thành.
class DashboardStats {
  const DashboardStats({
    required this.todayRevenue,
    required this.monthRevenue,
    required this.processingOrders,
    required this.completedOrders,
    this.yesterdayRevenue = 0,
    this.lastMonthSamePeriodRevenue = 0,
    this.monthGrossProfit,
    this.monthUncostedQuantity = 0,
    this.confirmedOrders = 0,
    this.shippingOrders = 0,
    this.pendingReturns,
    this.unrepliedReviews,
    this.unansweredQuestions,
    this.suspendReason,
    this.pendingViolations,
    this.todayOrders = 0,
    this.lowStockVariants,
    this.outOfStockVariants,
    this.last7Days = const [],
    this.monthTarget,
    this.overdueOrders,
    this.overdueHours,
    this.monthForecast,
    this.daysLeftInMonth,
    this.neededPerDay,
  });

  final double todayRevenue;
  final double yesterdayRevenue;
  final double monthRevenue;

  /// Tháng trước tính cùng số ngày đầu tháng như tháng này.
  final double lastMonthSamePeriodRevenue;

  /// Lợi nhuận gộp tháng này; `null` khi BE cũ chưa có.
  final double? monthGrossProfit;

  /// Số lượng bán trong tháng chưa có giá vốn (lợi nhuận đang cao hơn thực tế).
  final int monthUncostedQuantity;

  /// Đơn chờ xác nhận.
  final int processingOrders;

  /// Đơn đã xác nhận, cửa hàng đang chuẩn bị (chưa giao cho đơn vị vận chuyển).
  final int confirmedOrders;

  /// Đơn đang giao, chờ khách nhận.
  final int shippingOrders;

  /// Yêu cầu trả hàng chờ duyệt (khi xem một cửa hàng).
  final int? pendingReturns;

  /// Đánh giá của khách chưa trả lời (khi xem một cửa hàng).
  final int? unrepliedReviews;

  /// Câu hỏi của khách chưa trả lời (khi xem một cửa hàng).
  final int? unansweredQuestions;

  /// Cửa hàng đang xem bị ADMIN đình chỉ: lý do (null = đang hoạt động).
  final String? suspendReason;

  /// ADMIN xem toàn sàn: báo cáo vi phạm chờ xử lý.
  final int? pendingViolations;
  final int completedOrders;
  final int todayOrders;

  /// Chỉ có khi xem một cửa hàng (ADMIN xem toàn hệ thống thì `null`).
  final int? lowStockVariants;
  final int? outOfStockVariants;

  /// Doanh thu 7 ngày gần nhất, cũ trước.
  final List<RevenuePoint> last7Days;

  /// Đơn chờ xác nhận quá [overdueHours] giờ (null khi BE tắt nhắc).
  final int? overdueOrders;
  final int? overdueHours;

  /// Mục tiêu doanh thu tháng (null = chưa đặt / đang xem toàn sàn).
  final double? monthTarget;

  /// Dự báo cả tháng theo tốc độ từ đầu tháng tới nay.
  final double? monthForecast;

  /// Số ngày còn lại của tháng, tính cả hôm nay.
  final int? daysLeftInMonth;

  /// Mỗi ngày còn lại cần bán bao nhiêu để đạt mục tiêu (0 = đã đạt).
  final double? neededPerDay;

  /// Tiến độ mục tiêu 0–1 (có thể vượt 1); null khi chưa đặt.
  double? get targetProgress =>
      monthTarget == null || monthTarget! <= 0 ? null : monthRevenue / monthTarget!;

  double? get todayGrowth => percentChange(todayRevenue, yesterdayRevenue);

  double? get monthGrowth => percentChange(monthRevenue, lastMonthSamePeriodRevenue);

  /// Số việc cửa hàng cần theo dõi: đơn chờ xác nhận, cần giao, đang giao, trả hàng, đánh giá / câu hỏi chưa trả lời,
  /// hàng hết / sắp hết.
  int get pendingWork =>
      processingOrders +
      confirmedOrders +
      shippingOrders +
      (pendingReturns ?? 0) +
      (unrepliedReviews ?? 0) +
      (unansweredQuestions ?? 0) +
      (lowStockVariants ?? 0) +
      (outOfStockVariants ?? 0);
}

class RevenueSummary {
  const RevenueSummary({
    required this.ordersCount,
    required this.grossRevenue,
    required this.discountTotal,
    required this.netRevenue,
    this.shippingTotal = 0,
    this.coinsTotal = 0,
    this.refundTotal = 0,
    this.refundCount = 0,
    required this.averageOrderValue,
    this.from,
    this.to,
    this.costOfGoods = 0,
    this.grossProfit,
    this.profitMargin,
    this.uncostedQuantity = 0,
    this.previous,
    this.revenueGrowth,
    this.ordersGrowth,
    this.profitGrowth,
  });

  final DateTime? from;
  final DateTime? to;
  final int ordersCount;

  /// Tổng tiền hàng trước giảm giá.
  final double grossRevenue;
  final double discountTotal;

  /// Doanh thu thực thu: tiền hàng − giảm giá + phí giao.
  final double netRevenue;

  /// Phí giao hàng khách đã trả (nằm trong doanh thu thực thu).
  final double shippingTotal;

  /// Phần giảm do khách dùng xu thưởng (đã nằm trong [discountTotal]).
  final double coinsTotal;

  /// Tiền hoàn cho khách trả hàng trong kỳ (theo ngày hoàn) và số yêu cầu đã hoàn.
  final double refundTotal;
  final int refundCount;

  double get netAfterRefunds => netRevenue - refundTotal;
  final double averageOrderValue;

  /// Giá vốn hàng đã bán (chỉ các món đã có giá vốn).
  final double costOfGoods;

  /// Doanh thu thực thu − giá vốn; `null` khi BE cũ chưa tính.
  final double? grossProfit;

  /// Biên lợi nhuận gộp, phần trăm.
  final double? profitMargin;

  /// Số lượng bán chưa có giá vốn — lợi nhuận đang cao hơn thực tế khi khác 0.
  final int uncostedQuantity;

  /// Kỳ liền trước cùng độ dài.
  final RevenueSummary? previous;

  /// Tăng trưởng so với kỳ trước, phần trăm; `null` khi kỳ trước bằng 0.
  final double? revenueGrowth;
  final double? ordersGrowth;
  final double? profitGrowth;

  bool get hasUncostedSales => uncostedQuantity > 0;
}

class RevenuePoint {
  const RevenuePoint({
    required this.period,
    required this.ordersCount,
    required this.netRevenue,
  });

  /// "2026-09-19", "2026-09", "2026" hoặc "2026-W38" tuỳ mốc gộp.
  final String period;
  final int ordersCount;
  final double netRevenue;
}

class ProductRevenue {
  const ProductRevenue({
    required this.productVariantId,
    required this.productName,
    required this.quantitySold,
    required this.revenue,
    this.imageUrl,
    this.profit,
  });

  final int productVariantId;
  final String productName;
  final String? imageUrl;
  final int quantitySold;
  final double revenue;

  /// Lợi nhuận gộp; `null` khi còn đơn vị bán ra chưa có giá vốn.
  final double? profit;
}

/// Một phần doanh thu theo cách trả tiền (COD / VNPAY / OTHER) hoặc kênh bán (ONLINE / COUNTER).
class RevenueSlice {
  const RevenueSlice({required this.key, required this.ordersCount, required this.revenue, required this.share});

  final String key;
  final int ordersCount;
  final double revenue;

  /// Tỷ trọng doanh thu, phần trăm.
  final double share;

  String get label => switch (key) {
        'COD' => 'Tiền mặt / COD',
        'VNPAY' => 'VNPay',
        'MOCK' => 'Thẻ giả lập',
        'ONLINE' => 'Khách đặt online',
        'COUNTER' => 'Bán tại quầy',
        _ => 'Khác',
      };
}

class RevenueBreakdown {
  const RevenueBreakdown({this.byPaymentMethod = const [], this.byChannel = const []});

  final List<RevenueSlice> byPaymentMethod;
  final List<RevenueSlice> byChannel;

  bool get isEmpty => byPaymentMethod.isEmpty && byChannel.isEmpty;
}

class CategoryRevenue {
  const CategoryRevenue({
    required this.categoryId,
    required this.categoryName,
    required this.quantitySold,
    required this.revenue,
  });

  final int categoryId;
  final String categoryName;
  final int quantitySold;
  final double revenue;
}

class TopCustomer {
  const TopCustomer({
    required this.customerId,
    required this.name,
    required this.ordersCount,
    required this.totalSpent,
    this.phone,
  });

  final int customerId;
  final String name;
  final String? phone;
  final int ordersCount;
  final double totalSpent;
}

class StaffPerformance {
  const StaffPerformance({
    required this.userId,
    required this.name,
    required this.role,
    required this.ordersCount,
    required this.revenue,
  });

  final int userId;
  final String name;
  final Role role;
  final int ordersCount;
  final double revenue;
}

class CancellationRate {
  const CancellationRate({
    required this.totalOrders,
    required this.cancelledOrders,
    required this.rate,
  });

  final int totalOrders;
  final int cancelledOrders;

  /// Phần trăm (0–100).
  final double rate;
}

/// Lượt xem và chuyển đổi của một sản phẩm trong kỳ; [conversionRate] là phần trăm (0–100).
class ProductViewStat {
  const ProductViewStat({
    required this.productId,
    required this.productName,
    this.imageUrl,
    this.views = 0,
    this.orders = 0,
    this.unitsSold = 0,
    this.conversionRate = 0,
  });

  final int productId;
  final String productName;
  final String? imageUrl;
  final int views;
  final int orders;
  final int unitsSold;
  final double conversionRate;
}

/// Một dòng bảng xếp hạng cửa hàng của ADMIN; tỉ lệ ở dạng phần trăm (0–100).
class StoreRanking {
  const StoreRanking({
    required this.rank,
    required this.storeId,
    required this.name,
    this.imageUrl,
    this.paused = false,
    this.suspended = false,
    this.revenue = 0,
    this.revenueShare = 0,
    this.completedOrders = 0,
    this.placedOrders = 0,
    this.cancelledOrders = 0,
    this.cancelRate = 0,
    this.ratingAverage,
    this.ratingCount = 0,
  });

  final int rank;
  final int storeId;
  final String name;
  final String? imageUrl;
  final bool paused;
  final bool suspended;
  final double revenue;

  /// Phần trăm doanh thu toàn sàn trong kỳ.
  final double revenueShare;
  final int completedOrders;
  final int placedOrders;
  final int cancelledOrders;

  /// Phần trăm đơn đặt trong kỳ bị huỷ.
  final double cancelRate;
  final double? ratingAverage;
  final int ratingCount;
}

class LowStockItem {
  const LowStockItem({
    required this.productVariantId,
    required this.productName,
    required this.quantity,
    required this.minQuantity,
    this.color,
    this.size,
    this.sku,
  });

  final int productVariantId;
  final String productName;
  final String? color;
  final String? size;
  final String? sku;
  final int quantity;
  final int minQuantity;

  String get variantLabel =>
      [if ((color ?? '').isNotEmpty) color!, if ((size ?? '').isNotEmpty) size!].join(' · ');
}

/// Phân loại còn tồn kho mà lâu không bán được (BE `SlowMoverResponse`).
class SlowMover {
  const SlowMover({
    required this.productVariantId,
    required this.productName,
    required this.quantity,
    required this.stockValue,
    this.productId,
    this.color,
    this.size,
    this.sku,
    this.lastSoldAt,
    this.daysSinceLastSale,
    this.hidden = false,
  });

  final int? productId;
  final int productVariantId;
  final String productName;
  final String? color;
  final String? size;
  final String? sku;
  final int quantity;

  /// Vốn đang nằm trong kho = tồn × giá vốn (0 khi chưa có giá vốn).
  final double stockValue;

  /// `null` = chưa bán lần nào.
  final DateTime? lastSoldAt;
  final int? daysSinceLastSale;

  /// Cửa hàng đang ẩn sản phẩm này với khách.
  final bool hidden;

  String get variantLabel =>
      [if ((color ?? '').isNotEmpty) color!, if ((size ?? '').isNotEmpty) size!].join(' · ');

  String get lastSaleText => daysSinceLastSale == null ? 'Chưa bán lần nào' : 'Bán lần cuối $daysSinceLastSale ngày trước';
}

/// Khách mới / khách quay lại trong kỳ (BE `CustomerMixResponse`).
class CustomerMix {
  const CustomerMix({
    this.newCustomers = 0,
    this.returningCustomers = 0,
    this.newRevenue = 0,
    this.returningRevenue = 0,
    this.newShare,
    this.guestOrders = 0,
  });

  final int newCustomers;
  final int returningCustomers;
  final double newRevenue;
  final double returningRevenue;

  /// % doanh thu từ khách mới; null khi kỳ không có doanh thu.
  final double? newShare;

  /// Đơn tại quầy không gắn khách (không tính vào hai nhóm).
  final int guestOrders;

  int get customers => newCustomers + returningCustomers;

  /// % khách quay lại trên tổng số khách có đơn trong kỳ.
  double? get returningRate => customers == 0 ? null : returningCustomers / customers * 100;
}

/// Gợi ý nhập hàng: phân loại sắp hết theo tốc độ bán (BE `RestockSuggestionResponse`).
class RestockSuggestion {
  const RestockSuggestion({
    required this.productVariantId,
    required this.productName,
    required this.quantity,
    required this.soldInWindow,
    required this.perDay,
    required this.daysLeft,
    required this.suggestedQuantity,
    this.productId,
    this.color,
    this.size,
    this.estimatedCost,
  });

  final int? productId;
  final int productVariantId;
  final String productName;
  final String? color;
  final String? size;
  final int quantity;
  final int soldInWindow;

  /// Bán trung bình mỗi ngày.
  final double perDay;

  /// Ước tính còn bao nhiêu ngày thì hết (0 = đã hết).
  final int daysLeft;

  /// Nên nhập thêm để đủ bán [ReportBundle.restockCoverDays] ngày.
  final int suggestedQuantity;

  /// Tiền nhập ước tính theo giá vốn; null khi chưa có giá vốn.
  final double? estimatedCost;

  String get variantLabel =>
      [if ((color ?? '').isNotEmpty) color!, if ((size ?? '').isNotEmpty) size!].join(' · ');

  /// "1,5", "2" — một chữ số thập phân kiểu Việt Nam.
  String get perDayText {
    final text = perDay.toStringAsFixed(1).replaceAll('.', ',');
    return text.endsWith(',0') ? text.substring(0, text.length - 2) : text;
  }

  String get runOutText => daysLeft <= 0 ? 'Đã hết hàng' : 'Hết sau khoảng $daysLeft ngày';
}

/// Giờ vàng: đơn đặt trong kỳ theo thứ (ISO: 1 = Thứ hai … 7 = Chủ nhật) và giờ (BE `SalesByTimeResponse`).
class SalesByTime {
  const SalesByTime({
    this.cells = const [],
    this.byHour = const [],
    this.byWeekday = const [],
    this.totalOrders = 0,
    this.peak,
    this.peakHour,
    this.peakWeekday,
  });

  final List<SalesTimeCell> cells;

  /// 24 số, giờ 0–23.
  final List<int> byHour;

  /// 7 số, Thứ hai trước.
  final List<int> byWeekday;
  final int totalOrders;
  final SalesTimeCell? peak;
  final int? peakHour;
  final int? peakWeekday;

  bool get isEmpty => totalOrders == 0;

  static const weekdayLabels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
  static const weekdayNames = ['Thứ hai', 'Thứ ba', 'Thứ tư', 'Thứ năm', 'Thứ sáu', 'Thứ bảy', 'Chủ nhật'];

  /// Số đơn ở ô (thứ, giờ); 0 khi không có.
  int ordersAt(int dayOfWeek, int hour) {
    for (final c in cells) {
      if (c.dayOfWeek == dayOfWeek && c.hour == hour) return c.orders;
    }
    return 0;
  }
}

class SalesTimeCell {
  const SalesTimeCell({required this.dayOfWeek, required this.hour, required this.orders, required this.revenue});

  final int dayOfWeek;
  final int hour;
  final int orders;
  final double revenue;
}

/// Toàn bộ số liệu của một kỳ báo cáo.
class ReportBundle {
  const ReportBundle({
    required this.summary,
    required this.series,
    required this.topProducts,
    required this.categories,
    required this.topCustomers,
    required this.staff,
    required this.cancellation,
    required this.lowStock,
    this.breakdown = const RevenueBreakdown(),
    this.stores = const [],
    this.productViews = const [],
    this.slowMovers = const [],
    this.salesByTime = const SalesByTime(),
    this.restock = const [],
    this.customerMix = const CustomerMix(),
  });

  final RevenueSummary summary;
  final List<RevenuePoint> series;
  final List<ProductRevenue> topProducts;
  final List<CategoryRevenue> categories;
  final List<TopCustomer> topCustomers;
  final List<StaffPerformance> staff;
  final CancellationRate cancellation;
  final List<LowStockItem> lowStock;
  final RevenueBreakdown breakdown;

  /// Xếp hạng cửa hàng (chỉ khi ADMIN xem toàn sàn).
  final List<StoreRanking> stores;

  /// Sản phẩm được xem nhiều nhất kèm chuyển đổi.
  final List<ProductViewStat> productViews;

  /// Hàng còn tồn mà [slowMoverDays] ngày không bán được (không theo kỳ đang chọn).
  final List<SlowMover> slowMovers;

  static const slowMoverDays = 30;

  /// Giờ vàng của kỳ.
  final SalesByTime salesByTime;

  /// Gợi ý nhập hàng (theo tốc độ bán [restockDays] ngày qua, không theo kỳ đang chọn).
  final List<RestockSuggestion> restock;
  static const restockDays = 30;
  static const restockCoverDays = 30;

  /// Khách mới / khách quay lại của kỳ.
  final CustomerMix customerMix;
}
