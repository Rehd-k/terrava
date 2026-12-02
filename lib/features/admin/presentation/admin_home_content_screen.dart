import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:terrava/core/network/api_exception.dart';
import 'package:terrava/core/theme/terrava_theme.dart';
import 'package:terrava/core/widgets/terrava_logo.dart';
import 'package:terrava/features/home/data/home_models.dart';
import 'package:terrava/features/home/data/home_repository.dart';
import 'package:terrava/features/home/presentation/home_format.dart';
import 'package:terrava/features/home/providers/home_providers.dart';
import 'package:terrava/features/listings/data/media_repository.dart';

@RoutePage()
class AdminHomeContentScreen extends ConsumerWidget {
  const AdminHomeContentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        backgroundColor: TerravaColors.surface,
        appBar: AppBar(
          titleSpacing: 0,
          title: const Row(
            children: [
              TerravaLogo(height: 22),
              Text(' / Home'),
            ],
          ),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Hero'),
              Tab(text: 'Cards'),
              Tab(text: 'Stories'),
              Tab(text: 'Agents'),
              Tab(text: 'Searches'),
              Tab(text: 'Newsletter'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _SlidesTab(),
            _PromosTab(),
            _StoriesTab(),
            _AgentsTab(),
            _SearchesTab(),
            _SubscribersTab(),
          ],
        ),
      ),
    );
  }
}

class _SlidesTab extends ConsumerWidget {
  const _SlidesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slides = ref.watch(adminHeroSlidesProvider);
    return _AdminList(
      value: slides,
      onRetry: () => ref.invalidate(adminHeroSlidesProvider),
      onAdd: () => _editSlide(context, ref),
      itemCount: slides.asData?.value.length ?? 0,
      itemBuilder: (context, index) {
        final items = slides.requireValue;
        final slide = items[index];
        return _Row(
          title: slide.headline,
          subtitle: slide.active ? 'Live' : 'Hidden',
          onEdit: () => _editSlide(context, ref, slide),
          onUp: index == 0
              ? null
              : () => _move(ref, items.map((item) => item.id).toList(), index, -1),
          onDown: index == items.length - 1
              ? null
              : () => _move(ref, items.map((item) => item.id).toList(), index, 1),
        );
      },
    );
  }

  Future<void> _move(
    WidgetRef ref,
    List<String> ids,
    int index,
    int delta,
  ) async {
    final next = [...ids];
    final item = next.removeAt(index);
    next.insert(index + delta, item);
    await ref.read(homeAdminRepositoryProvider).reorderSlides(next);
    ref.invalidate(adminHeroSlidesProvider);
  }
}

Future<void> _editSlide(
  BuildContext context,
  WidgetRef ref, [
  HeroSlide? slide,
]) async {
  final headline = TextEditingController(text: slide?.headline ?? '');
  final image = TextEditingController(text: slide?.imageUrl ?? '');
  final listing = TextEditingController(text: slide?.listingId ?? '');
  var active = slide?.active ?? true;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return _Sheet(
        title: slide == null ? 'New slide' : 'Edit slide',
        child: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: headline,
                  decoration: const InputDecoration(labelText: 'Headline'),
                ),
                TextField(
                  controller: image,
                  decoration: const InputDecoration(labelText: 'Image URL'),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () async {
                      final url = await _uploadMedia(context, ref);
                      if (url != null) image.text = url;
                    },
                    child: const Text('Upload image'),
                  ),
                ),
                TextField(
                  controller: listing,
                  decoration: const InputDecoration(
                    labelText: 'Listing id (optional)',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Live'),
                  value: active,
                  onChanged: (value) => setState(() => active = value),
                ),
              ],
            );
          },
        ),
        onSave: () => Navigator.pop(context, true),
      );
    },
  );
  if (saved == true && context.mounted) {
    try {
      await ref.read(homeAdminRepositoryProvider).saveSlide(
        id: slide?.id,
        imageUrl: image.text,
        headline: headline.text,
        listingId: listing.text,
        active: active,
      );
      ref.invalidate(adminHeroSlidesProvider);
    } catch (error) {
      if (context.mounted) _showSaveError(context, error);
    }
  }
  headline.dispose();
  image.dispose();
  listing.dispose();
}

