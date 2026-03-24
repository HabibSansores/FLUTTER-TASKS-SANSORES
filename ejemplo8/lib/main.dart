import 'package:flutter/material.dart';

void main() {
  runApp(
    const MaterialApp(
      home: ExampleDragAndDrop(),
      debugShowCheckedModeBanner: false,
    ),
  );
}

const _urlPrefix =
    'https://docs.flutter.dev/assets/images/exercise/effects/split-check';

const List<Item> _items = [
  Item(
    name: 'Spinach Pizza',
    totalPriceCents: 1299,
    uid: '1',
    imageProvider: NetworkImage('$_urlPrefix/Food1.jpg'),
  ),
  Item(
    name: 'Veggie Delight',
    totalPriceCents: 799,
    uid: '2',
    imageProvider: NetworkImage('$_urlPrefix/Food2.jpg'),
  ),
  Item(
    name: 'Chicken Parmesan',
    totalPriceCents: 1499,
    uid: '3',
    imageProvider: NetworkImage('$_urlPrefix/Food3.jpg'),
  ),
];

class ExampleDragAndDrop extends StatefulWidget {
  const ExampleDragAndDrop({super.key});

  @override
  State<ExampleDragAndDrop> createState() => _ExampleDragAndDropState();
}

class _ExampleDragAndDropState extends State<ExampleDragAndDrop> {
  final List<Customer> _people = [
    Customer(
      name: 'Makayla',
      imageProvider: const NetworkImage('$_urlPrefix/Avatar1.jpg'),
    ),
    Customer(
      name: 'Nathan',
      imageProvider: const NetworkImage('$_urlPrefix/Avatar2.jpg'),
    ),
    Customer(
      name: 'Emilio',
      imageProvider: const NetworkImage('$_urlPrefix/Avatar3.jpg'),
    ),
  ];

  void _itemDroppedOnCustomerCart({
    required Item item,
    required Customer customer,
  }) {
    setState(() {
      customer.items.add(item);
    });
  }

  // --- NUEVA FUNCIONALIDAD: Calcular total de todos ---
  String get _grandTotal {
    int total = 0;
    for (var person in _people) {
      total += person.items.fold(0, (sum, item) => sum + item.totalPriceCents);
    }
    return '\$${(total / 100.0).toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: _buildAppBar(),
      body: _buildContent(),
      // Botón flotante para ver el total general
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Total de la mesa: $_grandTotal'),
              backgroundColor: const Color(0xFFF64209),
            ),
          );
        },
        label: Text('Total: $_grandTotal'),
        icon: const Icon(Icons.receipt_long),
        backgroundColor: const Color(0xFFF64209),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Order Food',
        style: TextStyle(
          fontSize: 28,
          color: Color(0xFFF64209),
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: const Color(0xFFF7F7F7),
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.grey),
          onPressed: () =>
              setState(() => _people.forEach((p) => p.items.clear())),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        Expanded(child: _buildMenuList()),
        const Divider(height: 1),
        _buildPeopleRow(),
      ],
    );
  }

  Widget _buildMenuList() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _buildMenuItem(item: _items[index]),
    );
  }

  Widget _buildMenuItem({required Item item}) {
    return LongPressDraggable<Item>(
      data: item,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: DraggingListItem(photoProvider: item.imageProvider),
      // --- MEJORA: El ítem original se vuelve gris cuando se arrastra ---
      childWhenDragging: Opacity(
        opacity: 0.4,
        child: MenuListItem(
          name: item.name,
          price: item.formattedTotalItemPrice,
          photoProvider: item.imageProvider,
        ),
      ),
      child: MenuListItem(
        name: item.name,
        price: item.formattedTotalItemPrice,
        photoProvider: item.imageProvider,
      ),
    );
  }

  Widget _buildPeopleRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
      child: Row(children: _people.map(_buildPersonWithDropZone).toList()),
    );
  }

  Widget _buildPersonWithDropZone(Customer customer) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: DragTarget<Item>(
          builder: (context, candidateItems, rejectedItems) {
            return GestureDetector(
              // --- NUEVA FUNCIONALIDAD: Ver y borrar items al tocar el cliente ---
              onTap: () => _showCustomerItems(customer),
              child: CustomerCart(
                hasItems: customer.items.isNotEmpty,
                highlighted: candidateItems.isNotEmpty,
                customer: customer,
              ),
            );
          },
          onAcceptWithDetails: (details) => _itemDroppedOnCustomerCart(
            item: details.data,
            customer: customer,
          ),
        ),
      ),
    );
  }

  void _showCustomerItems(Customer customer) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Items de ${customer.name}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (customer.items.isEmpty)
                    const Text('Sin productos todavía'),
                  ...customer.items.map(
                    (item) => ListTile(
                      leading: CircleAvatar(
                        backgroundImage: item.imageProvider,
                      ),
                      title: Text(item.name),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () {
                          setState(() => customer.items.remove(item));
                          setModalState(() {}); // Actualiza el modal
                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// Clases de soporte (He simplificado un poco los estilos para mayor legibilidad)

class CustomerCart extends StatelessWidget {
  const CustomerCart({
    super.key,
    required this.customer,
    this.highlighted = false,
    this.hasItems = false,
  });
  final Customer customer;
  final bool highlighted;
  final bool hasItems;

  @override
  Widget build(BuildContext context) {
    final textColor = highlighted ? Colors.white : Colors.black;
    return Transform.scale(
      scale: highlighted ? 1.05 : 1.0,
      child: Material(
        elevation: highlighted ? 8 : 2,
        borderRadius: BorderRadius.circular(16),
        color: highlighted ? const Color(0xFFF64209) : Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              CircleAvatar(radius: 25, backgroundImage: customer.imageProvider),
              const SizedBox(height: 8),
              Text(
                customer.name,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              if (hasItems) ...[
                Text(
                  customer.formattedTotalItemPrice,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${customer.items.length} items',
                  style: TextStyle(color: textColor, fontSize: 10),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class MenuListItem extends StatelessWidget {
  const MenuListItem({
    super.key,
    required this.name,
    required this.price,
    required this.photoProvider,
  });
  final String name, price;
  final ImageProvider photoProvider;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image(
            image: photoProvider,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
          ),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          price,
          style: const TextStyle(
            color: Color(0xFFF64209),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class DraggingListItem extends StatelessWidget {
  const DraggingListItem({super.key, required this.photoProvider});
  final ImageProvider photoProvider;

  @override
  Widget build(BuildContext context) {
    return FractionalTranslation(
      translation: const Offset(-0.5, -0.5),
      child: Material(
        elevation: 10,
        shape: const CircleBorder(),
        child: CircleAvatar(radius: 40, backgroundImage: photoProvider),
      ),
    );
  }
}

class Item {
  const Item({
    required this.totalPriceCents,
    required this.name,
    required this.uid,
    required this.imageProvider,
  });
  final int totalPriceCents;
  final String name, uid;
  final ImageProvider imageProvider;
  String get formattedTotalItemPrice =>
      '\$${(totalPriceCents / 100.0).toStringAsFixed(2)}';
}

class Customer {
  Customer({required this.name, required this.imageProvider, List<Item>? items})
    : items = items ?? [];
  final String name;
  final ImageProvider imageProvider;
  final List<Item> items;
  String get formattedTotalItemPrice {
    final total = items.fold<int>(
      0,
      (prev, item) => prev + item.totalPriceCents,
    );
    return '\$${(total / 100.0).toStringAsFixed(2)}';
  }
}
