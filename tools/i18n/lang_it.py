# Italian (it). Phase 6 machine-assisted translation: needs a native speaker's review.
UI_TEXT = r"""
common.close=Chiudi
common.ok=OK
common.cancel=Annulla
common.keep_playing=Continua a giocare
common.coming_soon=Prossimamente
common.travel_pass=Pass Viaggio
common.traveling=In viaggio
common.free=Gratis
common.on=Sì
common.off=No
home.title=Giro del mondo di sabbia
home.stamps=Timbri %d / %d
home.start=Inizia il viaggio
home.continue=Continua il viaggio
home.see_map=Apri la mappa del mondo
home.map=Mappa del mondo
home.album=Album  %d
home.now=In viaggio ora
home.first=Prima meta
home.record=Diario di viaggio
home.all_done=Hai visitato tutte le mete disponibili
map.title=Mappa del mondo
map.hint=Scegli un continente per vederne le mete
map.hint2=Sulla mappa compaiono solo le mete gratuite
map.card_info=%d luoghi · %d gratis · %d giocabili · %d timbri
map.card_soon=Le cartoline di nuove mete sono in arrivo
cont.sub=%s · %d luoghi
cont.legend=● Gratis · ○ Pass Viaggio
cont.legend_classic=■ Gratis · ▫ Pass Viaggio
cont.all=Tutte
cont.free=Gratis
cont.playable=Giocabili
cont.empty=Ancora nessuna meta disponibile
sheet.premium=Meta premium
sheet.free=Meta gratuita
sheet.unbuilt=Questa meta è ancora in preparazione. Potrai andarci quando le cartoline saranno pronte.
sheet.pass_built=Una meta premium che si apre con il Pass Viaggio.
sheet.pass_unbuilt=Una meta premium. Le cartoline sono in arrivo.
sheet.pass_info=Info sul Pass Viaggio
sheet.where=Da dove cominciamo?
sheet.album=Vedi le cartoline di %s nell'album
sheet.postcard_soon=Nuova cartolina in arrivo
sheet.role_puzzle=Puzzle · %s
sheet.role_done=Cartolina ottenuta · %s
sheet.replay=Gioca ancora
sheet.go=Si parte!
sheet.locked=Prima la precedente
album.title=Album di viaggio
album.count=%d/%d
album.stamps=Timbri di visita %d / %d luoghi
album.later=%d mete in arrivo
album.page=%s · Cartoline %d/%d
album.page_pass= · Pass Viaggio
album.not_visited=NON VISITATA
album.got=Ottenuta
album.not_got=Non ottenuta
album.soon_n=%d. Prossimamente
album.puzzle=Puzzle: %s
album.tap_close=Tocca ovunque per chiudere
game.load_error=Impossibile caricare questo livello
game.back_to_dest=Torna alla meta
game.btn_leave=Esci
game.btn_restart=Ricomincia
game.btn_settings=Opzioni
game.arrived=Benvenuto a %s!
game.got_postcard=Hai ottenuto la cartolina %s
game.recorded=Salvata nel tuo album di viaggio
game.all_three=Tutte e 3 le cartoline! Timbro di visita ottenuto
game.next=Livello successivo
game.new_postcard=Nuova cartolina trovata!
game.postcard=Cartolina di viaggio
game.solved=Puzzle completato · %s
game.already=Questa cartolina è già nel tuo album
game.dest_postcard=Cartolina da %s
game.leave_title=Uscire da questo puzzle?
game.leave_body=I progressi di questo puzzle non verranno salvati.
game.leave_ok=Esci
game.restart_title=Ricominciare dall'inizio?
game.restart_body=La sabbia raccolta e i blocchi spostati tornano all'inizio.
game.restart_ok=Ricomincia
settings.title=Impostazioni
settings.sound=Audio: %s
settings.language=Lingua: %s
settings.help=Come si gioca
settings.tutorial_reset=Rivedi la guida del primo livello: %s
settings.restore=Ripristina acquisti
pass.title=Pass Viaggio
pass.body=Le mete premium si aprono con il Pass Viaggio.\nIl Pass Viaggio non è ancora in vendita.\nLe mete gratuite sono sempre aperte.
store.no_ads=Rimuovi pubblicità
store.unavailable=Il negozio non è disponibile ora. Riprova più tardi.
store.not_ready=Gli acquisti non sono ancora disponibili.
store.restored=I tuoi acquisti sono stati ripristinati.
store.restored_none=Nessun acquisto da ripristinare.
store.cancelled=Acquisto annullato.
store.failed=Impossibile completare l'acquisto. Se non ti è stato addebitato nulla, riprova.
store.pending=In attesa della conferma del pagamento. Lo sblocco sarà automatico.
help.title=Come si gioca
help.1=Trascina un blocco di vetro con il dito per spostarlo.
help.2=Un blocco raccoglie solo la sabbia del suo colore. Portalo nella fila in alto, sotto quel colore.
help.3=Quando la sabbia in basso viene raccolta, quella sopra crolla.
help.4=Un blocco pieno è completo. Raccogli tutta la sabbia per superare il livello.
help.5=Supera un livello per ottenere una cartolina per il tuo album.
help.6=Bloccato? Usa Ricomincia in basso per ripartire.
tut.drag=Trascina un blocco di vetro per spostarlo
tut.color=I blocchi raccolgono solo il loro colore. Fila in alto, sotto quella sabbia!
tut.gravity=Raccogli la sabbia in basso e quella sopra crolla
tut.full=Un blocco pieno è completo. Raccogli tutta la sabbia per vincere!
tut.restart=Bloccato? Ricomincia, in basso, riavvia il puzzle
tut.postcard=Supera un livello per una cartolina nel tuo album
tut.skip=Salta la guida
tut.step=%d / %d
lang.system=Impostazione del dispositivo
map.journey=Il tuo viaggio
map.journey_line=Cartoline %d / %d · Mete completate %d / %d
map.next_stage=Continua · %s
map.card_postcards=Cartoline %d/%d
cont.done=Completate
settings.sfx=Effetti\n%s
settings.music=Musica\n%s
settings.haptic=Vibrazione\n%s
settings.choose_language=Scegli la lingua
save.recovered=Il tuo salvataggio aveva un problema ed è stato ripristinato da una copia di sicurezza.
store.offline=Sei offline. Connettiti a internet e riprova.
ads.failed=Impossibile caricare una pubblicità ora. Riprova più tardi.
ads.removed=La pubblicità è stata rimossa.
"""

