/// Efeitos sonoros curtos da plataforma.
library;

/// Os poucos sons que os jogos usam. São arquivos de poucos KB em
/// assets/sfx, sintetizados para o projeto.
enum Sfx { tap, link, error, exit, win, fail }

/// Toca efeitos sonoros. Quem chama não precisa olhar o ajuste "Som":
/// isso fica em [GameFeedback].
abstract interface class SoundService {
  void play(Sfx sfx);
}

/// Sem som (testes e aparelhos onde o áudio falha).
class SilentSound implements SoundService {
  const SilentSound();

  @override
  void play(Sfx sfx) {}
}
