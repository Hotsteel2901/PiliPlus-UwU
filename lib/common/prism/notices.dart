import 'package:PiliPlus/common/prism/surfaces.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const _asset = 'third_party/prism_ui/NOTICE.pili';

void registerPrismNotices() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      const ['prism_ui', 'PiliPlus-UwU · Prism UI integration'],
      await rootBundle.loadString(_asset),
    );
  });
}

/// Accessible offline even if a build tool strips nested package notices.
class PrismNoticesPage extends StatefulWidget {
  const PrismNoticesPage({super.key});

  @override
  State<PrismNoticesPage> createState() => _NoticesState();
}

class _NoticesState extends State<PrismNoticesPage> {
  late final _document = rootBundle.loadString(_asset);

  @override
  Widget build(BuildContext context) => SimpleScaffold(
    appBar: const PiliAppBar(title: Text('Prism UI · 开源许可')),
    body: SafeArea(
      top: false,
      child: FutureBuilder<String>(
        future: _document,
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('读取许可文件失败'));
          if (!snapshot.hasData) return const SizedBox.expand();
          final paragraphs = snapshot.requireData.split('\n\n');
          return SelectionArea(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
              itemCount: paragraphs.length,
              itemBuilder: (_, index) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(paragraphs[index]),
              ),
            ),
          );
        },
      ),
    ),
  );
}