class _PromosTab extends ConsumerWidget {
  const _PromosTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promos = ref.watch(adminPromosProvider);
    return _AdminList(
      value: promos,
      onRetry: () => ref.invalidate(adminPromosProvider),
      onAdd: () => _editPromo(context, ref),
      itemCount: promos.asData?.value.length ?? 0,
      itemBuilder: (context, index) {
        final items = promos.requireValue;
        final card = items[index];
        return _Row(
          title: card.title,
          subtitle: card.active ? 'Live' : 'Hidden',
          onEdit: () => _editPromo(context, ref, card),
          onUp: index == 0
              ? null
              : () => _shift(
                  () => ref.read(homeAdminRepositoryProvider).reorderPromos,
                  items.map((item) => item.id).toList(),
                  index,
                  -1,
                  () => ref.invalidate(adminPromosProvider),
                ),
          onDown: index == items.length - 1
              ? null
              : () => _shift(
                  () => ref.read(homeAdminRepositoryProvider).reorderPromos,
                  items.map((item) => item.id).toList(),
                  index,
                  1,
                  () => ref.invalidate(adminPromosProvider),
                ),
        );
      },
    );
  }
}

Future<void> _editPromo(
  BuildContext context,
  WidgetRef ref, [
  PromoCard? card,
]) async {
  final title = TextEditingController(text: card?.title ?? '');
  final body = TextEditingController(text: card?.body ?? '');
  final labels = List.generate(
    3,
    (index) => TextEditingController(
      text: index < (card?.buttons.length ?? 0) ? card!.buttons[index].label : '',
    ),
  );
  final values = List.generate(
    3,
    (index) => TextEditingController(
      text: index < (card?.buttons.length ?? 0)
          ? card!.buttons[index].value ?? ''
          : '',
    ),
  );
  var icon = card?.icon ?? 'home_work';
  var active = card?.active ?? true;
  final actions = List.generate(
    3,
    (index) => index < (card?.buttons.length ?? 0)
        ? card!.buttons[index].action
        : 'LIST_PROPERTY',
  );
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return _Sheet(
        title: card == null ? 'New card' : 'Edit card',
        child: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: icon,
                  decoration: const InputDecoration(labelText: 'Icon'),
                  items: [
                    for (final key in promoIconKeys)
                      DropdownMenuItem(value: key, child: Text(key)),
                  ],
                  onChanged: (value) => setState(() => icon = value ?? icon),
                ),
                TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                TextField(
                  controller: body,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Body'),
                ),
                for (var i = 0; i < 3; i++) ...[
                  const SizedBox(height: 8),
                  Text('Button ${i + 1}', style: const TextStyle(fontSize: 12)),
                  TextField(
                    controller: labels[i],
                    decoration: const InputDecoration(labelText: 'Label'),
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: actions[i],
                    items: [
                      for (final action in promoActions)
                        DropdownMenuItem(value: action, child: Text(action)),
                    ],
                    onChanged: (value) =>
                        setState(() => actions[i] = value ?? actions[i]),
                  ),
                  TextField(
                    controller: values[i],
                    decoration: const InputDecoration(
                      labelText: 'Link, search, or listing id',
                    ),
                  ),
                ],
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Live'),
                  value: active,
                  onChanged: (value) => setState(() => active = value),
                ),
              ],
            );
          },
        ),
        onSave: () => Navigator.pop(context, true),
      );
    },
  );
  final buttons = <PromoButton>[];
  for (var i = 0; i < 3; i++) {
    final label = labels[i].text.trim();
    if (label.isEmpty) continue;
    buttons.add(
      PromoButton(
        id: '',
        label: label,
        action: actions[i],
        value: values[i].text.trim(),
      ),
    );
  }
  if (saved == true && context.mounted) {
    try {
      await ref.read(homeAdminRepositoryProvider).savePromo(
        id: card?.id,
        icon: icon,
        title: title.text,
        body: body.text,
        active: active,
        buttons: buttons,
      );
      ref.invalidate(adminPromosProvider);
    } catch (error) {
      if (context.mounted) _showSaveError(context, error);
    }
  }
  title.dispose();
  body.dispose();
  for (final controller in [...labels, ...values]) {
    controller.dispose();
  }
}

