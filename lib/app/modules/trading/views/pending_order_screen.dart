import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pagepilot/pagepilot.dart';
import 'package:skeletons/skeletons.dart';
import 'package:thefatmoney/app/theme/app_colors.dart';

import '../../../../di/di.dart';
import '../../../../main.dart';
import '../../../routes/app_pages.dart';
import '../../../utils/amount_util.dart';
import '../../../utils/common_widgets.dart';
import '../../../utils/tracing/user_tracing.dart';
import '../../../utils/tracing/user_tracing_screens_name.dart';
import '../controllers/trading_controller.dart';

class PendingOrderScreen extends StatefulWidget {
  const PendingOrderScreen({super.key});

  @override
  State<PendingOrderScreen> createState() => _PendingOrderScreenState();
}

class _PendingOrderScreenState extends State<PendingOrderScreen> {
  final TradingController tradingController = Get.find<TradingController>();
  ValueNotifier<int> selectedIndex = ValueNotifier<int>(0);
  final Map<String, bool> _loadedBrokers = {};

  final Pagepilot _pagepilotPlugin = Pagepilot();

  @override
  void initState() {
    super.initState();
    _pagepilotPlugin.show(
      keys: {"#addOrdersKey": addOrdersKey},
      context: context,
      screen: Routes.PLACE_ORDER_SCREEN,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializeData());
  }

  Future<void> _initializeData() async {
    try {
      final hasData = tradingController.userBrokers.isNotEmpty &&
          tradingController.availableBroker.isNotEmpty;

      if (!hasData) {
        tradingController.isOverallLoading.value = true;
        await Future.wait([
          tradingController.fetchAvailableBroker(),
          tradingController.fetchUserBrokerAccount(true, true),
        ]);
        tradingController.isOverallLoading.value = false;
      }

      _setSelectedBrokerIndex();

      if (tradingController.userBrokers.isNotEmpty) {
        final selectedBroker = _getSelectedBroker();
        if (selectedBroker != null) {
          if (!hasData) tradingController.isOrdersLoading.value = true;
          await tradingController.getOrders(broker: selectedBroker);
          tradingController.isOrdersLoading.value = false;
        }
      }
    } catch (e, stackTrace) {
      debugPrint('Error initializing pending orders: $e\n$stackTrace');
      tradingController.isOverallLoading.value = false;
      tradingController.isOrdersLoading.value = false;
    }
  }

  void _setSelectedBrokerIndex() {
    final paramBroker = Get.parameters['broker'] ?? "";
    if (paramBroker.isNotEmpty) {
      final index = tradingController.userBrokers
          .indexWhere((broker) => broker.broker == paramBroker);
      selectedIndex.value = index != -1 ? index : 0;
    } else {
      selectedIndex.value = 0;
    }
  }

  dynamic _getSelectedBroker() {
    final paramBroker = Get.parameters['broker'] ?? "";

    final userBroker = tradingController.userBrokers
        .firstWhereOrNull((b) => b.broker == paramBroker);

    final matchedBroker = tradingController.availableBroker
        .firstWhereOrNull((b) => b.broker == userBroker?.broker);

    final defaultBroker = tradingController.availableBroker.firstWhereOrNull(
        (ab) =>
            tradingController.userBrokers.any((ub) => ub.broker == ab.broker));

    return matchedBroker ?? defaultBroker;
  }

