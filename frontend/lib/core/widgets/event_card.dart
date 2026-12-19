import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum EventCardVariant { featured, standard, compact, ticket }

class EventCard extends StatelessWidget {
  const EventCard({
    required this.title,
    super.key,
    this.variant = EventCardVariant.standard,
    this.category,
    this.location,
    this.startsAt,
    this.priceLabel,
    this.imageUrl,
    this.onTap,
    this.isBookmarked = false,
    this.onBookmarkTap,
  });

  final String title;
  final EventCardVariant variant;
  final String? category;
  final String? location;
  final DateTime? startsAt;
  final String? priceLabel;
  final String? imageUrl;
  final VoidCallback? onTap;
  final bool isBookmarked;
  final VoidCallback? onBookmarkTap;

  @override
  Widget build(BuildContext context) {
    switch (variant) {
      case EventCardVariant.featured:
        return _featuredCard(context);
      case EventCardVariant.standard:
        return _standardCard(context);
      case EventCardVariant.compact:
        return _compactCard(context);
      case EventCardVariant.ticket:
        return _ticketCard(context);
    }
  }

  Widget _featuredCard(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 168,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _EventImage(imageUrl: imageUrl),
                  if (category != null)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: _CategoryLabel(label: category!),
                    ),
                  if (onBookmarkTap != null)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton(
                        onPressed: onBookmarkTap,
                        tooltip: isBookmarked
                            ? 'Remove bookmark'
                            : 'Bookmark event',
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surface,
                        ),
                        icon: Icon(
                          isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: _EventDetails(
                title: title,
                dateLabel: _dateLabel(context),
                location: location,
                priceLabel: priceLabel,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _standardCard(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 96,
                  height: 104,
                  child: _EventImage(imageUrl: imageUrl),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _EventDetails(
                  title: title,
                  category: category,
                  dateLabel: _dateLabel(context),
                  location: location,
                  priceLabel: priceLabel,
                ),
              ),
              if (onBookmarkTap != null)
                IconButton(
                  onPressed: onBookmarkTap,
                  tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark event',
                  icon: Icon(
                    isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _compactCard(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.event_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _EventDetails(
                  title: title,
                  category: category,
                  dateLabel: _dateLabel(context),
                  location: location,
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ticketCard(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.confirmation_number_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _EventDetails(
                  title: title,
                  dateLabel: _dateLabel(context),
                  location: location,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                priceLabel ?? 'Ticket',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _dateLabel(BuildContext context) {
    if (startsAt == null) {
      return null;
    }
    final localDate = startsAt!.toLocal();
    final localizations = MaterialLocalizations.of(context);
    final date = localizations.formatMediumDate(localDate);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(localDate),
    );
    return '$date - $time';
  }
}

class _EventDetails extends StatelessWidget {
  const _EventDetails({
    required this.title,
    this.category,
    this.dateLabel,
    this.location,
    this.priceLabel,
  });

  final String title;
  final String? category;
  final String? dateLabel;
  final String? location;
  final String? priceLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (category != null) ...[
          Text(
            category!,
            style: AppTextStyles.caption.copyWith(color: AppColors.primary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
        ],
        Text(
          title,
          style: AppTextStyles.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (dateLabel != null || location != null) ...[
          const SizedBox(height: 6),
          if (dateLabel != null)
            _DetailLine(icon: Icons.schedule_outlined, text: dateLabel!),
          if (location != null)
            _DetailLine(icon: Icons.location_on_outlined, text: location!),
        ],
        if (priceLabel != null) ...[
          const SizedBox(height: 6),
          Text(
            priceLabel!,
            style: AppTextStyles.body.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryLabel extends StatelessWidget {
  const _CategoryLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EventImage extends StatelessWidget {
  const _EventImage({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return const _ImagePlaceholder();
    }
    return Image.network(
      imageUrl!,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const _ImagePlaceholder(),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.primaryLight,
      child: Center(
        child: Icon(
          Icons.event_outlined,
          size: 36,
          color: AppColors.primary.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}
