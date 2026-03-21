void main() {
  List<double> list = [10.0, 1.0, 5.0];
  list.sort((a, b) => a.compareTo(b));
  print("Sorted a.compareTo(b): $list");
  
  list = [10.0, 1.0, 5.0];
  list.sort((a, b) => b.compareTo(a));
  print("Sorted b.compareTo(a): $list");
}
