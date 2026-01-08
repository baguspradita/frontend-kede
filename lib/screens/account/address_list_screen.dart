import 'package:flutter/material.dart';
import '../../models/address_model.dart';
import '../../services/address_service.dart';

class AddressListScreen extends StatefulWidget {
  const AddressListScreen({Key? key}) : super(key: key);

  @override
  State<AddressListScreen> createState() => _AddressListScreenState();
}

class _AddressListScreenState extends State<AddressListScreen> {
  List<Address> _addresses = [];
  bool _loading = true;
  Set<int> _selectedIds = {};
  bool _autoOpenedAddForm = false;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    setState(() => _loading = true);
    final res = await AddressService.getAddresses();
    if (res['success'] == true && mounted) {
      setState(() {
        _addresses = res['data'] as List<Address>;
        _selectedIds = _addresses
            .where((addr) => addr.isSelected)
            .map((addr) => addr.id)
            .toSet();
        _loading = false;
      });

      // If user has no addresses, immediately show the add-address form.
      // Guarded to avoid repeatedly navigating.
      if (_addresses.isEmpty && !_autoOpenedAddForm && mounted) {
        _autoOpenedAddForm = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.pushNamed(context, '/add-address')
              .then((_) => _loadAddresses());
        });
      }
    } else {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Failed to load addresses')),
        );
      }
    }
  }

  Future<void> _toggleSelection(int id) async {
    final res = await AddressService.toggleSelectAddress(id);
    if (res['success'] == true) {
      await _loadAddresses();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selection updated')),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Failed to update')),
        );
      }
    }
  }

  Future<void> _bulkSelect(bool selected) async {
    if (_selectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No addresses selected')),
      );
      return;
    }

    final res = await AddressService.bulkSelectAddresses(
      addressIds: _selectedIds.toList(),
      selected: selected,
    );

    if (res['success'] == true) {
      await _loadAddresses();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(selected ? 'Addresses selected' : 'Addresses unselected')),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Failed to update')),
        );
      }
    }
  }

  Future<void> _deleteAddress(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Address'),
        content: const Text('Are you sure you want to delete this address?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final res = await AddressService.deleteAddress(id);
      if (res['success'] == true) {
        await _loadAddresses();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Address deleted')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res['message'] ?? 'Failed to delete')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Addresses'),
        actions: [
          if (_selectedIds.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'select') {
                  _bulkSelect(true);
                } else if (value == 'unselect') {
                  _bulkSelect(false);
                }
              },
              itemBuilder: (ctx) => [
                const PopupMenuItem(value: 'select', child: Text('Mark Selected')),
                const PopupMenuItem(value: 'unselect', child: Text('Mark Unselected')),
              ],
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _addresses.isEmpty
              ? const Center(child: Text('No addresses found'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _addresses.length,
                  itemBuilder: (ctx, i) {
                    final addr = _addresses[i];
                    final isChecked = _selectedIds.contains(addr.id);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: CheckboxListTile(
                        value: isChecked,
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedIds.add(addr.id);
                            } else {
                              _selectedIds.remove(addr.id);
                            }
                          });
                        },
                        title: Text(
                          addr.label,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('${addr.recipientName} • ${addr.phone}'),
                            Text(addr.fullAddress),
                            Text('${addr.city}, ${addr.province} ${addr.postalCode}'),
                            if (addr.isDefault)
                              const Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Chip(
                                  label: Text('Default', style: TextStyle(fontSize: 11)),
                                  padding: EdgeInsets.symmetric(horizontal: 4),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                            if (addr.isSelected)
                              const Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Chip(
                                  label: Text('Selected', style: TextStyle(fontSize: 11)),
                                  backgroundColor: Colors.green,
                                  labelStyle: TextStyle(color: Colors.white),
                                  padding: EdgeInsets.symmetric(horizontal: 4),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                          ],
                        ),
                        secondary: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'toggle') {
                              _toggleSelection(addr.id);
                            } else if (value == 'delete') {
                              _deleteAddress(addr.id);
                            }
                          },
                          itemBuilder: (ctx) => [
                            PopupMenuItem(
                              value: 'toggle',
                              child: Text(addr.isSelected ? 'Unselect' : 'Select'),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/add-address').then((_) => _loadAddresses());
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
