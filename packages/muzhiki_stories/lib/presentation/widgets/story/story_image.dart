import 'dart:io';

import 'package:flutter/material.dart';
import 'package:muzhiki_stories/data/model/story_item_model.dart';
import 'package:muzhiki_stories/presentation/state/stories_view_model.dart';
import 'package:muzhiki_ui/muzhiki_ui.dart';

class StoryImage extends StatefulWidget {
  const StoryImage({
    super.key,
    required this.item,
    required this.imageProvider,
    required this.viewModel,
    this.alignment = Alignment.center,
    this.showLoader = true,
    this.onImageLoadingChanged,
  });

  final StoryItemModel? item;
  final ImageProvider imageProvider;
  final StoriesViewModel viewModel;
  final Alignment alignment;
  final bool showLoader;
  final ValueChanged<bool>? onImageLoadingChanged;

  @override
  State<StoryImage> createState() => _StoryImageState();
}

class _StoryImageState extends State<StoryImage> {
  bool _hasFrame = false;
  bool _hasImageLoadError = false;

  @override
  void initState() {
    super.initState();
    _notifyImageLoading(true);
  }

  @override
  void didUpdateWidget(StoryImage oldWidget) {
    super.didUpdateWidget(oldWidget);

    final oldItem = oldWidget.item;
    final item = widget.item;
    final oldStoryImageKey = oldItem == null
        ? null
        : widget.viewModel.storyImageKey(item: oldItem);
    final storyImageKey = item == null
        ? null
        : widget.viewModel.storyImageKey(item: item);

    if (oldStoryImageKey != storyImageKey) {
      _hasFrame = false;
      _hasImageLoadError = false;
      _notifyImageLoading(true);
      return;
    }

    if (oldWidget.onImageLoadingChanged != widget.onImageLoadingChanged ||
        oldWidget.viewModel != widget.viewModel) {
      _notifyImageLoading(!_hasFrame && !_hasImageLoadError);
    }
  }

  void _notifyImageLoading(bool isLoading) {
    final onLoadingChanged = widget.onImageLoadingChanged;
    if (onLoadingChanged == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      onLoadingChanged(isLoading);
    });
  }

  void _setImageLoadFailed(StoryItemModel item) {
    if (_hasImageLoadError) return;

    final storyImageKey = widget.viewModel.storyImageKey(item: item);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          widget.item == null ||
          widget.viewModel.storyImageKey(item: widget.item!) != storyImageKey) {
        return;
      }
      setState(() => _hasImageLoadError = true);
      _notifyImageLoading(false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.item == null) {
      return _StoryImagePlaceholder(alignment: widget.alignment);
    }

    return ColoredBox(
      color: MuzhikiColors.black17,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.showLoader && !_hasFrame && !_hasImageLoadError)
            Center(
              child: Transform.scale(
                scale: Platform.isIOS ? 1.25 : 1.0,
                child: CircularProgressIndicator.adaptive(
                  strokeWidth: 2.5,
                  backgroundColor: Platform.isIOS ? MuzhikiColors.white : null,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    MuzhikiColors.white,
                  ),
                ),
              ),
            ),
          Image(
            key: ValueKey(widget.viewModel.storyImageKey(item: widget.item!)),
            image: widget.imageProvider,
            fit: BoxFit.cover,
            alignment: widget.alignment,
            width: double.infinity,
            height: double.infinity,
            gaplessPlayback: false,
            errorBuilder: (context, error, stackTrace) {
              _setImageLoadFailed(widget.item!);

              return _StoryImagePlaceholder(alignment: widget.alignment);
            },
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              final hasFrame = wasSynchronouslyLoaded || frame != null;
              if (hasFrame && !_hasFrame) {
                final storyImageKey = widget.viewModel.storyImageKey(
                  item: widget.item!,
                );
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted ||
                      widget.item == null ||
                      widget.viewModel.storyImageKey(item: widget.item!) !=
                          storyImageKey) {
                    return;
                  }
                  setState(() => _hasFrame = true);
                  _notifyImageLoading(false);
                });
              }

              return AnimatedOpacity(
                opacity: hasFrame ? 1 : 0,
                duration: wasSynchronouslyLoaded
                    ? Duration.zero
                    : const Duration(milliseconds: 280),
                curve: Curves.easeOut,
                child: child,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StoryImagePlaceholder extends StatelessWidget {
  const _StoryImagePlaceholder({required this.alignment});

  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/webp/story_image_placeholder.webp',
      package: 'muzhiki_stories',
      fit: BoxFit.cover,
      alignment: alignment,
      width: double.infinity,
      height: double.infinity,
    );
  }
}
