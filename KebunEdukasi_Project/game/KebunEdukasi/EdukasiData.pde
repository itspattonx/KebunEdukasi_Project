// EdukasiData.pde (v1.0.0)
class EdukasiData {
  JSONArray dataTanaman;
  void muatData(String path) {
    try {
      dataTanaman = loadJSONArray(path);
    } catch (Exception e) {
      dataTanaman = null;
    }
  }
}
