import 'package:flutter/material.dart';
import '../models/item.dart';
import '../services/firestore_service.dart';

class AddEditItemScreen extends StatefulWidget {
  final Item? item;
  const AddEditItemScreen({super.key, this.item});

  @override
  State<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends State<AddEditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();

  late String _name;
  late int _quantity;
  late double _price;
  late String _category;

  @override
  void initState() {
    super.initState();
    _name = widget.item?.name ?? '';
    _quantity = widget.item?.quantity ?? 0;
    _price = widget.item?.price ?? 0.0;
    _category = widget.item?.category ?? '';
  }

  void _saveItem() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final newItem = Item(
        id: widget.item?.id,
        name: _name,
        quantity: _quantity,
        price: _price,
        category: _category,
        createdAt: widget.item?.createdAt ?? DateTime.now(),
      );

      if (widget.item == null) {
        _firestoreService.addItem(newItem);
      } else {
        _firestoreService.updateItem(newItem);
      }

      Navigator.pop(context);
    }
  }

  void _deleteItem() async {
    if (widget.item?.id != null) {
      await _firestoreService.deleteItem(widget.item!.id!);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Add Item' : 'Edit Item'),
        actions: [
          if (widget.item != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteItem,
            )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter name' : null,
                onSaved: (value) => _name = value!,
              ),
              TextFormField(
                initialValue: _quantity.toString(),
                decoration: const InputDecoration(labelText: 'Quantity'),
                keyboardType: TextInputType.number,
                onSaved: (value) =>
                    _quantity = int.tryParse(value ?? '0') ?? 0,
              ),
              TextFormField(
                initialValue: _price.toString(),
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
                onSaved: (value) =>
                    _price = double.tryParse(value ?? '0') ?? 0.0,
              ),
              TextFormField(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                onSaved: (value) => _category = value!,
              ),
              if (widget.item != null) ...[
                const SizedBox(height: 16),
                Text(
                  'Created: ${widget.item!.createdAt.month}/${widget.item!.createdAt.day}/${widget.item!.createdAt.year} ${widget.item!.createdAt.hour.toString().padLeft(2, '0')}:${widget.item!.createdAt.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveItem,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
