import 'package:flutter/material.dart';

import '../../api/generated/gig_connect_api.dart';
import '../api/api_failure.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';
import 'gc_text_field.dart';

/// A chosen place: its name and where it is.
/// A place from the address search. [area] is the district students see before they are
/// accepted (browse-jobs minutes D2); null when the search gave none.
typedef ChosenPlace = ({
  String name,
  double latitude,
  double longitude,
  String? area,
});

/// The Location field of screen 22: type an address, press the search button, pick a
/// result. The search runs only when asked, as the map provider's rules require. A chosen
/// place becomes a card with a "Change" link (design/ui-rules.md, UI-08).
class PlaceSearchField extends StatefulWidget {
  const PlaceSearchField({
    super.key,
    required this.label,
    required this.search,
    required this.value,
    required this.onChanged,
    this.saved,
    this.errorText,
  });

  final String label;
  final Future<List<PlaceDto>> Function(String query) search;
  final ChosenPlace? value;

  /// Null when the user edits the text after choosing: the place must be picked again.
  final ValueChanged<ChosenPlace?> onChanged;

  /// The user's saved address, offered as "Use my saved address".
  final ChosenPlace? saved;
  final String? errorText;

  @override
  State<PlaceSearchField> createState() => _PlaceSearchFieldState();
}

class _PlaceSearchFieldState extends State<PlaceSearchField> {
  late final _text = TextEditingController(text: widget.value?.name ?? '');

  /// False shows the chosen place as a card; true shows the search field.
  late bool _editing = widget.value == null;
  List<PlaceDto>? _results;
  bool _searching = false;
  String? _failure;

  @override
  void didUpdateWidget(PlaceSearchField old) {
    super.didUpdateWidget(old);
    // A job that finishes loading sets the place from outside.
    final name = widget.value?.name;
    if (name != null && name != old.value?.name) {
      _text.text = name;
      _results = null;
      _editing = false;
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _text.text.trim();
    if (query.length < 3) {
      setState(() => _failure = 'Type at least 3 letters, then search.');
      return;
    }
    setState(() {
      _searching = true;
      _failure = null;
    });
    try {
      final results = await widget.search(query);
      if (!mounted) return;
      setState(() {
        _results = results;
        _failure = results.isEmpty
            ? 'No place found. Try the street or area name.'
            : null;
      });
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _failure = failure.message);
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _choose(ChosenPlace place) {
    _text.text = place.name;
    setState(() {
      _results = null;
      _failure = null;
      _editing = false;
    });
    widget.onChanged(place);
  }

  @override
  Widget build(BuildContext context) {
    final (value, saved, results) = (widget.value, widget.saved, _results);
    final error = _failure ?? widget.errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.label,
          style: context.text.label.copyWith(color: GcColors.textMuted),
        ),
        const SizedBox(height: GcSpace.s8),
        if (value != null && !_editing)
          _ChosenCard(
            place: value,
            onChange: () => setState(() => _editing = true),
          )
        else ...[
          TextField(
            controller: _text,
            textInputAction: TextInputAction.search,
            style: context.text.body,
            onChanged: (_) {
              if (widget.value != null) widget.onChanged(null);
            },
            onSubmitted: (_) => _search(),
            decoration: gcInputDecoration(
              context,
              hint: 'Street, building or area',
              prefix: const Icon(Icons.search, color: GcColors.textMuted),
              suffix: Padding(
                padding: const EdgeInsets.only(right: GcSpace.s8),
                child: Semantics(
                  button: true,
                  label: 'Search',
                  child: Material(
                    color: GcColors.surfaceInverse,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _searching ? null : _search,
                      child: SizedBox.square(
                        dimension: 40,
                        child: _searching
                            ? const Padding(
                                padding: EdgeInsets.all(GcSpace.s12),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: GcColors.textOnInverse,
                                ),
                              )
                            : const Icon(
                                Icons.arrow_forward,
                                color: GcColors.textOnInverse,
                                size: GcSpace.s24,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: GcSpace.s4),
              child: Text(
                error,
                style: context.text.label.copyWith(color: GcColors.danger),
              ),
            ),
          if ((results != null && results.isNotEmpty) || saved != null) ...[
            const SizedBox(height: GcSpace.s8),
            Material(
              color: GcColors.surface,
              borderRadius: BorderRadius.circular(GcRadius.r20),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final place in results ?? const <PlaceDto>[]) ...[
                    _ResultRow(
                      name: place.name,
                      onTap: () => _choose((
                        name: place.name,
                        latitude: place.latitude.toDouble(),
                        longitude: place.longitude.toDouble(),
                        area: place.area,
                      )),
                    ),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: GcColors.successSoft,
                    ),
                  ],
                  if (saved != null)
                    InkWell(
                      onTap: () => _choose(saved),
                      child: Padding(
                        padding: const EdgeInsets.all(GcSpace.s16),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.home_outlined,
                              color: GcColors.textMuted,
                            ),
                            const SizedBox(width: GcSpace.s12),
                            Expanded(
                              child: Text(
                                'Use my saved address',
                                style: context.text.bodySm.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              color: GcColors.textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (results != null && results.isNotEmpty) ...[
            const SizedBox(height: GcSpace.s4),
            // The map data's licence asks for this credit wherever results are shown.
            Text(
              'Search results © OpenStreetMap contributors',
              style: context.text.label.copyWith(color: GcColors.textMuted),
            ),
          ],
        ],
      ],
    );
  }
}

/// "Sunway University" and "5, Jalan Universiti, PJS 11, …" out of a long map address.
(String, String) _nameAndRest(String address) {
  final comma = address.indexOf(',');
  return comma < 0
      ? (address.trim(), '')
      : (
          address.substring(0, comma).trim(),
          address.substring(comma + 1).trim(),
        );
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.name, required this.onTap});
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (head, rest) = _nameAndRest(name);
    return Semantics(
      button: true,
      label: name,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(GcSpace.s16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.place_outlined, color: GcColors.link),
              const SizedBox(width: GcSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(head, style: context.text.button),
                    if (rest.isNotEmpty)
                      Text(
                        rest,
                        style: context.text.bodySm.copyWith(
                          color: GcColors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChosenCard extends StatelessWidget {
  const _ChosenCard({required this.place, required this.onChange});
  final ChosenPlace place;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final (head, rest) = _nameAndRest(place.name);
    return Container(
      padding: const EdgeInsets.all(GcSpace.s16),
      decoration: BoxDecoration(
        color: GcColors.surface,
        borderRadius: BorderRadius.circular(GcRadius.r20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: GcColors.successSoft,
              borderRadius: BorderRadius.circular(GcRadius.r12),
            ),
            child: const Icon(Icons.place, color: GcColors.successText),
          ),
          const SizedBox(width: GcSpace.s12),
          Expanded(
            child: Semantics(
              label: 'Location set: ${place.name}',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(head, style: context.text.button),
                  if (rest.isNotEmpty)
                    Text(
                      rest,
                      style: context.text.bodySm.copyWith(
                        color: GcColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
          TextButton(
            onPressed: onChange,
            child: Text(
              'Change',
              style: context.text.bodySm.copyWith(
                color: GcColors.link,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