CONT_TEXT = """
asia|Asia
europe|Europa
north_america|America del Nord
south_america|America del Sud
africa|Africa
oceania|Oceania
"""

COUNTRY_TEXT = """
Korea|Corea
Japan|Giappone
China|Cina
Taiwan|Taiwan
Hong Kong|Hong Kong
Thailand|Thailandia
Vietnam|Vietnam
Cambodia|Cambogia
Indonesia|Indonesia
Singapore|Singapore
Malaysia|Malesia
Philippines|Filippine
India|India
Nepal|Nepal
Sri Lanka|Sri Lanka
Maldives|Maldive
UAE|EAU
Jordan|Giordania
Türkiye|Turchia
Uzbekistan|Uzbekistan
UK|Regno Unito
France|Francia
Italy|Italia
Spain|Spagna
Portugal|Portogallo
Netherlands|Paesi Bassi
Belgium|Belgio
Germany|Germania
Switzerland|Svizzera
Austria|Austria
Czechia|Cechia
Hungary|Ungheria
Greece|Grecia
Croatia|Croazia
Norway|Norvegia
Iceland|Islanda
Finland|Finlandia
Denmark|Danimarca
Poland|Polonia
USA|USA
Canada|Canada
Mexico|Messico
Cuba|Cuba
Costa Rica|Costa Rica
Peru|Perù
Brazil|Brasile
Bolivia|Bolivia
Chile|Cile
Argentina|Argentina
Ecuador|Ecuador
Colombia|Colombia
Venezuela|Venezuela
Egypt|Egitto
Morocco|Marocco
Tanzania|Tanzania
Kenya|Kenya
South Africa|Sudafrica
Namibia|Namibia
Zambia · Zimbabwe|Zambia · Zimbabwe
Australia|Australia
New Zealand|Nuova Zelanda
Fiji|Figi
"""

