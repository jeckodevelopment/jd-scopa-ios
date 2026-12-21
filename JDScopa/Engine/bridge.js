// The original engine runs locally in JavaScriptCore. All state stays on device.
var game = null;
function snapshot() { return JSON.stringify(game); }
function newMatch(difficulty, target) {
  game = ScopaEngine.create({difficulty: difficulty, target: target});
  return snapshot();
}
function restoreMatch(json) {
  var candidate = JSON.parse(json);
  if (!candidate || candidate.version !== 1 || !Array.isArray(candidate.hands) ||
      candidate.hands.length !== 2 || !Array.isArray(candidate.table) ||
      !Array.isArray(candidate.total) || !['playing','round-over','match-over'].includes(candidate.stage)) {
    throw Error('Salvataggio non valido');
  }
  game = candidate;
  return snapshot();
}
function legalFor(cardId) {
  var card = game.hands[0].find(function(c) { return c.id === cardId; });
  return JSON.stringify(card ? ScopaEngine.takes(card, game.table) : []);
}
function humanMove(cardId, captureJSON) {
  ScopaEngine.play(game, 0, cardId, JSON.parse(captureJSON));
  return snapshot();
}
function computerMove() {
  var move = ScopaEngine.choose(game);
  ScopaEngine.play(game, 1, move.cardId, move.capture);
  return snapshot();
}
function advanceRound() { ScopaEngine.nextRound(game); return snapshot(); }
