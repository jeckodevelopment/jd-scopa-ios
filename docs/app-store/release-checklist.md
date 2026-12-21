# Pubblicazione JD Scopa 1.0

## Preparazione
- Bundle ID del progetto: `com.jeckodevelopment.jdscopa`.
- Versione: 1.0, build 1. Incrementare il numero di build a ogni caricamento.
- Pubblicare `docs/privacy/index.html` su un URL HTTPS pubblico stabile. Usare l’URL effettivo in App Store Connect.
- Preparare una pagina di supporto pubblica con il contatto info@jeckodevelopment.com.
- Le schede in italiano e inglese sono in questa cartella. L’interfaccia attuale è in italiano.
- Il workflow iOS compila per simulatore. Il workflow App Store screenshots produce schermate del simulatore come artefatto GitHub Actions.

## Sul Mac
1. Aggiornare il progetto con `git pull origin main`.
2. In Xcode aggiungere l’Apple Account in Settings > Accounts.
3. In JDScopa > Signing & Capabilities attivare Automatically manage signing e scegliere il Team del programma attivo.
4. Verificare che il Bundle Identifier corrisponda alla scheda App Store Connect.
5. Selezionare un dispositivo generico iOS o un dispositivo fisico e Product > Archive.
6. In Organizer scegliere Distribute App > App Store Connect > Upload.
7. Attendere l’elaborazione della build in App Store Connect e assegnarla a TestFlight.

## App Store Connect
- Creare una nuova app iOS con nome JD Scopa, lingua italiana, Bundle ID del progetto e SKU `jd-scopa-ios`.
- Inserire descrizione, sottotitolo, parole chiave e screenshot.
- Inserire URL pubblici di privacy e supporto.
- Compilare il questionario di classificazione per età e le dichiarazioni privacy in base al comportamento effettivo della build.
- Verificare le domande sulla conformità di esportazione e sullo stato di operatore commerciale nell’UE.
- Compilare le informazioni per la revisione e selezionare la build.
- Provare TestFlight su iPhone, quindi inviare ad App Review.

## Collaudo
Verificare partita completa, prese multiple, scope, riepilogo, ripresa dopo chiusura, nuova partita dopo conclusione, suoni e feedback aptico. Controllare leggibilità e selezione su schermi piccoli e grandi.

La firma e il caricamento richiedono un team Apple Developer attivo. Non inserire certificati, password o chiavi nel repository.
