import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../models/item_report.dart';
import '../services/auth_service.dart';
import '../services/report_service.dart';

class ReportFormScreen extends StatefulWidget {
  final String type;
  final ItemReport? report;
  final String studentName;

  const ReportFormScreen({
    super.key,
    required this.type,
    required this.studentName,
    this.report,
  });

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  static const _categories = [
    'ID Card',
    'Wallet',
    'Books',
    'Mobile',
    'Keys',
    'Bottle',
    'Bag',
    'Clothing',
    'Other'
  ];
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  final _contact = TextEditingController();
  final _picker = ImagePicker();
  String _category = 'ID Card';
  DateTime _date = DateTime.now();
  XFile? _image;
  Uint8List? _imageBytes;
  bool _saving = false;

  bool get _editing => widget.report != null;

  @override
  void initState() {
    super.initState();
    final report = widget.report;
    if (report != null) {
      _title.text = report.title;
      _description.text = report.description;
      _location.text = report.location;
      _contact.text = report.contact;
      _category =
          _categories.contains(report.category) ? report.category : 'Other';
      _date = report.date;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _selectImage() async {
    try {
      final image = await _picker.pickImage(
          source: ImageSource.gallery, maxWidth: 1400, imageQuality: 82);
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (mounted) {
        setState(() {
          _image = image;
          _imageBytes = bytes;
        });
      }
    } on PlatformException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(error.message ?? 'Could not open the gallery.')),
        );
      }
    }
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
    );
    if (date != null && mounted) setState(() => _date = date);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = AuthService.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in again to publish.')),
      );
      return;
    }
    setState(() => _saving = true);
    final previous = widget.report;
    final report = ItemReport(
      id: previous?.id ?? '',
      ownerId: user.uid,
      ownerName: widget.studentName.isEmpty ? user.name : widget.studentName,
      title: _title.text.trim(),
      description: _description.text.trim(),
      category: _category,
      location: _location.text.trim(),
      type: previous?.type ?? widget.type,
      contact: _contact.text.trim(),
      date: _date,
      imageUrl: previous?.imageUrl,
      imagePath: previous?.imagePath,
    );
    try {
      await ReportService.saveReport(
        report: report,
        image: _image,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save report: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = widget.report?.imageUrl;
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Edit report' : 'Report ${widget.type} item'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              Text(
                _editing
                    ? 'Update the details so your campus has the latest information.'
                    : 'Share clear details to help your campus find the owner.',
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 18),
              InkWell(
                onTap: _selectImage,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  height: 165,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE0E6EF)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _imageBytes != null
                      ? Image.memory(_imageBytes!, fit: BoxFit.cover)
                      : imageUrl != null
                          ? Image.network(imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _imagePickerPlaceholder())
                          : _imagePickerPlaceholder(),
                ),
              ),
              const SizedBox(height: 18),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _title,
                      textCapitalization: TextCapitalization.sentences,
                      decoration:
                          const InputDecoration(labelText: 'Item name *'),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Enter the item name'
                              : null,
                    ),
                    const SizedBox(height: 13),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: _categories
                          .map((category) => DropdownMenuItem(
                              value: category, child: Text(category)))
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _category = value ?? _category),
                    ),
                    const SizedBox(height: 13),
                    TextFormField(
                      controller: _location,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                          labelText: widget.type == 'Lost'
                              ? 'Last seen at *'
                              : 'Found at *',
                          prefixIcon: const Icon(Icons.location_on_outlined)),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Enter a campus location'
                              : null,
                    ),
                    const SizedBox(height: 13),
                    TextFormField(
                      controller: _description,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                          labelText: 'Description',
                          hintText: 'Colour, brand or identifying details'),
                    ),
                    const SizedBox(height: 13),
                    InkWell(
                      onTap: _selectDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                            labelText: 'Date', prefixIcon: Icon(Icons.event)),
                        child:
                            Text('${_date.day}/${_date.month}/${_date.year}'),
                      ),
                    ),
                    const SizedBox(height: 13),
                    TextFormField(
                      controller: _contact,
                      keyboardType: TextInputType.text,
                      decoration: const InputDecoration(
                          labelText: 'Contact information *',
                          hintText: 'Phone or college email',
                          prefixIcon: Icon(Icons.contact_mail_outlined)),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Enter a way to contact you'
                              : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15)),
                icon: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.publish_outlined),
                label: Text(_editing ? 'Save changes' : 'Publish report'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imagePickerPlaceholder() => const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_photo_alternate_outlined,
              size: 38, color: Color(0xFF3157A4)),
          SizedBox(height: 8),
          Text('Add an item photo (optional)',
              style: TextStyle(color: Colors.black54)),
        ],
      );
}
