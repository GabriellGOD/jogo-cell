import 'dart:math';

/// Rotação 3D (matriz 3×3, linha por linha), para tabuleiros em 3D.
/// Eixos da tela: x para a direita, y para cima, z saindo da tela.
class Rot3 {
  const Rot3(this.m);
  final List<double> m;

  static const identity = Rot3([1, 0, 0, 0, 1, 0, 0, 0, 1]);

  static Rot3 aroundX(double a) {
    final c = cos(a), s = sin(a);
    return Rot3([1, 0, 0, 0, c, -s, 0, s, c]);
  }

  static Rot3 aroundY(double a) {
    final c = cos(a), s = sin(a);
    return Rot3([c, 0, s, 0, 1, 0, -s, 0, c]);
  }

  /// Rotação de [a] radianos em torno do eixo (x, y, 0), já normalizado.
  static Rot3 aroundScreenAxis(double x, double y, double a) {
    final c = cos(a), s = sin(a), t = 1 - c;
    return Rot3([
      t * x * x + c,
      t * x * y,
      s * y,
      t * x * y,
      t * y * y + c,
      -s * x,
      -s * y,
      s * x,
      c,
    ]);
  }

  /// Giro causado por arrastar o dedo [dx], [dy] (pixels, y para baixo),
  /// como se o dedo segurasse o objeto: a frente vai junto com o dedo.
  /// [invert] troca o sentido (opção nos ajustes).
  static Rot3 fromDrag(double dx, double dy, double radiansPerPixel, {bool invert = false}) {
    final len = sqrt(dx * dx + dy * dy);
    if (len == 0) return identity;
    final sign = invert ? -1.0 : 1.0;
    // Eixo perpendicular ao arraste, no plano da tela (y da tela é para baixo).
    return aroundScreenAxis(dy / len, dx / len, sign * len * radiansPerPixel);
  }

  Rot3 operator *(Rot3 o) {
    final a = m, b = o.m;
    return Rot3([
      for (var r = 0; r < 3; r++)
        for (var c = 0; c < 3; c++)
          a[r * 3] * b[c] + a[r * 3 + 1] * b[3 + c] + a[r * 3 + 2] * b[6 + c],
    ]);
  }

  (double, double, double) apply(double x, double y, double z) => (
    m[0] * x + m[1] * y + m[2] * z,
    m[3] * x + m[4] * y + m[5] * z,
    m[6] * x + m[7] * y + m[8] * z,
  );

  /// Mistura com [o] (0..1) e corrige para continuar sendo rotação.
  Rot3 lerp(Rot3 o, double t) =>
      orthonormal([for (var i = 0; i < 9; i++) m[i] + (o.m[i] - m[i]) * t]);

  static Rot3 orthonormal(List<double> m) {
    double dot(List<double> x, List<double> y) => x[0] * y[0] + x[1] * y[1] + x[2] * y[2];
    List<double> norm(List<double> x) {
      final l = sqrt(dot(x, x));
      return l == 0 ? x : [x[0] / l, x[1] / l, x[2] / l];
    }

    final a = norm([m[0], m[1], m[2]]);
    final b0 = [m[3], m[4], m[5]];
    final d = dot(a, b0);
    final b = norm([b0[0] - d * a[0], b0[1] - d * a[1], b0[2] - d * a[2]]);
    final c = [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
    return Rot3([...a, ...b, ...c]);
  }
}