class _StoriesTab extends ConsumerWidget {
  const _StoriesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stories = ref.watch(adminStoriesProvider);
    return _AdminList(
      value: stories,
      onRetry: () => ref.invalidate(adminStoriesProvider),
      onAdd: () => _editStory(context, ref),
      itemCount: stories.asData?.value.length ?? 0,
      itemBuilder: (context, index) {
        final items = stories.requireValue;
        final story = items[index];
        return _Row(
          title: story.title,
          subtitle: '${story.mediaType} · ${story.active ? 'Live' : 'Hidden'}',
          onEdit: () => _editStory(context, ref, story),
          onUp: index == 0
              ? null
              : () => _shift(
                  () => ref.read(homeAdminRepositoryProvider).reorderStories,
                  items.map((item) => item.id).toList(),
                  index,
                  -1,
                  () => ref.invalidate(adminStoriesProvider),
                ),
          onDown: index == items.length - 1
              ? null
              : () => _shift(
                  () => ref.read(homeAdminRepositoryProvider).reorderStories,
                  items.map((item) => item.id).toList(),
                  index,
                  1,
                  () => ref.invalidate(adminStoriesProvider),
                ),
        );
      },
    );
  }
}

Future<void> _editStory(
  BuildContext context,
  WidgetRef ref, [
  HomeStory? story,
]) async {
  final title = TextEditingController(text: story?.title ?? '');
  final media = TextEditingController(text: story?.mediaUrl ?? '');
  final thumb = TextEditingController(text: story?.thumbnailUrl ?? '');
  final link = TextEditingController(text: story?.linkUrl ?? '');
  var type = story?.mediaType ?? 'IMAGE';
  var active = story?.active ?? true;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return _Sheet(
        title: story == null ? 'New story' : 'Edit story',
        child: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Media'),
                  items: const [
                    DropdownMenuItem(value: 'IMAGE', child: Text('Photo')),
                    DropdownMenuItem(value: 'VIDEO', child: Text('Clip')),
                  ],
                  onChanged: (value) => setState(() => type = value ?? type),
                ),
                TextField(
                  controller: media,
                  decoration: const InputDecoration(labelText: 'Media URL'),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () async {
                      final url = await _uploadMedia(
                        context,
                        ref,
                        video: type == 'VIDEO',
                      );
                      if (url != null) media.text = url;
                    },
                    child: const Text('Upload'),
                  ),
                ),
                TextField(
                  controller: thumb,
                  decoration: const InputDecoration(
                    labelText: 'Thumbnail URL (optional)',
                  ),
                ),
                TextField(
                  controller: link,
                  decoration: const InputDecoration(
                    labelText: 'Blog or social link',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Live'),
                  value: active,
                  onChanged: (value) => setState(() => active = value),
                ),
              ],
            );
          },
        ),
        onSave: () => Navigator.pop(context, true),
      );
    },
  );
  if (saved == true && context.mounted) {
    try {
      await ref.read(homeAdminRepositoryProvider).saveStory(
        id: story?.id,
        title: title.text,
        mediaType: type,
        mediaUrl: media.text,
        thumbnailUrl: thumb.text,
        linkUrl: link.text,
        active: active,
      );
      ref.invalidate(adminStoriesProvider);
    } catch (error) {
      if (context.mounted) _showSaveError(context, error);
    }
  }
  title.dispose();
  media.dispose();
  thumb.dispose();
  link.dispose();
}

