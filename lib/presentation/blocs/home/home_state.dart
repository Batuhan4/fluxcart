import 'package:equatable/equatable.dart';

import '../../../domain/entities/product.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.featured = const [],
    this.trending = const [],
    this.errorMessage,
  });

  final HomeStatus status;
  final List<Product> featured;
  final List<Product> trending;
  final String? errorMessage;

  HomeState copyWith({
    HomeStatus? status,
    List<Product>? featured,
    List<Product>? trending,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      featured: featured ?? this.featured,
      trending: trending ?? this.trending,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, featured, trending, errorMessage];
}
