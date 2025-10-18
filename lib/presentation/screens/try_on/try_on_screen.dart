import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/utils/image_resolver.dart';
import '../../../domain/entities/product.dart';
import '../../blocs/try_on/try_on_cubit.dart';
import '../../blocs/try_on/try_on_state.dart';
import 'try_on_preview_screen.dart';

class TryOnScreen extends StatefulWidget {
  const TryOnScreen({super.key, this.productId});

  final String? productId;

  @override
  State<TryOnScreen> createState() => _TryOnScreenState();
}

class _TryOnScreenState extends State<TryOnScreen> {
  final ImagePicker _picker = ImagePicker();
  late final TextEditingController _styleController;
  Uint8List? _lastOpenedPreview;

  @override
  void initState() {
    super.initState();
    _styleController = TextEditingController();
  }

  @override
  void dispose() {
    _styleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Virtual Try-On')),
      body: BlocConsumer<TryOnCubit, TryOnState>(
        listenWhen: (previous, current) =>
            previous.stylePrompt != current.stylePrompt ||
            previous.previewBytes != current.previewBytes,
        listener: (context, state) {
          if (!mounted) return;

          if (_styleController.text != state.stylePrompt) {
            _styleController.text = state.stylePrompt;
          }

          if (state.previewBytes == null) {
            _lastOpenedPreview = null;
            return;
          }

          if (!identical(_lastOpenedPreview, state.previewBytes)) {
            _lastOpenedPreview = state.previewBytes;
            _openPreview(previewBytes: state.previewBytes!);
          }
        },
        buildWhen: (previous, current) => previous != current,
        builder: (context, state) {
          if (state.status == TryOnStatus.loadingProduct) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == TryOnStatus.failure && state.product == null) {
            return _ErrorState(
              message: state.errorMessage ?? 'Unable to open virtual try-on.',
              onRetry: () => context.read<TryOnCubit>().initialize(
                productId: widget.productId,
              ),
            );
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Try before you buy',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.product != null
                        ? 'Preview how ${state.product!.name} will look on you using Google AI.'
                        : 'Upload a portrait to see how items look on you.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  if (state.product != null)
                    _ProductSummary(product: state.product!),
                  const SizedBox(height: 16),
                  Expanded(child: _PreviewPane(state: state)),
                  const SizedBox(height: 16),
                  _StylePromptField(
                    controller: _styleController,
                    onChanged: context.read<TryOnCubit>().updateStylePrompt,
                  ),
                  const SizedBox(height: 16),
                  if (state.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        state.errorMessage!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  _ActionButtons(
                    isGenerating: state.status == TryOnStatus.generating,
                    canGenerate: state.canGenerate,
                    onGenerate: context.read<TryOnCubit>().generatePreview,
                    onPickGallery: () => _pickImage(ImageSource.gallery),
                    onPickCamera: () => _pickImage(ImageSource.camera),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: source == ImageSource.camera ? 85 : 90,
      );
      if (file == null || !mounted) return;

      final bytes = await file.readAsBytes();
      if (!mounted) return;
      final mimeType = _inferMimeType(file.path);
      context.read<TryOnCubit>().setUserImage(bytes: bytes, mimeType: mimeType);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not access photo: $error')));
    }
  }

  void _openPreview({required Uint8List previewBytes}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TryOnPreviewScreen(previewBytes: previewBytes),
      ),
    );
  }

  String _inferMimeType(String path) {
    final extension = path.split('.').last.toLowerCase();
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'heic':
      case 'heif':
        return 'image/heic';
      default:
        return 'image/jpeg';
    }
  }
}

class _ProductSummary extends StatelessWidget {
  const _ProductSummary({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image(
              image: resolveProductImage(product.imageUrl),
              width: 72,
              height: 90,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  product.category.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  product.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewPane extends StatelessWidget {
  const _PreviewPane({required this.state});

  final TryOnState state;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 640;

        final children = <Widget>[
          Expanded(
            child: _PreviewCard(
              label: 'Your photo',
              imageBytes: state.userImageBytes,
              placeholder: 'Upload or capture a clear portrait photo.',
            ),
          ),
          SizedBox(height: isWide ? 0 : 16, width: isWide ? 16 : 0),
          Expanded(
            child: _PreviewCard(
              label: 'AI preview',
              imageBytes: state.previewBytes,
              placeholder: state.status == TryOnStatus.generating
                  ? 'Creating your try-on preview...'
                  : 'Generated preview will appear here.',
              footer: state.description,
              heroTag: state.previewBytes != null ? 'tryOnPreview' : null,
            ),
          ),
        ];

        return isWide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              )
            : Column(children: children);
      },
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.label,
    required this.imageBytes,
    required this.placeholder,
    this.footer,
    this.heroTag,
  });

  final String label;
  final Uint8List? imageBytes;
  final String placeholder;
  final String? footer;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage = imageBytes != null;

    Widget buildImage() {
      if (!hasImage) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              placeholder,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ),
        );
      }

      final image = Image.memory(
        imageBytes!,
        fit: BoxFit.cover,
        gaplessPlayback: true,
      );

      if (heroTag == null) {
        return image;
      }

      return Hero(
        tag: heroTag!,
        child: Material(type: MaterialType.transparency, child: image),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: theme.colorScheme.surfaceContainerHighest,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  color: theme.colorScheme.surface,
                  child: buildImage(),
                ),
              ),
            ),
            if (footer != null) ...[
              const SizedBox(height: 12),
              Text(footer!, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

class _StylePromptField extends StatelessWidget {
  const _StylePromptField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: 'Style preferences (optional)',
        hintText: 'e.g. Natural lighting, urban background, oversized fit',
        prefixIcon: const Icon(Icons.tune),
      ),
      textInputAction: TextInputAction.done,
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({
    required this.isGenerating,
    required this.canGenerate,
    required this.onGenerate,
    required this.onPickGallery,
    required this.onPickCamera,
  });

  final bool isGenerating;
  final bool canGenerate;
  final VoidCallback onGenerate;
  final VoidCallback onPickGallery;
  final VoidCallback onPickCamera;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: onPickGallery,
          icon: const Icon(Icons.upload),
          label: const Text('Upload photo'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onPickCamera,
          icon: const Icon(Icons.camera_alt_outlined),
          label: const Text('Capture with camera'),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: !canGenerate || isGenerating ? null : onGenerate,
          icon: isGenerating
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.auto_awesome),
          label: Text(
            isGenerating ? 'Generating preview...' : 'Generate try-on',
          ),
        ),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
