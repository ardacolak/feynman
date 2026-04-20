import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';

class MindMapScreen extends StatefulWidget {
  final LibraryWork note;

  const MindMapScreen({
    super.key,
    required this.note,
  });

  @override
  State<MindMapScreen> createState() => _MindMapScreenState();
}

class _MindMapScreenState extends State<MindMapScreen> {
  late String _selectedBranchId = _preferredMindMapBranch(widget.note);
  final TransformationController _viewportController =
      TransformationController();
  Size? _lastViewportSize;
  Size? _lastCanvasSize;
  String? _lastViewportBranchId;
  _MindMapLayout? _lastLayout;

  @override
  Widget build(BuildContext context) {
    final branches = _mindMapBranches(context, widget.note);
    final selectedBranch = branches.firstWhere(
      (branch) => branch.id == _selectedBranchId,
      orElse: () => branches.first,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF0EEF9),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0xFFEDEBFA),
              Color(0xFFF8F4EC),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _TopCircleButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _TopInfoChip(label: widget.note.source)),
                    const SizedBox(width: 12),
                    const _TopCircleButton(icon: Icons.hub_rounded),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  widget.note.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 30,
                    height: 1.04,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.8,
                    color: Color(0xFF202538),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: branches.map((branch) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _BranchChip(
                          key: Key('mindMapChip_${branch.id}'),
                          branch: branch,
                          selected: branch.id == selectedBranch.id,
                          onTap: () => _selectBranch(branch.id),
                        ),
                      );
                    }).toList(growable: false),
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: Container(
                    key: const Key('mindMapScreen'),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          Color(0xFFF9F8FF),
                          Color(0xFFFFFCF7),
                        ],
                      ),
                      border: Border.all(color: const Color(0xFFE8E2F2)),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 30,
                          offset: Offset(0, 18),
                          spreadRadius: -24,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: Stack(
                        children: <Widget>[
                          const Positioned(
                            left: -70,
                            top: -50,
                            child: _GlowBlob(
                              size: 220,
                              colors: <Color>[
                                Color(0x2C6B8BFF),
                                Color(0x006B8BFF),
                              ],
                            ),
                          ),
                          const Positioned(
                            right: -70,
                            bottom: -40,
                            child: _GlowBlob(
                              size: 220,
                              colors: <Color>[
                                Color(0x278B79FF),
                                Color(0x008B79FF),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                            child: Column(
                              children: <Widget>[
                                Expanded(
                                  child: LayoutBuilder(
                                    builder: (context, constraints) {
                                      final viewportSize = Size(
                                        constraints.maxWidth,
                                        constraints.maxHeight,
                                      );
                                      final baseCanvasSize = Size(
                                        math.max(
                                          viewportSize.width * 1.72,
                                          720,
                                        ),
                                        math.max(
                                          viewportSize.height * 1.48,
                                          920,
                                        ),
                                      );
                                      final layout = _MindMapLayout.build(
                                        baseCanvasSize,
                                        branches,
                                        selectedBranch.id,
                                      );
                                      _lastLayout = layout;
                                      _syncViewport(
                                        layout: layout,
                                        viewportSize: viewportSize,
                                        selectedBranchId: selectedBranch.id,
                                      );
                                      return Stack(
                                        children: <Widget>[
                                          Positioned.fill(
                                            child: ClipRect(
                                              child: InteractiveViewer(
                                                key: const Key(
                                                  'mindMapViewport',
                                                ),
                                                transformationController:
                                                    _viewportController,
                                                panEnabled: true,
                                                scaleEnabled: true,
                                                constrained: false,
                                                minScale: 0.58,
                                                maxScale: 2.4,
                                                boundaryMargin:
                                                    const EdgeInsets.all(160),
                                                child: SizedBox(
                                                  key: const Key(
                                                    'mindMapCanvas',
                                                  ),
                                                  width:
                                                      layout.canvasSize.width,
                                                  height:
                                                      layout.canvasSize.height,
                                                  child: Stack(
                                                    children: <Widget>[
                                                      Positioned.fill(
                                                        child: CustomPaint(
                                                          painter:
                                                              _MindMapPainter(
                                                            layout: layout,
                                                            selectedBranchId:
                                                                selectedBranch
                                                                    .id,
                                                          ),
                                                        ),
                                                      ),
                                                      Positioned.fromRect(
                                                        rect: layout.rootRect,
                                                        child: _RootNode(
                                                          key: const Key(
                                                            'mindMapRootNode',
                                                          ),
                                                          note: widget.note,
                                                        ),
                                                      ),
                                                      for (final branch
                                                          in branches)
                                                        Positioned.fromRect(
                                                          rect: layout
                                                                  .branchRects[
                                                              branch.id]!,
                                                          child: _BranchNode(
                                                            key: Key(
                                                              'mindMapBranch_${branch.id}',
                                                            ),
                                                            branch: branch,
                                                            selected: branch
                                                                    .id ==
                                                                selectedBranch
                                                                    .id,
                                                            onTap: () =>
                                                                _selectBranch(
                                                              branch.id,
                                                            ),
                                                          ),
                                                        ),
                                                      for (int index = 0;
                                                          index <
                                                              layout.leafRects
                                                                  .length;
                                                          index++)
                                                        Positioned.fromRect(
                                                          rect: layout
                                                              .leafRects[index],
                                                          child: _LeafNode(
                                                            key: Key(
                                                              'mindMapLeaf_${selectedBranch.id}_$index',
                                                            ),
                                                            branch:
                                                                selectedBranch,
                                                            leaf: selectedBranch
                                                                .leaves[index],
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 6,
                                            right: 6,
                                            child: _CanvasActionButton(
                                              icon: Icons.center_focus_strong,
                                              onTap: _recenterViewport,
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 16),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  child: _FocusPanel(
                                    key: ValueKey<String>(
                                      selectedBranch.id,
                                    ),
                                    branch: selectedBranch,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _selectBranch(String branchId) {
    if (_selectedBranchId == branchId) return;
    setState(() => _selectedBranchId = branchId);
  }

  void _syncViewport({
    required _MindMapLayout layout,
    required Size viewportSize,
    required String selectedBranchId,
  }) {
    if (_lastViewportBranchId == selectedBranchId &&
        _lastViewportSize == viewportSize &&
        _lastCanvasSize == layout.canvasSize) {
      return;
    }
    _lastViewportBranchId = selectedBranchId;
    _lastViewportSize = viewportSize;
    _lastCanvasSize = layout.canvasSize;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _applyViewport(layout: layout, viewportSize: viewportSize);
    });
  }

  void _recenterViewport() {
    final layout = _lastLayout;
    final viewportSize = _lastViewportSize;
    if (layout == null || viewportSize == null) return;
    _applyViewport(layout: layout, viewportSize: viewportSize);
  }

  void _applyViewport({
    required _MindMapLayout layout,
    required Size viewportSize,
  }) {
    final targetBounds = layout.visibleBounds.inflate(56);
    final fittedScale = math.min(
      viewportSize.width / targetBounds.width,
      viewportSize.height / targetBounds.height,
    );
    final scale = _fit(fittedScale, 0.72, 1.08);
    final dx = ((viewportSize.width - (targetBounds.width * scale)) / 2) -
        (targetBounds.left * scale);
    final dy = ((viewportSize.height - (targetBounds.height * scale)) / 2) -
        (targetBounds.top * scale);
    _viewportController.value = Matrix4.identity()
      ..translate(dx, dy)
      ..scale(scale);
  }

  @override
  void dispose() {
    _viewportController.dispose();
    super.dispose();
  }
}

class _MindMapLayout {
  final Size canvasSize;
  final Rect rootRect;
  final Map<String, Rect> branchRects;
  final List<Rect> leafRects;
  final Rect visibleBounds;

  const _MindMapLayout({
    required this.canvasSize,
    required this.rootRect,
    required this.branchRects,
    required this.leafRects,
    required this.visibleBounds,
  });

  factory _MindMapLayout.build(
    Size size,
    List<_MindMapBranchData> branches,
    String selectedBranchId,
  ) {
    const contentPadding = 56.0;
    final selected = branches.firstWhere(
      (branch) => branch.id == selectedBranchId,
      orElse: () => branches.first,
    );
    final rootSize = Size(
      _fit(size.width * 0.31, 220, 308),
      _fit(size.height * 0.19, 156, 220),
    );
    final branchSize = Size(
      _fit(size.width * 0.24, 168, 214),
      _fit(size.height * 0.12, 104, 126),
    );
    final leafSize = Size(
      _fit(size.width * 0.24, 170, 220),
      _fit(size.height * 0.16, 126, 164),
    );

    final rootCenter = Offset(
      (size.width * 0.5) - (math.cos(selected.angle) * size.width * 0.09),
      (size.height * 0.43) - (math.sin(selected.angle) * size.height * 0.07),
    );
    final rootRect = Rect.fromCenter(
      center: rootCenter,
      width: rootSize.width,
      height: rootSize.height,
    );
    final branchRadiusX = size.width * 0.29;
    final branchRadiusY = size.height * 0.25;
    final branchRects = <String, Rect>{};

    for (final branch in branches) {
      final center = Offset(
        rootCenter.dx + math.cos(branch.angle) * branchRadiusX,
        rootCenter.dy + math.sin(branch.angle) * branchRadiusY,
      );
      branchRects[branch.id] = Rect.fromCenter(
        center: center,
        width: branchSize.width,
        height: branchSize.height,
      );
    }

    final selectedRect = branchRects[selected.id]!;
    final selectedCenter = selectedRect.center;
    final leafRects = <Rect>[];

    final prefersHorizontal =
        math.cos(selected.angle).abs() >= math.sin(selected.angle).abs();
    if (prefersHorizontal) {
      final direction = math.cos(selected.angle).isNegative ? -1.0 : 1.0;
      final baseX = selectedCenter.dx +
          (direction * ((branchSize.width / 2) + (leafSize.width / 2) + 40));
      final totalHeight = (selected.leaves.length * leafSize.height) +
          ((selected.leaves.length - 1) * 18);
      final startY =
          selectedCenter.dy - (totalHeight / 2) + (leafSize.height / 2);

      for (int index = 0; index < selected.leaves.length; index++) {
        final center = Offset(
          baseX + (direction * (index.isOdd ? 14 : 0)),
          startY + (index * (leafSize.height + 18)),
        );
        leafRects.add(
          Rect.fromCenter(
            center: center,
            width: leafSize.width,
            height: leafSize.height,
          ),
        );
      }
    } else {
      final direction = math.sin(selected.angle).isNegative ? -1.0 : 1.0;
      final baseY = selectedCenter.dy +
          (direction * ((branchSize.height / 2) + (leafSize.height / 2) + 36));
      final totalWidth = (selected.leaves.length * leafSize.width) +
          ((selected.leaves.length - 1) * 18);
      final startX =
          selectedCenter.dx - (totalWidth / 2) + (leafSize.width / 2);

      for (int index = 0; index < selected.leaves.length; index++) {
        final center = Offset(
          startX + (index * (leafSize.width + 18)),
          baseY + (direction * (index.isOdd ? 14 : 0)),
        );
        leafRects.add(
          Rect.fromCenter(
            center: center,
            width: leafSize.width,
            height: leafSize.height,
          ),
        );
      }
    }

    var visibleBounds = rootRect;
    for (final rect in branchRects.values) {
      visibleBounds = visibleBounds.expandToInclude(rect);
    }
    for (final rect in leafRects) {
      visibleBounds = visibleBounds.expandToInclude(rect);
    }

    final expandedCanvasSize = Size(
      math.max(size.width, visibleBounds.width + (contentPadding * 2)),
      math.max(size.height, visibleBounds.height + (contentPadding * 2)),
    );
    final centeredOffset = Offset(
      contentPadding -
          visibleBounds.left +
          ((expandedCanvasSize.width -
                      visibleBounds.width -
                      (contentPadding * 2)) /
                  2)
              .clamp(0, double.infinity),
      contentPadding -
          visibleBounds.top +
          ((expandedCanvasSize.height -
                      visibleBounds.height -
                      (contentPadding * 2)) /
                  2)
              .clamp(0, double.infinity),
    );

    final shiftedRootRect = rootRect.shift(centeredOffset);
    final shiftedBranchRects = <String, Rect>{
      for (final entry in branchRects.entries)
        entry.key: entry.value.shift(centeredOffset),
    };
    final shiftedLeafRects = leafRects
        .map((rect) => rect.shift(centeredOffset))
        .toList(growable: false);
    final shiftedVisibleBounds = visibleBounds.shift(centeredOffset);

    return _MindMapLayout(
      canvasSize: expandedCanvasSize,
      rootRect: shiftedRootRect,
      branchRects: shiftedBranchRects,
      leafRects: shiftedLeafRects,
      visibleBounds: shiftedVisibleBounds,
    );
  }
}

class _MindMapBranchData {
  final String id;
  final String label;
  final IconData icon;
  final Color color;
  final double angle;
  final List<_MindMapLeafData> leaves;

  const _MindMapBranchData({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
    required this.angle,
    required this.leaves,
  });
}

class _MindMapLeafData {
  final String title;
  final String detail;

  const _MindMapLeafData({
    required this.title,
    this.detail = '',
  });
}

double _fit(double value, double min, double max) {
  return math.max(min, math.min(max, value));
}

class _TopCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _TopCircleButton({
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 24,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.78),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE9E4F0)),
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: const Color(0xFF444B5F)),
      ),
    );
  }
}

class _TopInfoChip extends StatelessWidget {
  final String label;

  const _TopInfoChip({
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.76),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE9E4F0)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.auto_awesome_rounded,
            size: 18,
            color: Color(0xFF5F69D4),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF31384A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BranchChip extends StatelessWidget {
  final _MindMapBranchData branch;
  final bool selected;
  final VoidCallback onTap;

  const _BranchChip({
    super.key,
    required this.branch,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? branch.color.withOpacity(0.14)
              : Colors.white.withOpacity(0.72),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? branch.color.withOpacity(0.56)
                : const Color(0xFFE7E1EE),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(branch.icon, size: 16, color: branch.color),
            const SizedBox(width: 8),
            Text(
              branch.label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Color(0xFF30374A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RootNode extends StatelessWidget {
  final LibraryWork note;

  const _RootNode({
    super.key,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF4763E5),
            Color(0xFF8E87F7),
          ],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x22435DE0),
            blurRadius: 28,
            offset: Offset(0, 18),
            spreadRadius: -18,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(17),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.hub_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  note.source,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.82),
                    fontSize: 13.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Align(
              alignment: Alignment.topLeft,
              child: Text(
                note.title,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  height: 1.1,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BranchNode extends StatelessWidget {
  final _MindMapBranchData branch;
  final bool selected;
  final VoidCallback onTap;

  const _BranchNode({
    super.key,
    required this.branch,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 220),
      scale: selected ? 1.03 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            decoration: BoxDecoration(
              color: selected
                  ? branch.color.withOpacity(0.22)
                  : Colors.white.withOpacity(0.78),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: selected
                    ? branch.color.withOpacity(0.76)
                    : const Color(0xFFE3DDEB),
                width: selected ? 1.6 : 1.2,
              ),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: branch.color.withOpacity(selected ? 0.9 : 0.18),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    branch.icon,
                    color: selected ? Colors.white : branch.color,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    branch.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.1,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF283041),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.84),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${branch.leaves.length}',
                    style: TextStyle(
                      color: branch.color,
                      fontSize: 12.3,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LeafNode extends StatelessWidget {
  final _MindMapBranchData branch;
  final _MindMapLeafData leaf;

  const _LeafNode({
    super.key,
    required this.branch,
    required this.leaf,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: branch.color.withOpacity(0.28), width: 1.2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: branch.color.withOpacity(0.14),
            blurRadius: 22,
            offset: const Offset(0, 16),
            spreadRadius: -20,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: branch.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Icon(branch.icon, size: 15, color: branch.color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  leaf.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.4,
                    height: 1.22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF283041),
                  ),
                ),
              ),
            ],
          ),
          if (leaf.detail.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Expanded(
              child: Text(
                leaf.detail,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.8,
                  height: 1.38,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6A7286),
                ),
              ),
            ),
          ] else
            const Spacer(),
        ],
      ),
    );
  }
}

class _FocusPanel extends StatelessWidget {
  final _MindMapBranchData branch;

  const _FocusPanel({
    super.key,
    required this.branch,
  });

  @override
  Widget build(BuildContext context) {
    final preview = branch.leaves.isEmpty ? '' : branch.leaves.first.title;
    return Container(
      key: const Key('mindMapFocusPanel'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFBFF).withOpacity(0.94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE6E1EF)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 24,
            offset: Offset(0, 16),
            spreadRadius: -20,
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: branch.color.withOpacity(0.16),
              borderRadius: BorderRadius.circular(21),
            ),
            alignment: Alignment.center,
            child: Icon(branch.icon, color: branch.color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  branch.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF22283A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  preview,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.8,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF697185),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: branch.color.withOpacity(0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '${branch.leaves.length}',
              style: TextStyle(
                color: branch.color,
                fontSize: 12.8,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CanvasActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CanvasActionButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.88),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2DDEF)),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 18,
                offset: Offset(0, 12),
                spreadRadius: -14,
              ),
            ],
          ),
          child: Icon(
            icon,
            size: 20,
            color: const Color(0xFF4A5266),
          ),
        ),
      ),
    );
  }
}

class _GlowBlob extends StatelessWidget {
  final double size;
  final List<Color> colors;

  const _GlowBlob({
    required this.size,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: colors),
        ),
      ),
    );
  }
}

class _MindMapPainter extends CustomPainter {
  final _MindMapLayout layout;
  final String selectedBranchId;

  const _MindMapPainter({
    required this.layout,
    required this.selectedBranchId,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rootCenter = layout.rootRect.center;
    canvas.drawCircle(
      rootCenter,
      84,
      Paint()..color = const Color(0x11667AFF),
    );
    canvas.drawCircle(
      rootCenter,
      126,
      Paint()
        ..color = const Color(0x0A6F7C96)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    layout.branchRects.forEach((branchId, rect) {
      _drawConnection(
        canvas,
        start: rootCenter,
        end: rect.center,
        color: _branchColor(branchId),
      );
    });

    final selectedRect = layout.branchRects[selectedBranchId];
    if (selectedRect == null) return;
    for (final rect in layout.leafRects) {
      _drawConnection(
        canvas,
        start: selectedRect.center,
        end: rect.center,
        color: _branchColor(selectedBranchId),
      );
    }
  }

  void _drawConnection(
    Canvas canvas, {
    required Offset start,
    required Offset end,
    required Color color,
  }) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(
        start.dx + ((end.dx - start.dx) * 0.42),
        start.dy + ((end.dy - start.dy) * 0.28),
        end.dx - ((end.dx - start.dx) * 0.42),
        end.dy - ((end.dy - start.dy) * 0.28),
        end.dx,
        end.dy,
      );
    final halo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 10
      ..color = color.withOpacity(0.15);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.5
      ..color = color.withOpacity(0.48);
    canvas.drawPath(path, halo);
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(covariant _MindMapPainter oldDelegate) {
    return oldDelegate.layout != layout ||
        oldDelegate.selectedBranchId != selectedBranchId;
  }
}

List<_MindMapBranchData> _mindMapBranches(
  BuildContext context,
  LibraryWork note,
) {
  return <_MindMapBranchData>[
    _MindMapBranchData(
      id: 'smart_notes',
      label: context.l10n.smartNotesSectionTitle,
      icon: Icons.auto_stories_rounded,
      color: const Color(0xFF6B7EFF),
      angle: -math.pi / 2,
      leaves: <_MindMapLeafData>[
        _MindMapLeafData(title: _mindMapSummary(context, note)),
      ],
    ),
    _MindMapBranchData(
      id: 'key_points',
      label: context.l10n.keyPointsSectionTitle,
      icon: Icons.local_fire_department_rounded,
      color: const Color(0xFF23A582),
      angle: 0,
      leaves: _mindMapKeyPoints(note)
          .take(4)
          .map((point) => _MindMapLeafData(title: point))
          .toList(growable: false),
    ),
    _MindMapBranchData(
      id: 'sources',
      label: context.l10n.sourceReferencesSectionTitle,
      icon: Icons.bookmarks_rounded,
      color: const Color(0xFFF39A5D),
      angle: math.pi,
      leaves: _mindMapSources(note),
    ),
    _MindMapBranchData(
      id: 'transcript',
      label: context.l10n.transcriptPreviewSectionTitle,
      icon: Icons.graphic_eq_rounded,
      color: const Color(0xFF8B79FF),
      angle: math.pi / 2,
      leaves: _mindMapTranscript(note),
    ),
  ];
}

String _preferredMindMapBranch(LibraryWork note) {
  if (_mindMapKeyPoints(note).isNotEmpty) return 'key_points';
  if (note.citations.isNotEmpty || note.source.trim().isNotEmpty) {
    return 'sources';
  }
  if (note.transcript.trim().isNotEmpty) return 'transcript';
  return 'smart_notes';
}

String _mindMapSummary(BuildContext context, LibraryWork note) {
  final summary = note.summary.trim();
  if (summary.isNotEmpty) return summary;
  final bodyLines = note.editableBody
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty && line != note.title.trim())
      .where((line) => !line.endsWith(':'))
      .toList();
  if (bodyLines.isEmpty) return context.l10n.noteSummaryEmptyState;
  return bodyLines.take(3).join(' ');
}

List<String> _mindMapKeyPoints(LibraryWork note) {
  if (note.keyPoints.isNotEmpty) {
    return note.keyPoints
        .map((point) => point.trim())
        .where((point) => point.isNotEmpty)
        .toList(growable: false);
  }
  return note.editableBody
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.startsWith('- '))
      .map((line) => line.substring(2).trim())
      .where((line) => line.isNotEmpty)
      .take(4)
      .toList(growable: false);
}

List<_MindMapLeafData> _mindMapSources(LibraryWork note) {
  final citations = note.citations
      .take(3)
      .map(
        (citation) => _MindMapLeafData(
          title: citation.label,
          detail: _compactMindMapText(citation.snippet, 110),
        ),
      )
      .toList(growable: false);
  if (citations.isNotEmpty) return citations;
  if (note.source.trim().isNotEmpty) {
    return <_MindMapLeafData>[
      _MindMapLeafData(
        title: note.source.trim(),
        detail: _compactMindMapText(
            _mindMapTranscriptPreview(note.transcript), 110),
      ),
    ];
  }
  return <_MindMapLeafData>[const _MindMapLeafData(title: '...')];
}

List<_MindMapLeafData> _mindMapTranscript(LibraryWork note) {
  final normalized = note.transcript.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (normalized.isEmpty) {
    return <_MindMapLeafData>[
      _MindMapLeafData(title: _compactMindMapText(note.editableBody, 96)),
    ];
  }
  final sentences = normalized
      .split(RegExp(r'(?<=[.!?])\s+'))
      .map((sentence) => sentence.trim())
      .where((sentence) => sentence.isNotEmpty)
      .toList();
  if (sentences.isEmpty) {
    return <_MindMapLeafData>[
      _MindMapLeafData(title: _mindMapTranscriptPreview(normalized)),
    ];
  }

  final chunks = <String>[];
  final buffer = StringBuffer();
  for (final sentence in sentences.take(5)) {
    if (buffer.isNotEmpty && buffer.length + sentence.length > 92) {
      chunks.add(buffer.toString().trim());
      buffer
        ..clear()
        ..write(sentence);
    } else {
      if (buffer.isNotEmpty) buffer.write(' ');
      buffer.write(sentence);
    }
  }
  if (buffer.isNotEmpty) chunks.add(buffer.toString().trim());
  return chunks
      .take(3)
      .map((chunk) => _MindMapLeafData(title: chunk))
      .toList(growable: false);
}

String _mindMapTranscriptPreview(String transcript) {
  final normalized = transcript.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (normalized.length <= 150) return normalized;
  return '${normalized.substring(0, 147).trimRight()}...';
}

String _compactMindMapText(String text, int maxLength) {
  final normalized = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (normalized.length <= maxLength) return normalized;
  return '${normalized.substring(0, maxLength - 3).trimRight()}...';
}

Color _branchColor(String branchId) {
  switch (branchId) {
    case 'smart_notes':
      return const Color(0xFF6B7EFF);
    case 'key_points':
      return const Color(0xFF23A582);
    case 'sources':
      return const Color(0xFFF39A5D);
    case 'transcript':
      return const Color(0xFF8B79FF);
    default:
      return const Color(0xFF94A0B8);
  }
}
