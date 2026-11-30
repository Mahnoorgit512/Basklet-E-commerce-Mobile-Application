
import '../models/home_models.dart';

class HomeData {
  static List<HomeCategory> get categories => [
    HomeCategory(id: '1', name: 'Fashion', image: ''),
    HomeCategory(id: '2', name: 'Electronics', image: ''),
    HomeCategory(id: '3', name: 'Beauty', image: ''),
    HomeCategory(id: '4', name: 'Home', image: ''),
    HomeCategory(id: '5', name: 'Shoes', image: ''),
    HomeCategory(id: '6', name: 'Accessories', image: ''),
  ];

  static List<HomeBanner> get banners => [
    HomeBanner(
      id: '1',
      title: 'Discover Your Style',
      subtitle: 'Find your favourites at amazing prices.',
      buttonText: 'Shop Now',
      image: 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=1000',
    ),
    HomeBanner(
      id: '2',
      title: 'Upgrade Your Lifestyle',
      subtitle: 'Explore the latest electronics.',
      buttonText: 'Explore Now',
      image: 'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=1000',
    ),
  ];

  static List<HomeProduct> get products => [
    HomeProduct(
      id: '1',
      name: 'Wireless Headphones',
      price: 3499,
      oldPrice: 4999,
      image: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600',
      rating: 4.8,
      reviews: 120,
      category: 'Electronics',
    ),
    HomeProduct(
      id: '2',
      name: 'Classic Handbag',
      price: 2499,
      oldPrice: 3299,
      image: 'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=600',
      rating: 4.7,
      reviews: 85,
      category: 'Fashion',
    ),
    HomeProduct(
      id: '3',
      name: 'Smart Watch',
      price: 5999,
      oldPrice: 7499,
      image: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=600',
      rating: 4.9,
      reviews: 210,
      category: 'Electronics',
    ),
    HomeProduct(
      id: '4',
      name: 'Running Sneakers',
      price: 2799,
      oldPrice: 3599,
      image: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600',
      rating: 4.6,
      reviews: 95,
      category: 'Shoes',
    ),
    HomeProduct(
      id: '5',
      name: 'Beauty Essentials',
      price: 1899,
      oldPrice: 2499,
      image: 'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=600',
      rating: 4.8,
      reviews: 145,
      category: 'Beauty',
    ),
    HomeProduct(
      id: '6',
      name: 'Modern Table Lamp',
      price: 1599,
      oldPrice: 1999,
      image: 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=600',
      rating: 4.5,
      reviews: 64,
      category: 'Home',
    ),
  ];
}
