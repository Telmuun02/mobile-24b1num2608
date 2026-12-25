import 'package:flutter/material.dart';

import '../core/catalog_utils.dart';

class ProductGridSkeleton extends StatefulWidget {
  const ProductGridSkeleton({super.key});

  @override
  State<ProductGridSkeleton> createState() => _ProductGridSkeletonState();
}

class _ProductGridSkeletonState extends State<ProductGridSkeleton> {
  bool _dimmed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _toggle());
  }

  void _toggle() {
    if (mounted) setState(() => _dimmed = !_dimmed);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _dimmed ? 0.4 : 1,
      duration: const Duration(milliseconds: 700),
      onEnd: _toggle,
      child: LayoutBuilder(
        builder: (context, constraints) => GridView.builder(
          padding: const EdgeInsets.all(16),
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: gridColumnCount(constraints.maxWidth),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.62,
          ),
          itemCount: 6,
          itemBuilder: (context, i) => const _SkeletonCard(),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    final gray = Theme.of(context).colorScheme.surfaceContainerHighest;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Container(color: gray)),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Container(height: 14, width: 120, color: gray),
                Container(height: 14, width: 80, color: gray),
                Container(height: 14, width: 60, color: gray),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
