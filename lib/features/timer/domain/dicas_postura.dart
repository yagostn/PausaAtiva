/// Poucas dicas curtas, no espírito da NR-17, em rotação (issue #41).
/// Não é um feed: uma frase por vez na tela do timer.
const dicasPostura = [
  'Ajuste a altura da tela: o topo do monitor deve ficar na linha dos olhos.',
  'Apoie os pés no chão ou num apoio, com os joelhos perto de 90 graus.',
  'Mantenha os cotovelos junto ao corpo e os punhos retos ao digitar.',
  'Encoste a lombar no encosto da cadeira.',
  'Deixe o monitor a cerca de um braço de distância.',
];

/// A dica do dia muda a cada hora, sem sortear a cada redesenho.
String dicaDoMomento(DateTime agora) =>
    dicasPostura[(agora.day * 24 + agora.hour) % dicasPostura.length];