  /// Skeleton for connect broker card
  Widget buildConnectBrokerCardSkeleton() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2C4190), Color(0xFF0A174E)],
        ),
        borderRadius: const BorderRadius.all(Radius.circular(20)),
      ),
    );
  }

  /// Skeleton for broker list
  Widget buildBrokerListSkeleton(int count) {
    return SizedBox(
      height: 100.h,
      child: ListView.builder(
        itemCount: count,
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          return Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            margin: EdgeInsets.symmetric(vertical: 8.h),
            child: Column(
              children: [
                SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                    shape: BoxShape.rectangle,
                    width: 30.w,
                    height: 30.h,
                  ),
                ),
                SizedBox(height: 8.h),
                SkeletonLine(
                  style: SkeletonLineStyle(
                    height: 14.h,
                    width: 60.w,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 4.h),
                SkeletonLine(
                  style: SkeletonLineStyle(
                    height: 2.h,
                    width: 60.w,
                    borderRadius: BorderRadius.circular(1.r),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final noBroker = tradingController.userBrokers.isEmpty;

      if (tradingController.isOverallLoading.value && !noBroker) {
        final skeletonCount = tradingController.userBrokers.length.clamp(3, 10);

        return Column(
          children: [
            buildBrokerListSkeleton(skeletonCount),
            SizedBox(height: 20.h),
            Expanded(
              child: SkeletonTheme(
                themeMode: ThemeMode.dark,
                shimmerGradient: LinearGradient(
                  colors: [
                    colors.linearGradient1,
                    colors.linearGradient2,
                    colors.linearGradient1
                  ],
                  stops: [0.1, 0.3, 0.4],
                  begin: Alignment(-1.0, -0.3),
                  end: Alignment(1.0, 0.3),
                  tileMode: TileMode.clamp,
                ),
                child: buildConnectBrokerCardSkeleton(),
              ),
            ),
          ],
        );
      }

      // Normal UI
      return Column(
        children: [
          if (noBroker)
            buildConnectBrokerCard(noBroker: true)
          else ...[
            SizedBox(
              height: 90.h,
              child: ListView.builder(
                itemCount: tradingController.userBrokers.length,
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  final brokerName =
                      tradingController.userBrokers[index].broker;
                  final broker = tradingController.availableBroker
                      .firstWhereOrNull((b) => b.broker == brokerName);

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () async {
                      tradingController.isOrdersLoading.value = true;
                      await tradingController.getOrders(broker: broker);
                      selectedIndex.value = index;
                      tradingController.isOrdersLoading.value = false;
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      margin: EdgeInsets.symmetric(vertical: 8.h),
                      child: Column(
                        children: [
                          CachedNetworkImage(
                            imageUrl: broker?.icon ?? "",
                            height: 30.h,
                            width: 30.w,
                            placeholder: (context, url) => SkeletonAvatar(
                              style: SkeletonAvatarStyle(
                                shape: BoxShape.circle,
                                width: 30.w,
                                height: 30.h,
                              ),
                            ),
                            errorWidget: (context, url, error) => Icon(
                              Icons.error,
                              size: 30.h,
                              color: Colors.grey,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            broker?.displayName ?? "",
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          ValueListenableBuilder(
                            valueListenable: selectedIndex,
                            builder: (context, int selectedIndexValue, child) =>
                                Container(
                              height: 2.h,
                              width: 60.w,
                              color: selectedIndexValue == index
                                  ? Color(0xFF2885FF)
                                  : Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            tradingController.isOrdersLoading.value
                ? Expanded(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: 5,
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      separatorBuilder: (context, index) => SizedBox(
                        height: 10.h,
                      ),
                      itemBuilder: (context, index) => SkeletonAvatar(
                        style: SkeletonAvatarStyle(
                            shape: BoxShape.rectangle,
                            width: 30.w,
                            height: 100.h,
                            borderRadius: BorderRadius.circular(10.r)),
                      ),
                    ),
                  )
                : tradingController.pendingOrders.isEmpty
                    ? Padding(
                        padding: EdgeInsets.only(top: 2.h),
                        child: buildConnectBrokerCard(),
                      )
                    : Expanded(
                        child: ValueListenableBuilder(
                            valueListenable: selectedIndex,
                            builder: (context, int selectedIndexValue, child) {
                              final brokerName = tradingController
                                  .userBrokers[selectedIndexValue].broker;
                              final broker = tradingController.availableBroker
                                  .firstWhereOrNull(
                                      (b) => b.broker == brokerName);
                              return RefreshIndicator(
                                onRefresh: () async {
                                  final brokerName = tradingController
                                      .userBrokers[selectedIndexValue].broker;
                                  final broker = tradingController
                                      .availableBroker
                                      .firstWhereOrNull(
                                          (b) => b.broker == brokerName);
                                  tradingController.isOrdersLoading.value =
                                      true;
                                  await tradingController.getOrders(
                                      broker: broker);
                                  tradingController.isOrdersLoading.value =
                                      false;
                                },
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  itemCount:
                                      tradingController.pendingOrders.length,
                                  itemBuilder: (context, index) {
                                    final order =
                                        tradingController.pendingOrders[index];

                                    return Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 10.w, vertical: 10.h),
                                      margin: EdgeInsets.symmetric(
                                          horizontal: 12.w, vertical: 5.h),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0xFF15265C),
                                            Color(0xFF1E3683),
                                            Color(0xFF15265C),
                                          ],
                                          stops: [0.0, 0.536, 1.0],
                                        ),
                                        border: Border.all(
                                            color: Color(0xFFECF5FF)
                                                .withOpacity(0.15)),
                                        borderRadius:
                                            BorderRadius.circular(10.r),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                order.direction ?? "",
                                                style: TextStyle(
                                                  fontSize: 14.sp,
                                                  color: (order.direction
                                                              ?.toUpperCase() ==
                                                          "BUY")
                                                      ? Colors.green
                                                      : Colors.red,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              SizedBox(
                                                height: 30.h,
                                                width: 30.w,
                                                child: Image.network(
                                                  broker?.icon ?? '',
                                                  loadingBuilder: (context,
                                                      child, loadingProgress) {
                                                    if (loadingProgress ==
                                                        null) {
                                                      return child;
                                                    }
                                                    return SkeletonAvatar(
                                                      style:
                                                          SkeletonAvatarStyle(
                                                        shape: BoxShape.circle,
                                                        width: 30.w,
                                                        height: 30.h,
                                                      ),
                                                    );
                                                  },
                                                  errorBuilder: (context, error,
                                                          stackTrace) =>
                                                      Icon(
                                                    Icons.error,
                                                    size: 30.h,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10.h),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Row(
                                                  children: [
                                                    Text(
                                                      broker?.broker ?? "",
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: Colors.white,
                                                          fontSize: 14.sp),
                                                    ),
                                                    SizedBox(width: 5.w),
                                                    Text(
                                                      formatAmount(
                                                          order.price ?? 0),
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: Colors.white,
                                                          fontSize: 14.sp),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text(
                                                "${order.quantity} Qty",
                                                style: TextStyle(
                                                    fontWeight: FontWeight.w500,
                                                    color: Colors.white,
                                                    fontSize: 14.sp),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 5.h),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                order.symbol ?? "",
                                                style: TextStyle(
                                                    fontWeight: FontWeight.w400,
                                                    color: Colors.white,
                                                    fontSize: 16.sp),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              );
                            }),
                      ),
          ],
        ],
      );
    });
  }

  Widget buildConnectBrokerCard({bool noBroker = false}) {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 15.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 30.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.tradingPortfolioCard, colors.tradingPortfolioCard2],
          ),
          border: Border.all(color: colors.white.withOpacity(0.15)),
          borderRadius: const BorderRadius.all(Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              'assets/icons/no_order.png',
              height: 49.h,
              width: 49.w,
            ),
            SizedBox(height: 12.h),
            Text(
              "noOrders".tr,
              style: TextStyle(
                color: colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 6.h),
            Text(
              noBroker
                  ? "linkBroker".tr
                  : "There are no orders for this broker.",
              style: TextStyle(
                color: colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 23.h),
            noBroker
                ? commonWidgets.primaryButton(
                    true,
                    eventName: "selectBroker".tr,
                    icon: Icon(Icons.add, size: 20.h, color: Colors.white),
                    onTap: () {
                      locator<UserTracing>().trace(
                          "",
                          ScreensTracing.addBrokerScreen.name,
                          ScreensTracing.addBrokerScreen.action
                              .connectBrokerScreenButton);
                      Get.toNamed(Routes.CONNECT_BROKER);
                    },
                    width: 295.w,
                    height: 50.h,
                    fontSize: 16.sp,
                  )
                : ValueListenableBuilder(
                    valueListenable: selectedIndex,
                    builder: (context, value, child) =>
                        commonWidgets.primaryButton(
                      true,
                      eventName: "Refresh Orders",
                      onTap: () async {
                        tradingController.isOrdersLoading.value = true;
                        await tradingController.getOrders(
                          broker: tradingController.availableBroker
                              .firstWhereOrNull(
                            (broker) =>
                                broker.broker ==
                                tradingController.userBrokers[value].broker,
                          ),
                          force: true,
                        );
                        tradingController.isOrdersLoading.value = false;
                      },
                      width: 295.w,
                      height: 50.h,
                      fontSize: 16.sp,
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
