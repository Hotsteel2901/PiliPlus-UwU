import 'package:PiliPlus/common/prism/accessories.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

const Widget m3eLoading = Center(child: prism.ActivityIndicator.page());

const Widget linearLoading = SliverToBoxAdapter(
  child: PiliLinearProgress(),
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
