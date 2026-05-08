// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'IPOT — 桌台点餐';

  @override
  String get scanTableQr => '扫描桌台二维码';

  @override
  String get toggleFlashlight => '切换手电筒';

  @override
  String get enterTableIdManually => '手动输入桌台编号';

  @override
  String get enterTableId => '输入桌台编号';

  @override
  String get tableIdHint => '例如：T001';

  @override
  String get cancel => '取消';

  @override
  String get go => '确认';

  @override
  String get invalidQrCode => '无效的二维码，请扫描有效的桌台二维码。';

  @override
  String table(String tableId) {
    return '$tableId 号桌';
  }

  @override
  String get viewCart => '查看购物车';

  @override
  String get retry => '重试';

  @override
  String get noItemsFound => '未找到相关菜品。';

  @override
  String get searchMenu => '搜索菜单…';

  @override
  String addItem(String itemName) {
    return '添加 $itemName';
  }

  @override
  String addedToCart(String itemName) {
    return '$itemName 已加入购物车';
  }

  @override
  String get required => '必选';

  @override
  String pickUpTo(int count) {
    return '最多选 $count 项';
  }

  @override
  String addToCart(String price) {
    return '加入购物车 • $price';
  }

  @override
  String get yourCart => '我的购物车';

  @override
  String get cartEmpty => '购物车为空';

  @override
  String get browseMenu => '浏览菜单';

  @override
  String get specialRequests => '特殊要求（可选）';

  @override
  String get specialRequestsHint => '例如：不要味精，多拿纸巾…';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件商品',
    );
    return '$_temp0';
  }

  @override
  String get total => '合计';

  @override
  String get placeOrder => '提交订单';

  @override
  String get orderStatus => '订单状态';

  @override
  String get backToHome => '返回首页';

  @override
  String get orderPlaced => '下单成功！';

  @override
  String orderNumber(String orderId) {
    return '订单号 #$orderId';
  }

  @override
  String estimatedTime(int minutes) {
    return '预计等待：约 $minutes 分钟';
  }

  @override
  String get orderProgress => '订单进度';

  @override
  String get currentStatus => '当前状态';

  @override
  String get autoRefreshing => '自动刷新中…';

  @override
  String get orderAgain => '再次点餐';

  @override
  String get statusPending => '待确认';

  @override
  String get statusConfirmed => '已确认';

  @override
  String get statusPreparing => '准备中';

  @override
  String get statusReady => '已出餐';

  @override
  String get statusServed => '已上桌';

  @override
  String get statusUnknown => '未知';

  @override
  String pageNotFound(String path) {
    return '页面未找到：$path';
  }
}