class _AgentsTab extends ConsumerWidget {
  const _AgentsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agents = ref.watch(adminHomeAgentsProvider);
    return _AdminList(
      value: agents,
      onRetry: () => ref.invalidate(adminHomeAgentsProvider),
      itemCount: agents.asData?.value.length ?? 0,
      itemBuilder: (context, index) {
        final items = agents.requireValue;
        final agent = items[index];
        final featured = items.where((item) => item.featuredOnHome).toList();
        final featuredIndex = featured.indexWhere((item) => item.id == agent.id);
        return SwitchListTile(
          title: Text(agent.name),
          subtitle: Text(
            '${agent.email ?? ''} · ${formatListingCount(agent.listingCount)}',
          ),
          value: agent.featuredOnHome,
          secondary: agent.featuredOnHome
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _MiniButton(
                      icon: Icons.arrow_upward,
                      onTap: featuredIndex <= 0
                          ? null
                          : () => _reorderFeatured(ref, featured, featuredIndex, -1),
                    ),
                    _MiniButton(
                      icon: Icons.arrow_downward,
                      onTap: featuredIndex < 0 || featuredIndex >= featured.length - 1
                          ? null
                          : () => _reorderFeatured(ref, featured, featuredIndex, 1),
                    ),
                  ],
                )
              : null,
          onChanged: (value) async {
            await ref.read(homeAdminRepositoryProvider).updateAgent(
              agent.id,
              featuredOnHome: value,
            );
            ref.invalidate(adminHomeAgentsProvider);
          },
        );
      },
    );
  }

  Future<void> _reorderFeatured(
    WidgetRef ref,
    List<HomeAgent> featured,
    int index,
    int delta,
  ) async {
    final ids = featured.map((agent) => agent.id).toList();
    final id = ids.removeAt(index);
    ids.insert(index + delta, id);
    await ref.read(homeAdminRepositoryProvider).reorderAgents(ids);
    ref.invalidate(adminHomeAgentsProvider);
  }
}

class _SearchesTab extends ConsumerWidget {
  const _SearchesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searches = ref.watch(adminPopularSearchesProvider);
    return _AdminList(
      value: searches,
      onRetry: () => ref.invalidate(adminPopularSearchesProvider),
      onAdd: () => _editSearch(context, ref),
      empty: 'No uploaded searches. The home page uses real search activity.',
      itemCount: searches.asData?.value.length ?? 0,
      itemBuilder: (context, index) {
        final items = searches.requireValue;
        final term = items[index];
        return _Row(
          title: term.label,
          subtitle: '${term.query} · ${term.active ? 'Live' : 'Hidden'}',
          onEdit: () => _editSearch(context, ref, term),
          onUp: index == 0
              ? null
              : () => _shift(
                  () => ref.read(homeAdminRepositoryProvider).reorderSearches,
                  items.map((item) => item.id!).toList(),
                  index,
                  -1,
                  () => ref.invalidate(adminPopularSearchesProvider),
                ),
          onDown: index == items.length - 1
              ? null
              : () => _shift(
                  () => ref.read(homeAdminRepositoryProvider).reorderSearches,
                  items.map((item) => item.id!).toList(),
                  index,
                  1,
                  () => ref.invalidate(adminPopularSearchesProvider),
                ),
        );
      },
    );
  }
}