DEST_TEXT = """
seoul||Palazzo Gyeongbokgung
gyeongju||Eredità di Silla (Bulguksa, Cheomseongdae, Donggung e Wolji)
jeju||Seongsan Ilchulbong
fuji|Monte Fuji|Ciliegi e pagoda
kyoto||Santuario Fushimi Inari
tokyo||Tokyo Tower
beijing|Pechino|Grande Muraglia
shanghai|Shanghai|Il Bund di notte
zhangjiajie||Pilastri di arenaria
taipei||Vecchia via di Jiufen
victoria_harbour|Porto Victoria|Skyline notturno
bangkok||Wat Arun
chiang_mai||Tempio d'oro
ha_long_bay|Baia di Ha Long|Isole calcaree
hoi_an||Via delle lanterne
siem_reap||Angkor Wat
bali||Tempio Ulun Danu
java|Giava|Borobudur
marina_bay||Gardens by the Bay
kuala_lumpur||Torri Petronas
bohol||Colline di Cioccolato
agra||Taj Mahal
jaipur||Hawa Mahal
himalaya|Himalaya|Everest
sigiriya||Rocca del Leone
maldives|Atolli|Bungalow sull'acqua
dubai||Burj Khalifa
petra||Città scolpita nella roccia
cappadocia||Mongolfiere
samarkand|Samarcanda|Piazza Registan
london|Londra|Big Ben
edinburgh|Edimburgo|Castello di Edimburgo
paris|Parigi|Torre Eiffel
mont_saint_michel||Abbazia
rome|Roma|Colosseo
venice|Venezia|Gondole e canali
pisa||Torre pendente
barcelona|Barcellona|Sagrada Família
granada||Alhambra
lisbon|Lisbona|Tram giallo
amsterdam||Canali e biciclette
bruges||Canali medievali
fussen||Castello di Neuschwanstein
zermatt||Cervino
hallstatt||Villaggio sul lago
prague|Praga|Ponte Carlo
budapest||Parlamento di notte
santorini||Villaggio delle cupole blu
athens|Atene|Partenone
dubrovnik||Mura e mare
tromso|Tromsø|Aurora boreale
skogafoss||Cascata
rovaniemi||Foresta innevata
copenhagen|Copenaghen|Porto di Nyhavn
krakow|Cracovia|Piazza della città vecchia
hawaii||Diamond Head e spiaggia
new_york||Statua della Libertà
san_francisco||Golden Gate Bridge
arizona||Grand Canyon
utah||Monument Valley
yellowstone||Grand Prismatic Spring
las_vegas||La Strip al neon
alaska||Ghiacciai e aurore
seattle||Space Needle
florida||Key West
banff||Lago Moraine
niagara||Cascate
quebec||Château Frontenac
chichen_itza||Piramide maya
guanajuato||Città colorata
havana|L'Avana|Strade di auto d'epoca
arenal||Vulcano e foresta pluviale
machu_picchu||Rovine inca
cusco||Città di montagna
rio_de_janeiro||Cristo Redentore
iguazu||Cascate
uyuni||Deserto di sale
atacama||Deserto rosso
torres_del_paine||Picchi di granito
perito_moreno||Ghiacciaio
buenos_aires||Obelisco
galapagos||Tartarughe e isole vulcaniche
cartagena||Centro storico colorato
angel_falls|Salto Angel|Cascata gigante
giza||Piramidi e Sfinge
luxor||Tempio di Karnak
marrakech||Suq
chefchaouen||Città blu
serengeti||Giraffe e savana
kilimanjaro||Vetta innevata
maasai_mara||Safari
cape_town|Città del Capo|Table Mountain
sossusvlei||Dune rosse
victoria_falls|Cascate Vittoria|Cascate e arcobaleno
sydney||Opera House
uluru||Roccia rossa
great_barrier_reef|Grande barriera corallina|Barriera corallina
queenstown||Lago Wakatipu
milford_sound||Fiordo
mamanuca|Isole Mamanuca|Isole tropicali
"""

TITLE_TEXT = """
hawaii_01|Prima spiaggia
hawaii_02|All'ombra delle palme
hawaii_03|Il suono delle onde
fuji_01|Viale dei ciliegi
fuji_02|Pagoda a cinque piani
fuji_03|Vetta innevata
london_01|Ponte al tramonto
london_02|Autobus rosso
london_03|Notte dell'orologio
gyeongju_01|Bulguksa
gyeongju_02|Cheomseongdae
gyeongju_03|Donggung e Wolji
"""

SUBJ_TEXT = """
Surfboard|Tavola da surf
Palm Tree|Palma
Hibiscus|Ibisco
Cherry Tree|Ciliegio
Five-Story Pagoda|Pagoda a cinque piani
Mt. Fuji|Monte Fuji
Red Phone Box|Cabina rossa
London Eye|London Eye
Double-Decker Bus|Autobus a due piani
Big Ben|Big Ben
Temple Gate|Porta del tempio
Bulguksa|Bulguksa
Cheomseongdae|Cheomseongdae
Silla Crown|Corona di Silla
Donggung Pavilion|Padiglione Donggung
Taj Mahal|Taj Mahal
Peacock|Pavone
Lotus|Loto
Windmill|Mulino a vento
Tulips|Tulipani
Canal Houses|Case sul canale
Tuk-tuk|Tuk-tuk
Elephant|Elefante
Golden Temple|Tempio d'oro
Great Wall|Grande Muraglia
Panda|Panda
Temple of Heaven|Tempio del Cielo
Maya Pyramid|Piramide maya
Cactus|Cactus
Sombrero|Sombrero
Pyramids|Piramidi
Sphinx|Sfinge
Camel|Cammello
Junk Boat|Giunca
Limestone Islands|Isole calcaree
Non La Hat|Cappello nón lá
Giraffe|Giraffa
Lion|Leone
Acacia Tree|Acacia
Llama|Lama
Mountain Ruins|Rovine di montagna
Andean Textile|Tessuto andino
Statue of Liberty|Statua della Libertà
Yellow Taxi|Taxi giallo
Skyscrapers|Grattacieli
Eiffel Tower|Torre Eiffel
Croissant|Cornetto
Arc de Triomphe|Arco di Trionfo
Christ the Redeemer|Cristo Redentore
Macaw|Ara
Cable Car|Funivia
Colosseum|Colosseo
Gelato|Gelato
Scooter|Scooter
Blue Dome Church|Chiesa dalla cupola blu
Olive|Oliva
Opera House|Teatro dell'opera
Koala|Koala
Kangaroo|Canguro
Matterhorn|Cervino
Mountain Train|Treno di montagna
Chalet|Chalet
"""
