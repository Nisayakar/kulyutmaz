enum FeedSort {
  recent('recent', 'En yeni'),
  popular('popular', 'En çok ihbar edilen');

  const FeedSort(this.code, this.label);

  final String code;
  final String label;
}
