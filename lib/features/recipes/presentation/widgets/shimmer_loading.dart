import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constants/app_colors.dart';

class ShimmerLoading extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const ShimmerLoading({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.mutedSand,
      highlightColor: AppColors.white,
      period: const Duration(milliseconds: 1500),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.mutedSand,
          borderRadius: borderRadius ?? BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class RecipeCardShimmer extends StatelessWidget {
  const RecipeCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerLoading(
            width: double.infinity,
            height: 130,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const ShimmerLoading(width: double.infinity, height: 16),
                const SizedBox(height: 6),
                const ShimmerLoading(width: 100, height: 12),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const ShimmerLoading(
                        width: 50,
                        height: 20,
                        borderRadius: BorderRadius.all(Radius.circular(10))),
                    const SizedBox(width: 6),
                    const ShimmerLoading(
                        width: 60,
                        height: 20,
                        borderRadius: BorderRadius.all(Radius.circular(10))),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RecipeListItemShimmer extends StatelessWidget {
  const RecipeListItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const ShimmerLoading(
            width: 120,
            height: 120,
            borderRadius: BorderRadius.horizontal(left: Radius.circular(20)),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const ShimmerLoading(width: double.infinity, height: 18),
                  const SizedBox(height: 8),
                  const ShimmerLoading(width: 100, height: 14),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const ShimmerLoading(
                          width: 60,
                          height: 20,
                          borderRadius: BorderRadius.all(Radius.circular(10))),
                      const SizedBox(width: 8),
                      const ShimmerLoading(
                          width: 70,
                          height: 20,
                          borderRadius: BorderRadius.all(Radius.circular(10))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ShimmerGrid extends StatelessWidget {
  final int itemCount;

  const ShimmerGrid({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) => const RecipeCardShimmer(),
    );
  }
}

class ShimmerList extends StatelessWidget {
  final int itemCount;

  const ShimmerList({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: itemCount,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) => const RecipeListItemShimmer(),
    );
  }
}
