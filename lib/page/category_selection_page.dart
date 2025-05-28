import 'package:flutter/material.dart';
import 'package:ddundddun/page/category_page.dart';
import 'package:ddundddun/functions/refresh_count_file_categories.dart';
import 'package:provider/provider.dart';
import 'package:ddundddun/constants/app_categories.dart';
import 'package:ddundddun/constants/app_constants.dart';

class CategorySelectionPage extends StatefulWidget {
  final Function(String, String)? onCategorySelected;

  const CategorySelectionPage({super.key, this.onCategorySelected});

  @override
  _CategorySelectionPageState createState() => _CategorySelectionPageState();
}

class _CategorySelectionPageState extends State<CategorySelectionPage> {
  final RefreshCountFileCategories _refreshCountFileCategories =
      RefreshCountFileCategories();

  String? selectedCategory;

  @override
  void initState() {
    super.initState();
    _refreshCountFileCategories.countFilesInCategories(AppCategories.clothingCategories);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _refreshCountFileCategories,
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: Consumer<RefreshCountFileCategories>(
              builder: (context, refreshCountFileCategories, child) {
                return ListView.builder(
                  itemCount: AppCategories.clothingCategories.length,
                  itemBuilder: (context, index) {
                    final category = AppCategories.clothingCategories.keys.elementAt(index);
                    return ListTile(
                      title: Text(
                        '$category (${refreshCountFileCategories.fileCounts[category]?.values.reduce((a, b) => a + b) ?? 0})',
                        style: selectedCategory == category
                            ? TextStyle(
                                fontFamily: AppConstants.koreanFont,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black)
                            : TextStyle(
                                fontFamily: AppConstants.koreanFont,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                      ),
                      onTap: () {
                        setState(() {
                          selectedCategory = category;
                        });
                      },
                      tileColor: selectedCategory == category
                          ? Colors.white
                          : Colors.black,
                    );
                  },
                );
              },
            ),
          ),
          Expanded(
            flex: 2,
            child: selectedCategory != null
                ? ListView.builder(
                    itemCount: AppCategories.clothingCategories[selectedCategory]!.length,
                    itemBuilder: (context, index) {
                      final subCategory =
                          AppCategories.clothingCategories[selectedCategory]![index];
                      return ListTile(
                        title: Text(
                          '$subCategory  (${_refreshCountFileCategories.fileCounts[selectedCategory]?[subCategory] ?? 0})',
                          style: selectedCategory == subCategory
                              ? TextStyle(fontFamily: AppConstants.koreanFont,fontSize: 16, color: Colors.black)
                              : TextStyle(fontFamily: AppConstants.koreanFont,fontSize: 16, color: Colors.white),
                        ),
                        onTap: () {
                          if (widget.onCategorySelected != null) {
                            widget.onCategorySelected!(
                                selectedCategory!, subCategory);
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CategoryPage(
                                    category: selectedCategory!,
                                    subCategory: subCategory),
                              ),
                            ).then((result) {
                              if (result != null && result) {
                                _refreshCountFileCategories
                                    .countFilesInCategories(AppCategories.clothingCategories);
                              }
                            });
                          }
                        },
                        tileColor: selectedCategory == subCategory
                            ? Colors.grey
                            : Colors.black87,
                      );
                    },
                  )
                : Container(),
          ),
        ],
      ),
    );
  }
}

