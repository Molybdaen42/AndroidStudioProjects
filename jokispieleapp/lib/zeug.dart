
bool isEqual(List<dynamic> a, List<dynamic> b){
  int len = a.length;
  if (b.length != len)
    return false;
  for (int i = 0; i < len; i++){
    if (a[i] != b[i])
      return false;
  }
  return true;
}
