import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:max_arch/core/utils/extensions.dart';

class CommonLoader extends StatefulWidget {
  const CommonLoader({
    super.key,
    this.size = 30,
    this.visible = true,
    this.onBuild,
    this.progress,
  });

  final double size;
  final bool visible;
  final void Function()? onBuild;
  final int? progress;

  @override
  State<CommonLoader> createState() => _CommonLoaderState();
}

class _CommonLoaderState extends State<CommonLoader> {
  @override
  void initState() {
    widget.onBuild?.call();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) return const SizedBox();
    return Center(
      child: Container(
        height: widget.size,
        width: widget.size,
        margin: const EdgeInsets.all(10),
        child: Platform.isIOS && widget.progress == null
            ? const FittedBox(child: CupertinoActivityIndicator())
            : CircularProgressIndicator(
                color: context.theme.primaryColor,
                strokeWidth: widget.size * 0.1,
                strokeCap: StrokeCap.round,
                value: widget.progress != null ? widget.progress! / 100 : null,
              ),
      ),
    );
  }
}
