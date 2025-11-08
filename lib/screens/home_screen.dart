import 'package:flutter/material.dart';
import '../models/item.dart';
import '../services/firestore_service.dart';
import 'add_edit_item.dart';

class InventoryHomeScreen extends StatefulWidget {
  const InventoryHomeScreen({super.key});

  @override
  State<InventoryHomeScreen> createState() => _InventoryHomeScreenState();
}

class _InventoryHomeScreenState extends State<InventoryHomeScreen> {
  final firestoreService = FirestoreService();
  String searchQuery = '';
  String selectedCategory = 'All';

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventory')),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by name...',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() => searchQuery = value.toLowerCase());
              },
            ),
          ),

          // Category Filter Dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: StreamBuilder<List<Item>>(
              stream: firestoreService.getItemsStream(),
              builder: (context, snapshot) {
                final categories = ['All'];
                if (snapshot.hasData) {
                  for (var item in snapshot.data!) {
                    if (!categories.contains(item.category)) {
                      categories.add(item.category);
                    }
                  }
                }

                return DropdownButton<String>(
                  value: selectedCategory,
                  items: categories
                      .map((cat) =>
                          DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                  onChanged: (value) {
                    setState(() => selectedCategory = value!);
                  },
                );
              },
            ),
          ),

          // Item List
          Expanded(
            child: StreamBuilder<List<Item>>(
              stream: firestoreService.getItemsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return const Center(child: Text('Error loading data'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No items yet.'));
                }

                final items = snapshot.data!
                    .where((item) =>
                        item.name.toLowerCase().contains(searchQuery) &&
                        (selectedCategory == 'All' ||
                            item.category == selectedCategory))
                    .toList();

                if (items.isEmpty) {
                  return const Center(child: Text('No results found.'));
                }

                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Dismissible(
                      key: Key(item.id ?? index.toString()),
                      background: Container(color: Colors.red),
                      onDismissed: (_) => firestoreService.deleteItem(item.id!),
                      child: ListTile(
                        title: Text(item.name),
                        subtitle: Text(
                            'Qty: ${item.quantity} | \$${item.price.toStringAsFixed(2)} | ${_formatDate(item.createdAt)}'),
                        trailing: Text(item.category),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  AddEditItemScreen(item: item),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddEditItemScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
