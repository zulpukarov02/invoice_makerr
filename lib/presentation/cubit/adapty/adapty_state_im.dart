class AdaptyStateIM {
  final bool isPremium;
  final bool isLoading;

  const AdaptyStateIM({required this.isPremium, this.isLoading = false});

  AdaptyStateIM copyWith({bool? isPremium, bool? isLoading}) {
    return AdaptyStateIM(
      isPremium: isPremium ?? this.isPremium,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
