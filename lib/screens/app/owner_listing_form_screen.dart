import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:iskan_project/core/utils/image_urls.dart';
import 'package:iskan_project/models/listing_models.dart';
import 'package:iskan_project/providers/locations_provider.dart';
import 'package:iskan_project/providers/owner_listings_provider.dart';
import 'package:iskan_project/widgets/state_views.dart';

class OwnerListingFormScreen extends StatefulWidget {
  final ListingModel? existing;

  const OwnerListingFormScreen({super.key, this.existing});

  @override
  State<OwnerListingFormScreen> createState() => _OwnerListingFormScreenState();
}

class _OwnerListingFormScreenState extends State<OwnerListingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _priceController;
  late final TextEditingController _areaSqmController;
  late final TextEditingController _addressController;
  late final TextEditingController _roomsController;
  late final TextEditingController _bathroomsController;
  late final TextEditingController _floorController;

  late String _propertyType;
  late String _listingType;
  late String _currency;
  String? _condition;
  String? _governorateId;
  String? _areaId;

  ListingModel? _current;
  bool _hasChanges = false;

  bool get _isEditing => _current != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _current = e;

    _titleController = TextEditingController(text: e?.title ?? '');
    _descController = TextEditingController(text: e?.description ?? '');
    _priceController = TextEditingController(text: e?.price ?? '');
    _areaSqmController = TextEditingController(text: e?.areaSqm ?? '');
    _addressController = TextEditingController(text: e?.detailedAddress ?? '');
    _roomsController =
        TextEditingController(text: e?.rooms?.toString() ?? '');
    _bathroomsController =
        TextEditingController(text: e?.bathrooms?.toString() ?? '');
    _floorController =
        TextEditingController(text: e?.floor?.toString() ?? '');

    _propertyType = e?.propertyType.isNotEmpty == true
        ? e!.propertyType
        : 'APARTMENT';
    _listingType =
        e?.listingType.isNotEmpty == true ? e!.listingType : 'SALE';
    _currency = e?.currency.isNotEmpty == true ? e!.currency : 'ILS';
    _condition = e?.condition;
    _governorateId = e?.area?.governorateId;
    _areaId = e?.areaId.isNotEmpty == true ? e!.areaId : null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final loc = context.read<LocationsProvider>();
      loc.loadGovernorates();
      if (_governorateId != null && _governorateId!.isNotEmpty) {
        loc.loadAreas(_governorateId!);
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _areaSqmController.dispose();
    _addressController.dispose();
    _roomsController.dispose();
    _bathroomsController.dispose();
    _floorController.dispose();
    super.dispose();
  }

  int? _parseOptionalInt(TextEditingController c) {
    final t = c.text.trim();
    if (t.isEmpty) return null;
    return int.tryParse(t);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_areaId == null || _areaId!.isEmpty) {
      _showSnack('يرجى اختيار المحافظة والمنطقة.', Colors.red);
      return;
    }

    final payload = ListingUpsertPayload(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      propertyType: _propertyType,
      listingType: _listingType,
      price: num.parse(_priceController.text.trim()),
      currency: _currency,
      areaSqm: num.parse(_areaSqmController.text.trim()),
      areaId: _areaId!,
      detailedAddress: _addressController.text.trim(),
      rooms: _parseOptionalInt(_roomsController),
      bathrooms: _parseOptionalInt(_bathroomsController),
      floor: _parseOptionalInt(_floorController),
      condition: _condition,
    );

    final provider = context.read<OwnerListingsProvider>();
    ListingModel? saved;
    if (_isEditing) {
      saved = await provider.updateListing(
        _current!.id,
        payload.toJson(includeNullables: true),
      );
    } else {
      saved = await provider.createListing(payload);
    }

    if (!mounted) return;

    if (saved != null) {
      setState(() {
        _current = saved;
        _hasChanges = true;
      });
      _showSnack(
        _isEditing && widget.existing != null
            ? 'تم حفظ التعديلات. (الإعلانات المنشورة تعود للمراجعة عند التعديل)'
            : 'تم إنشاء المسودة بنجاح. يمكنك الآن إضافة الصور أو إرسالها للمراجعة.',
        AppBrand.green,
      );
    } else {
      _showSnack(provider.actionError ?? 'تعذر حفظ الإعلان.', Colors.red);
    }
  }

  Future<void> _pickAndUploadImage() async {
    final listing = _current;
    if (listing == null) return;

    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null || !mounted) return;

    final bytes = await file.readAsBytes();
    if (!mounted) return;
    final filename = file.name.isNotEmpty ? file.name : 'listing_image.jpg';

    final provider = context.read<OwnerListingsProvider>();
    final img = await provider.uploadImage(
      listingId: listing.id,
      bytes: bytes,
      filename: filename,
    );
    if (!mounted) return;

    if (img != null) {
      final refreshed = await provider.refreshListing(listing.id);
      if (!mounted) return;
      if (refreshed != null) {
        setState(() {
          _current = refreshed;
          _hasChanges = true;
        });
      }
      _showSnack('تم رفع الصورة بنجاح.', AppBrand.green);
    } else {
      _showSnack(provider.actionError ?? 'تعذر رفع الصورة.', Colors.red);
    }
  }

  Future<void> _deleteImage(ListingImageModel img) async {
    final listing = _current;
    if (listing == null) return;

    final provider = context.read<OwnerListingsProvider>();
    final updated = await provider.deleteImage(listing.id, img.id);
    if (!mounted) return;
    if (updated != null) {
      setState(() {
        _current = updated;
        _hasChanges = true;
      });
      _showSnack('تم حذف الصورة.', AppBrand.green);
    } else {
      _showSnack(provider.actionError ?? 'تعذر حذف الصورة.', Colors.red);
    }
  }

  Future<void> _setMainImage(ListingImageModel img) async {
    final listing = _current;
    if (listing == null) return;

    final provider = context.read<OwnerListingsProvider>();
    final updated = await provider.setMainImage(listing.id, img.id);
    if (!mounted) return;
    if (updated != null) {
      setState(() {
        _current = updated;
        _hasChanges = true;
      });
      _showSnack('تم تعيين الصورة الرئيسية.', AppBrand.green);
    } else {
      _showSnack(provider.actionError ?? 'تعذر تحديث الصورة الرئيسية.', Colors.red);
    }
  }

  void _showSnack(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocationsProvider>();
    final owner = context.watch<OwnerListingsProvider>();
    final areas = loc.areasFor(_governorateId);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _hasChanges);
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: Text(
              widget.existing == null ? 'إضافة عقار جديد' : 'تعديل العقار',
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            iconTheme: const IconThemeData(color: Colors.black),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context, _hasChanges),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      maxLength: 191,
                      decoration: const InputDecoration(
                        labelText: 'عنوان الإعلان *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        if (t.isEmpty) return 'أدخل عنوان الإعلان';
                        if (t.length > 191) {
                          return 'العنوان يجب ألا يتجاوز 191 حرفاً';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descController,
                      maxLines: 4,
                      maxLength: 5000,
                      decoration: const InputDecoration(
                        labelText: 'الوصف التفصيلي *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        if (t.isEmpty) return 'أدخل وصف العقار';
                        if (t.length > 5000) {
                          return 'الوصف يجب ألا يتجاوز 5000 حرف';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _listingType,
                            decoration: const InputDecoration(
                              labelText: 'نوع العرض *',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                  value: 'SALE', child: Text('للبيع')),
                              DropdownMenuItem(
                                  value: 'RENT', child: Text('للإيجار')),
                            ],
                            onChanged: (v) =>
                                setState(() => _listingType = v ?? 'SALE'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _propertyType,
                            decoration: const InputDecoration(
                              labelText: 'نوع العقار *',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                  value: 'APARTMENT', child: Text('شقة')),
                              DropdownMenuItem(
                                  value: 'HOUSE', child: Text('منزل')),
                              DropdownMenuItem(
                                  value: 'LAND', child: Text('أرض')),
                            ],
                            onChanged: (v) => setState(
                                () => _propertyType = v ?? 'APARTMENT'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _priceController,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'السعر *',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                              final n = num.tryParse(v?.trim() ?? '');
                              if (n == null || n < 0.01 || n > 9999999999.99) {
                                return 'أدخل سعراً صالحاً (أكبر من 0)';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _currency,
                            decoration: const InputDecoration(
                              labelText: 'العملة *',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                  value: 'ILS', child: Text('شيكل')),
                              DropdownMenuItem(
                                  value: 'USD', child: Text('دولار')),
                            ],
                            onChanged: (v) =>
                                setState(() => _currency = v ?? 'ILS'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _areaSqmController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'المساحة بالمتر المربع (م²) *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final n = num.tryParse(v?.trim() ?? '');
                        if (n == null || n < 0.01 || n > 99999999.99) {
                          return 'أدخل مساحة صالحة (أكبر من 0)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      initialValue: loc.governorates
                              .any((g) => g.id == _governorateId)
                          ? _governorateId
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'المحافظة *',
                        border: OutlineInputBorder(),
                      ),
                      items: loc.governorates
                          .map(
                            (g) => DropdownMenuItem<String?>(
                              value: g.id,
                              child: Text(g.nameAr),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        setState(() {
                          _governorateId = v;
                          _areaId = null;
                        });
                        if (v != null) {
                          context.read<LocationsProvider>().loadAreas(v);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      initialValue:
                          areas.any((a) => a.id == _areaId) ? _areaId : null,
                      decoration: InputDecoration(
                        labelText: loc.isLoadingAreas(_governorateId)
                            ? 'جاري تحميل المناطق...'
                            : 'المنطقة *',
                        border: const OutlineInputBorder(),
                      ),
                      items: areas
                          .map(
                            (a) => DropdownMenuItem<String?>(
                              value: a.id,
                              child: Text(a.nameAr),
                            ),
                          )
                          .toList(),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'اختر المنطقة' : null,
                      onChanged: _governorateId == null
                          ? null
                          : (v) => setState(() => _areaId = v),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _addressController,
                      maxLength: 1000,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'العنوان التفصيلي (خاص بالمالك) *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        if (t.isEmpty) return 'أدخل العنوان التفصيلي';
                        if (t.length > 1000) {
                          return 'العنوان يجب ألا يتجاوز 1000 حرف';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _roomsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'الغرف',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                              final t = v?.trim() ?? '';
                              if (t.isEmpty) return null;
                              final n = int.tryParse(t);
                              if (n == null || n < 0 || n > 1000) {
                                return '0 - 1000';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _bathroomsController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'الحمامات',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                              final t = v?.trim() ?? '';
                              if (t.isEmpty) return null;
                              final n = int.tryParse(t);
                              if (n == null || n < 0 || n > 1000) {
                                return '0 - 1000';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _floorController,
                            keyboardType: const TextInputType.numberWithOptions(
                                signed: true),
                            decoration: const InputDecoration(
                              labelText: 'الطابق',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                              final t = v?.trim() ?? '';
                              if (t.isEmpty) return null;
                              final n = int.tryParse(t);
                              if (n == null || n < -100 || n > 1000) {
                                return '-100 - 1000';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      initialValue: _condition,
                      decoration: const InputDecoration(
                        labelText: 'حالة العقار (اختياري)',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('غير محدد')),
                        DropdownMenuItem(value: 'NEW', child: Text('جديد')),
                        DropdownMenuItem(value: 'USED', child: Text('مستعمل')),
                        DropdownMenuItem(
                          value: 'NEEDS_MAINTENANCE',
                          child: Text('يحتاج صيانة'),
                        ),
                      ],
                      onChanged: (v) => setState(() => _condition = v),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 50,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppBrand.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: owner.isSubmitting ? null : _save,
                        child: owner.isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Text(
                                _isEditing ? 'حفظ التعديلات' : 'حفظ كمسودة',
                                style: const TextStyle(fontSize: 16),
                              ),
                      ),
                    ),
                    if (_current != null) ...[
                      const Divider(height: 36),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'صور العقار',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: owner.isSubmitting
                                ? null
                                : _pickAndUploadImage,
                            icon: const Icon(Icons.add_a_photo_outlined),
                            label: const Text('رفع صورة'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (_current!.images.isEmpty)
                        const Text(
                          'لا توجد صور مرفوعة بعد.',
                          style: TextStyle(color: Colors.black54),
                        )
                      else
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _current!.images.asMap().entries.map((e) {
                            final idx = e.key;
                            final img = e.value;
                            final isMain = idx == 0;
                            final thumbUrl = iskanImageUrl(
                              img.url,
                              width: 300,
                            );
                            final placeholder = Container(
                              width: 112,
                              height: 84,
                              color: Colors.grey.shade200,
                            );
                            final errorFallback = Container(
                              width: 112,
                              height: 84,
                              color: Colors.grey.shade200,
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.broken_image_outlined,
                                size: 24,
                                color: Colors.grey,
                              ),
                            );
                            return SizedBox(
                              width: 112,
                              child: Column(
                                children: [
                                  Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: kIsWeb
                                            ? Image.network(
                                                thumbUrl,
                                                key: ValueKey(thumbUrl),
                                                width: 112,
                                                height: 84,
                                                fit: BoxFit.cover,
                                                gaplessPlayback: true,
                                                loadingBuilder: (
                                                  context,
                                                  child,
                                                  progress,
                                                ) {
                                                  if (progress == null) {
                                                    return child;
                                                  }
                                                  return placeholder;
                                                },
                                                errorBuilder: (
                                                  context,
                                                  error,
                                                  stackTrace,
                                                ) =>
                                                    errorFallback,
                                              )
                                            : CachedNetworkImage(
                                                key: ValueKey(thumbUrl),
                                                imageUrl: thumbUrl,
                                                memCacheWidth: 300,
                                                fadeInDuration: const Duration(
                                                  milliseconds: 150,
                                                ),
                                                fadeOutDuration: const Duration(
                                                  milliseconds: 100,
                                                ),
                                                width: 112,
                                                height: 84,
                                                fit: BoxFit.cover,
                                                placeholder: (_, _) =>
                                                    placeholder,
                                                errorWidget: (_, _, _) =>
                                                    errorFallback,
                                              ),
                                      ),
                                      if (isMain)
                                        PositionedDirectional(
                                          top: 4,
                                          start: 4,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppBrand.green,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: const Text(
                                              'رئيسية',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      if (!isMain)
                                        IconButton(
                                          iconSize: 18,
                                          tooltip: 'تعيين كرئيسية',
                                          onPressed: owner.isSubmitting
                                              ? null
                                              : () => _setMainImage(img),
                                          icon: const Icon(
                                            Icons.star_border,
                                            color: AppBrand.green,
                                          ),
                                        ),
                                      IconButton(
                                        iconSize: 18,
                                        tooltip: 'حذف الصورة',
                                        onPressed: owner.isSubmitting
                                            ? null
                                            : () => _deleteImage(img),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
  ),
);
  }
}
