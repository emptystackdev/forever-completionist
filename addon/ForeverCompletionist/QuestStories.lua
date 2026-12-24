local _, KH = ...

local dungeons = "https://worldofwarcraft.blizzard.com/en-us/news/24301455/"
local riverglades = "https://worldofwarcraft.blizzard.com/en-gb/news/24304071/"
local rivergladesQuests = "https://legacyofwarcraft.com/db/forever/quests/riverglades.html"
local hinterlandsQuests = "https://legacyofwarcraft.com/db/forever/quests/the-hinterlands.html"
local searingGorgeQuests = "https://legacyofwarcraft.com/db/forever/quests/searing-gorge.html"
local feralasQuests = "https://legacyofwarcraft.com/db/forever/quests/feralas.html"
local tanarisQuests = "https://legacyofwarcraft.com/db/forever/quests/tanaris.html"
local tides = {"journal.source.tides", "https://worldofwarcraft.blizzard.com/en-gb/news/9979033/the-library-tides-of-darkness"}
local portal = {"journal.source.portal", "https://www.simonandschuster.net/books/World-of-Warcraft-Beyond-the-Dark-Portal/Aaron-Rosenberg/WORLD-OF-WARCRAFT/9781416550860"}

local stories = {
    {
        title = "Nesingwary i trzy próby w dżungli",
        zones = {33},
        chapters = {
            {title = "Ścieżka Ajecka",
                text = "Polowania na tygrysy zaczynają się od młodych osobników i stopniowo stają się coraz trudniejsze. Ajeck traktuje trzy pierwsze próby jako przygotowanie do spotkania z Sin’Dall, po którym może uznać cię za mistrza w obecności Hemeta.", quests = {583, 185, 186, 187, 188}},
            {title = "Dwie równoległe próby",
                text = "Erlgadin ocenia twoje zdolności podczas polowań na pantery. Hemet śledzi twoje postępy w polowaniu na raptory. Obaj kończą swoją próbę zleceniem na jedno konkretne zwierzę.", quests = {190, 191, 192, 193, 194, 195, 196, 197}},
            {title = "Co zapisuje się z przygody",
                text = "Barnil szuka zaginionych stron książki o Stranglethorn. To ślad po innej stronie wyprawy, która oprócz trofeów chce zachować także opowieść o dżungli. Imię Hemet Nesingwary jest anagramem Ernest Hemingway, a tytuł książki nawiązuje do Zielonych wzgórz Afryki.", quests = {338, 339, 340, 341, 342}},
        },
        sources = {"journal.source.jungle",
            "https://db.icy-veins.com/wow-forever/quests/187", "https://questing.wiki/wow-forever/quests/193/"},
    },
    {
        title = "Perenolde’owie i Syndicate",
        zones = {36, 267},
        chapters = {
            {title = "Cena przejścia przez góry",
                text = "W Falach Ciemności król Aiden Perenolde pozwala Hordzie przejść przez Alterac, licząc na ocalenie swojej ziemi. Przez Mroczny Portal pokazuje, że jeszcze po wojnie jego rodzina próbuje odzyskać wpływy. Dla dawnego królestwa to początek walki o to, kto ma prawo mówić w jego imieniu."},
            {title = "Przykrywka w Strahnbrad",
                text = "Forsaken z Tarren Mill próbują dowiedzieć się, co planuje Syndicate. Infiltration otwiera śledztwo w terenie. Valik to krótka odnoga, którą można przeoczyć, oddając główne zadanie przed rozmową z nim.", quests = {533, 535, 503}},
            {title = "Kto dziś rozdaje karty",
                text = "Horda trafia na Alidena, syna Aidena, którego znasz z książek. W osobnym śledztwie Przymierza Magistrate Maleb z Southshore wskazuje Nagaza i magów z jego otoczenia. Obie serie oglądają Syndicate z różnych stron granicy.", quests = {507, 537}},
        },
        sources = {tides, portal, "journal.source.syndicate"},
    },
    {
        title = "Hillsbrad między Southshore a Tarren Mill",
        zones = {267},
        chapters = {
            {title = "Port uchodźców",
                text = "Na początku Fal Ciemności Lothar i uchodźcy ze zniszczonego Stormwind docierają do Southshore. W Forever port nadal leży u wylotu tych samych dróg. Możesz spojrzeć na wybrzeże z perspektywy ludzi, którzy pierwsi zobaczyli, że wojna na południu jest też sprawą Lordaeronu."},
            {title = "Rozkazy z Tarren Mill",
                text = "W Battle of Hillsbrad Forsaken uderzają w zaplecze miejscowych osad. Kolejne polecenia prowadzą od mieszkańców i ich zapasów do lepiej bronionych miejsc. Sama nazwa serii zostaje, ale z każdym etapem zmienia się to, kto stoi po drugiej stronie.", quests = {527, 528, 532, 550}},
            {title = "Osobna sprawa aptekarzy",
                text = "Elixir of Agony biegnie równolegle. Na początku zlecenia wyglądają jak zbieranie składników. Gdy poznajesz zastosowanie mieszanki, widać, jak wojna na polach Hillsbrad łączy się z pracą aptekarzy.", quests = {509, 515, 524}},
        },
        sources = {tides, "journal.source.hillsbrad"},
    },
    {
        title = "Dalaran od wartowników do kanałów",
        zones = {36, 267, 16544},
        chapters = {
            {title = "Trop na zewnątrz",
                text = "Horda wchodzi w sprawę przez więźnia i ruch patrolowy w Alteracu. W Prison Break In i Dalaran Patrols poznajesz miasto od strony ludzi, którzy pilnują jego granicy. Blood in the Streets prowadzi dalej do sprawy samego wejścia.", quests = {544, 545, 92434}},
            {title = "Ślady po drugiej stronie bramy",
                text = "Heart of Disruption otwiera drogę do podziemi. W środku można zajmować się osobno źródłem arcane, pozostałościami po konstruktach i historią założenia miasta. Książka i rdzenie odpowiadają na inne pytania, choć szuka się ich podczas tej samej wyprawy.", quests = {96984, 96988, 96987}},
        },
        sources = {dungeons, "journal.source.dalaran"},
    },
    {
        title = "Gurubashi pod wodą",
        zones = {33, 16550},
        chapters = {
            {title = "Dlaczego Kin’weelay wysyła na rafę",
                text = "Grom’gol daje dostęp do trollowych opowieści o dawnych rytuałach. Na Vile Reef każdy ślad ma dwóch potencjalnych czytelników: szamana, który próbuje odczytać przeszłość, i ludzi, których interesuje zdobycie tego, co zostało po Gurubashi.", quests = {629, 95773}},
            {title = "Tablice I’lalai",
                text = "W Drowned City robisz odbitki tablic, żeby móc wynieść ich treść z ruin. W tej samej instancji Saltseerowie zbierają przedmioty dla własnych celów. Wyprawa ma więc jednocześnie wymiar śledztwa i walki o dostęp do znalezisk.", quests = {95775, 95789, 95791}},
            {title = "Dokąd trafiają znaleziska",
                text = "Przedmiot powierzony Mazu’konowi prowadzi inną drogą niż odbitki dla Kin’weelaya. Po powrocie do Grom’gol A Tale Spun Around the Fire pozwala podążyć za opowieścią dalej, do Sen’jin Village.", quests = {96774, 96078}},
        },
        sources = {dungeons, "journal.source.gurubashi"},
    },
    {
        title = "Brackenwall, Jarl i spalona gospoda",
        zones = {15},
        chapters = {
            {title = "Śledztwo przy drodze",
                text = "Spalony Shady Rest Inn nadal ma przedmioty, które można pokazać ludziom z okolicznych osad. The Black Shield prowadzi za przedmiotem i jego pochodzeniem. Z rozmów po drodze wynika więcej niż z samych zgliszczy.", quests = {1251, 1253, 1321}},
            {title = "Inne sprawy na tym samym bagnie",
                text = "Zadania Jarla wynikają z życia na uboczu. Przyprawy i składniki z lokalnych stworzeń pomagają prześledzić codzienne potrzeby jego domu. Warto czytać je osobno od sprawy gospody, nawet gdy cele leżą blisko siebie.", quests = {1218, 1206}},
        },
        sources = {"journal.source.brackenwall"},
    },
    {
        title = "Wyprawa na Alcaz",
        zones = {15, 16620},
        chapters = {
            {title = "Wyspa poza wzrokiem z lądu",
                text = "Z brzegu Dustwallow widać wyspę, ale łatwo przeoczyć, że odosobnienie pozwala ukryć więźniów. The Secret Prison zmienia podejście do miejsca. Zamiast omijać patrol, grupa próbuje ustalić, kto i dlaczego jest zamknięty na Alcaz.", quests = {95262, 95263}},
            {title = "Sprawa wraca do Hordy",
                text = "No Orc Left Behind i dalsze rozmowy prowadzą od losu konkretnych ludzi do pytania, kto powinien dowiedzieć się o więzieniu. Na kartach możesz sprawdzić, które polecenia dotyczyły wyspy, a które prosiły o złożenie meldunku.", quests = {95309, 95454, 95483}},
        },
        sources = {dungeons, "journal.source.alcaz"},
    },
    {
        title = "Magram, Gelkis i droga do Shen’dralas",
        zones = {405, 16651},
        chapters = {
            {title = "Sojusz jest dla obu stron narzędziem",
                text = "W Desolace Magram i Gelkis próbują skierować przybysza przeciw rywalom. Kiedy popierasz wybraną stronę, zyskujesz dostęp do jej zleceń i tracisz przychylność drugiej. Economic Warfare pokazuje, że wojna między klanami dotyczy też towarów i zasobów.", quests = {1367, 1368, 92811, 92812}},
            {title = "Valley of Bones",
                text = "Spór przenosi się dalej niż obozy centaurów. Przy Valley of Bones pojawiają się wyrzutki, kości i nekromancja. To ta sama wyprawa widziana z innej strefy, więc część kart z tej drogi znajduje się pod Shen’dralas.", quests = {92841, 92844, 92846, 93034}},
            {title = "Czyje są ogrody",
                text = "Dziennik i spotkania wokół zrujnowanych ogrodów odsłaniają osobny wątek. Eldre’Thalas i Shen’dralar wyjaśniają, dlaczego za południowym skrajem Desolace można natrafić na historię starszą od obecnego sporu.", quests = {93644, 93341, 93394}},
        },
        sources = {riverglades, "journal.source.desolace"},
    },
    {
        title = "Rog’mar i Farholde po dwóch stronach rzeki",
        zones = {16591},
        chapters = {
            {title = "Farma, tartak i garnizon",
                text = "Dla Krom’rosha zajęcie Meadowsbrook zapoczątkowało ekspansję ludzi nad rzeką. Atakuje ich rolników i przejmuje zapasy, żeby nakarmić własnych rekrutów. Z perspektywy Farholde drewno z tartaku i siano Wheelerów są tym, od czego zależy obrona twierdzy.", quests = {93786, 93787, 93788, 94480, 94481, 95156, 96009}},
            {title = "Ten sam konflikt widziany z wieży",
                text = "Cornelius obserwuje, jak Horda wchodzi na równinę. Chce zatrzymać jej kłusowników, szkolenie rekrutów i dostawy. Po drugiej stronie Neza poluje na zwiadowcę Farholde, który utrudnia jej śledzenie ruchów ludzi.", quests = {93971, 94483, 94924, 95064, 95066, 95329, 95426, 95882, 95912}},
        },
        sources = {riverglades, rivergladesQuests},
    },
    {
        title = "Sunnyglade po dwóch wojnach",
        zones = {16591},
        chapters = {
            {title = "Ruiny pamiętają pierwszego Warcrafta",
                text = "Sunnyglade pojawia się już w kampaniach ludzi i orków w Warcraft: Orcs & Humans. W Forever Mirelle Tremayne pamięta pożar dawnej osady i rodzinnej zbrojowni. W Drugiej Wojnie zginęła w Lordaeronie. Teraz możesz spotkać ją w Undercity, skąd wysyła cię po księgę swojej rodziny.", quests = {97884}},
            {title = "Do ruin wracają obie strony",
                text = "Po ataku Twilight’s Hammer Demar myśli o uchodźcach, którzy schronili się w Farholde. Tran’gul obawia się, że Rog’mar podzieli los Sunnyglade. Obie strony zbierają dokumenty, żeby ustalić, kto koordynuje ataki.", quests = {94672, 94680, 94877, 94879, 94881}},
            {title = "Kogo można spotkać na miejscu",
                text = "Elbrim szuka śladów bliskich, a gnoll Fuzzle chce zemsty za zamknięcie w wieży. Pod ziemią Clubtoe szuka znajomych ogrów. Claire przychodzi z Farholde badać te same wykopaliska, ale dla niej Sunnyglade jest też rodzinną miejscowością.", quests = {94727, 94829, 94858, 94961, 94963, 95417, 95562, 95601, 95602, 95642, 95643}},
        },
        sources = {"journal.source.sunnyglade",
            "https://warcraft.wiki.gg/wiki/Warcraft:_Orcs_%26_Humans_missions",
            "https://www.wowhead.com/forever/quest=97884/armory-of-sunnyglade", rivergladesQuests},
    },
    {
        title = "Ogry Bolder’ok i arena Bloodmastera",
        zones = {16591},
        chapters = {
            {title = "Życie po odejściu z kultu",
                text = "Clugfist odszedł z Twilight’s Hammer razem z innymi ogrami. Tran’gul sięga po pamięć o dawnym przymierzu orków z ogrami, ale uznanie w Bolder’ok trzeba zdobyć podczas prób siły. W międzyczasie Na’zok utrzymuje miejsce na ich ziemi, dostarczając pieczyste ze swojej hodowli.", quests = {95418, 95420, 95424, 95425, 95428, 95162, 95163}},
            {title = "Widowisko Jezapa",
                text = "Jezap organizuje pojedynki za opłatą i prowadzi przy okazji własne sprawy. Dla Hordy to droga do uznania w Bolder’ok. Po stronie Przymierza tę samą arenę oglądasz oczami pojmanego zwiadowcy Dunstona Willisa.", quests = {94668, 94669, 94670, 94739, 94962, 94964, 95063, 96125, 96126, 94927}},
            {title = "Między pojedynkami",
                text = "Gobam zna zwyczaje Snufflesnout lepiej niż promotor areny. Hamur z kolei dopasowuje broń do kogoś mniejszego od ogra, a Bal i Mog toczą we wspólnym ciele spór o to, co bardziej przydaje się w walce.", quests = {94733, 94734, 94737, 94965, 95183, 96026, 96027, 96028}},
        },
        sources = {rivergladesQuests},
    },
    {
        title = "Zachodni front i ukryte Krol’dok",
        zones = {16591, 16842},
        chapters = {
            {title = "Patrole wysłane ku fortecy",
                text = "Krom’rosh traci z oczu ludzi wysłanych z bratem, a Demar szuka patrolu Riftana i marszałka Ryana. Ślady prowadzą obu stronom do Twilight’s Shroud. Oblężenie, odbijanie jeńców i dalsze meldunki mają sprawdzić, jak daleko sięga władza Kilgara.", quests = {94744, 94745, 94748, 94768, 94885, 94886, 94887, 94888, 94889, 94890, 95181, 95278}},
            {title = "Twierdza pod górami",
                text = "Meldunki mówią o kultystach poruszających się nocą w ukrytej sieci jaskiń. Krol’dok okazuje się kolejnym przyczółkiem Twilight’s Hammer w regionie. Krom’rosh i Demar chcą obalić dowódcę, a Tran’gul i Ashe szukają zapisków o magii kultu.", quests = {94968, 94972, 94975, 94982, 94983, 94984, 96771}},
            {title = "To, co wynosimy z wyprawy",
                text = "Po walce poza dowodami na działalność kultu da się odzyskać też przedmioty przydatne w kolejnych wyprawach. Forma znaleziona w Krol’dok trafia do kuźni we własnej osadzie. Część trofeów Przymierza trzeba najpierw oczyścić z obcej energii.", quests = {94973, 94974, 94980, 94981, 94997, 94998}},
        },
        sources = {dungeons, rivergladesQuests, "https://everfor.gg/quests/data/"},
    },
    {
        title = "Powderfuse Port i interesy z piratami",
        zones = {16591},
        chapters = {
            {title = "Port utrzymuje kontakty po obu stronach",
                text = "Kreza zna Friz z dawnych interesów, a Farholde zdobywa u niej amunicję za skóry. Gdy piraci Eastsea zaczną odbierać ładunki, portowy zarządca Whizzbuzz i sama Friz mają własne powody, by odpowiedzieć.", quests = {93976, 94925, 94928, 95059, 95062, 95119, 95288}},
            {title = "Windstead i statki Eastsea",
                text = "Po zaatakowaniu Windstead piraci mogą dalej wchodzić w głąb lądu i sprowadzać posiłki morzem. Whizzbuzz chce użyć ich własnego prochu, żeby odciąć tę drogę. Osobno Friz wysyła własną wiadomość kapitanowi Bentcoinowi.", quests = {95122, 95123, 95124, 95165, 95293, 95294}},
            {title = "Fracht na drugi kontynent",
                text = "Układy Friz sięgają Booty Bay i Steamwheedle Port. Jedna odnoga prowadzi przez kontrakt z Bloodsail Buccaneers i spór z Venture Co. Druga zaczyna się od odprawy skrzyni i zamienia się w pościg za dłużnikiem w Tanaris.", quests = {95295, 95296, 95312, 95321, 95322, 95325, 95326, 95327, 95383, 95472}},
        },
        sources = {riverglades, rivergladesQuests},
    },
    {
        title = "Mieszkańcy Farholde i jego okolic",
        zones = {16591},
        chapters = {
            {title = "Kto karmi i zaopatruje twierdzę",
                text = "Wheelerowie hodują konie dla garnizonu. Turner uprawia nowe drzewa w miejscach dawnego wyrębu, a Cassandra dzieli się z jego drwalami nadwyżkami plonów. Dzięki tym pobocznym zleceniom widać gospodarstwa, od których zależy życie za murami Farholde.", quests = {94613, 94614, 94615, 94617, 94618, 94842, 94843, 94857, 94861, 94992, 95330}},
            {title = "Kaplica i lazaret",
                text = "Rowland i Lowley opiekują się rannymi i podtrzymują pamięć o poległych. Gdy choroba zaczyna się szerzyć w garnizonie, z kaplicy rusza śledztwo w sprawie wody pitnej.", quests = {95603, 95613, 95615, 96081, 96082, 96083, 96084, 96085}},
            {title = "Tessa, Gray i Emma",
                text = "Sprawa zaczyna się od zapłakanego dziecka i prośby o jabłka. Szukanie tego, czego Emmie brakuje, przenosi cię z twierdzy do portowej gospody. Tam możesz zobaczyć, co powstrzymuje jej ojca przed powrotem.", quests = {95561, 95913, 95961, 95988, 95957, 95975}},
        },
        sources = {rivergladesQuests},
    },
    {
        title = "Łowcy i wynalazcy Riverglades",
        zones = {16591},
        chapters = {
            {title = "Tropy na równinie",
                text = "Cornelius i Neza rozpoznają na znalezionej czaszce ślady zębów. W obu wersjach śledztwa wywabiasz lwa głosem rannego ptaka. Rzeka ma własnego drapieżnika. Wheatley obawia się o konie, a Tan’jani urządza polowanie z nagrodą za kieł Ghostmawa.", quests = {95983, 95984, 95986, 95991, 95992, 96103, 96104, 96105}},
            {title = "Kopalnia na papierze",
                text = "Gelinda odkryła skały, które mogą być warte wydobycia. Potrzebuje kogoś do oczyszczenia jaskini ze smoków i próbki, którą pokaże przyszłym wspólnikom. Oba questy biorą się z tego samego interesu.", quests = {95792, 95934}},
            {title = "Czego jeszcze można szukać przy wodzie",
                text = "Sleebo chce zasilić maszynę gazem z mokradeł. Argo chce udowodnić, że w okolicy pływa potwór z jego opowieści. Obaj liczą na próbę w terenie, chociaż tylko jeden może z góry powiedzieć, co za chwilę zostanie uruchomione.", quests = {95260, 95261, 95267, 96063, 96067}},
        },
        sources = {rivergladesQuests},
    },
    {
        title = "Aerie Peak i gryfy Wildhammer",
        zones = {47},
        chapters = {
            {title = "Gniazdo jeźdźców Kurdrana",
                text = "W Falach Ciemności Kurdran Wildhammer przyjmuje w Aerie Peak ludzi Przymierza, a jego jeźdźcy ruszają do walki na gryfach. W zadaniach z Aerie Peak widać, jak bliska jest ta więź. Gdy znika potomek Swiftwinga, mistrz gryfów wysyła ludzi daleko poza własną twierdzę.", quests = {1450, 1451, 2988, 2989, 2990, 2992, 2993, 2994}},
            {title = "Wiadomość dla krasnoludów",
                text = "Z punktu widzenia Revantusk Wildhammer szkolą gryfy do polowania na trolle i wzmacniają się dzięki elfom z Quel’Danil. Markhor prosi o trofeum ze starego gryfa. Otho idzie dalej i każe zanieść ostrzeżenie pod studnię w Aerie Peak.", quests = {7830, 7841, 7842, 7843}},
        },
        sources = {tides, hinterlandsQuests, "https://www.wowhead.com/forever/quest=2988/witherbark-cages"},
    },
    {
        title = "Revantusk i najazd z Jintha’Alor",
        zones = {47},
        chapters = {
            {title = "Trzy klany na tych samych wzgórzach",
                text = "Revantusk zajmują wybrzeże. Witherbark mają własne wioski, a Vilebranch kontrolują Jintha’Alor i okoliczne świątynie. Yayo’jin przypomina, że wspólne pochodzenie nie powstrzymuje Vilebranch przed atakowaniem innych trolli. Ich wypady dotykają również mieszkańców plaży.", quests = {7839, 7840, 7844}},
            {title = "Jedna noc, dwie rodziny",
                text = "Podczas tego samego najazdu Vilebranch porwali starszego Torntuska i zabili Malkhora, brata Markhora i kapitana straży. Revantusk próbuje uwolnić więźnia, odzyskać szczątki kapitana i znaleźć kogoś, kto stanie na czele straży.", quests = {7845, 7846, 7847, 7849, 7862}},
            {title = "Kapłanka i rytuały",
                text = "Torntusk wiąże zajadłość Vilebranch z naczyniami używanymi w rytuałach Hexx. W tej samej twierdzy Yeh’kinya szuka reliktu z czasów dawnych imperiów trolli, bo proroctwo przypisuje mu władzę nad esencją Hakkara.", quests = {4787, 7850, 7861, 86616}},
        },
        sources = {hinterlandsQuests, "https://www.wowhead.com/forever/quest=7845/kidnapped-elder-torntusk"},
    },
    {
        title = "Witherbark od Grom’gol do ołtarza Shadry",
        zones = {47},
        chapters = {
            {title = "Rachunki za dawny sojusz",
                text = "Nimboya w Grom’gol oskarża Witherbark o zdradę Thralla. Revantusk ma też własny problem z czarownikiem Ti’ikiem. Gdy Rin’ji prosi o ratunek, wie, że członek jego klanu musi mieć coś do zaoferowania, żeby zyskać pomoc Hordy.", quests = {2742, 2782, 2932, 8273, 98203}},
            {title = "Butelki, które interesują aptekarzy",
                text = "Zwykły jad pająków z okolic Shadra’Alor okazuje się zbyt słaby, by wyjaśnić zawartość butelek. Lydon potrzebuje wiedzy trolli z Sen’jin o rytuale Witherbark. W ten sposób lokalne znalezisko przykuwa uwagę aptekarzy na drugim kontynencie i w Undercity.", quests = {2933, 2934, 2935, 2937, 2938}},
        },
        sources = {hinterlandsQuests, "https://www.wowhead.com/forever/quest=2937/summoning-shadra"},
    },
    {
        title = "Szmaragdowy Sen za portalem w Seradane",
        zones = {47},
        chapters = {
            {title = "Znajome miejsca w innym świecie",
                text = "Przez portal w Seradane Korlian kieruje wyprawy do odpowiedników Skulk Rock, Shaol’watha i Agol’watha w Szmaragdowym Śnie. Po drugiej stronie zwykłe punkty orientacyjne pomagają odnaleźć zwiadowców i miejsca skażone przez koszmar.", quests = {81786, 81787, 81788, 81789, 81817, 81820}},
            {title = "Co można odzyskać z Koszmaru",
                text = "Zwiadowcy szukają zagubionych druidów i przedmiotów przejętych przez stworzenia ze Snu. Korlian prosi też zbieraczy o rośliny, rudę i muszle, których magię można wykorzystać do odwracania szkód.", quests = {81826, 81830, 81832, 81833, 81834, 81835, 81850, 81851, 81852}},
        },
        sources = {hinterlandsQuests, "https://www.wowhead.com/forever/quest=82068/fight-the-nightmare-incursions"},
    },
    {
        title = "Strażnice i pochodnia Windblade’a",
        zones = {51},
        chapters = {
            {title = "Plan przeciw czterem wieżom",
                text = "Windblade chce przełamać obronę Dark Iron, zanim straż zdąży odpowiedzieć. Każdy etap przygotowań dotyczy innego elementu pochodni. Płomień pochodzi od żywiołaków i golemów, trzonek powstaje z broni nadzorców, a zaklęcie na osłonę pochodzi od wyznawców Ragnarosa.", quests = {3441, 3442, 3443, 3452}},
            {title = "Od kuźni do posterunków",
                text = "Gdy pochodnia jest gotowa, instrukcje przejmuje giermek Maltrake. W środku każdej wieży trzeba zostawić ogień, którego załoga nie będzie umiała ugasić. Po powrocie czeka zapieczętowana skrzynia.", quests = {3453, 3454, 3462, 3463, 3481}},
        },
        sources = {searingGorgeQuests, "https://www.wowhead.com/forever/quest=3441/divine-retribution"},
    },
    {
        title = "Thorium Brotherhood i skradziony topnik",
        zones = {51},
        chapters = {
            {title = "Nadzorca, który zmienił stronę",
                text = "Maltorius opuścił Thorium Brotherhood, żeby objąć stanowisko w kopalni Dark Iron. Burninate podejrzewa, że urząd dostał za przepis na topnik. Przy tym samym wypadzie do Slag Pit możesz odzyskać plany i wykonać rozkaz Oilfista.", quests = {7701, 7722, 7728, 7729}},
            {title = "Od receptury do pracy w kuźni",
                text = "Odzyskanie receptury daje Burninate’owi szansę wznowienia produkcji. Kolejne dostawy podtrzymują pracę bractwa. Wyprawy do Blackrock Depths pozwalają z czasem przynieść osad, który kowal dodaje do mieszanki.", quests = {7727, 7736, 7737, 8241, 8242}},
            {title = "Ludzie uwięzieni pod rozpadliną",
                text = "W Slag Pit pracują niewolnicy. Gospodarze Hordy i Przymierza słyszą o ich położeniu i widzą sposób wykorzystania nowo zaklętych kamieni powrotu. Ich zlecenia zaczynają się przy tym od znacznie przyziemniejszego problemu z zapasem żywności.", quests = {97486, 97487, 97488, 97489}},
        },
        sources = {searingGorgeQuests, "https://www.wowhead.com/forever/quest=7722/what-the-flux",
            "https://legacyofwarcraft.com/db/forever/quest/97487.html"},
    },
    {
        title = "Suntara i ostatni list Doriusa",
        zones = {51},
        chapters = {
            {title = "Co znaleźli archeolodzy",
                text = "Ironforge szuka kamieni Suntara, a ciężko ranny Dorius ma wieści z wykopalisk. Jego list mówi o ekipie zniewolonej magią i o pracy, którą Lathoric każe jej wykonywać pod rozpadliną.", quests = {3367, 3368}},
            {title = "Ołtarz, relikt i Obsidion",
                text = "Żeby uwolnić archeologów, trzeba zrozumieć związek ołtarza z artefaktem strzeżonym przez Twilight’s Hammer. Tymczasem Lathoric nadal ma do dyspozycji konstrukt, nad którym zmuszał ekipę do pracy.", quests = {3372, 3566}},
        },
        sources = {searingGorgeQuests, "https://www.wowhead.com/forever/quest=3368/suntara-stones"},
    },
    {
        title = "Wykopaliska Whelgara i relikt",
        zones = {11, 16732, 1638},
        chapters = {
            {title = "Praca archeologów na cudzym terenie",
                text = "Whelgarowi zależy na odzyskaniu znalezisk z mokradeł. W Forever pojawia się dodatkowa droga przez thicket i działania Dragonmaw. Open the Maw każe sprawdzić zarówno ludzi przy wejściu, jak i to, co zdradzają ich rozkazy.", quests = {299, 95646, 95663, 95682}},
            {title = "Kto rozpozna znalezisko",
                text = "Elder Knowledge zawozi relikt daleko od wykopalisk, do Thunder Bluff. Earthen Echo prowadzi z nim do Mulna Earthfury w Mulgore. Dzięki tej drodze widać, że odnalezienie przedmiotu i zrozumienie, czym jest, to dwie różne sprawy.", quests = {95664, 98823}},
        },
        sources = {riverglades, dungeons},
    },
    {
        title = "Faldir’s Cove i sprawy Blackwater",
        zones = {45},
        chapters = {
            {title = "Zatoka schowana za górami",
                text = "W Arathi łatwo trzymać się dróg między Hammerfall a Stromgarde. Zejście do zatoki prowadzi do zupełnie innej historii. Załoga Blackwater potrzebuje pomocy przy ludziach i ładunku, do których trudno dotrzeć z brzegu.", quests = {663, 662}},
            {title = "Co wraca do Booty Bay",
                text = "Profesor Phizzlethorpe prowadzi wyprawę do jaskini. Próbka klejnotu z późniejszego etapu trafia do Seahorna w Booty Bay. Na mapie to odległe punkty, ale dla załogi zatoki obie lokacje należą do tego samego szlaku.", quests = {665, 666, 669}},
        },
        sources = {"journal.source.faldir"},
    },
    {
        title = "Gdy Shimmering Flats potrzebuje sponsora",
        zones = {400, 33},
        chapters = {
            {title = "Tor na solnej równinie",
                text = "Na Shimmering Flats wyścigi wymagają ludzi, części i dostępu do nowych pomysłów. Stan toru widać w drobnych prośbach załóg. Sponsor dla Pozzika pozwala rozwiązać jeden problem, po czym wyprawa przenosi się na drugi kontynent.", quests = {1175, 1178}},
            {title = "Technologia Venture Co.",
                text = "Baron Revilgaz szuka dostępu do nowych regulatorów z maszyn Venture Co. Projekt jest u nadzorcy Cazzle’a przy Lake Nazferiti. Powrót z planami do Booty Bay spina sprawę dżungli z rywalizacją na pustynnym torze.", quests = {1180, 1181, 1182, 1183}},
        },
        sources = {"journal.source.sponsor"},
    },
    {
        title = "Pola nad Mrocznym Portalem",
        zones = {4, 8},
        chapters = {
            {title = "Nethergarde z książek",
                text = "W Przez Mroczny Portal twierdza Nethergarde jest pierwszą linią obrony, kiedy orkowie znów ruszają z Draenoru. Podczas wyprawy w Forever nadal możesz stanąć między twierdzą a portalem i zobaczyć, jak małą odległość musiała osłaniać załoga."},
            {title = "Co pozostało na ziemi",
                text = "Zadania Kum’ishy pokazują inną stronę krajobrazu. Bada kryształy i przedmioty, które można znaleźć na spalonej ziemi. Wyprawa wyjaśnia przez konkretne znaleziska, skąd wzięła się jego obsesja na punkcie miejscowych osobliwości.", quests = {2521, 2522, 3501}},
        },
        sources = {portal, "journal.source.kumisha"},
    },
    {
        title = "Silithidy od Feralas po Un’Goro",
        zones = {357, 440, 490},
        chapters = {
            {title = "Dwa śledztwa w tym samym lesie",
                text = "Taurenów z Camp Mojache niepokoją coraz śmielsze ataki gnolli Woodpaw. Nocne elfy z Feathermoon szukają zaginionego kuriera Raschala. Horda przejmuje plany gnolli, a Przymierze bada znaleziony nóż i szuka plecaków. Oba tropy prowadzą do gniazda Zukk’ash.", quests = {2862, 2863, 2902, 2903, 7730, 7731, 7732, 4124, 4125, 4127, 4129, 4130, 4131, 4135, 4265, 4266, 4267}},
            {title = "Studnie, które wysychają",
                text = "W Tanaris kompania wodna szuka kolejnych źródeł dla Gadgetzan. Gobliny zauważają, że woda znika w pobliżu gniazda Centipaar, a ich mierniczy przepada w Gaping Chasm. Gdy Pestlezugg bada próbki, posyła swój raport do tych samych ludzi, którzy słyszą o silithidach z Feralas.", quests = {992, 82, 10, 110, 113, 32, 162}},
            {title = "Kolonia w kraterze",
                text = "Gadgetzan próbuje wyjaśnić, jak kolonie silithidów współdziałają. W Un’Goro Pestlezugg wykorzystuje ślady robotnic do zwabienia królowej Gorishi i zbiera dowody, które później mają przekonać władze obu frakcji do zajęcia się sprawą.", quests = {4496, 4507, 4508, 4509}},
        },
        sources = {feralasQuests, tanarisQuests},
    },
    {
        title = "Relikty elfów w Solarsal i Ravenwind",
        zones = {357},
        chapters = {
            {title = "Feathermoon pod obserwacją",
                text = "Pierwszy zwiad elfów uznał Solarsal za opuszczone ruiny. Pojawienie się naga zmieniło ocenę Shandris. Musi osłaniać twierdzę, więc wysyła niewielki oddział pod dowództwem Latronicusa, żeby sprawdzić, czego szukają Hatecrest.", quests = {2866, 2867, 3130, 2869, 2870, 2871}},
            {title = "Książka za zdjęcie żółwia",
                text = "Troyas szuka w starych kronikach opisu laski z ruin. Daryn pożyczy tom, jeśli uda się sfotografować olbrzymiego żółwia w Hinterlands. Aparat trzeba odebrać od Curgle w Tanaris. Po tej wyprawie Troyas może wreszcie sprawdzić, do czego służyły laska i wciąż płonące ognie w Ravenwind.", quests = {2939, 2940, 2941, 2944, 2943, 2879, 2942}},
        },
        sources = {feralasQuests, "https://www.wowhead.com/forever/quest=2944/the-super-snapper-fx"},
    },
    {
        title = "Grimtotem i smoki z Feralas",
        zones = {357},
        chapters = {
            {title = "Dlaczego w Camp Mojache pytają o rogi",
                text = "Zaczyna się od płaszcza, który Krueg chce uszyć dla Korrin. Gdy dowiaduje się o taurenach napotkanych podczas zbierania skrzydeł, rozpoznaje klan Grimtotem i przypomina sobie o nagrodzie Belgroma w Orgrimmarze. W innej części lasu Blaise pada ofiarą zasadzki Grimtotem. Po ataku może porozumiewać się tylko na piśmie.", quests = {2973, 2974, 2976, 92878}},
            {title = "Klatki zauważone ze zbocza",
                text = "Kindal i Jer’kai odkrywają, że Grimtotem przetrzymują smocze młode. Zależy im na uwolnieniu więźniów, zanim ktokolwiek zdąży ich przenieść. Dalsze zadania pokazują, ile opieki wymaga jedno ocalałe jajo po zakończeniu walki.", quests = {2969, 2970, 2972, 3841, 3842, 3843, 4297, 4298}},
        },
        sources = {feralasQuests},
    },
    {
        title = "Szmaragdowy Sen po drugiej stronie Dream Bough",
        zones = {357},
        chapters = {
            {title = "Bliźniacze Kolosy po drugiej stronie",
                text = "Arunnel wysyła wyprawy przez portal w Dream Bough. Kolosy i ruiny pomagają odnaleźć drogę także we Śnie. Dzieci Cenariusa uległy Koszmarowi, a w altanie w Oneiros zachowało się jajo, które trzeba wynieść spod skażonych smoków.", quests = {81855, 81856, 81857, 81858, 81861}},
            {title = "Ślady strażników i zaginieni druidzi",
                text = "Na stokach można odzyskać notatki strażnika, a między Kolosami nadal krąży gajowy Alondrius. Zadania Arunnel prowadzą aż do ruin Ravenwind, gdzie druidka Treemender śpi wśród atakujących harpii.", quests = {81863, 81870, 81874}},
        },
        sources = {feralasQuests},
    },
    {
        title = "Gadgetzan walczy o wodę",
        zones = {440},
        chapters = {
            {title = "Kto trzyma pustynne studnie",
                text = "Wastewander wyrzucili pracowników kompanii wodnej ze studni. Stąd żądanie Bilgewhizzle’a, nagroda za Calipha i zapłata za każdy odzyskany bukłak. Woda jest w Gadgetzan dość cenna, żeby targować się nią również o zasilacz potrzebny do badań.", quests = {1690, 1691, 1707, 1878, 2781, 379, 654, 841}},
            {title = "Napój Marina Noggenfoggera",
                text = "Marin szuka czegoś do picia w gruczołach pustynnych stworzeń. Gdy miejscowa rosa okazuje się niesmaczna, Sprinkle przypomina sobie grzyb z Hinterlands, którym kiedyś ratowała potrawy siostry. Przepis zaczyna się więc od pragnienia i wyprawy po składnik, który zmieni smak napoju.", quests = {2605, 2606, 2641, 2661, 2662}},
        },
        sources = {tanarisQuests, "https://www.wowhead.com/forever/quest=2641/sprinkles-secret-ingredient"},
    },
    {
        title = "Steamwheedle i piraci na szlaku do Booty Bay",
        zones = {440},
        chapters = {
            {title = "Czyj rum jest mocniejszy",
                text = "Spór dwóch barmanów zaczyna się od zakładu i obietnicy przesłania butelki do Booty Bay. Skradziona dostawa prowadzi do Cuerga i jego ludzi. Zlecenia Kartelu w tym samym obozie pokazują, że piraci planują rabunki przy pomocy rozkładu rejsów.", quests = {2872, 2873, 2874, 2875, 2876, 2882, 8365, 8366}},
            {title = "Druga strona goblińskiego szlaku",
                text = "Fizzgrimble wysyła przesyłkę do siostrzanego portu w Riverglades. To kolejny powód, dla którego Steamwheedle przydaje się bezpieczna żegluga. Kartel przyjmuje też materiały na żagle i uzbrojenie od ludzi, którzy chcą odzyskać jego zaufanie.", quests = {95144, 9268}},
        },
        sources = {tanarisQuests, "https://www.wowhead.com/forever/quest=2882/cuergos-gold"},
    },
    {
        title = "Marvon, Yeh’kinya i zatopiona świątynia",
        zones = {357, 440},
        chapters = {
            {title = "Wąż na kamieniu Marvona",
                text = "Angelas szuka wieści o badaczu, który opuścił Ratchet, by zająć się ruinami trolli. Wspomnienie posągów węży ze Swamp of Sorrows pomaga Marvonowi rozpoznać symbol na kamieniu, który leży w jego warsztacie. Osobno bada ozdoby Sandfury, wzorowane jego zdaniem na hydrze Gahz’rilli.", quests = {3445, 3444, 3161}},
            {title = "Skrzeczydła i proroctwo Yeh’kinyi",
                text = "Yeh’kinya prosi o esencję ptaków z Feralas. Chce sprawdzić ich związek z wierzeniami trolli, a dalszy trop prowadzi do reliktu w Jintha’Alor i wysłannika Zandalaru, który zna historię Hakkara.", quests = {3520, 4787, 8182}},
        },
        sources = {feralasQuests, tanarisQuests, hinterlandsQuests},
    },
    {
        title = "Kronika berła Ahn’Qiraj",
        zones = {440},
        chapters = {
            {title = "Zadanie podpisane przez Anachronosa",
                text = "W zapisach o otwarciu bram Ahn’Qiraj Anachronos powierza poszukiwaczowi odzyskanie części berła, które są powiązane z różnymi smoczymi stadami. To jeden z powodów, dla których tak wiele śladów tego wydarzenia prowadzi do Tanaris.", quests = {8555, 8742}},
            {title = "Smoczy rękopis i zaginiony podręcznik",
                text = "Zapisków Azuregosa nie sposób odczytać bez pomocy Naraina. Tłumacz potrzebuje podręcznika, którego części Doctor Weavil rozrzucił po Azeroth. Odczytany tekst daje projekt boi, którą trzeba dopiero zbudować z rzadkich materiałów.", quests = {8576, 8577, 8597, 8598, 8606, 8620, 8728}},
        },
        sources = {tanarisQuests, "https://questing.wiki/wow-forever/quests/8555/", "https://questing.wiki/wow-forever/quests/8742/"},
    },
}

local byQuest, byZone, contextByQuest = {}, {}, {}
KH.QuestStories = {all = stories, byQuest = byQuest, byZone = byZone, contextByQuest = contextByQuest}
for _, story in ipairs(stories) do
    for _, chapter in ipairs(story.chapters) do
        if chapter.quests and chapter.quests[1] then
            story.key = chapter.quests[1]
            break
        end
    end
    for _, zone in ipairs(story.zones) do
        byZone[zone] = byZone[zone] or {}
        table.insert(byZone[zone], story)
    end
    local seen = {}
    for _, chapter in ipairs(story.chapters) do
        for _, id in ipairs(chapter.quests or {}) do
            contextByQuest[id] = contextByQuest[id] or chapter
            if not seen[id] then
                seen[id] = true
                byQuest[id] = byQuest[id] or {}
                table.insert(byQuest[id], story)
            end
        end
    end
end
