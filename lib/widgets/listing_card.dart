import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../core/utils/image_urls.dart';
import '../models/listing_models.dart';
import 'state_views.dart';

class ListingCard extends StatelessWidget {
  final ListingModel listing;
  final VoidCallback onTap;
  final bool? isFavorite;
  final bool isFavoriteBusy;
  final VoidCallback? onFavoriteTap;
  final Widget? footer;
  final bool showStatusBadge;
  final double bottomMargin;

  const ListingCard({
    super.key,
    required this.listing,
    required this.onTap,
    this.isFavorite,
    this.isFavoriteBusy = false,
    this.onFavoriteTap,
    this.footer,
    this.showStatusBadge = false,
    this.bottomMargin = 14,
  });

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PUBLISHED':
        return AppBrand.green;
      case 'PENDING_REVIEW':
        return Colors.orange.shade800;
      case 'REJECTED':
        return Colors.red.shade700;
      case 'SOLD':
      case 'RENTED':
        return Colors.blueGrey.shade700;
      case 'CLOSED':
      case 'HIDDEN':
        return Colors.grey.shade700;
      default:
        return Colors.blue.shade700;
    }
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey.shade200,
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppBrand.green,
        ),
      ),
    );
  }

  Widget _buildError() {
    return Container(
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: const Icon(
        Icons.broken_image_outlined,
        size: 40,
        color: Colors.grey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rawImageUrl = listing.mainImageUrl?.trim();
    final hasImage = rawImageUrl != null && rawImageUrl.isNotEmpty;
    final resolvedImageUrl =
        hasImage ? iskanImageUrl(rawImageUrl, width: 600) : null;

    return Card(
      margin: EdgeInsets.only(bottom: bottomMargin),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: resolvedImageUrl != null
                      ? (kIsWeb
                      ? Image.network(
                    resolvedImageUrl,
                    key: ValueKey(resolvedImageUrl),
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return _buildPlaceholder();
                    },
                    errorBuilder: (context, error, stackTrace) => _buildError(),
                  )
                      : CachedNetworkImage(
                    key: ValueKey(resolvedImageUrl),
                    imageUrl: resolvedImageUrl,
                    memCacheWidth: 600,
                    fadeInDuration: const Duration(milliseconds: 150),
                    fadeOutDuration: const Duration(milliseconds: 100),
                    fit: BoxFit.cover,
                    placeholder: (_, _) => _buildPlaceholder(),
                    errorWidget: (_, _, _) => _buildError(),
                  ))
                      : Container(
                    color: AppBrand.greenLight,
                    child: const Icon(
                      Icons.home_work_outlined,
                      size: 48,
                      color: AppBrand.green,
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 10,
                  start: 10,
                  child: Wrap(
                    spacing: 6,
                    children: [
                      _ChipBadge(
                        label: ListingModel.listingTypeLabel(listing.listingType),
                        color: AppBrand.green,
                      ),
                      _ChipBadge(
                        label:
                        ListingModel.propertyTypeLabel(listing.propertyType),
                        color: Colors.black87,
                      ),
                      if (showStatusBadge)
                        _ChipBadge(
                          label: ListingModel.statusLabel(listing.status),
                          color: _statusColor(listing.status),
                        ),
                      if (listing.isAvailable == false)
                        _ChipBadge(
                          label: 'غير متاح حالياً',
                          color: Colors.red.shade700,
                        ),
                    ],
                  ),
                ),
                if (onFavoriteTap != null)
                  PositionedDirectional(
                    top: 6,
                    end: 6,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: isFavoriteBusy ? null : onFavoriteTap,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: isFavoriteBusy
                              ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppBrand.green,
                            ),
                          )
                              : Icon(
                            isFavorite == true
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: isFavorite == true
                                ? Colors.red
                                : Colors.black54,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          listing.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        listing.formattedPrice,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppBrand.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Colors.black54,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          listing.locationText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      _MetaItem(
                        icon: Icons.square_foot,
                        label: listing.formattedArea,
                      ),
                      if (listing.rooms != null)
                        _MetaItem(
                          icon: Icons.bed_outlined,
                          label: '${listing.rooms} غرف',
                        ),
                      if (listing.bathrooms != null)
                        _MetaItem(
                          icon: Icons.bathtub_outlined,
                          label: '${listing.bathrooms} حمام',
                        ),
                      if (listing.floor != null)
                        _MetaItem(
                          icon: Icons.layers_outlined,
                          label: 'طابق ${listing.floor}',
                        ),
                    ],
                  ),
                  if (footer != null) ...[
                    const SizedBox(height: 10),
                    footer!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChipBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _ChipBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Colors.black54),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: Colors.black87),
        ),
      ],
    );
  }
}
