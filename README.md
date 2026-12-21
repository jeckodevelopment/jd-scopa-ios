# JD Scopa per iPhone

App iOS SwiftUI per giocare a Scopa contro il computer. Il motore JavaScript originale di JD Scopa viene eseguito localmente tramite JavaScriptCore. Le 40 carte e il dorso derivano dalle illustrazioni vettoriali della versione web.

## Avvio

1. Aprire `JDScopa.xcodeproj` con Xcode su macOS.
2. Selezionare lo schema JDScopa e un simulatore iPhone.
3. Avviare con Run. Per un dispositivo fisico scegliere un team di firma nelle impostazioni del target.

Requisito minimo del progetto: iOS 16. Nessun servizio remoto è necessario durante il gioco.

## Funzioni

- Partita 1 contro 1, tre difficoltà e traguardi di 11, 16 o 21 punti.
- Prese singole o per somma, selezione touch e conferma.
- Punteggio, scope, primiera, settebello e riepilogo della smazzata.
- Salvataggio locale e ripresa, suoni di sistema e feedback aptico configurabili.

## Risorse originali

Il motore proviene da https://jeckodevelopment.com/play/scopa/engine.js (versione web 1.0.0). I sorgenti grafici sono in `Artwork/` e le immagini esportate in `JDScopa/Cards/`. Per rigenerarle occorrono Node.js e il pacchetto npm `sharp`, quindi eseguire `node Artwork/generate.cjs`. L'icona sorgente è in `Artwork/icon.svg`.

## Verifiche

`node Tests/engine.test.cjs` esegue test delle regole, della conservazione delle carte e simulazioni complete alle tre difficoltà. Il workflow iOS compila il progetto sul runner macOS per simulatore.

La distribuzione su App Store richiede configurazione della firma, identificativo definitivo, informazioni privacy e verifica su dispositivi reali.
