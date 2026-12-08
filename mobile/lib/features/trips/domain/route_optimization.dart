enum RouteOptimization { fastest, cheapest, balanced }

extension RouteOptimizationX on RouteOptimization {
  String get label => switch (this) {
    RouteOptimization.fastest => 'Najbrža',
    RouteOptimization.cheapest => 'Najjeftinija',
    RouteOptimization.balanced => 'Uravnotežena',
  };
}