Future<void> _editSearch(
  BuildContext context,
  WidgetRef ref, [
  PopularSearch? term,
]) async {
  final label = TextEditingController(text: term?.label ?? '');
  final query = TextEditingController(text: term?.query ?? '');
  var active = term?.active ?? true;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return _Sheet(
        title: term == null ? 'New search' : 'Edit search',
        child: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: label,
                  decoration: const InputDecoration(labelText: 'Label'),
                ),
                TextField(
                  controller: query,
                  decoration: const InputDecoration(labelText: 'Search query'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Live'),
                  value: active,
                  onChanged: (value) => setState(() => active = value),
                ),
              ],
            );
          },
        ),
        onSave: () => Navigator.pop(context, true),
      );
    },
  );
  if (saved == true && context.mounted) {
    try {
      await ref.read(homeAdminRepositoryProvider).saveSearch(
        id: term?.id,
        label: label.text,
        query: query.text,
        active: active,
      );
      ref.invalidate(adminPopularSearchesProvider);
    } catch (error) {
      if (context.mounted) _showSaveError(context, error);
    }
  }
  label.dispose();
  query.dispose();
}

class _SubscribersTab extends ConsumerWidget {
  const _SubscribersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.watch(adminSubscribersProvider);
    return _AdminList(
      value: people,
      onRetry: () => ref.invalidate(adminSubscribersProvider),
      empty: 'No subscribers yet.',
      itemCount: people.asData?.value.length ?? 0,
      itemBuilder: (context, index) {
        final person = people.requireValue[index];
        return ListTile(
          title: Text(person.email),
          subtitle: Text(person.createdAt.toLocal().toString().split('.').first),
        );
      },
    );
  }
}

class _AdminList<T> extends StatelessWidget {
  const _AdminList({
    required this.value,
    required this.onRetry,
    required this.itemCount,
    required this.itemBuilder,
    this.onAdd,
    this.empty = 'Nothing here yet.',
  });

  final AsyncValue<List<T>> value;
  final VoidCallback onRetry;
  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final VoidCallback? onAdd;
  final String empty;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error.toString(), textAlign: TextAlign.center),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
      data: (_) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
          children: [
            if (onAdd != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ),
            if (itemCount == 0)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  empty,
                  style: TextStyle(color: TerravaColors.onSurfaceVariant),
                ),
              ),
            for (var index = 0; index < itemCount; index++)
              itemBuilder(context, index),
          ],
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.subtitle,
    required this.onEdit,
    this.onUp,
    this.onDown,
  });

  final String title;
  final String subtitle;
  final VoidCallback onEdit;
  final VoidCallback? onUp;
  final VoidCallback? onDown;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onEdit,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MiniButton(icon: Icons.arrow_upward, onTap: onUp),
          _MiniButton(icon: Icons.arrow_downward, onTap: onDown),
          IconButton(onPressed: onEdit, icon: const Icon(Icons.edit_outlined)),
        ],
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
      icon: Icon(icon, size: 18),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.title,
    required this.child,
    required this.onSave,
  });

  final String title;
  final Widget child;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            child,
            const SizedBox(height: 12),
            FilledButton(onPressed: onSave, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}

void _showSaveError(BuildContext context, Object error) {
  if (!context.mounted) return;
  final message = error is ApiException ? error.message : 'Could not save';
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

Future<void> _shift(
  Future<void> Function(List<String> ids) Function() reorder,
  List<String> ids,
  int index,
  int delta,
  VoidCallback refresh,
) async {
  final next = [...ids];
  final item = next.removeAt(index);
  next.insert(index + delta, item);
  await reorder()(next);
  refresh();
}

Future<String?> _uploadMedia(
  BuildContext context,
  WidgetRef ref, {
  bool video = false,
}) async {
  try {
    final picker = ImagePicker();
    final file = video
        ? await picker.pickVideo(source: ImageSource.gallery)
        : await picker.pickImage(
            source: ImageSource.gallery,
            imageQuality: 85,
          );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final media = ref.read(mediaRepositoryProvider);
    final auth = await media.fetchAuth();
    final uploaded = await media.uploadToImageKit(
      bytes: bytes,
      fileName: file.name,
      auth: auth,
    );
    return uploaded.url;
  } catch (error) {
    if (context.mounted) {
      final message = error is ApiException ? error.message : 'Upload failed';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
    return null;
  }
}
