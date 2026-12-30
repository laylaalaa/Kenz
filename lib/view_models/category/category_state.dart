part of 'category_cubit.dart';

abstract class CategoryState {}

class CategoryInitial extends CategoryState {}

class CategoryLoading extends CategoryState {}

class CategoryLoaded extends CategoryState {
  final List<CategoryModel> categories;
  final String selectedCategory;

  CategoryLoaded({required this.categories, required this.selectedCategory});
}

class CategoryError extends CategoryState {
  final String message;

  CategoryError(this.message);
}
