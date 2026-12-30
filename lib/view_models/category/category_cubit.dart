import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:Kenz/features/products/models/category_model.dart';
import 'package:Kenz/view_models/category/category_remote_data_source.dart';

part 'category_state.dart';

class CategoryCubit extends Cubit<CategoryState> {
  final CategoryRemoteDataSource _dataSource = CategoryRemoteDataSource();

  CategoryCubit() : super(CategoryInitial());

  Future<void> fetchCategories() async {
    emit(CategoryLoading());
    try {
      final categories = await _dataSource.getAllCategories();
      
      if (!categories.any((c) => c.slug == 'all')) {
        categories.insert(0, CategoryModel(slug: 'all', name: 'All', url: ''));
      }
      
      emit(CategoryLoaded(categories: categories, selectedCategory: 'all'));
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }

  void selectCategory(String category) {
    if (state is CategoryLoaded) {
      final currentState = state as CategoryLoaded;
      emit(CategoryLoaded(
        categories: currentState.categories,
        selectedCategory: category,
      ));
    }
  }
}
