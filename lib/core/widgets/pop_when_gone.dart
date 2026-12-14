import 'package:flutter/widgets.dart';

/// Leaves the current page once shown, used when the displayed entity no
/// longer exists.
class PopWhenGone extends StatefulWidget {
  final Widget child;

  const PopWhenGone({super.key, required this.child});

  @override
  State<PopWhenGone> createState() => _PopWhenGoneState();
}

class _PopWhenGoneState extends State<PopWhenGone> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
