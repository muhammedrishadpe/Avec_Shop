import '../providers/product.dart';

/// Sample products used in demo mode (no backend configured).
///
/// Products without an image get a tinted tile with their initial, so the
/// catalogue still looks finished when a picture is missing or offline.
List<Product> seedProducts() => [
      Product(
        id: 'p1',
        title: 'Cast iron pan',
        description:
            'A 26 cm skillet that goes from the hob straight into the oven. '
            'Heavy, even heat and it only gets better with use.',
        price: 49.99,
        imageUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/1/14/Cast-Iron-Pan.jpg/1024px-Cast-Iron-Pan.jpg',
      ),
      Product(
        id: 'p2',
        title: 'Wool trousers',
        description:
            'Straight-leg trousers in a soft wool blend. Sharp enough for the '
            'office, comfortable enough for the train home.',
        price: 59.99,
        imageUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e8/Trousers%2C_dress_%28AM_1960.022-8%29.jpg/512px-Trousers%2C_dress_%28AM_1960.022-8%29.jpg',
      ),
      Product(
        id: 'p3',
        title: 'Yellow scarf',
        description:
            'Long, warm and a little bit loud. Knitted from a cotton and '
            'cashmere mix for grey winter mornings.',
        price: 19.99,
        imageUrl:
            'https://live.staticflickr.com/4043/4438260868_cc79b3369d_z.jpg',
      ),
      Product(
        id: 'p4',
        title: 'White oxford shirt',
        description:
            'A classic button-down in heavy oxford cotton. Washes well, '
            'irons easily and works with almost everything.',
        price: 29.99,
        imageUrl: '',
      ),
      Product(
        id: 'p5',
        title: 'Stoneware mug',
        description:
            'Hand-glazed 350 ml mug with a thick wall that keeps coffee hot '
            'for longer. Dishwasher safe.',
        price: 14.50,
        imageUrl: '',
      ),
      Product(
        id: 'p6',
        title: 'Canvas tote',
        description:
            'Sturdy cotton canvas with an inside pocket for keys. Big enough '
            'for a laptop and the weekly shop.',
        price: 24.00,
        imageUrl: '',
      ),
    ];
