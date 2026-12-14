import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

const Widget m3eLoading = Center(
  child: MiuixInfiniteProgressIndicator(
    size: 28,
    strokeWidth: 2.5,
    orbitingDotSize: 3,
  ),
);

const Widget linearLoading = SliverToBoxAdapter(
  child: MiuixLinearProgressIndicator(height: 3.5),
);

const Widget scrollableError = CustomScrollView(slivers: [HttpError()]);

Widget scrollErrorWidget({
  String? errMsg,
  VoidCallback? onReload,
  ScrollController? controller,
}) => CustomScrollView(
  controller: controller,
  slivers: [
    HttpError(
      errMsg: errMsg,
      onReload: onReload,
    ),
  ],
);
