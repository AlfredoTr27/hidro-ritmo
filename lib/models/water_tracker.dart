class WaterTracker {
  int tomado;
  final int meta;
  
  WaterTracker({this.tomado = 0, this.meta = 2000});
  
  void agregarAgua(int cantidad) {
    tomado += cantidad;
    if (tomado > meta) {
      tomado = meta; // No permitir exceder la meta
    }
  }
  
  double get progreso => tomado / meta;
  
  void reiniciar() {
    tomado = 0;
  }
}