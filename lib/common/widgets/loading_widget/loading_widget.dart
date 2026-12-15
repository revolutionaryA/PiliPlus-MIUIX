import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:material_ui/material_ui.dart';

const Widget m3eLoading = Center(
  child: SizedBox.square(
    dimension: 26,
    child: CircularProgressIndicator(strokeWidth: 2.5),
  ),
);

const Widget linearLoading = SliverToBoxAdapter(
  child: LinearProgressIndicator(minHeight: 2),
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
