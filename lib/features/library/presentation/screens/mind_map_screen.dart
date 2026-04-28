import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/widgets/mind_map/mind_map_canvas.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/widgets/mind_map/mind_map_controls.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/widgets/mind_map/mind_map_graph_builder.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/widgets/mind_map/mind_map_models.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/widgets/mind_map/top_action_button.dart';

class MindMapScreen extends StatefulWidget {
  const MindMapScreen({
    super.key,
    required this.note,
  });

  final LibraryWork note;

  @override
  State<MindMapScreen> createState() => _MindMapScreenState();
}

class _MindMapScreenState extends State<MindMapScreen>
    with SingleTickerProviderStateMixin {
  static const double _minScale = 0.42;
  static const double _maxScale = 2.45;

  late final TransformationController _transformationController;
  late final AnimationController _matrixAnimationController;
  Animation<Matrix4>? _matrixAnimation;

  late MindMapGraphData _graph;
  late Map<String, MindMapNodeModel> _nodesById;
  String? _selectedNodeId;
  String? _draggedNodeId;
  Size _viewportSize = Size.zero;
  Size? _lastFittedViewportSize;
  bool _pendingInitialFit = true;

  @override
  void initState() {
    super.initState();
    _graph = MindMapGraphBuilder.fromNote(widget.note);
    _nodesById = {
      for (final node in _graph.nodes) node.id: node,
    };
    _selectedNodeId = _graph.initialSelectedNodeId;
    _transformationController = TransformationController();
    _matrixAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    )..addListener(_handleMatrixAnimationTick);
  }

  @override
  void didUpdateWidget(covariant MindMapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.note.id != widget.note.id ||
        oldWidget.note.title != widget.note.title ||
        oldWidget.note.summary != widget.note.summary ||
        oldWidget.note.keyPoints != widget.note.keyPoints ||
        oldWidget.note.citations != widget.note.citations) {
      _graph = MindMapGraphBuilder.fromNote(widget.note);
      _nodesById = {
        for (final node in _graph.nodes) node.id: node,
      };
      _selectedNodeId = _graph.initialSelectedNodeId;
      _draggedNodeId = null;
      _pendingInitialFit = true;
      _lastFittedViewportSize = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => _fitToScreen());
    }
  }

  void _handleMatrixAnimationTick() {
    final animation = _matrixAnimation;
    if (animation == null) return;
    _transformationController.value = animation.value;
  }

  @override
  void dispose() {
    _matrixAnimationController
      ..removeListener(_handleMatrixAnimationTick)
      ..dispose();
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F3F7),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final viewportSize = Size(
              constraints.maxWidth,
              constraints.maxHeight,
            );
            _scheduleFitIfNeeded(viewportSize);

            return Stack(
              children: [
                Positioned.fill(
                  child: MindMapCanvas(
                    viewportSize: viewportSize,
                    sceneSize: _graph.sceneSize,
                    transformationController: _transformationController,
                    nodes: _nodesById,
                    edges: _graph.edges,
                    selectedNodeId: _selectedNodeId,
                    draggedNodeId: _draggedNodeId,
                    onNodeTap: _handleNodeTap,
                    onNodeDragStart: _handleNodeDragStart,
                    onNodeDragUpdate: _handleNodeDragUpdate,
                    onNodeDragEnd: _handleNodeDragEnd,
                  ),
                ),
                Positioned(
                  top: 18,
                  left: 18,
                  child: TopActionButton(
                    buttonKey: const Key('mindMapBackButton'),
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ),
                Positioned(
                  top: 18,
                  right: 18,
                  child: TopActionButton(
                    buttonKey: const Key('mindMapTopActionButton'),
                    onTap: _openMapInfoSheet,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 26,
                  child: Center(
                    child: MindMapControls(
                      onFitToScreen: _fitToScreen,
                      onZoomIn: () => _zoomBy(1.18),
                      onZoomOut: () => _zoomBy(0.86),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _handleNodeTap(String nodeId) {
    setState(() => _selectedNodeId = nodeId);
  }

  void _handleNodeDragStart(String nodeId) {
    setState(() {
      _selectedNodeId = nodeId;
      _draggedNodeId = nodeId;
    });
  }

  void _handleNodeDragUpdate(String nodeId, DragUpdateDetails details) {
    final node = _nodesById[nodeId];
    if (node == null) return;
    final scale = _transformationController.value.getMaxScaleOnAxis();
    final safeScale = scale == 0 ? 1.0 : scale;
    final sceneDelta = Offset(
      details.delta.dx / safeScale,
      details.delta.dy / safeScale,
    );
    final maxX = _graph.sceneSize.width - node.size.width;
    final maxY = _graph.sceneSize.height - node.size.height - 14;
    final nextPosition = Offset(
      (node.position.dx + sceneDelta.dx).clamp(24.0, maxX),
      (node.position.dy + sceneDelta.dy).clamp(24.0, maxY),
    );

    setState(() {
      _nodesById = {
        ..._nodesById,
        nodeId: node.copyWith(position: nextPosition),
      };
    });
  }

  void _handleNodeDragEnd(String nodeId) {
    if (_draggedNodeId != nodeId) return;
    setState(() => _draggedNodeId = null);
  }

  void _scheduleFitIfNeeded(Size viewportSize) {
    if (_viewportSize == viewportSize && !_pendingInitialFit) return;
    _viewportSize = viewportSize;
    if (_pendingInitialFit || _lastFittedViewportSize != viewportSize) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _fitToScreen(animated: !_pendingInitialFit);
        _pendingInitialFit = false;
      });
    }
  }

  void _fitToScreen({bool animated = true}) {
    if (_viewportSize == Size.zero) return;

    final contentBounds = _contentBounds().inflate(84);
    final usableWidth = math.max(_viewportSize.width - 44, 80);
    final usableHeight = math.max(_viewportSize.height - 180, 80);
    final fittedScale = math.min(
      usableWidth / contentBounds.width,
      usableHeight / contentBounds.height,
    );
    final scale = fittedScale.clamp(_minScale, 1.08);

    final dx = ((_viewportSize.width - (contentBounds.width * scale)) / 2) -
        (contentBounds.left * scale);
    final dy = ((_viewportSize.height - (contentBounds.height * scale)) / 2) -
        (contentBounds.top * scale) -
        28;

    final target = Matrix4.identity()
      ..translate(dx, dy)
      ..scale(scale);

    _lastFittedViewportSize = _viewportSize;
    _animateTo(target, animated: animated);
  }

  void _zoomBy(double factor) {
    if (_viewportSize == Size.zero) return;
    final currentMatrix = _transformationController.value.clone();
    final currentScale = currentMatrix.getMaxScaleOnAxis();
    final nextScale = (currentScale * factor).clamp(_minScale, _maxScale);
    if ((nextScale - currentScale).abs() < 0.001) return;

    final viewportCenter = Offset(
      _viewportSize.width / 2,
      _viewportSize.height / 2,
    );
    final sceneCenter = _toScene(viewportCenter);
    final dx = viewportCenter.dx - (sceneCenter.dx * nextScale);
    final dy = viewportCenter.dy - (sceneCenter.dy * nextScale);

    final target = Matrix4.identity()
      ..translate(dx, dy)
      ..scale(nextScale);
    _animateTo(target);
  }

  Offset _toScene(Offset viewportPoint) {
    final inverted = Matrix4.inverted(_transformationController.value);
    return MatrixUtils.transformPoint(inverted, viewportPoint);
  }

  Rect _contentBounds() {
    Rect? bounds;
    for (final node in _nodesById.values) {
      bounds = bounds == null ? node.rect : bounds.expandToInclude(node.rect);
    }
    return bounds ??
        Rect.fromLTWH(0, 0, _graph.sceneSize.width, _graph.sceneSize.height);
  }

  void _animateTo(Matrix4 target, {bool animated = true}) {
    if (!animated) {
      _matrixAnimationController.stop();
      _transformationController.value = target;
      return;
    }

    _matrixAnimation = Matrix4Tween(
      begin: _transformationController.value.clone(),
      end: target,
    ).animate(
      CurvedAnimation(
        parent: _matrixAnimationController,
        curve: Curves.easeOutCubic,
      ),
    );
    _matrixAnimationController.forward(from: 0);
  }

  Future<void> _openMapInfoSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x20000000),
                    blurRadius: 26,
                    offset: Offset(0, 14),
                    spreadRadius: -18,
                  ),
                ],
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mind Map İpuçları',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Parmaklarını açıp kapatarak yakınlaştırabilir, boş alanı sürükleyerek tuvali gezebilir ve düğümleri taşıyarak bağlantıları canlı olarak güncelleyebilirsin.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF667085),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
