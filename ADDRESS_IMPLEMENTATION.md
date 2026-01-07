# Address Management Implementation

## Overview
Added complete address saving and multi-selection functionality to the Flutter app with backend integration.

## Backend Changes (Already Completed)
- ✅ Migration: Added `is_selected` field to addresses table
- ✅ Model: Updated Address model with `is_selected` field
- ✅ Controller: Added bulk select and toggle select endpoints
- ✅ Routes: Registered new address selection endpoints

## Flutter Implementation

### 1. Models
**Created: `lib/models/address_model.dart`**
- Full Address model with all fields including `isSelected`
- JSON serialization/deserialization
- `copyWith` method for immutability

### 2. Services
**Updated: `lib/services/address_service.dart`**
- `getAddresses()` - Fetch all user addresses
- `createAddress()` - Create new address with `isSelected` support
- `updateAddress()` - Update existing address
- `deleteAddress()` - Delete address
- `toggleSelectAddress(id)` - Toggle single address selection
- `bulkSelectAddresses(ids, selected)` - Select/unselect multiple addresses
- `setDefaultAddress(id)` - Set default address

### 3. Screens

**Created: `lib/screens/account/address_list_screen.dart`**
- View all saved addresses
- Checkbox multi-select UI
- Bulk actions (select/unselect multiple)
- Individual address actions (toggle, delete)
- Visual indicators for default and selected addresses
- Floating action button to add new address

**Created: `lib/screens/account/add_address_screen.dart`**
- Form to add new address with validation
- All required fields: label, recipient, phone, address, city, province, postal code
- Switches for "Set as default" and "Mark as selected"
- Save and navigate back

**Updated: `lib/screens/account/profile_screen.dart`**
- Added "Manage Addresses" button to navigate to address list

**Updated: `lib/screens/cart/checkout_screen.dart`**
- When creating address during checkout, automatically mark it as selected (`isSelected: true`)

### 4. Navigation
**Updated: `lib/main.dart`**
- Added route `/addresses` → AddressListScreen
- Added route `/add-address` → AddAddressScreen

## How to Use

### 1. Run Backend Migration
```powershell
cd restapi-kede
php artisan migrate
```

### 2. Access Address Management
From the app:
1. Go to Profile screen
2. Tap "Manage Addresses" button
3. View all addresses with selection status
4. Tap "+" button to add new address

### 3. Multi-Select Workflow
1. In Address List screen, tap checkboxes to select multiple addresses
2. Use top-right menu to:
   - Mark Selected (bulk select)
   - Mark Unselected (bulk unselect)
3. Or use individual address menu to toggle/delete

### 4. Form Features
When adding/editing an address:
- Fill in all required fields
- Toggle "Set as default address" for single default
- Toggle "Mark as selected" for multi-selection
- During checkout, addresses are auto-selected

## API Endpoints Used
- GET `/api/addresses` - List all addresses
- POST `/api/addresses` - Create address
- PUT `/api/addresses/{id}` - Update address
- DELETE `/api/addresses/{id}` - Delete address
- PUT `/api/addresses/{id}/select` - Toggle single selection
- POST `/api/addresses/select` - Bulk select/unselect
- PUT `/api/addresses/{id}/default` - Set default

## Key Features
✅ Save addresses from form with validation
✅ View all saved addresses
✅ Multi-select with checkbox UI
✅ Bulk operations for selected addresses
✅ Individual toggle/delete actions
✅ Default address indicator (single selection)
✅ Selected address indicator (multi-selection)
✅ Auto-select during checkout
✅ No breaking changes to existing code

## Notes
- `is_default` remains single-selection (only one default address)
- `is_selected` supports multiple selections
- All address operations require authentication
- Changes are persisted to backend database
