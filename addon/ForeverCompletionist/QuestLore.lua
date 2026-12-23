local _, KH = ...

-- Original Polish summaries of the Forever quest records. Questie still owns
-- objectives, availability and location data. Key every entry by quest ID.
local toogaOasis = {area = 440, x = 41.2, y = 54.3, label = "map.escort_stop", name = "Tooga"}
local spectator = {area = 357, x = 61.9, y = 30.1, name = "Griniblix the Spectator"}
local function shadowHold(options)
    local entry = options or {}
    entry.area, entry.x, entry.y, entry.label = 361, 35.3, 58.7, "quest.shadow_hold"
    entry.entrance = true
    return entry
end

local function maulTrophy(mob, item)
    return {maulMob = mob, maulItem = item, endpoints = spectator,
        description = "The Maul to otwarta arena PvP na dziedzińcu między wejściami do Dire Maul w Feralas. Zostań na zewnątrz instancji.",
        tip = "Porozmawiaj z Griniblixem na trybunach nad areną. Zachowaj trofeum do Maul or Nothing!"}
end

-- Directions supplement Questie objectives. Coordinates always use the outdoor
-- zone or city map, even when the quest belongs to an instance or class.
-- Each point is {pin role, landmark name, x, y}. An empty list means text only.
KH.QuestRoutes = {}
local function route(key, area, points, quests, turnIns)
    local path = {hint = "route." .. key, area = area, points = points}
    for _, id in ipairs(quests) do
        KH.QuestRoutes[id] = {available = path, active = path}
    end
    for _, id in ipairs(turnIns == true and quests or turnIns or {}) do
        KH.QuestRoutes[id].ready = path
    end
    return path
end

route("sunnyglade", 16591, {
    {"entrance", "Sunnyglade", 49.7, 46.2},
}, {94727, 95417, 95601, 95602, 95427}, true)
route("klunk", 16591, {
    {"entrance", "Klunk", 76.0, 26.0},
}, {95425})
route("shroud", 16591, {
    {"entrance", "Twilight’s Shroud", 27.7, 36.8},
}, {96015})
route("familiars", 14, {
    {"entrance", "Burning Blade Coven", 45.0, 56.0},
}, {792, 1485})
route("yarrog", 14, {
    {"entrance", "Burning Blade Coven", 45.0, 56.0},
}, {794})
route("skull_rock", 14, {}, {827})
route("northwatch", 17, {
    {"landmark", "Whessan", 60.0, 55.0},
    {"landmark", "Captain Fairmount", 62.0, 55.0},
    {"landmark", "Smythe", 63.0, 57.0},
}, {891})
route("perrine", 85, {
    {"landmark", "Nightmare Vale", 51.7, 67.5},
}, {370})
route("vachon", 85, {
    {"landmark", "Captain Vachon", 78.8, 56.1},
}, {371})
route("melrache", 85, {
    {"landmark", "Captain Melrache", 79.4, 25.3},
}, {372})
route("fargodeep", 12, {
    {"entrance", "Fargodeep Mine", 39.0, 82.0},
}, {47, 60, 62})
route("goldtooth", 12, {
    {"entrance", "Fargodeep Mine", 39.0, 82.0},
}, {87})
route("neals", 12, {
    {"landmark", "Northshire Abbey", 49.5, 41.5},
}, {3905}, true)
route("jasperlode", 12, {
    {"entrance", "Jasperlode Mine", 61.8, 53.9},
}, {76})
route("jasperlode_work", 12, {
    {"entrance", "Jasperlode Mine", 61.8, 53.9},
}, {91723, 91732})
route("kirith", 4, {}, {2721}, true)
route("cornelius", 1, {}, {98319}, true)
route("mazthoril", 618, {
    {"landmark", "Mazthoril", 52.8, 55.8},
}, {6501}, true)

-- Instance approaches. Only list quests that require this trip.
route("blackmaw", 16, {
    {"entrance", "Blackmaw Hold", 38.5, 33.3},
    {"portal", "Blackmaw Hold", 35.0, 23.4},
}, {92065, 92066, 92069, 92343, 92344, 97173, 97198})
route("kroldok", 16591, {
    {"portal", "Krol'dok Stronghold", 37.5, 37.9},
}, {94968, 94972, 94975, 94982, 94983, 94984, 96771})
route("shapers", 490, {
    {"approach", "Marshal’s Refuge", 49.8, 7.1},
    {"portal", "Shaper’s Terrace", 48.2, 5.7},
}, {95790, 95924, 95925, 95926, 95928, 97049})
route("alcaz", 15, {
    {"landmark", "Alcaz Prison", 74.6, 14.6},
}, {95262, 95309, 95454, 96332, 96334, 96381, 96335, 96772}, {95262, 95309, 95454, 96335})
route("drowned", 33, {
    {"landmark", "Sunken Hollow", 21.4, 27.9},
}, {95775, 95776, 95787, 95788, 95789, 95791, 96774, 97130})
route("lordaeron", 85, {
    {"portal", "Ruins of Lordaeron", 63.3, 67.5},
}, {92421, 92422, 95195, 95216, 95250})
route("wetlands", 11, {
    {"approach", "Thelgen Rock", 53.9, 65.4},
    {"portal", "Excavation Site", 48.1, 56.5},
}, {95697, 98815, 95646, 95772}, {95772})
route("dalaran", 130, {
    {"entrance", "City of Dalaran", 69.3, 45.6},
}, {96986, 92456, 92457, 96988, 92489, 96987})
route("thanes", 1537, {
    {"entrance", "The High Seat", 46.3, 52.3},
    {"approach", "Old Ironforge", 38.1, 52.9},
    {"portal", "Hall of Thanes", 28.4, 47.8},
}, {96395, 96394, 96393, 96403}, {96395})
local mouth = route("wailing", 17, {
    {"entrance", "Wailing Caverns", 46.0, 36.0},
}, {914, 962, 1491})
route("magglish", 17, {
    {"entrance", "Wailing Caverns", 46.0, 36.0},
}, {959})
-- Nalpak and Ebru give and receive these quests above the main cave.
route("wailing_eye", 17, {
    {"entrance", "Nalpak · Ebru", 46.0, 35.7},
}, {1486, 1487}, true)
for _, id in ipairs({1486, 1487}) do KH.QuestRoutes[id].active = mouth end
route("temple", 8, {
    {"entrance", "Sunken Temple", 69.6, 53.4},
}, {1475, 1445, 4143, 4146, 3446, 3447, 9053, 8418, 8413, 8422, 8425, 1446, 8232, 8253, 8257, 8236, 3528, 3373}, {3446, 3447, 3373})

KH.QuestLore = {
    -- The Nesingwary expedition. The three hunters run parallel trials.
    [583] = {
        description = "W obozie Nesingwary’ego każdy z trzech myśliwych sprawdza inną umiejętność. Ajeck zajmuje się tygrysami, Erlgadin panterami, a Hemet raptorami. Najpierw poznajesz gospodarza wyprawy, potem możesz podejmować te próby równolegle.",
        tip = "Porozmawiaj z Hemetem Nesingwarym w obozie ekspedycji.",
    },
    [185] = {
        description = "Ajeck Rouack bierze cię na próbę przed trudniejszymi wyprawami. Zaczyna od młodych tygrysów, żebyś przywykł do tropienia zwierząt w dżungli w pobliżu obozu. To pierwszy z czterech etapów jego sprawdzianu.",
        tip = "Zabij 10 Young Stranglethorn Tigers i wróć do Ajecka.",
    },
    [186] = {
        description = "Po pierwszej próbie Ajeck podnosi poprzeczkę. Powierza ci dorosłe tygrysy, zanim dopuści cię do polowania na starsze osobniki. Dla ekspedycji dowodem umiejętności jest poradzenie sobie z coraz trudniejszą zwierzyną.",
        tip = "Zabij 10 Stranglethorn Tigers i zamelduj się ponownie u Ajecka.",
    },
    [187] = {
        description = "Ajeck Rouack sprawdza, czy jesteś gotów na finał polowania przed Hemetem Nesingwarym. Starsze tygrysy trudniej wytropić i trudniej pokonać. Ten etap ma dowieść, że po młodych i dorosłych osobnikach poradzisz sobie z najgroźniejszą zwierzyną.",
        tip = "Zabij 10 Elder Stranglethorn Tigers. Po powrocie do Ajecka możesz podjąć ostatnią próbę z tygrysicą Sin’Dall.",
    },
    [188] = {
        description = "W ostatniej próbie Ajeck wskazuje jedną konkretną tygrysicę, Sin’Dall. Jej łapa ma być dowodem, że potrafisz wytropić i pokonać zwierzę, które wybija się nawet wśród najgroźniejszych tygrysów Stranglethorn.",
        tip = "Pokonaj Sin’Dall i zanieś jej łapę do Ajecka.",
    },
    [190] = {
        description = "Sir S. J. Erlgadin prowadzi własną próbę, równoległą do polowań Ajecka i Hemeta. Na początek daje ci młode pantery, żeby sprawdzić, jak radzisz sobie ze zwierzyną kryjącą się w dżungli.",
        tip = "Zabij 10 Young Panthers i wróć do Erlgadina.",
    },
    [191] = {
        description = "Erlgadin chce zobaczyć, czy doświadczenie z młodymi panterami wystarczy na dorosłe. To drugi krok jego próby i przygotowanie do tropienia trudniejszych do zauważenia kotów.",
        tip = "Zabij 10 Panthers i oddaj zadanie u Erlgadina.",
    },
    [192] = {
        description = "Shadowmaw są trudniejsze do zauważenia, więc Erlgadin sprawdza teraz, jak tropisz ostrożne koty. Ta próba przygotowuje do finału, w którym sam wskazuje zwierzę godne doświadczonego myśliwego.",
        tip = "Zabij 10 Shadowmaw Panthers, a potem wróć do Erlgadina.",
    },
    [193] = {
        description = "W finale Erlgadin żąda kła Bhag’thery. Ten dowód zamyka polowanie na pantery, które zaczynałeś od młodych osobników w pobliżu obozu.",
        tip = "Zacznij od 49.4, 24.0 przy Mosh’Ogg Ogre Mound. Gdy tam jej nie ma, sprawdź 48.8, 20.0 oraz 47.2, 28.4. Kieł oddaj Erlgadinowi.",
    },
    [194] = {
        description = "Hemet sam prowadzi próby z raptorami. Zaczyna od Stranglethorn Raptors, dając ci okazję poznać ich zachowanie, zanim wyśle cię do groźniejszych gatunków.",
        tip = "Zabij 10 Stranglethorn Raptors i zamelduj się u Hemeta.",
    },
    [195] = {
        description = "Nesingwary przerzuca cię na Lashtail Raptors. Każdy etap jego próby zmienia gatunek zwierzyny i sprawdza, czy potrafisz zastosować zdobyte doświadczenie na nowym terenie.",
        tip = "Zabij 10 Lashtail Raptors i wróć do Hemeta.",
    },
    [196] = {
        description = "Tym razem Hemet kieruje cię przeciw Jungle Stalkers. To ostatnia próba z grupą zwykłych raptorów, zanim zleci polowanie na osobnika znanego mu z imienia.",
        tip = "Zabij 10 Jungle Stalkers i oddaj zadanie u Hemeta.",
    },
    [197] = {
        description = "Tethis jest dla Hemeta właściwym sprawdzianem umiejętności tropienia raptorów. Po trzech polowaniach na całe grupy masz wytropić jednego nieuchwytnego osobnika i wrócić z dowodem.",
    },
    [338] = {
        description = "Barnil próbuje odzyskać rozsypany rękopis wyprawy. Gdy pozostali myśliwi liczą trofea, on ratuje tekst, z którego ktoś ma się dowiedzieć o przygodach Nesingwary’ego. Poszczególne zadania odpowiadają czterem rozdziałom książki.",
        tip = "Przekaż Barnilowi brakujące strony w czterech zadaniach rozdziałów, a potem oddaj komplet.",
    },
    -- Stonard and the Misty Reed coast.
    [93663] = { -- Lost in Transit
        description = "Dar ze Stonard wymienia zapasy na ryby łowione przez draenei z The Harborage. Gobliński kurier, któremu powierzył dostawę, zaginął na bagnach. Dar chce dotrzymać umowy z osadą.",
        tip = "Poszukaj Mangled Corpse przy wodzie w okolicy 30.0, 54.3. Podnieś Courier's Shipment i zanieś prosto do Magtoora w The Harborage.",
    },
    [1418] = { -- Neeka Bloodscar
        description = "Helgrum the Swift próbuje utrzymać łączność między Stonard a Kargath. Obie placówki Hordy dzieli długa droga, a bliskość alianckiego Loch Modan utrudnia wymianę meldunków.",
        tip = "Neeka Bloodscar jest zwiadowczynią w Kargath w Badlands. Po rozmowie sprawdź, czy ma dla ciebie jej raport.",
    },
    [698] = { -- Lack of Surplus
        description = "Tok’Kar pilnuje wybrzeża i gotuje dla swojego oddziału. Dar ze Stonard prosi cię o dostarczenie mięsa na posterunek, bo żołnierze mają za mało czasu na polowanie.",
        tip = "Zbierz osiem Unprepared Sawtooth Flanks z dorosłych krokolisków. Dostawę oddajesz Tok’Karowi na południowo-wschodnim wybrzeżu.",
    },
    [699] = { -- Lack of Surplus
        description = "Posterunek Tok’Kara ma ostrzec Stonard w razie większego ataku od strony morza. Jego załoga wyrabia broń z pazurów krokolisków i potrzebuje kolejnej partii materiału.",
        tip = "Tym razem szukasz sześciu Sawtooth Snapper Claws. Wróć z nimi do Tok’Kara i weź następny etap prowadzący do Katara.",
    },
    [1422] = { -- Threat From the Sea
        description = "Tok’Kar zabiera się do pracy nad bronią z dostarczonych pazurów. W tym czasie wysyła cię do Katara, który potrzebuje wsparcia przy patrolowaniu plaży.",
        tip = "Na tym etapie wystarczy rozmowa z Katarem. Zlecenie na murloki dostaniesz dopiero od niego.",
    },
    [1426] = { -- Threat From the Sea
        description = "Katar chce przerzedzić murloki na Misty Reed Strand. Dla jego oddziału to obrona wybrzeża, a dla niego osobiście okazja do rozprawy ze stworami, których szczerze nie znosi.",
        tip = "Zabij po dziesięć Marsh Murlocs, Marsh Inkspewers i Marsh Flesheaters. Jeśli masz Fresh Meat, na plaży możesz po drodze zbierać też nogi krabów.",
    },
    [1427] = { -- Threat From the Sea
        description = "Kiedy patrol był w terenie, Tok’Kar skończył wyrabiać broń. Katar odsyła cię po nagrodę za pomoc na wybrzeżu.",
        tip = "Oddaj ten etap u Tok’Kara. Katar ma jeszcze Continued Threat z kolejną rundą murloków.",
    },
    [1428] = { -- Continued Threat
        description = "Katar wraca do sprawy murloków. Tym razem chce uderzyć także w ich wyrocznie, które nadal kręcą się po plaży.",
        tip = "Druga lista obejmuje po dziesięć Marsh Inkspewers, Marsh Flesheaters i Marsh Oracles.",
    },
    [1430] = { -- Fresh Meat
        description = "Dar ma w Orgrimmarze klientów na mięso wielkich krabów z bagien. Skoro wybierasz się na wybrzeże, proponuje ci zebrać towar na kolejną wysyłkę.",
        tip = "Zbierz dziesięć Monstrous Crawler Legs na plaży i w płytkiej wodzie. To ten sam rejon co patrole Katara.",
    },

    -- The Harborage and Fallow Sanctuary.
    [1389] = { -- Draenethyst Crystals
        description = "Magtoor opiekuje się draenei, którzy schronili się w The Harborage. Ich pobratymcy z Fallow Sanctuary zabrali święte kryształy. Magtoor obawia się, że bez draenetystu los jego osady będzie podobny do losu Lost Ones.",
        tip = "Sześć kryształów zbierasz z dużych niebieskich obiektów wokół chat i ognisk w Fallow Sanctuary. Możesz połączyć to z Blood of My Blood.",
    },
    [93429] = { -- Blood of My Blood
        description = "Karana mówi o Lost Ones jak o rodzinie, której nie potrafi już pomóc. Jej zdaniem ich przemoc zagraża reszcie draenei z The Harborage. Prosi cię o powstrzymanie napastników w Fallow Sanctuary.",
        tip = "Do celu liczy się kilka rodzajów Lost Ones. Przy okazji wypatruj niebieskich kryształów Magtoora.",
    },
    [93430] = { -- Taking the Bait Back
        description = "Pelluk utrzymuje, że jeden z Lost Ones przeciął mu żyłkę i uciekł ze szczęśliwą przynętą. Dla rybaka z małej osady to sprawa zapasów, a nie tylko urażonej dumy.",
        tip = "Szukaj Lost One Fisherman nad wodą na wschód od The Harborage. Odzyskaną przynętę oddaj Pellukowi.",
    },
    [93464] = { -- The Visiting Mage
        description = "Magtoor nie rozumie, skąd draenetyst czerpie swoją moc. Przypomina sobie ludzkiego maga, który ostrzegał przed oddaniem kryształów w niepowołane ręce. Magtoor chce teraz usłyszeć, co wiedział tamten gość.",
        tip = "Po oddaniu Draenethyst Crystals szukaj Azore’a Aldamorta w Desolace, w okolicy 39.0, 28.0, na zachód od Thunder Axe Fortress.",
    },
    [1392] = { -- Noboru the Cudgel
        description = "Noboru od dawna nęka draenei z The Harborage. Jego maczuga jest dla mieszkańców znakiem przemocy, jakiej doświadczyli ze strony Lost Ones.",
        tip = "Kliknij Noboru's Cudgel po zlootowaniu go z Noboru i zanieś maczugę Magtoorowi.",
    },
    [1393] = { -- Galen's Escape
        description = "Lost Ones więżą Galena Goodwarda w Fallow Sanctuary. Za wyprowadzenie go z obozu oferuje zawartość swojej skrzyni i obiecuje pokazać, jak ją otworzyć.",
        tip = "Po udanej eskorcie podejdź do Galen's Strongbox w jego obozie na północ od Stonard i tam oddaj zadanie.",
    },
    [93679] = { -- Visions of Another
        description = "Po lekturze przyniesionych notatek Magtoor rozmawia z Onku, najstarszym z wróżbitów osady. Onku ma wizję, która może pomóc w poszukiwaniach kuli z draenetystu.",
        tip = "Po przyjęciu zadania zostań z Magtoorem i obejrzyj wizję Onku w The Harborage.",
    },
    [93684] = { -- The Found One
        description = "Wizja Onku sugeruje, że na pustkowiach może żyć jeszcze jeden draenei poszukujący draenetystu. Magtoor wysyła cię do Blasted Lands, żebyś odnalazł go i zaoferował pomoc.",
        tip = "W Blasted Lands szukasz Kum’ishy the Collectora.",
    },

    -- The temple and the missing orders.
    [1424] = { -- Pool of Tears
        description = "Fel’zerul bada zatopioną świątynię Atal’Hakkar z polecenia wodza. Miejsce obserwują zielone smoki, a po dawnych mieszkańcach zostały rozrzucone przedmioty. Z artefaktów Fel’zerul chce odtworzyć wydarzenia, które doprowadziły do zatopienia świątyni.",
        tip = "Zbierasz dziesięć Atal'ai Artifacts wokół Pool of Tears. Zacznij od brzegu i płytkiej wody. Na ten etap wystarczy jezioro.",
    },
    [1429] = { -- The Atal'ai Exile
        description = "Skaut Fel’zerula odnalazł wyrok wygnania kapłana Atal’ai. Kapłan schronił się wśród trolli Witherbark i może wiedzieć, do czego służyły artefakty znalezione w jeziorze.",
        tip = "Zanieś pakunek do Atal’ai Exile w Shadra’Alor w The Hinterlands. Ten etap przygotowuje cię do późniejszej wyprawy do świątyni.",
    },
    [2622] = { -- The Missing Orders
        description = "Dowódca Ruag utrzymuje, że rozkazy wodza zostały wysłane. Posłańców napadły murloki i według Ruaga ocalał tylko ciężko ranny Bengor. To jedyny świadek, z którym możesz porozmawiać.",
        tip = "Bengor przebywa w karczmie w Stonard. Po rozmowie sprawdź jego dalsze zadanie.",
    },
    [2623] = { -- The Swamp Talker
        description = "Bengorowi udaje się opowiedzieć o zasadzce na drodze do Blasted Lands. Rozkazy zabrał murlok zwany Swamp Talkerem i według Bengora ukrywa się teraz w jaskini na wschodzie.",
        tip = "Poszukaj wejścia do jaskini w Stagalbog. Rozkazy oddajesz poległemu bohaterowi Hordy na drodze przy granicy z Blasted Lands.",
    },
    [3374] = { -- The Essence of Eranikus
        description = "Itharius należy do zielonych smoków i chce dotrzeć do tej części świadomości Eranikusa, która wciąż opiera się skażeniu. Oathstone pozwala ci przyjąć jego prośbę o pomoc.",
        tip = "Oddanie zadania zużywa Chained Essence of Eranikus. Przeczytaj cele karty, jeśli korzystasz z tego trinketu.",
    },
    [3512] = { -- In Eranikus' Own Words
        description = "Eranikus jest zawieszony między snem a śmiercią. Itharius ma nadzieję, że ludzkie medium potrafiące przemawiać do zmarłych pomoże nawiązać kontakt z uwięzionym smokiem.",
        tip = "Rozmowa z Umbranse the Spiritspeaker odbywa się we wschodnim Winterspring.",
    },

    -- Travelers whose objectives lead across several zones.
    [1116] = { -- Dream Dust in the Swamp
        description = "Krazek z Booty Bay ma zdobyć informacje o Nazzu dla ludzi z toru wyścigowego w Shimmering Flats. Zanim odezwie się do swoich kontaktów, prosi cię o pył z małych bagiennych smoków.",
        tip = "Przyjmij zadanie u Krazeka przed podróżą z Booty Bay. Dziesięć Specks of Dream Dust wraca do tego samego goblina.",
    },
    [93176] = { -- My Little Friends
        description = "Amaryllis Webb od lat bada małe stworzenia, ale opieka nad własną kolekcją przywiązała ją do bagien. Powierza ci zestaw początkującego entomologa i wysyła po trzy nowe okazy.",
        tip = "Otwórz Entomology Starter Kit i użyj dołączonej siatki na każdym z trzech okazów. Pierwsze miejsca do sprawdzenia to Arbor Tarantula w Stranglethorn Vale (45.5, 19.6), Hay Weevil w Arathi (32.4, 28.5) i Flesh Picker przy Kodo Graveyard w Desolace (53.3, 58.3). Włącz Critters and Companions w ustawieniach nameplate’ów, żeby łatwiej zobaczyć owady.",
    },
    [624] = { -- Cortello's Riddle, Booty Bay to the swamp
        description = "Od znaleziska na pokładzie pirackiego statku zaczyna się pościg za serią wskazówek Cortella. Pierwsza zagadka prowadzi spod Booty Bay do starej przeprawy w Swamp of Sorrows.",
        tip = "Szukaj A Soggy Scroll pod mostem w zachodniej części bagien. Zejdź do wody przy moście, zamiast szukać z poziomu drogi.",
    },
    [625] = { -- Cortello's Riddle, the swamp to Dustwallow
        description = "Rozmoknięta kartka skryta pod mostem zawiera kolejną zagadkę. Cortello tym razem każe opuścić Eastern Kingdoms i szukać śladu na bagnach Kalimdoru.",
        tip = "Następna wskazówka jest w jaskini w południowo-zachodniej części Dustwallow Marsh.",
    },

    -- Alliance entries also present in the zone database.
    [93585] = { -- This Light of Mine
        description = "Father Tuttle przybył w imieniu Kościoła Świętego Światła. Liczy, że rozmowa z draenei otworzy Przymierzu drogę do sojuszu na bagnach. Potrzebuje eskorty przez teren zajęty przez Lost Ones.",
        tip = "Zostań blisko Tuttle’a aż do The Harborage. To zadanie Przymierza.",
    },
    [1396] = { -- Encroaching Wildlife
        description = "Watcher Biggs utknął na bagnach. Miejscowe drapieżniki podchodzą coraz bliżej, więc prosi o oczyszczenie okolicy.",
    },
    [1421] = { -- The Lost Caravan
        description = "W Fallow Sanctuary pozostała skrzynia z karawany Biggsa. Zawiera odczynniki, których nie da się łatwo zastąpić na tym odludziu.",
        tip = "Poszukaj Caravan Chest w Fallow Sanctuary i zanieś Wizards' Reagents do Biggsa.",
    },
    [1398] = { -- Driftwood
        description = "Biggs nadal próbuje doprowadzić wóz do porządku. Drewno wyrzucone na brzeg może posłużyć jako materiał do naprawy.",
        tip = "Zbierz osiem Sundried Driftwood z wybrzeża.",
    },
    [1425] = { -- Deliver the First Shipment
        description = "Biggs zebrał najcenniejsze zapasy ocalałe po atakach na karawanę. Powierza ci dostawę do Nethergarde Keep, placówki Przymierza strzegącej okolic Mrocznego Portalu.",
    },
    [1423] = { -- The Lost Supplies
        description = "Na rozrzuconych po bagnach zapasach wciąż widnieje znak kwatermistrza Nethergarde Keep. Jeśli zabierzesz ładunek, możesz zwrócić go Lungertzowi.",
    },
    [94929] = { -- Deliver the Second Shipment
        description = "Biggs ma drugą pilną przesyłkę, tym razem dla dawnego znajomego w Riverglades. To okazja, by poznać drogę łączącą bagna z twierdzą Farholde.",
        tip = "Zanieś Shipment to Farholde Keep do Demara Branta.",
    },

    -- Rog'mar, Sunnyglade and the Horde's path into Krol'dok Stronghold.
    [93786] = { -- A Message in Blood
        description = "Krom’rosh pamięta, jak ludzie zajęli niewielką farmę za rzeką. Mieli tam drewno i kamień, a z czasem rozszerzyli wpływy aż po Farholde. Atak na Meadowsbrook ma im przypomnieć, że Horda wciąż ma tu własny przyczółek.",
    },
    [93787] = { -- Food for the Taking
        description = "Krom’rosh chce uderzyć też w zapasy Farholde. Woli przejąć żywność z Meadowsbrook, zanim ludzie zdążą wykorzystać ją do zaopatrzenia własnych oddziałów. Przyda się Rog’mar, które ma wrogów po obu stronach rzeki.",
        tip = "Zbierz 6 Feed Satchels na tej samej farmie, na której robisz A Message in Blood.",
    },
    [94480] = { -- A Gift From Our Enemies
        description = "Zdobyta na farmie żywność trafia do Gorga w Rog’mar. Ma z niej ugotować posiłek dla sojuszników placówki. Krom’rosh już teraz liczy, że przydadzą się w starciu z gnollami i coraz śmielszymi kultystami.",
    },
    [94483] = { -- Show Them How It's Done
        description = "Zwiadowcy Hordy znaleźli nad rzeką obozy szkoleniowe Farholde. Krom’rosh chce osłabić ich patrole i zmusić ludzi do skupienia sił wokół twierdzy. To da Rog’mar czas, żeby zająć się kolejnym zagrożeniem.",
    },
    [94672] = { -- Encroaching Twilight
        description = "Sunnyglade było ludzką osadą, zanim zajęli je wyznawcy Twilight’s Hammer. Tran’gul widzi w jego upadku ostrzeżenie dla Rog’mar. Wysyła cię do ruin, żeby ograniczyć siły kultu, zanim ruszą na kolejne osady.",
        tip = "Weź jednocześnie Twilight Missives. Jeśli masz już zadanie Fuzzle’a, te same walki pomogą ci zebrać kości.",
    },
    [94680] = { -- Twilight Missives
        description = "Tran’gul pamięta czasy, gdy w Riverglades działały tylko małe grupki kultystów. Teraz ktoś koordynuje ich działania. Meldunki shadowmancerów mogą wyjaśnić, co ściągnęło tylu wyznawców do Sunnyglade.",
        tip = "Zbierz 3 Twilight Missives z Twilight Shadowmancerów w Sunnyglade.",
    },
    [94727] = { -- Digging for Answers
        description = "Tran’gul dowiaduje się, że kult prowadzi wykopaliska. Podejrzewa poszukiwania źródła mocy i chce usłyszeć, co wiedzą robotnicy. Górnik w tunelach pod Sunnyglade może powiedzieć więcej niż kapłani kultu.",
    },
    [94961] = { -- Biting the Hand, collect the finger bones
        description = "Fuzzle siedzi w klatce w wieży w Sunnyglade. Gnoll pokazuje ci odrobinę złota i proponuje układ. Chce zemsty na kultystach, a jako dowód przysługi żąda kości z ich palców. W zamian obiecuje pokazać, gdzie trzyma skarb.",
        tip = "Zbierz 20 Twilight Finger Bones z kultystów w Sunnyglade i wróć do Fuzzle’a w wieży.",
    },
    [94963] = { -- Biting the Hand, escort
        description = "Fuzzle dostał dowód zemsty i chce teraz wydostać się z ruin. Zna drogę do swojej skrytki, ale potrzebuje kogoś, kto pomoże mu przejść przez ulice pełne kultystów. Zapłatę obiecuje, gdy obaj będziecie bezpieczni.",
        tip = "Trzymaj się Fuzzle’a podczas wyjścia z Sunnyglade. Zadanie oddajesz przy jego skrzyni, Fuzzle’s Treasure.",
    },
    [95278] = { -- It Is Time, Brother...
        description = "Da’grosh wysyła do brata meldunek o tym, co znaleźli zwiadowcy. Krom’rosh pamięta, jak w dzieciństwie Da’grosh namawiał go do wspólnej służby w Hordzie. Dla obu sprawa obrony Rog’mar ma też wymiar osobisty.",
    },
    [94975] = { -- A Token of Vengeance
        description = "Da’grosh chce pomścić sojuszników, którzy ucierpieli z rąk Twilight’s Hammer. Zwiadowcy widzieli, jak nocą kultyści wchodzą do jaskiń w pobliżu Krol’dok. Tam masz szukać ludzi odpowiedzialnych za najazdy.",
    },
    [94968] = { -- Eye of Mugg
        description = "Z wypraw do wnętrza twierdzy wróciło niewielu zwiadowców. Krom’rosh wie już, że kultyści mają znacznie mocniejszą pozycję, niż sądził. Chce rozbić ich siły w Krol’dok i dostać dowód, że Overlord Mugg nie żyje.",
    },
    [94972] = { -- Tome of Twilight
        description = "Meldunki z Sunnyglade pomogły ustalić, że kult ma szersze plany. Tran’gul liczy, że w twierdzy jego przywódcy trzymają zapiski, których nie powierzają podwładnym. Prosi cię o odzyskanie księgi Nar’gurka.",
    },
    [94973] = { -- Krol'dok Moulding
        description = "Przy kuźni w twierdzy Tunk ma formę, którą można wykorzystać do odlania klucza. Jeśli ktoś w Rog’mar rozpozna jej przeznaczenie, Horda zyska własny sposób otwierania bram wewnątrz Krol’dok.",
    },
    [94974] = { -- Key Ingredients
        description = "Kreza Darkthorn ocenia, że zużyta forma wytrzyma jeszcze jeden odlew. Podtrzymuje żar w kuźni i czeka na materiały, z których zrobi klucz do wewnętrznych przejść twierdzy.",
        tip = "Przynieś 12 Iron Bar i 4 Thick Leather do Krezy w Rog’mar.",
    },

    -- Riverglades quest cards, ordered by ID.
    [93788] = { -- Borrowed Blades
        description = "Ludzie kontrolują tartak Turnera, a kultyści naciskają od zachodu. Kreza i Gur’dok chcą przetopić siekiery drwali na broń dla Rog’mar, żeby zaopatrzyć kuźnię mimo walk.",
    },
    [93971] = { -- Farholde Scouting Report
        description = "Dokument nosi pieczęć Farholde. Dla Krom’rosha to szansa, by poznać plany ludzi zza rzeki z ich własnego raportu.",
    },
    [93976] = { -- The Goblin Trader
        description = "Kreza wykonała osobne ostrze dla goblinki z portu, która ma kontakty w całych Wschodnich Królestwach. Masz jej powiedzieć, że rachunki między nimi są wyrównane. Goblini pamiętają takie przysługi.",
    },
    [94481] = { -- A Serving of Strength
        description = "Gorg przerobił zdobyczne zapasy z Meadowsbrook na gulasz dla rekrutów. Możesz zobaczyć, jak łup z pierwszego wypadu Krom’rosha trafia wprost na poligon Rog’mar.",
    },
    [94532] = { -- Gnoll Infestation
        description = "Kultyści wyparli część gnolli ze swoich terenów, ale w Bristle Hills wciąż napadają one na podróżnych. Neza chce udrożnić szlak dla sojuszników Rog’mar.",
    },
    [94533] = { -- Snargl's Snout
        description = "Starzejący się Snargl zagrzewa gnolle z Bristle Hills swoim jazgotem. Neza chce uciszyć przywódcę i zatrzymać jego ryj jako trofeum.",
    },
    [94535] = { -- Bristle Hills Bandits
        description = "Górnicy Rog’mar wydobyli rudę na południu, lecz zagarnęły ją gnolle. Kreza wysyła cię po surowiec, który już raz kosztował robotników sporo pracy.",
    },
    [94556] = { -- Jom-jom's Escape
        description = "Jom-jom zakradł się tu w poszukiwaniu przyjaciela i teraz chce tylko wrócić do domu. Wyprowadź go do Clugfista w Bolder’ok, gdzie będzie wśród swoich.",
    },
    [94613] = { -- My Kingdom for a Horse
        description = "Farholde opiera część obrony na kawalerii. Zniknięcie całego stada Wheelerów stawia jej dalsze działania przeciw Hordzie pod znakiem zapytania, więc jedziesz wypytać Benjy’ego.",
    },
    [94614] = { -- Freshwater Fiends
        description = "Mudfiny zajęły brzeg, z którego korzystały zwierzęta Wheelerów. Benjy stracił przy okazji ulubione łowisko i chętnie odzyskałby jedno i drugie.",
    },
    [94615] = { -- Foal Play
        description = "Benjy rankiem zastał puste stajnie. Podejrzewa każdego od orków po dzikie zwierzęta, więc ślady przy gospodarstwie są pierwszą pewną wskazówką.",
    },
    [94617] = { -- Coyote Huntin'
        description = "Gdy murloki wyparły kojoty znad rzeki, wataha przerzuciła się z ryb na konie. Benjy liczy, że po śmierci ciemnego Sootfura reszta watahy rozproszy się.",
    },
    [94618] = { -- Wheeler's Fleeing Steeds
        description = "Części koni nie ma wśród ofiar watahy. Benjy daje ci paszę ze stajni, żeby oswoić przerażonego uciekiniera i sprowadzić go do domu.",
    },
    [94668] = { -- Bloodmaster's Ring
        description = "Po starciach z ogrami kultu Clugfist dopuszcza cię do prób w Bolder’ok. Od tej pory twoim łącznikiem z areną będzie wygadany goblin Jezap.",
    },
    [94669] = { -- Pay to Play
        description = "Jezap pobiera opłatę za twoje rzekome bezpieczeństwo. Dla goblina to interes, a dla Clugfista dowód, że naprawdę zamierzasz wejść na arenę.",
    },
    [94670] = { -- Bloodmaster's Ring
        description = "Buzzbeak otwiera zawody. Jezap sprzedaje publiczności historię o bestii, która chętnie oczyściłaby twoje kości, i każe ci mimo to wejść do dołu.",
    },
    [94678] = { -- Gnoll Infestation
        description = "Gnolle z Bristle Hills od dawna zagrażają osadnikom poza murami Farholde. Cedric chce, żeby z Southern Watch dało się znów bezpiecznie ruszyć na północ.",
    },
    [94679] = { -- Snargl's Snout
        description = "Cedric wie, jak wielką wagę gnolle przywiązują do siły. Wybiera Snargla, bo utrata tak znanego wojownika ma zachwiać morale całej bandy.",
    },
    [94733] = { -- Our Ogre Friend
        description = "Pomiędzy starciami Jezap prosi o prywatną przysługę. Obiecał opiekę nad dzikiem Chub’choba, więc kieruje cię do Gobama, który wie, czym nakarmić Snufflesnout.",
    },
    [94734] = { -- A Boar's Delight
        description = "Gobam zna upodobania Snufflesnout. Słodkie jagody z gospodarstwa nad morzem i rośliny znad rzeki mają się zamienić w przysmak dla dzika.",
    },
    [94737] = { -- A Treat for a Friend
        description = "Gobam pakuje wszystko, co lubi Snufflesnout, i prosi cię o dostarczenie paczki Jezapowi. Prosi też o coś znacznie trudniejszego. Spróbuj namówić goblina, żeby mniej gadał.",
    },
    [94739] = { -- Bloodmaster's Ring
        description = "Jezap zna Kronka od dawna. W zapowiedzi podkreśla, że ogr ma prostą strategię i dość siły, żeby mu ona wystarczyła.",
    },
    [94744] = { -- The Wayward Warrior
        description = "Brat Krom’rosha, Da’grosh, wyruszył z własnym zwiadem, zanim dotarły posiłki. Po osłabieniu Sunnyglade ciężar walk przesuwa się pod zachodnią twierdzę kultu.",
    },
    [94745] = { -- Carving a Path
        description = "Da’grosh patrzy na szeregi Twilight’s Hammer za murami i widzi przeciwników zbyt ufnych w swoją magię. Twój atak ma otworzyć drogę w głąb Twilight’s Shroud.",
    },
    [94748] = { -- Break Their Chains
        description = "Kult zaskoczył zwiad Rog’mar, zanim ten zdołał zaatakować. Da’grosh się wyrwał, ale jego ludzie wciąż siedzą w klatkach na terenie twierdzy.",
    },
    [94768] = { -- Bring Me His Head
        description = "Notatki Tran’gula wskazały Kilgara jako dowódcę miejscowych kultystów. Po odbiciu zwiadowców Da’grosh chce uderzyć w sam środek twierdzy i pomścić na nich zasadzkę.",
    },
    [94829] = { -- What We Lost
        description = "Elbrim uprawiał ziemię dla cywilów i armii, która miała go chronić. Gdy kultyści zniszczyli gospodarstwo, po robotnikach zostały pamiątki. Odzyskujesz je, żeby złożyć je na ich grobach.",
    },
    [94832] = { -- Belle's Ring
        description = "Pierścień Belle wciąż czeka na rozpoznanie. Daythor znał dawny regiment lepiej od innych, więc może połączyć pamiątkę z konkretną osobą i jej rodziną.",
    },
    [94842] = { -- Unsavory Plant Food
        description = "Turner ma własny przepis na nawóz. Skorupy raków, obornik i głowy murloków cuchną, ale zdaniem drwala pozwalają nowym drzewom rosnąć jak chwasty.",
    },
    [94843] = { -- From Seed to Sprout
        description = "Podczas wyrębu drwale zbierają nasiona, a Turner wykorzystuje zrobiony dla niego nawóz do odnowienia lasu. Teraz możesz posadzić młode drzewa tam, gdzie obóz już pracował.",
    },
    [94857] = { -- If a Tree Falls, and No One Hears...
        description = "Curly’ego przygniotło drzewo. Sam się nie wydostanie, a krew i dzikie zwierzęta sprawiają, że liczy się szybki powrót po pomoc do obozu Turnera.",
    },
    [94858] = { -- All That's Left
        description = "Elbrim ukrył rodzinę i innych bezbronnych ludzi w stodole, sądząc, że ominą ich walki. Po ataku kultu prosi cię o odzyskanie pamiątek, bo sam nie ma siły tam wrócić.",
    },
    [94861] = { -- Helping Hands
        description = "Hurley po nieobecności Curly’ego spodziewał się kolejnego wypadku. Ruszy z tobą osobiście, żeby wyciągnąć kolegę spod drzewa, zanim będzie za późno.",
    },
    [94877] = { -- Saving Sunnyglade
        description = "Demar patrzy na Sunnyglade przez pryzmat ludzi, którzy uciekli stamtąd do Farholde. Skoro pomoc ze Stormwind nie nadeszła, miejscowy garnizon sam próbuje odbić ruiny.",
    },
    [94879] = { -- Scraps of Knowledge
        description = "Ashe podejrzewa, że ataki kultu są koordynowane z jednego miejsca. Porzucone stronice mają zdradzić więcej o tym planie niż dotychczasowe wypady żołnierzy.",
    },
    [94881] = { -- Curious Trinkets
        description = "W kulcie praktykujący magię cieszą się szczególnymi względami. Ashe chce zbadać ich amulety, bo są jednocześnie oznaką pozycji i próbką magii Twilight’s Hammer.",
    },
    [94884] = { -- An Unsettling Discovery
        description = "Uwolniony badacz jest zbyt osłabiony, by nieść kryształ pełen energii. Prosi cię o dostarczenie próbek Ashe, podczas gdy sam spróbuje wydostać się z jaskini.",
    },
    [94885] = { -- Field Marshal's Log
        description = "Ktoś skrupulatnie zapisywał ruchy wojsk kultu po całym regionie. Dziennik przetrwał, ale po jego właścicielu ani śladu. Demar może rozpoznać, czyje to zapiski.",
    },
    [94886] = { -- The Western Front
        description = "Patrol sierżanta Riftana zaginął podczas pilnowania zachodniej granicy. Odkrycia Ashe sugerują, że żołnierze weszli prosto na teren głównej bazy Twilight’s Hammer.",
    },
    [94887] = { -- Saving Marshal Ryan
        description = "Ostatnie meldunki Ryana prowadzą pod zachodnią fortecę. Jego własny dziennik jest teraz najlepszym tropem dla tych, którzy próbują sprowadzić marszałka do domu.",
    },
    [94888] = { -- No Soldier Left Behind
        description = "Każda próba wysłania gońca kończy się pojmaniem kolejnych ludzi Riftana. Sierżant chce najpierw odzyskać uwięzionych zwiadowców, a klucze noszą czempioni kultu.",
    },
    [94889] = { -- Carving a Path
        description = "Riftan widzi, że kult gromadzi ludzi szybciej, niż Farholde dostaje wsparcie. Obawia się, że odwrót tylko przeniesie przyszłą bitwę pod bramy jego domu.",
    },
    [94890] = { -- Bring Me His Head
        description = "Po odbiciu jeńców Riftan chce wykorzystać zamieszanie w szeregach kultu. Kilgar zaszył się w twierdzy, a sierżant liczy, że jego śmierć pozbawi podwładnych dowództwa.",
    },
    [94891] = { -- News to Farholde
        description = "Riftan zostaje obserwować fortecę. Odsyła cię do Ashe z głową Kilgara. Uważa, że to wystarczy za cały raport.",
    },
    [94892] = { -- Dying Wish
        description = "Umierający Ryan powierza ci swój znak marszałkowski dla Demara. W ostatnich chwilach myśli o Abigail i o tym, że powinien był wrócić do domu.",
    },
    [94893] = { -- Delivering Closure
        description = "Abigail, narzeczona Ryana, została w Stormwind po ich nieporozumieniu i nigdy nie przeniosła się do Farholde. Demar powierza ci doręczenie wiadomości o jego śmierci i znaku, który po nim pozostał.",
    },
    [94894] = { -- The Twilight Threat
        description = "Farholde szykowało się do walki z Hordą, a teraz grozi mu wojna na dwa fronty. Demar chce, by Bolvar zobaczył dowód zagrożenia i wreszcie wysłuchał apelu o pomoc.",
    },
    [94907] = { -- A Small Favor
        description = "Amulety kultu prowadzą Ashe do pomysłu na rytuał. Chce, żebyś przy przewodniku energii przywołał sługę Twilight’s Hammer i zamknął go w kamieniu dusz do przesłuchania.",
    },
    [94923] = { -- Hats Off
        description = "Robbie zgubił urodzinowy kapelusz od siostry podczas zabawy nad rzeką. Prosi o dyskrecję, bo rodzina zabroniła mu tam chodzić ze względu na murloki.",
    },
    [94924] = { -- Hunting the Hunters
        description = "Cornelius uważa kłusowników z Rog’mar za zagrożenie zarówno dla mieszkańców, jak i dla stad na równinie. Wysyła cię za ich grupami patrolującymi otwarty teren.",
    },
    [94925] = { -- A Fur Trade
        description = "Farholde potrzebuje specjalnej amunicji, której samo nie zdobywa. Terral dogadał się z handlarzem z Powderfuse Port i potrzebuje na wymianę skór lwów z równiny.",
    },
    [94926] = { -- Drop the Hammer
        description = "Przerośnięty młot Komuka zdradza, kto się nim posługiwał. W rękach mieszkańców Farholde przyda się przede wszystkim jako dowód, że ogr już im nie zagrozi.",
    },
    [94927] = { -- Dunston Checks Out
        description = "Dunston sam rozepnie kajdany i chce iść najkrótszą drogą przez środek obozu. Potem zamierza poszukać pomocy medycznej. O wyniku ucieczki masz donieść Corneliusowi samodzielnie, bo Dunston chce uniknąć wymówek.",
    },
    [94928] = { -- A Few Furs for Friz
        description = "Friz zna już warunki wymiany z Farholde. Dostarczasz skóry ze stada, których potrzebuje gobliński port, i domykasz swoją część umowy na dostawy amunicji.",
    },
    [94931] = { -- Stolen Saws
        description = "Nocne wypady gnolli na tartak kończą się zwykle kradzieżą ostrzy pił. Halligan podejrzewa, że przerabiają je na broń, i wysyła cię po nie do ich obozów.",
    },
    [94962] = { -- Bloodmaster's Ring
        description = "Po dwóch zwycięstwach Jezap dalej studzi twoje ambicje mistrzowskie. Na trzecią rundę wprowadza Bonegnawa, którego traktuje jako niespodziankę dla ciebie i widowni.",
    },
    [94964] = { -- Bloodmaster's Ring
        description = "Kolejny rywal ma podtrzymać zainteresowanie widowni. Jezap ostrzega, że Mog’thar będzie poważniejszym przeciwnikiem niż jego lekki ton mógłby sugerować.",
    },
    [94965] = { -- Bloodmaster's Ring
        description = "Jezap zamierza użyć przysmaku w kolejnej rundzie, bo Snufflesnout wpada przy nim w szał. Masz zyskać uznanie ogrów, a twoim przeciwnikiem jest ukochany dzik Chub’choba.",
    },
    [94992] = { -- Rescue Roundup
        description = "Zbiegły koń zaufał ci na tyle, żeby ruszyć za tobą. Odprowadzasz go do Wheelerów, którzy próbują odzyskać resztkę stada po ataku kojotów.",
    },
    [94999] = { -- Eyes for the Watchman
        description = "Fredericks zagląda na ranczo podczas patroli. Eleanor chce mu podziękować drobnym podarunkiem, ale musi zostać z młodszym bratem i dopilnować gospodarstwa.",
    },
    [95033] = { -- On the Other Side
        description = "Tan’jani poleca ci starego znajomego z Feralas. Uzer’i jest znany w Camp Mojache z magii, ale według Tan’janiego to również myśliwy, który doceni twoją pomoc.",
    },
    [95059] = { -- Frazzlespark's Crate
        description = "Friz ma przesyłkę dla Demara, która pokazuje, że Farholde utrzymuje kontakty handlowe z goblinami. Zapamiętała też, że dowódca lubi, gdy zwraca się do niego pełnym tytułem.",
    },
    [95062] = { -- Frazzlespark's Crate
        description = "Friz wysyła przez ciebie skrzynię do Krom’rosha. Zaleca pośpiech i ostrożność, a jej znajomość z Rog’mar widać najlepiej po tym, jak mało chce powiedzieć o ładunku.",
    },
    [95063] = { -- Bloodmaster's Ring
        description = "Chub’chob, dotychczasowy mistrz Bolder’ok, ma już powody, by brać cię osobiście. Przed finałem Jezap wreszcie przyznaje, ile warta była jego opłata za bezpieczeństwo.",
    },
    [95064] = { -- Preventative Measures
        description = "Po rozprawie z kłusownikami Cornelius kieruje uwagę na rekrutów Rog’mar. W ich poligonie na równinie widzi kolejny krok ku zajęciu ziem należących według niego do Farholde.",
    },
    [95066] = { -- The Rog'mar Situation
        description = "Cornelius uznaje działania przeciw Rog’mar za czytelny sygnał, że Farholde będzie bronić równiny. Wracasz z meldunkiem do Demara, który oceni wynik całej operacji.",
    },
    [95118] = { -- Saltwater Savages
        description = "Na murloki narzekają marynarze, rybacy i nawet dzieci Whizzbuzza. Whizzbuzz ma port do prowadzenia, więc zleca oczyszczenie wybrzeża komuś z zewnątrz.",
    },
    [95119] = { -- Unfriendly Competition
        description = "Piraci Eastsea rabują ładunki i topią statki. Whizzbuzz liczy szkody w złocie i chce zacząć od załóg, które zapuszczają się najbliżej jego portu.",
    },
    [95120] = { -- WANTED: Old Rot-Chum
        description = "Rybacy nazwali szczególnie agresywnego murloka Old Rot-Chum. Gdy zaczął napadać na łodzie w pobliżu wysepek, Whizzbuzz wywiesił ogłoszenie z nagrodą.",
    },
    [95121] = { -- A Taste of the Sea
        description = "W barze Fimba codziennie królują pieczony dzik i pieczona ryba. Kucharz planuje morski gulasz, a według niego świeże murlocze oczy to atut miejscowej kuchni.",
    },
    [95122] = { -- Unchecked Expansion
        description = "Załogi z pierwszego wypadu były tylko częścią Eastsea. Silniejszy oddział splądrował i spalił Windstead, więc Whizzbuzz chce powstrzymać go przed wejściem w głąb lądu.",
    },
    [95123] = { -- A Blast Ye Scurvy Dogs!
        description = "Po rozprawie z częścią piratów zostają ich statki, którymi mogą sprowadzić posiłki. Whizzbuzz ma plan i zamierza użyć prochu zgromadzonego przez samych Eastsea.",
    },
    [95124] = { -- Admiral Lamora
        description = "Whizzbuzz chce dopaść admirała oraz odzyskać część strat w postaci jego łupu. Lamora trzyma skarb na jednym ze statków, więc szukasz i kapitana, i jego skrytki.",
    },
    [95147] = { -- The Lost Scout
        description = "Bolain jest pobity i ma zakażone ugryzienie w nodze. Każe ci zabrać wiadomość do Daltona, ale nawet teraz nie chce przyznać kapitanowi racji.",
    },
    [95148] = { -- Southern Watch Gnoll Report
        description = "Dalton złagodził treść zakrwawionego meldunku Bolaina, zanim wysłał go dalej. W Farholde mają się dowiedzieć, jak się sprawy mają z gnollami, podczas gdy kapitan zostaje na posterunku.",
    },
    [95156] = { -- Stuff 'Em and Stick 'Em
        description = "Zużyte manekiny nie wystarczają już do szkolenia garnizonu Farholde. Ember prosi o siano od Wheelerów na nowe wypełnienie i obiecuje wynagrodzić ich za dostawy.",
    },
    [95162] = { -- Paletusk Harvesting
        description = "Na’zok hoduje dziki na jednym z niewielu terenów poza kontrolą ludzi lub kultystów. Ogry pozwalają mu zostać za udział w pieczystym, a Rog’mar potrzebuje coraz więcej mięsa.",
    },
    [95163] = { -- Drive Them Back
        description = "Gorgegut odstrasza ludzi sprawniej, niż pilnuje młodych dzików. Te, które uciekły za rzekę, trzeba zagonić z powrotem, bo Na’zokowi zależy na zachowaniu stada.",
    },
    [95165] = { -- See Ya, Scallywags!
        description = "Odzyskany proch zamienia się w ładunki na trzy statki Eastsea. Ładownie przy armatach podpowiadają, jak Whizzbuzz zamierza wzmocnić wybuch.",
    },
    [95181] = { -- Twilight Scouting Report
        description = "Azka prowadzi zwiad pod nosem kultystów. Każe ci odejść po cichu z meldunkiem, zanim Twilight’s Hammer odkryje następną osobę z Rog’mar w tych wzgórzach.",
    },
    [95183] = { -- Step One: Rock
        description = "Hamur uznał, że standardowa ogrza broń jest na ciebie za duża. Zgodził się zrobić mniejszą, jeśli przyniesiesz mu znad rzeki kamienie godne jego warsztatu.",
    },
    [95184] = { -- The Sharpest of Blades
        description = "Ember postanawia przejść od wypchanych manekinów do lekcji o prawdziwym ostrzu. Osełki mają pokazać rekrutom, ile w walce daje porządnie utrzymana broń.",
    },
    [95219] = { -- From Port to Port
        description = "Friz potrzebuje dostawy do Feathermoon Stronghold, po drugiej stronie oceanu. Zapakowała najlepsze porto szczelnie i wyraźnie liczy, że beczka dojedzie w jednym kawałku.",
    },
    [95254] = { -- WANTED: Trapclaw
        description = "Trapclaw kradnie przynętę i przecina rybakom żyłki pod pomostami. Fimbo widzi w jego wielkim szczypcu szansę na nowe danie i obiecuje ci porcję.",
    },
    [95260] = { -- Terrors From the Deep
        description = "Na skórze namalowano długoszyją bestię wynurzającą się z fal, używając tego, co było pod ręką nad morzem. W Powderfuse Port można sprawdzić, czy któryś marynarz widział ją na żywo.",
    },
    [95261] = { -- It Takes Guts
        description = "Argo rozpoznaje potwora z opowieści, z których dotąd śmiali się jego sąsiedzi. Chce zwabić go pod murlocze wyspy zapachem wnętrzności i grzybów z jaskini pod Windstead.",
    },
    [95267] = { -- The Monster Surfaces
        description = "Argo każe rzucić przygotowaną przynętę tam, gdzie woda niesie świeże szczątki statku. Głowa potwora ma dowieść, że pijany rybak od początku widział coś prawdziwego.",
    },
    [95288] = { -- Smuggler's Paradise
        description = "Eastsea przechwycili towar, który Friz wcześniej sama ukradła. Goblinka uważa to za złamanie zasad fachu i urządza ci pierwszą lekcję odzyskiwania własności.",
    },
    [95293] = { -- Smuggler's Special
        description = "Friz odczytuje kradzież jako próbę przejęcia jej interesów przez Bentcoina. Wysyła kapitanowi specjalnie przygotowaną skrzynię i każe ci wręczyć ją osobiście.",
    },
    [95294] = { -- Smuggler's Bargain
        description = "Przesyłka Friz wymusiła zmianę tonu rozmów z Eastsea. Nowy kapitan woli zawrzeć układ, niż dalej odpierać kolejne wypady ludzi wysyłanych przez goblinkę.",
    },
    [95295] = { -- I Know a Guy
        description = "Friz ma kontakt z piratami za pośrednictwem Ruzzgota w Booty Bay. Po sprawie Eastsea pokazuje ci, że na południu podobne interesy robi się pod inną nazwą.",
    },
    [95296] = { -- Shipping and Handling
        description = "Friz przekazuje ci skrzynię do Steamwheedle Port. Po starciach z piratami następna lekcja obejmuje odprawę celną i odzyskiwanie należności.",
    },
    [95312] = { -- Coming to Collect
        description = "Tazzik utrzymuje, że zainwestował pieniądze Friz w zakład na Slugjawa. Po rzekomą wygraną wysyła cię do organizatora walk w Gadgetzan i zasłania się bólem pleców.",
    },
    [95321] = { -- Tazzik's Dues
        description = "Fizbuz wie, że zawodnik Tazzika odpadł niemal od razu. Skoro nie ma wygranej do odebrania, wracasz na nabrzeże, gdzie dłużnik może już szukać statku.",
    },
    [95322] = { -- Get the Goods
        description = "Ruzzgot kupuje od Bloodsail Buccaneers to, za co Friz jest skłonna zapłacić. Posyła cię do skrzyni za miastem, gdzie piraci mieli zostawić zamówiony ładunek.",
    },
    [95325] = { -- We've Been Robbed!
        description = "Ruzzgot już zapłacił za towar i podejrzewa, że przejęła go Venture Co. W księgach kompanii nad jeziorem Nazferiti można szukać śladu agenta odpowiedzialnego za kradzież.",
    },
    [95326] = { -- The Big Payback
        description = "Rejestr Venture Co. ujawnia, że kradzież była zaplanowana i odnotowano w nim kolejne dostawy Ruzzgota. Ostatni wpis pozwala namierzyć agenta, który przejął przesyłkę.",
    },
    [95327] = { -- All's Well That Ends Well
        description = "Ruzzgot odzyskał ładunek i może wywiązać się z umowy z Friz. Dla niego to zakończony interes, bo już czeka na kolejny statek od Southsea Pirates.",
    },
    [95329] = { -- Out in the Field
        description = "Demar chce meldunku z samotnej wieży obserwującej ruchy Hordy na równinie. Ostrzega, że Cornelius dostał tak odległy posterunek po części za swoje małomówne usposobienie.",
    },
    [95330] = { -- Love Thy Neighbor
        description = "Cassandra sprzedaje plony w Farholde, a w dobrych sezonach odkłada nadwyżkę dla sąsiadów. Tym razem możesz zanieść świeże jedzenie drwalom Turnera, którzy rzadko mają taki wybór.",
    },
    [95383] = { -- Shipping and Handling
        description = "Odrobina złota poprawia pamięć Steamfizzle’a. Po odprawie możesz zanieść sekretną skrzynię Tazzikowi na nabrzeże, gdzie nikt nie chce przyłapać portowego urzędnika na rozmowie o ładunku.",
    },
    [95417] = { -- The Purple Ones
        description = "Clubtoe widział, jak znajomi znikali w jaskini. Ci, którzy wrócili, mieli purpurową skórę i zachowywali się obco. Prosi cię o sprawdzenie, co spotkało resztę.",
    },
    [95418] = { -- Spread the Word
        description = "Clubtoe słyszał, że Clugfist zerwał z kultem i zabrał innych na wzgórza. Teraz sam chce pójść ich śladem, a jedną z głów Chogg’Zaca oddaje Tran’gulowi na dowód.",
    },
    [95420] = { -- Land of Giants
        description = "Tran’gul widzi szansę na odnowienie dawnego sojuszu orków i ogrów. Głowa Chogga ma pokazać krewnym Clubtoe, że Rog’mar również wystąpiło przeciw kultowi.",
    },
    [95424] = { -- Might Makes Right
        description = "Dla Clugfista o miejscu w Bolder’ok rozstrzyga siła. Pierwsza próba dla przybysza polega na pokonaniu ogrów, które nadal walczą dla Twilight’s Hammer.",
    },
    [95425] = { -- Unworthy Champion
        description = "Klunk był mistrzem Clugfista i otrzymał od niego broń. Zabrał ją i wrócił do Twilight’s Hammer z grupą ogrów. Przywódca Bolder’ok chce odzyskać oręż i rozliczyć dawnego czempiona.",
    },
    [95426] = { -- Rog'mar Supplies
        description = "Farholde zna problem dostaw przerywanych przez miejscowe bandy. Cornelius chce wykorzystać tę samą słabość po drugiej stronie i odebrać zapasy rekrutom Rog’mar.",
    },
    [95427] = { -- Twilight No More!
        description = "Po odkryciu śmierci przyjaciół Clubtoe obwinia dwugłowego Chogg’Zaca. Obietnica większej siły kosztowała jego ziomków życie, więc ogr prosi cię o pomoc w zemście.",
    },
    [95428] = { -- Clugfist's Decree
        description = "Po obu próbach Clugfist pozwala przybyszom z Hordy bywać w Bolder’ok. Jego decyzja jest warunkowa, ale Krom’rosh może już liczyć na porozumienie z byłymi członkami kultu.",
    },
    [95431] = { -- Rumblings of Discontent
        description = "Wieść o Bolder’ok ośmieliła ogry zmuszane do pracy przez kult. Zwiad Rog’mar wypatrzył wojownika, który szuka krewnych w zachodniej jaskini, by pomóc im się zbuntować.",
    },
    [95432] = { -- Rise Up!
        description = "Crag’rog chciał uwolnić swoich ludzi od chwili, gdy usłyszał o pierwszym buncie. Z twoją pomocą chce przekonać górników, że mogą wystąpić przeciw nadzorcom.",
    },
    [95433] = { -- Death to the Executioner
        description = "Morg próbował zatrzymać Clugfista, gdy ten odchodził z Twilight’s Hammer. Przywódca wraca do dawnego zatargu i chce maczugi kata jako dowodu, że Bolder’ok może się obronić.",
    },
    [95472] = { -- Consolation Prize
        description = "Tazzik twierdzi, że z całego majątku została mu tylko noszona koszula. Jego ostatnia wymówka staje się rzeczą, którą możesz faktycznie zabrać Friz.",
    },
    [95561] = { -- Apple of My Eye
        description = "W Farholde Tessa próbuje uspokoić małą Emmę, podczas gdy jej mąż szuka zapasów. Kilka jabłek pozwoli jej zrobić mus dla dziecka i odpocząć od płaczu.",
    },
    [95562] = { -- Cut Off the Heads
        description = "Claire zgłosiła się do zbadania Sunnyglade, bo przed wojną był to jej dom. Teraz chce rozprawić się z Chogg’Zakiem, którego widzi jako sprawcę krzywdy wyrządzonej i osadzie, i ofiarom rytuałów.",
    },
    [95601] = { -- The Purple Ones
        description = "Ciało jednego ze znajomych Clubtoe zdradza cenę obiecywanego wzmocnienia. Część ogrów przeżywa rytuał, część ginie, a na dnie jaskini nadal pracują odpowiedzialni za to kultyści.",
    },
    [95602] = { -- Sickening Lights
        description = "Clubtoe rozbija skały na rozkaz Chogg’Zaca i widzi, jak kultyści używają znalezionego światła do kreślenia znaków. Od tych kręgów robi mu się niedobrze, więc prosi, byś je rozbił za niego.",
    },
    [95603] = { -- Bats in the Belfry
        description = "Rowland i Lowley pomagają teraz mieszkańcom w świeckich sprawach, a nabożeństwa ustały. Siostra wciąż dba o kościół, choć na jego piętrach zadomowiły się nietoperze.",
    },
    [95613] = { -- Keeping the Light On
        description = "Rowland nadal zapala świece dla poległych, choć kościół opustoszał. Ich płomień to dla niej znak, że Farholde pamięta o swoich zmarłych. Wie, kto może mieć świece na zapas.",
    },
    [95615] = { -- In Memoriam
        description = "Rowland oddaje ci przygotowane świece, byś zaniósł je na cmentarz. Po zadaniach dla garnizonu masz chwilę, żeby uczcić ludzi pochowanych przy twierdzy.",
    },
    [95642] = { -- Abominable Magics
        description = "Ashe wysłała Claire do zbadania wykopalisk pod Sunnyglade. Kryształ badaczki potrafi wchłonąć moc z rytuałów i ich uczestników, więc możesz zabrać do Farholde próbkę tego, czego używa kult.",
    },
    [95643] = { -- Indiscriminate Purge
        description = "Claire zna się na mrocznej magii, ale nie spodziewała się tylu ogrów wzmocnionych mocą Pustki. Po tym, jak sama wpadła w ich ręce, chce usunąć i ogry, i prowadzących eksperymenty rytualistów.",
    },
    [95792] = { -- Clear 'em Out
        description = "Gelinda wypatrzyła nieeksploatowane złoża i widzi już przyszłą kopalnię. Za drobną przeszkodę uważa smoki, które obecnie zajmują jaskinię, więc ich usunięcie zleca tobie.",
    },
    [95882] = { -- WANTED: Scoutmaster Vargas
        description = "Neza już raz dopadła Vargasa i pozbawiła go oka. Zwiadowca nadal śledzi ruchy Rog’mar, a na dodatek nazwał swoje zwierzę na jej cześć. Teraz Neza chce dowodu, że drugi raz nie umknął.",
    },
    [95912] = { -- WANTED: Blademaster Kaijo
        description = "Ember zauważa, że kolejni rekruci Rog’mar coraz lepiej radzą sobie z bronią. Chce dopaść ich instruktora Kaijo i zabrać jego sztandar, żeby uderzyć też w morale oddziału.",
    },
    [95913] = { -- Fit for a Princess
        description = "Jabłka nie uspokoiły Emmy. Tessa podejrzewa teraz, że małej niewygodnie w kołysce zbudowanej przez jej ojca, więc chce wyłożyć ją świeżymi skórami.",
    },
    [95934] = { -- Proof of Profit
        description = "Przyrządy wskazują na minerał, który Gelinda nazwała cubic draconia. Żeby przekonać ludzi do wyprawy pod ziemię, potrzebuje kryształu, który będą mogli zobaczyć i wziąć do ręki.",
    },
    [95935] = { -- Hail the Dragonslayer
        description = "Od paszczy Scaldarona nadal bije żar. Zaniesiesz głowę do Daltona, żeby na Southern Watch dowiedziano się, że smok już nie zagraża okolicy.",
    },
    [95936] = { -- Hail the Dragonslayer
        description = "Głowa Scaldarona wciąż oddaje ciepło ostatniego zionięcia. Krom’rosh może po niej poznać, jakie niebezpieczeństwo zniknęło z okolic Rog’mar.",
    },
    [95943] = { -- Foreman's Plight
        description = "Bertrand nadzoruje budowę Farholde. Po spotkaniu z kultystami wrócił bez skrzyni narzędzi i potrzebuje jej, żeby dalej pracować przy twierdzy.",
    },
    [95951] = { -- Fetch 'n' Fletch
        description = "Tan’jani chce dać ci lekcję polowania po trollowemu. Zaczynasz od wykonania własnych włóczni z drewna, które leży na stosach w tartaku Turnera.",
    },
    [95955] = { -- Stick 'Em
        description = "Zrobione włócznie wypada wypróbować. Tan’jani wybrał krokoliski słodkowodne, bo przy takim celu szybko okaże się, kto potrafi dobrze rzucać i w porę odskoczyć.",
    },
    [95957] = { -- Drink Up!
        description = "Zizplink podaje własny sposób na otrzeźwienie Graya. Wystarczy posłuchać, jak mówi o myciu rąk i chronieniu oczu, żeby domyślić się, jak łagodny będzie ten napój.",
    },
    [95961] = { -- Stepped Out
        description = "Tessa wie, że zwykle tylko ojciec umie rozweselić Emmę. Gray miał już wrócić z zakupów, więc ruszasz do Powderfuse Port sprawdzić, co go zatrzymało.",
    },
    [95975] = { -- Her World
        description = "Gray po rozmowie z tobą chce wrócić do Tessy i Emmy. Prosi o kwiaty i wiadomość, że będzie w domu, gdy się ogarnie.",
    },
    [95982] = { -- Not My Circus
        description = "Jasperowi klienci zostawiają pod opieką wilki, konie i wszystko pomiędzy. Gulasz Fimba ma pomóc zapanować nad głodnymi zwierzętami, zanim urządzą na nabrzeżu zamieszanie.",
    },
    [95983] = { -- A Feast for Buzzards
        description = "Zniszczony przez drapieżnika i słońce szkielet trudno rozpoznać. Czaszka z zachowanymi śladami ugryzień pozwoli Corneliusowi ustalić, co grasuje na równinie.",
    },
    [95984] = { -- Song of the Strider
        description = "Cornelius rozpoznaje ślady wielkiego lwa i planuje zwabić go głosem rannego tallstridera. Z prawdziwego dzioba zrobi wabik, który zabrzmi jak łatwa zdobycz.",
    },
    [95986] = { -- King of the Wild Plains
        description = "Gwizdek Corneliusa jest gotowy. Na wzgórzu należącym do stada możesz nim sprowokować lwa, którego żerowanie zdradziły ślady na znalezionych kościach.",
    },
    [95988] = { -- Goes Down Smooth
        description = "Gray zasiedział się w gospodzie i w obecnym stanie mało gdzie dojdzie. Zizplink prosi o składniki na gobliński napój na otrzeźwienie, a lista zakupów dobrze oddaje jego poczucie humoru.",
    },
    [95991] = { -- WANTED: Ghostmaw
        description = "Wheatley wstrzymuje transport koni przez rzekę, odkąd słyszy o ogromnym krokolisku. Kieł Ghostmawa ma mu dać pewność, że drogę można znów otworzyć.",
    },
    [95992] = { -- WANTED: Ghostmaw
        description = "Biały krokolisk wymyka się nawet łowcom głów. Tan’jani zrobił z nakazu oczyszczenia rzeki zawody i obiecuje całą pulę temu, kto przyniesie kieł Ghostmawa.",
    },
    [96009] = { -- High Stakes
        description = "Bertrand wie, że ludzie są zdeterminowani, by rozbudować twierdzę pośrodku spornego terenu. Dostawy z tartaku niemal stanęły przez niebezpieczne drogi, więc liczy na twój transport drewna.",
    },
    [96015] = { -- A Miner Problem
        description = "Riftan zauważył, że silne ogry kopią dla kultu z dala od głównych walk. Wykorzystuje podział sił i wysyła cię do jaskini, żeby praca nadzorców i górników stanęła.",
    },
    [96026] = { -- Step Two: More Rock
        description = "Po wybraniu kamieni znad rzeki Hamur potrzebuje czegoś cięższego, by dokończyć broń. Tym razem jego zamówienie trafia do kowali, którzy robią obciążniki.",
    },
    [96027] = { -- Might Over Magic
        description = "Bal ma dość słuchania drugiej głowy, która ciągle zachwala magię. Polowanie na Plains Prowlers ma rozstrzygnąć na korzyść pięści spór, który toczy się w jednym ciele.",
    },
    [96028] = { -- Magic Over Might
        description = "Mog uczył się magii, żeby ich wspólne ciało stało się silniejsze. Chce pokazać Balowi, że można sobie radzić inaczej niż ciągłym uderzaniem pięścią.",
    },
    [96063] = { -- Gaseous Gold
        description = "Sleebo uważa gaz z mokradeł za przyszłość przemysłu. Zaprojektował silnik wykorzystujący bąble wydobywające się przy wodzie, ale do prób brakuje mu paliwa.",
    },
    [96067] = { -- Rock 'em and Sock 'em
        description = "G45-B4G nosi w piersi jedyny działający silnik Sleeba. Po wlaniu gazu goblin urządza test wytrzymałości w walce. Twierdzi, że mechaniczny towarzysz i tak niczego nie poczuje.",
    },
    [96081] = { -- Wound Dressings
        description = "Farholde nie wytwarza dość własnej tkaniny, więc lazaret zdaje się na handel z goblinami i zdobycze wojenne. Lowley prosi o mageweave, zanim będzie musiał ciąć na bandaże stare koszule.",
    },
    [96082] = { -- Doctor's Orderly
        description = "Lowley zabiera się za szycie kolejnych bandaży i daje ci te już przygotowane. Pod jego opieką jest za dużo rannych, by sam zdążył do wszystkich.",
    },
    [96083] = { -- Clerical Quarantine
        description = "W małej kaplicy obok kościoła siostra Rowland odizolowała chorych żołnierzy. Lowley kieruje cię do niej, gdy pomoc przy zwykłych ranach jest już zapewniona.",
    },
    [96084] = { -- Something's in the Water
        description = "Plony z okolicznych gospodarstw przeszły kontrolę, więc Rowland podejrzewa rzekę. Chce dostać próbkę z rozlewisk, przez które przepływa woda używana przez garnizon.",
    },
    [96085] = { -- Upstream Contamination
        description = "Próbka wskazuje, że trucizna ma organiczne pochodzenie. Rowland kieruje cię w górę rzek, gdzie można znaleźć stworzenie zanieczyszczające wodę Farholde.",
    },
    [96103] = { -- A Feast for Buzzards
        description = "Na równinie zostały tylko kości ofiary, zbyt zniszczone, by łatwo ją rozpoznać. Zabierasz czaszkę do Rog’mar, gdzie doświadczona łowczyni może odczytać ślady zębów.",
    },
    [96104] = { -- Song of the Strider
        description = "Neza rozpoznaje znaki po ataku dorodnego lwa. Pierwszeństwo w polowaniu oddaje tobie, a z dzioba tallstridera zrobi wabik na przywódcę stada.",
    },
    [96105] = { -- King of the Wild Plains
        description = "Wabik Nezy ma zabrzmieć jak nawoływanie rannego ptaka. Na szczycie wzgórza lwów kończy się trop zaczęty od kości na równinie i zaczyna właściwe polowanie.",
    },
    [96107] = { -- Feathers for Fletching
        description = "Neza sama robi strzały, bo ufa jakości własnych wyrobów. Pióra miejscowych sępów mają odpowiednią sztywność na lotki, które przygotuje do kolejnych łowów.",
    },
    [96108] = { -- Poison Tips
        description = "Neza używa zatrutych grotów, kiedy zależy jej na szybkim obezwładnieniu zdobyczy i nie zamierza zachować mięsa. Żmije z południowych rozlewisk dostarczą jej potrzebnego jadu.",
    },
    [96109] = { -- A Hunter's Quiver
        description = "Neza chce kołczanu, który pomieści dużo strzał i nie przeszkodzi w pogoni. Skóry lwów z równiny mają wytrzymać te same warunki, w których poluje ich przyszła właścicielka.",
    },
    [96125] = { -- In Need of Relief
        description = "Cornelius mógłby zejść z posterunku, gdyby zmiennik wrócił z wyprawy. Dunston poszedł kilka dni temu na zwiad do Bolder’ok i wieża wciąż czeka na jego powrót.",
    },
    [96126] = { -- An Ogre's Captive
        description = "Ogry pojmały Dunstona i zmusiły go do walk dla rozrywki. Zwiadowca wie, że klucz do jego kajdan nosi Gronok Rzeźnik, a sam nie ma już siły go zdobyć.",
    },
    [97884] = { -- Armory of Sunnyglade
        description = "Rodzina Mirelle prowadziła zbrojownię w Sunnyglade. Mirelle poległa w Drugiej Wojnie i jako Forsaken chce odzyskać rodzinne techniki płatnerskie, które pamięta z piwnicy dawnego domu.",
    },

    -- Additional Krol'dok Stronghold quest cards.
    [94969] = { -- Krol'dok No More!
        description = "Marcus Tilwell chce wydostać się z twierdzy i odkłada wyjaśnienia na później. Prosi o pomoc w znalezieniu wyjścia, nim ktoś wam je odetnie.",
    },
    [94980] = { -- Krol'dok Moulding
        description = "W Krol’dok trafiasz na formę przypominającą odlew klucza. Rzemieślnik w Farholde może ustalić, czy da się z niej skorzystać przy kolejnej wyprawie.",
    },
    [94981] = { -- Key Ingredients
        description = "Alphonse Dumas sądzi, że prymitywna forma wciąż się nada. Podtrzymuje ogień i powierza ci zebranie żelaza oraz skóry potrzebnych do wykonania klucza.",
    },
    [94982] = { -- Eye of Mugg
        description = "Ludzie Demara widzieli kultystów wychodzących nocą z jaskiń pod górami. Zwiadowcy wysłani w głąb w większości zaginęli, więc dowódca zleca ci uderzenie na ich przywódcę.",
    },
    [94983] = { -- Twilight Mementos
        description = "Meldunki ocalałych zwiadowców opisują jaskinię prowadzącą do ukrytej bazy kultu. Riftan chce dowodu, że kultystów odpowiedzialnych za te wydarzenia dosięgnął odwet.",
    },
    [94984] = { -- Tome of Twilight
        description = "Sługa zamknięty przez Ashe w kamieniu dusz zdradził imię Nar’gurka i położenie twierdzy. Ashe szuka księgi, która może wyjaśnić, skąd płynie moc miejscowych kultystów.",
    },
    [94997] = { -- Lingering Essence
        description = "Po wyprawie bransolety kultystów nadal emanują obcą energią. Riftan wysyła je prosto do Ashe, bo niewiele osób w Farholde ma podobne doświadczenie z taką magią.",
    },
    [94998] = { -- Curios of Curiosity
        description = "Ashe usunęła z bransolet zaklęcie. Nadal interesuje ją sposób ich wykonania, więc odsyła już bezpieczne pamiątki do Melanie Sable.",
    },
    [96771] = { -- Vengeance of the Highborne
        description = "Ranath chce rozliczyć Zalfana Moonshadowa. Współpracę tego wysoko urodzonego elfa z kultem i używanie dla niego skradzionej wiedzy magicznej uważa za hańbę dla swojej linii.",
    },

    -- The Hinterlands.
    [77] = { -- A Sticky Situation
        description = "Gilveradin chce dwóch butelek dla siebie za przepakowanie miodowego trunku dla Drana Droffersa. Zapas został w opuszczonej bazie Hordy pod Skulk Rock, gdzie po dawnych gospodarzach zadomowiły się szlamy.",
    },
    [485] = { -- Find OOX-09/HL!
        description = "Metalowe jajo okazuje się nadajnikiem Oglethorpe’a Obnoticusa. Gnom nasłuchuje swojego rozbitego robota i prosi, byś dotarł z nadajnikiem do miejsca katastrofy w pobliżu Skulk Rock.",
    },
    [836] = { -- Rescue OOX-09/HL!
        description = "Oglethorpe musi uruchomić mechanizmy startu i kamuflaż robota. Dlatego masz odprowadzić maszynę na otwarty brzeg za Overlook Cliff i dopiero potem zameldować się w Booty Bay.",
    },
    [1444] = { -- Return to Fel'Zerul
        description = "Jammal’an wygnał kapłana, który podważył jego proroctwo. Wygnaniec uspokaja, że przyniesione zabytki są nieszkodliwe, ale ostrzega Fel’Zerula przed rytuałem, gdyby prorok zdobył odpowiednie zaklęcie.",
    },
    [1450] = { -- Gryphon Master Talonaxe
        description = "W Aerie Peak pytasz o lot nad bagnami, który odbył stary znajomy Brohanna. Wartownik odsyła cię do Talonaxe’a, bo to mistrz gryfów może wiedzieć, kto wtedy leciał.",
    },
    [1451] = { -- Rhapsody Shindigger
        description = "Shindigger był znakomitym jeźdźcem gryfów. Talonaxe pamięta, że zaczęło się z nim źle dziać po wyprawie z Brohannem. Teraz można go znaleźć we własnym obozie piwowarskim na wschodzie.",
    },
    [1452] = { -- Rhapsody's Kalimdor Kocktail
        description = "Rhapsody przeżył z Brohannem coś, o czym woli mówić przy mocnym trunku. Składniki na jego koktajl zabierają cię aż do Tanaris i Feralas.",
    },
    [1469] = { -- Rhapsody's Tale
        description = "Rhapsody po upadku z gryfa wpadł do wody, która zniosła go między trolle. Fragment tablicy przywieziony z tej kąpieli może potwierdzić Brohannowi, że poszukiwana świątynia rzeczywiście leży pod wodą.",
    },
    [2742] = { -- Rin'ji is Trapped!
        description = "Rin’ji stracił topór i trafił do niewoli w Quel’Danil Lodge. Wie, że trudno ufać komuś z jego klanu, więc kusi cię sekretem schowanym przy nadmorskich klifach.",
    },
    [2782] = { -- Rin'ji's Secret
        description = "Znalezisko Rin’jiego pokrywają znaki klanu Witherbark. Ich znaczenie może rozpoznać Oran Snakewrithe z Dzielnicy Magii w Undercity. Na razie wciąż nie wiesz, czy obiecana nagroda jest coś warta.",
    },
    [2877] = { -- Skulk Rock Clean-up
        description = "Fraggar upatrzył sobie Skulk Rock, gdzie kiedyś stacjonowała Horda. Po odejściu garnizonu osiadły tam szlamy. Wildhammer potrzebują uprzątnąć teren, zanim wcielą w życie własne plany.",
    },
    [2880] = { -- Troll Necklace Bounty
        description = "Fraggar podkreśla, że o przychylność Wildhammer trzeba się postarać samemu. Naszyjniki noszone przez miejscowe trolle posłużą za dowód, że pomogłeś krasnoludom z Aerie Peak.",
    },
    [2881] = { -- Troll Necklace Bounty
        description = "Fraggar przyjął już pierwszy dowód twojej pomocy, ale pozwala przynosić kolejne naszyjniki. To sposób na zdobywanie przychylności Wildhammer także po zakończeniu pierwszego polowania.",
    },
    [2932] = { -- Grim Message
        -- QuestieDB's triggerEnd covers Zun'watha. Hiri'watha is the other valid village.
        -- https://www.wowhead.com/forever/quest=2932/grim-message
        placement = {
            material = 9320, required = 20, item = 9319,
            collect = "quest.grim_collect", assemble = "quest.grim_assemble", place = "quest.grim_place",
            sources = "quest.grim_skulls", label = "quest.grim_pin", map = 1425,
            sites = {{name = "Hiri'watha", x = 31, y = 57}, {name = "Zun'watha", x = 23.41, y = 58.06}},
        },
        tip = "Zbierz 20 czaszek trolli Witherbark i użyj Nimboya's Pike w torbie. Wejdź do Hiri'watha lub Zun'watha w Hinterlands i użyj Nimboya's Laden Pike w środku osady. Wystarczy jedna wioska.",
        description = "Nimboya rozlicza Witherbark za to, że według niego zdradzili Thralla. Każe zostawić dzidę z czaszkami w jednej z osad, żeby ostrzeżenie zobaczył cały klan.",
    },
    [2933] = { -- Venom Bottles
        description = "W wiosce Witherbark stoją liczne butelki z gęstym zielonym jadem. Ktoś wyraźnie zbiera go na zapas, a aptekarz w pobliskim Tarren Mill może ustalić, do czego się nadaje.",
        tip = "Kliknij zieloną butelkę na stole w Zun’watha w Hinterlands (23.5, 58.8). Zanieś ją Apothecary Lydonowi w Tarren Mill. Stamtąd zaczyna się łańcuch na The Spider God w Zul’Farrak.",
    },
    [2934] = { -- Undamaged Venom Sac
        description = "Apothecary Lydon chce porównać zawartość znalezionych butelek ze świeżym jadem. Wysyła cię po nienaruszony gruczoł jednego z pająków krążących wokół Shadra’Alor.",
        tip = "Zdobądź woreczek z pająków Witherbark Broodguard przy Shadra’Alor (35.5, 74.4). Jeśli robisz też młot do Zul’Farrak, zbierz woreczek po naładowaniu młota. Woreczek znika po czasie, więc po zdobyciu wracaj prosto do Lydona w Tarren Mill.",
    },
    [2935] = { -- Consult Master Gadrin
        description = "Jad zwykłych pająków okazuje się słabszy od próbki z butelki. Lydon odsyła cię aż do Sen’jin Village, bo Master Gadrin zna zwyczaje Witherbark i może wskazać prawdziwe źródło.",
    },
    [2937] = { -- Summoning Shadra
        tip = "Zbierz grupę przed użyciem Gadrin's Parchment przy ołtarzu Shadra’Alor nad jeziorem (34, 73). Shadra jest elitą. Zabierz z niej Shadra's Venom. Jeśli po porażce brakuje pergaminu, sprawdź najpierw, czy Shadra nadal jest przy ołtarzu. Jeśli zniknęła, możesz ponownie wziąć to zadanie u Master Gadrina w Sen’jin Village.",
        description = "Gadrin prowadzi cię do ołtarza Shadra’Alor. Zapisany na pergaminie rytuał ma przywołać pajęczą boginię trolli, której jadu szuka Lydon.",
    },
    [2938] = { -- Venom to the Undercity
        description = "Lydon przetestował jad Shadry na królikach i chce, żeby jego przełożony powtórzył badania. Próbka wędruje do Faranella w Undercity.",
    },
    [2988] = { -- Witherbark Cages
        description = "Zaginął Sharpbeak, młody gryf i potomek Swiftwinga. Talonaxe podejrzewa Witherbark, więc pierwsze poszukiwania obejmują klatki w dwóch ich wioskach.",
    },
    [2989] = { -- The Altar of Zul
        description = "W klatkach Witherbark nie było gryfa. Następny trop kieruje Talonaxe’a ku Vilebranch i ich ołtarzowi na zachodnim skraju terytorium.",
    },
    [2990] = { -- Thadius Grimshade
        description = "Talonaxe posyła cię do wróżbity w Nethergarde, który opuścił Aerie Peak, żeby zgłębiać mroczniejszą magię. Pióro zabrane z gniazda ma połączyć rytuał z zaginionym gryfem.",
    },
    [2992] = { -- The Divination
        description = "Grimshade chce podążyć za magiczną więzią między piórem a jego właścicielem. Sugeruje zamknięcie oczu, gdyby podczas wróżby coś poszło nie po jego myśli.",
    },
    [2993] = { -- Return to the Hinterlands
        description = "Wróżba wskazuje na klatkę wysoko w Jintha’Alor. Grimshade wie też, która kapłanka ma klucz, więc Talonaxe wreszcie może przygotować prawdziwą akcję ratunkową.",
    },
    [2994] = { -- Saving Sharpbeak
        description = "Talonaxe wysyła cię na samą górę Jintha’Alor. Hexx trzyma klucz, a dla Wildhammer odzyskanie młodego gryfa jest warte wyprawy na teren Vilebranch.",
    },
    [4787] = { -- The Ancient Egg
        description = "Proroctwo Mosh’aru wspomina jajo, które ma pomieścić esencję Hakkara. Yeh’kinya w Tanaris traktuje je jako zabezpieczenie przed bogiem krwi i wysyła cię po relikt do groty nad amfiteatrem Jintha’Alor.",
    },
    [7815] = { -- Snapjaws, Mon!
        description = "Katoom ma dość tracenia żyłek, przynęty i ryb przy brzegu Revantusk. Wielkie oczy żółwi mogą wyglądać niewinnie, ale Katoom widzi w nich zapowiedź kolejnej ukradzionej przynęty.",
    },
    [7816] = { -- Gammerita, Mon!
        description = "Gammerita zerwała Katoomowi z żyłki jego ulubioną przynętę. Od tamtej pory ryby biorą mu gorzej. Rybak jest gotów posłać cię po zgubę prosto do żołądka wielkiego żółwia.",
    },
    [7828] = { -- Stalking the Stalkers
        description = "Wilki Silvermane cierpliwie czekają w zaroślach na łowców Revantusk. Markhor chce, żeby tym razem ktoś podszedł je w sposób, w jaki one polują na jego ludzi.",
    },
    [7829] = { -- Hunt the Savages
        description = "Markhor pamięta wojowników Revantusk, którzy nie wrócili ze spotkania z dzikimi sowobestiami. Widzi w ich przetrzebieniu sposób na ograniczenie dalszych strat wśród mieszkańców.",
    },
    [7830] = { -- Avenging the Fallen
        description = "Markhor ma Wildhammer za treserów gryfów polujących na trolle. Chce pióra jednego ze starych Skylordów jako potwierdzenia, że zginął drapieżnik, którego obawia się wioska.",
    },
    [7839] = { -- Vilebranch Hooligans
        description = "Narzędzia skradzione Slagtree’owi dostał kiedyś od gnoma, który uratował mu życie. Ma czym pracować dalej, ale tego kompletu nie zastąpi mu żaden inny.",
    },
    [7840] = { -- Lard Lost His Lunch
        description = "Lard urządził sobie piknik na ulubionej wysepce. W trakcie ucieczki przed Vilebranch zostawił posiłek na miejscu. Teraz głód wygrał ze wstydem i prosi cię o odzyskanie lunchu.",
    },
    [7841] = { -- Message to the Wildhammer
        description = "Otho uważa współpracę między Wildhammer i elfami z Quel’Danil za zagrożenie dla Revantusk. Chce uderzyć w elfy, by ostrzeżenie dotarło do ich krasnoludzkich sojuszników.",
    },
    [7842] = { -- Another Message to the Wildhammer
        description = "Otho wie, jak bliska więź łączy Wildhammer z gryfami. Ich pióra mają stać się częścią kolejnego ostrzeżenia, wymierzonego już w coś, na czym krasnoludom szczególnie zależy.",
    },
    [7843] = { -- The Final Message to the Wildhammer
        description = "Otho owija zakrwawioną włócznię w gryfie pióra. Każe ci zostawić ją przy studni w środku Aerie Peak, żeby wiadomość dotarła do całej osady.",
    },
    [7844] = { -- Cannibalistic Cousins
        description = "Yayo’jin mówi o trzech klanach tych wzgórz i oskarża Vilebranch o pożeranie innych trolli. Wspomina też nieobecnego Zul’jina. Revantusk musi dziś sam się uporać z wrogimi sąsiadami.",
    },
    [7845] = { -- Kidnapped Elder Torntusk!
        description = "Vilebranch porwali starszego Torntuska podczas nocnego najazdu. Jego partnerka wysyła cię do Jintha’Alor, bo zwiad ostrzega, że kapłanka Hexx szykuje więźnia na ofiarę dla Hakkara.",
    },
    [7846] = { -- Recover the Key!
        description = "Starszy Torntusk przeżył, ale nadal tkwi w kajdanach. Klucz nosi strzeżona Hitah’ya. Dopóki go nie odzyskasz, nawet odnalezienie więźnia niewiele daje.",
    },
    [7847] = { -- Return to Primal Torntusk
        description = "Po zdjęciu kajdan starszy chce wrócić do domu o własnych siłach. Powierza ci wiadomość dla Primal Torntusk, żeby w Revantusk wiedzieli, że nocny najazd nie odebrał im przywódcy.",
    },
    [7849] = { -- Separation Anxiety
        description = "W tym samym napadzie zginął Malkhor, bliźniak Markhora. Łowca prosi o wydobycie szczątków z miejsc żerowania szlamów i wilków, bo wierzy, że wciąż może ocalić duszę brata.",
    },
    [7850] = { -- Dark Vessels
        description = "Primal Torntusk widzi źródło niezwykłej zajadłości Vilebranch w naczyniach z krwią rozstawionych po Jintha’Alor. Chce je oczyścić i w ten sposób zmniejszyć wpływ Hakkara na klan.",
    },
    [7861] = { -- WANTED: Vile Priestess Hexx and Her Minions
        description = "Primal Torntusk ogłasza nagrodę za Hexx oraz jej elitarnych strażników Aman’zasi. To publiczny rozkaz wymierzony w kapłankę i ludzi, którzy chronią jej obrzędy w Jintha’Alor.",
    },
    [7862] = { -- Job Opening: Guard Captain of Revantusk Village
        description = "Po śmierci Malkhora wioska potrzebuje nowego kapitana straży. Kandydat ma najpierw udowodnić swoją wartość, rozprawiając się z licznymi oddziałami Vilebranch w ich twierdzy.",
    },
    [8273] = { -- Oran's Gratitude
        description = "Oran przygląda się tablicy Rin’jiego i wypytuje o wysepkę pod Overlook Cliffs. Bez wyjawiania treści znaleziska stwierdza, że zainteresuje ono Mroczną Panią, i wręcza ci nagrodę.",
        source = "https://questcorehq.com/wowdb/forever/quest/8273/orans-gratitude",
    },
    [81786] = { -- Hinterlands Mission I: Defeat Moonkin
        description = "Korlian obawia się, że demony odciągają uwagę od tego, co dzieje się w Szmaragdowym Śnie. Po przejściu przez portal w Seradane wysyła cię przeciw skażonym moonkinom w sennym Skulk Rock.",
    },
    [81787] = { -- Hinterlands Mission II: Defeat Giant Turtles
        description = "Część skażenia w Szmaragdowym Śnie objęła żółwie z okolic Shaol’watha. Korlian kieruje cię do ich sennych odpowiedników, podczas gdy jego siły odpierają demony przy portalu.",
    },
    [81788] = { -- Hinterlands Mission III: Defeat Dragonkin
        description = "Za portalem w Seradane smocze istoty zajęły senne Agol’watha. Korlian chce osłabić zarówno młode smoki, jak i polujące tam wyrmkiny.",
    },
    [81789] = { -- Hinterlands Mission IV: Dragon Intelligence
        description = "Dreamwarden Laninar prowadzi rozpoznanie w sennym Agol’watha. Meldunek spod kamiennego łuku powie Korlianowi, co dzieje się w części koszmaru zajętej przez smoki.",
    },
    [81817] = { -- Hinterlands Mission V: Turtle Intelligence
        description = "Sanathel zebrała wieści z Shaol’watha po drugiej stronie portalu. Po raport musisz dotrzeć w okolice bębna, w sam środek terenu zajętego przez żółwie.",
    },
    [81820] = { -- Hinterlands Mission VI: Moonkin Intelligence
        description = "Valori obserwuje skażenie pod Skulk Rock. Meldunek czeka nad podziemnym jeziorem, w głębi kryjówki księżycowych bestii.",
    },
    [81826] = { -- Hinterlands Mission VII: Recover Star-Touched Dragonegg
        description = "W środkowej chacie sennego Agol’watha znajduje się jajo naznaczone gwiezdną magią. Korlian chce je wydobyć z obszaru opanowanego przez smoki i dostarczyć poza portal.",
    },
    [81830] = { -- Hinterlands Mission VIII: Recover Elunar Relic
        description = "Moonkiny schowały elunarną relikwię wysoko w sennym Skulk Rock. Dla Korliana odbicie tego miejsca oznacza również odzyskanie przedmiotu, który istoty zabrały do swojej kryjówki.",
    },
    [81832] = { -- Hinterlands Mission IX: Recover Dreampearl
        description = "Żółwie w sennym Shaol’watha skrywają perłę przy fontannie z wężem. Korlian wysyła cię po nią pośród tych samych stworzeń, którym jego ludzie próbują odebrać teren.",
    },
    [81833] = { -- Hinterlands Mission X: Star Lotus
        description = "Korlian chce odwrócić skutki skażenia, używając magii roślin wyrosłych wewnątrz Snu. Gwiezdny lotos może dostarczyć zielarz zdolny zebrać go za portalem.",
    },
    [81834] = { -- Hinterlands Mission XI: Starsilver Ore
        description = "Ruda starsilver kryje się w skałach za portalem. Korlian potrzebuje pomocy górnika, bo właściwości tego materiału mają posłużyć do odwrócenia szkód wyrządzonych w Śnie.",
    },
    [81835] = { -- Hinterlands Mission XII: Starshells
        description = "Korliana interesuje magia muszli wielkich żółwi z koszmaru. Do ich pozyskania przyda się ktoś, kto umie fachowo odzyskiwać materiały ze zwierząt.",
    },
    [81837] = { -- Hinterlands Mission XIII: Defeat Florius
        description = "Smocze istoty w sennym Agol’watha mają towarzystwo dorosłego smoka. Korlian wskazuje główny dziedziniec jako miejsce, gdzie można dopaść Floriusa.",
    },
    [81838] = { -- Hinterlands Mission XIV: Defeat Doomkin
        description = "Pośród skażonych moonkinów Skulk Rock wyróżnia się ogromny Doomkin. Korlian kieruje cię na głęboko położoną półkę, gdzie można go dosięgnąć.",
    },
    [81839] = { -- Hinterlands Mission XV: Defeat Ghamoo-Raja
        description = "Ghamoo-Raja jest nazywany królem żółwi. Korlian chce go usunąć z dziedzińca sennego Shaol’watha, skąd zagraża kolejnym wyprawom na ten teren.",
    },
    [81850] = { -- Hinterlands Mission XVI: Rescue Elianar Shadowdrinker
        description = "Druid Szponu Elianar zasnął w sennym Agol’watha. Korlian potrzebuje kogoś, kto dotrze do trollowych umocnień i wyprowadzi druida w bezpieczne miejsce.",
    },
    [81851] = { -- Hinterlands Mission XVII: Rescue Serlina Starbright
        description = "Serlina Starbright utknęła we Śnie przy umocnieniach koło Shaol’watha. Korlian powierza ci jej eskortę przez teren, na którym patrolują skażone żółwie.",
    },
    [81852] = { -- Hinterlands Mission XVIII: Rescue Veanna Cloudsleeper
        description = "Korlian wysyła cię po Veannę, która śpi w hamaku nad sennym Skulk Rock. Trzeba znaleźć druidkę i pomóc jej wydostać się z obszaru objętego koszmarem.",
    },
    [82210] = { -- Troll Necklace Bounty
        description = "Fraggar daje wyraźnie do zrozumienia, że będzie przyjmował dalsze trofea. Każda dostawa jest dla krasnoludów następnym dowodem, że warto traktować cię jako sojusznika.",
        source = "https://legacyofwarcraft.com/db/forever/quest/82210.html",
    },
    [84011] = { -- More Star Lotus
        description = "Po pierwszym zbiorze gwiezdnego lotosu wciąż potrzeba roślin do odwrócenia skutków skażenia. Zadanie odsyła zielarza przez ten sam portal w Seradane.",
        source = "https://legacyofwarcraft.com/db/forever/quest/84011.html",
    },
    [84012] = { -- More Starsilver Ore
        description = "Dotychczasowa ilość gwiezdnego srebra nie wystarczyła do walki ze skażeniem. Kolejnej porcji rudy trzeba poszukać po drugiej stronie przejścia w Seradane.",
        source = "https://legacyofwarcraft.com/db/forever/quest/84012.html",
    },
    [84013] = { -- More Starshells
        description = "Do zwalczania koszmaru potrzeba następnej partii muszli z żółwi. Zbieracze wracają po nie do sennego Hinterlands przez portal w Seradane.",
        source = "https://forevertavern.net/zones/eastern-kingdoms/the-hinterlands/quests/84013-more-starshells",
    },
    [86616] = { -- Repurposed Totems
        description = "Maret Firetend tłumaczy, że żywioły chętnie odpowiadają także szamanom Vilebranch. Chce unieszkodliwić ich totemy, z których część służy jako osłony ustawione wokół ołtarza.",
    },
    [98203] = { -- Witch Doctor Ti'ik
        description = "Zwiad Revantusk odkrył kryjówkę Ti’ika na zachód od Hiri’watha. Qujo obawia się tego, co czarownik Witherbark hoduje przy pomocy magii rozkładu, i chce powstrzymać go, zanim zagrozi wiosce.",
    },

    -- Searing Gorge.
    [3181] = { -- The Horn of the Beast
        description = "W rogu Margola tkwi odłamek topora z nazwiskiem Pebblebitty. Ostrze kruszy się przy próbie wyjęcia, ale róg wystarczy, by strażniczka rozpoznała zwierzę, któremu wcześniej próbowała się przeciwstawić.",
    },
    [3367] = { -- Suntara Stones
        description = "Ciężko ranny Dorius potrzebuje pomocy po wyprawie do Searing Gorge. Uczony chce wrócić do Ironforge i zdążyć przekazać to, czego dowiedział się podczas wykopalisk.",
    },
    [3368] = { -- Suntara Stones
        description = "W nadpalonym liście Dorius pisze, że Lathoric wykorzystuje kamienie Suntara, by zmusić jego ekipę do pracy nad Obsidionem. Brat archeologa w Ironforge ma dostać szansę uratowania pozostałych.",
    },
    [3372] = { -- Release Them
        description = "Moc Suntara trzyma archeologów przy pracy nawet wtedy, gdy ich ciała odmawiają posłuszeństwa. Relikt strzeżony przez Twilight’s Hammer może uruchomić ołtarz i przerwać więź.",
    },
    [3377] = { -- Prayer to Elune
        description = "Zamael chce opowiedzieć, jak jego losy splotły się z kultem. Dopiero gdy go wysłuchasz, dowiesz się, dlaczego wobec tylu wyznawców Ragnarosa szuka właśnie modlitwy do Elune.",
    },
    [3378] = { -- Prayer to Elune
        description = "Zamael odzyskał wiarę, ale pamięta czyny popełnione na rzecz kultu. Chce odzyskać złotą tablicę z własną modlitwą i przekazać ją Astarii w Darnassus, chociaż nie spodziewa się przebaczenia.",
    },
    [3441] = { -- Divine Retribution
        description = "Velarok Windblade ma własną sprawę z Dark Iron. Zaczyna od rozmowy o tym, dlaczego cztery wieże strzegące rozpadliny są tak ważne dla jego planu.",
    },
    [3442] = { -- The Flawless Flame
        description = "Velarok zaczyna od ognia, który ma unieruchomić strażnice. Serca żywiołaków i olej z golemów posłużą mu do stworzenia płomienia zdolnego palić się długo po odejściu atakujących.",
    },
    [3443] = { -- Forging the Shaft
        description = "Zwykły trzonek nie wystarczy do pochodni. Velarok chce przekuć zaklęty stop z broni nadzorców Dark Iron, by stworzyć część, która utrzyma ogień.",
    },
    [3452] = { -- The Flame's Casing
        description = "Ostatnią część pochodni ma zapewnić właśnie kult czczący ogień. Z symbolu Ragnarosa zabranego jego wyznawcom Velarok chce wydobyć zaklęcie na osłonę płomienia.",
    },
    [3453] = { -- The Torch of Retribution
        description = "Po zdobyciu ognia, metalu i symbolu Velarok może połączyć wszystkie części. W tym etapie czekasz, aż Windblade nałoży zaklęcia i skończy pracę nad pochodnią.",
    },
    [3454] = { -- The Torch of Retribution
        description = "Gotową pochodnię trzeba związać z tym, kto jej użyje. Jej odebranie kończy pracę przy warsztacie i przygotowuje cię do wykonania planu w terenie.",
    },
    [3462] = { -- Squire Maltrake
        description = "Velarok powierza dokładne instrukcje swojemu wysłannikowi Maltrake’owi. Rozmowa przenosi zadanie od wykonania pochodni do użycia jej przeciw załogom wież.",
    },
    [3463] = { -- Set Them Ablaze!
        description = "Każda z czterech wież stanowi część linii obrony Dark Iron. Magiczny ogień ma sprawić, że strażnicy nie będą mogli obsadzić posterunków, nawet jeśli kamienne budowle przetrwają.",
    },
    [3481] = { -- Trinkets...
        description = "Po akcji przy strażnicach zostaje ci do otwarcia zamknięta skrzynia. Jej zawartość to ostatnia rzecz, jaką masz odebrać po wykonaniu planu Velaroka.",
    },
    [3566] = { -- Rise, Obsidion!
        description = "Wyprawa po artefakt okazała się częścią pułapki Lathorica. Zanim wrócisz do Thoriusa, masz rozprawić się z krasnoludem i z Obsidionem, nad którym pracowali zniewoleni archeolodzy.",
    },
    [4449] = { -- Caught!
        description = "Nieznajomy próbował ukryć się przed Dark Iron w wychodku. Geolodzy zamknęli go od zewnątrz. Oprócz zemsty prosi też o jedwab, choć przez drzwi wyraźnie woli przemilczeć jego zastosowanie.",
    },
    [4450] = { -- Ledger from Tanaris
        description = "Uwięziony w wychodku ma na głowie niedokończone zlecenie dla Krinkle’a Goodsteela. Wsuwa wykaz pod drzwiami, żebyś mógł zebrać towary i rozliczyć je w Gadgetzan.",
    },
    [4451] = { -- The Key to Freedom
        description = "Napis ostrzegający przed dorabianiem klucza zdradza, że należał do właścicieli wychodka Dark Iron. Gdzieś w wąwozie jest zamek, do którego pasuje to dość zwyczajne znalezisko.",
    },
    [7701] = { -- WANTED: Overseer Maltorius
        description = "Oilfist wyznacza nagrodę za Maltoriusa. Ten odszedł z Thorium Brotherhood i objął stanowisko nadzorcy Dark Iron w Slag Pit. Bractwo zleca ci rozliczenie dawnego członka.",
    },
    [7702] = { -- Kill 'Em With Sleep Deprivation
        description = "Evonice chce uderzyć w wydajność kopalni. Jej pomysł polega na odebraniu ludziom ze Slag Pit poduszek, bez których według niej żaden Dark Iron porządnie się nie wyśpi.",
        source = "https://everlookdb.com/quest/7702/kill-em-with-sleep-deprivation",
    },
    [7704] = { -- Look at the Size of It!
        description = "Pokojówka Pillaclencher miała poduszkę, której wielkość i zdobienia trudno przeoczyć. Kto, jeśli nie Evonice Sootsmoker, potrafiłby docenić taki łup w samym środku górniczego konfliktu?",
    },
    [7722] = { -- What the Flux?
        description = "Burninate jest bardziej zły o skradzioną recepturę niż o samo odejście Maltoriusa. Podejrzewa, że sekret topnika był ceną za jego awans wśród Dark Iron.",
    },
    [7723] = { -- Curse These Fat Fingers
        description = "Hansel obwinia klimat i ciśnienie za to, że jego palce spuchły jak kiełbaski z Thelsamar. Z tego powodu rozprawę z ciężkimi golemami wojennymi zleca tobie.",
    },
    [7724] = { -- Fiery Menace!
        description = "Hansel chciałby w końcu odpocząć, ale Oilfist zwraca uwagę na plujące ogniem pająki. Ich zachowanie niepokoi mieszkańców, więc krasnolud przekazuje ci kolejne zlecenie.",
    },
    [7727] = { -- Incendosaurs? Whateverosaur is More Like It
        description = "Scrange i Burninate chcą zbadać jeziora lawy w Slag Pit. Żeby ich ekipy mogły wejść do środka, Hansel potrzebuje kogoś, kto usunie z tych miejsc incendosaury.",
    },
    [7728] = { -- STOLEN: Smithing Tuyere and Lookout's Spyglass
        description = "Z posterunku zniknęła luneta, z kuźni niezastąpiona dysza do podsycania ognia. Scrange obwinia Dark Iron i oferuje nagrodę za sprzęt, od którego zależy praca obserwatorów i kowali.",
    },
    [7729] = { -- JOB OPPORTUNITY: Culling the Competition
        description = "Scrange wystawia ogłoszenie o pracy dla każdego, kto osłabi załogę Slag Pit. Pod „konkurencją” rozumie nadzorców i handlarzy niewolników Dark Iron.",
    },
    [7736] = { -- Restoring Fiery Flux Supplies via Kingsblood
        description = "Po odzyskaniu receptury Burninate musi odnowić zapas topnika. W tej partii łączy kingsblood z łuskami incendosaurów i węglem.",
    },
    [7737] = { -- Gaining Acceptance
        description = "Burninate zaczyna dzielić się z tobą szczegółami pracy bractwa. Osad zbierany w Blackrock Depths ma udoskonalić odzyskaną recepturę topnika.",
    },
    [8241] = { -- Restoring Fiery Flux Supplies via Iron
        description = "Kowal daje ci wariant dostawy z żelaznymi sztabkami. Węgiel i łuski nadal są potrzebne do paleniska i mieszanki, którą przygotowuje dla bractwa.",
    },
    [8242] = { -- Restoring Fiery Flux Supplies via Heavy Leather
        description = "Jeśli masz dostęp do ciężkiej skóry, Burninate przyjmie ją jako składnik kolejnej partii topnika. Kowal uzupełnia też zapas łusek i węgla.",
    },
    [93163] = { -- Heart of the Obliterator
        description = "Serce Iodaxa przetrwało kolejne zniszczenie golema. Ślad prowadzi do Thorium Point, gdzie krasnoludy mogą zainteresować się tym, kto pierwotnie zbudował konstrukt.",
        source = "https://everfor.gg/quests/93163/heart-of-the-obliterator/",
    },
    [97486] = { -- To Feed an Army
        description = "Gospodarz Hordy chce zaopatrzyć podróżnych w porządny zapas mięsa. Zauważył worgi na południowy wschód od obozu, po drugiej stronie rozpadliny.",
        source = "https://legacyofwarcraft.com/db/forever/quest/97486.html",
    },
    [97487] = { -- Inn and Out
        description = "Gospodarz po stronie Hordy nie ma pewności, czy jego zaklęcie zadziała. W Slag Pit są ludzie, którym działający hearthstone pomógłby uciec z niewoli, i tam chce przeprowadzić pierwszą próbę.",
        source = "https://legacyofwarcraft.com/db/forever/quest/97487.html",
    },
    [97488] = { -- To Feed an Army
        description = "Gospodarz Przymierza ledwie ma dość jedzenia dla bractwa. Wysyła cię głównie po mięso lawowych pająków, bo u worgów na południowym wschodzie spodziewa się już łowców Hordy.",
        source = "https://legacyofwarcraft.com/db/forever/quest/97488.html",
    },
    [97489] = { -- Inn and Out
        description = "Gospodarz Przymierza dowiaduje się, że Thorium Brotherhood skupia się na nadzorcach kopalni. Świeżo zaklęte hearthstone’y mają dać uwięzionym robotnikom własną szansę wydostania się z podziemi.",
        source = "https://legacyofwarcraft.com/db/forever/quest/97489.html",
    },

    -- Feralas.
    [2766] = { -- Find OOX-22/FE!
        description = "Metalowe jajo odbiera głos Oglethorpe’a. Wynalazca lokalizuje rozbitą maszynę w grocie pod Feral Scar Vale i każe ci dostarczyć tam nadajnik.",
    },
    [2767] = { -- Rescue OOX-22/FE!
        description = "Oglethorpe potrzebuje miejsca na start i czasu, żeby przywrócić kamuflaż. Robot ma wyruszyć z jaskini do pomostu na Forgotten Coast, zanim złożysz meldunek w Booty Bay.",
    },
    [2821] = { -- The Mark of Quality
        description = "Pratt chce sprawdzić, jak grube skóry yeti sprawdzają się w jego wyrobach. Za przyniesienie materiału obiecuje ci wybór spośród gotowych rzeczy własnej roboty.",
    },
    [2822] = { -- The Mark of Quality
        description = "Jangdor ocenia jakość wyrobu już po użytym materiale. Poszukuje skór yeti z Feral Scar Vale, żeby uszyć coś godnego warsztatu Camp Mojache.",
    },
    [2844] = { -- The Giant Guardian
        description = "Olbrzym Rockbiter zgubił małą Shay, której miał pilnować w ruinach. Prosi cię o przeszukanie okolicy, bo nie wie, w którą stronę poszła jego przyjaciółka.",
    },
    [2845] = { -- Wandering Shay
        description = "Shay chętnie wróci do Rockbitera, ale po drodze interesuje ją niemal wszystko. Daje ci dzwonek, którego znajomy dźwięk przywoła ją, gdy zboczy ze ścieżki.",
    },
    [2862] = { -- War on the Woodpaw
        description = "Ataki Woodpaw na Camp Mojache stają się coraz śmielsze. Hadoken widzi w nich zagrożenie dla całej osady i żąda dowodu, że udało się ograniczyć liczebność gnolli.",
    },
    [2863] = { -- Alpha Strike
        description = "Hadoken chce uderzyć w przywódców Woodpaw niemal równocześnie. Odejście tylu alf w krótkim czasie ma zostawić grupy gnolli bez dowództwa, zanim zdążą zareagować.",
    },
    [2866] = { -- The Ruins of Solarsal
        description = "Pierwszy zwiad elfów uznał Solarsal za puste ruiny. Po przybyciu licznych naga Shandris podejrzewa, że przyciągnęło je coś, co wcześniej przeoczono.",
    },
    [2867] = { -- Return to Feathermoon Stronghold
        description = "Budowla w sercu Solarsal wyróżnia się pośród ruin. Wracasz do Shandris z pierwszym znaleziskiem, które może wyjaśnić, czemu naga tak tłumnie zajęły wyspę.",
    },
    [2869] = { -- Against the Hatecrest
        description = "Latronicus obawia się, że Hatecrest będą chcieli zatrzymać wyspę. Zdobycie ich łusek ma potwierdzić, że oddziały stacjonujące w ruinach zostały osłabione.",
    },
    [2870] = { -- Against Lord Shalzaru
        description = "Zwiadowcy dowiedzieli się, że wydobyciem kieruje naga z rodu królewskiego. Shalzaru znalazł już relikt w grocie na Isle of Dread, więc Latronicus chce go przejąć do badań.",
    },
    [2871] = { -- Delivering the Relic
        description = "Latronicus powierza relikt Vestii, swojej żonie. Jest kapłanką i uczoną, której ufa w sprawach dawnych przedmiotów bardziej niż własnej intuicji.",
    },
    [2878] = { -- Corrupted Songflower
        description = "Znaleziony śpiewający kwiat wciąż przypomina zdrową roślinę, ale jego zapach zdradza skażenie. Możesz spróbować przywrócić mu dawną kondycję, wykorzystując znany druidom sposób oczyszczania.",
    },
    [2879] = { -- The Stave of Equinex
        description = "Troyas podejrzewa, że niepozorna laska jest kluczem pozostawionym przez dawnych mieszkańców Ravenwind. Do otwarcia monolitu może posłużyć energia czterech nadal płonących ogni.",
    },
    [2902] = { -- Woodpaw Investigation
        description = "Ataki gnolli są zbyt skoordynowane, żeby Hadoken uznał je za przypadek. Szuka w ich obozie zapisków, które zdradzą, co zmieniło zachowanie Woodpaw.",
    },
    [2903] = { -- The Battle Plans
        description = "Plan Woodpaw podpowiada, że w sprawie chodzi o więcej niż samą napaść na drogę. Hadoken ma teraz w rękach dokument, który może porównać z wcześniejszymi atakami.",
    },
    [2939] = { -- In Search of Knowledge
        description = "Troyas znalazł laskę pośród ruin, lecz w księgach Feathermoon nie znalazł jej opisu. Wysyła cię do Daryn, która ma lepszy dostęp do historii dawnych osad.",
    },
    [2940] = { -- Feralas: A History
        description = "Tom o Feralas wygląda na dawno nieotwierany. W środku jest trop, którego szuka Troyas, ale książkę trzeba najpierw pożyczyć od właścicielki.",
    },
    [2941] = { -- The Borrower
        description = "Daryn chce zobaczyć olbrzymią Gammeritę z Hinterlands, o której dotąd tylko czytała. Prosi, żebyś załatwił dla niej aparat od wynalazczyni z Tanaris.",
    },
    [2942] = { -- The Morrow Stone
        description = "Gdy zabierasz relikt z monolitu, laska zaczyna tracić naładowaną wcześniej energię. Troyas powinien zobaczyć osobno narzędzie, które otworzyło zabytek, i sam kamień.",
    },
    [2943] = { -- Return to Troyas
        description = "Daryn wreszcie powierza ci książkę, której Troyas potrzebował do rozpoznania laski. Z wiedzą zdobytą w Rut’theran można wrócić do ruin Feralas.",
    },
    [2944] = { -- The Super Snapper FX
        description = "Curgle daje ci działający prototyp aparatu. Fotografia Gammerity pomoże Daryn obejrzeć zwierzę, którego nie może odwiedzić podczas własnych badań.",
    },
    [2969] = { -- Freedom for All Creatures
        description = "Kindal zauważyła, że Grimtotem trzymają małe smoki w zagrodzie. Nie zna celu uwięzienia i chce wypuścić je, zanim ktokolwiek zdąży je przenieść.",
    },
    [2970] = { -- Doling Justice
        description = "Po otwarciu klatek Jer’kai i Kindal postanawiają uderzyć w Grimtotem. Obóz widoczny ze zbocza jest tylko jednym z kilku miejsc, z których taurenowie kontrolują okolicę.",
    },
    [2972] = { -- Doling Justice
        description = "Jer’kai nie ma czym wynagrodzić cię w lesie, więc daje własny sygnet. Tyrande rozpozna pieczęć i dowie się, że obie elfki są całe.",
    },
    [2973] = { -- A New Cloak's Sheen
        description = "Krueg przyjechał załatwiać sprawy Orgrimmaru, a przy okazji chce uszyć dla Korrin płaszcz. Skrzydła małych smoków z lasu mają nadać prezentowi połysk.",
    },
    [2974] = { -- A Grim Discovery
        description = "Wzmianka o napotkanych taurenach zmienia rozmowę o płaszczu. Po opisie Krueg rozpoznaje Grimtotem i przypomina sobie o nagrodzie Belgroma za rozprawienie się z klanem.",
    },
    [2975] = { -- The Ogres of Feralas
        description = "Rok Orhan widzi, jak Gordunni zajmują kolejne części Feralas. Najpierw chce osłabić ich wysunięty obóz nad rzeką, zanim rozrosną się ich wpływy.",
    },
    [2976] = { -- A Grim Discovery
        description = "Krueg pakuje rogi do skrzyni. To ty masz zawieźć do Belgroma dowód polowania i opowiedzieć mu o tym, co Grimtotem robią w Feralas.",
    },
    [2978] = { -- The Gordunni Scroll
        description = "Zabrudzony zwój Gordunni wygląda na plan spotkania lub ceremonii. Rok Orhan może rozpoznać, czy ma to związek z działaniami ogrów w okolicy.",
        tip = "Poszukaj zwoju leżącego na ziemi w Gordunni Outpost, na północ od Camp Mojache. Sprawdź okolice 79.3, 34.7 oraz wejście do jaskini przy 75.2, 28.6. Podnieś zwój i przyjmij zadanie. Oddaj je Rokowi Orhanowi w Camp Mojache.",
    },
    [2979] = { -- Dark Ceremony
        description = "Rok odczytuje ze zwoju ślad rytuału władców magów. Ich kula może powiedzieć o źródle mocy więcej niż sam rysunek obrzędu.",
    },
    [2980] = { -- The Ogres of Feralas
        description = "Za pierwszym obozem Gordunni leżą dawne ziemie nocnych elfów. Rok wysyła cię na ten trudniejszy teren, gdzie nad ruinami panują ogrzy szamani i czarnoksiężnicy.",
    },
    [2982] = { -- The High Wilderness
        description = "Troyas chodzi sam po ruinach badanych wspólnie z Angelas. Ogry zajęły tę część High Wilderness, więc Angelas próbuje zabezpieczyć teren, zanim jej mąż tam wróci.",
    },
    [2987] = { -- Gordunni Cobalt
        description = "Orwin chciałby zobaczyć, co Gordunni robią z kobaltem tak pilnie ukrywanym przed obcymi. Ogry zakopują minerał, a spod ziemi nadal widać jego niebieską poświatę.",
        tip = "W Gordunni Outpost na północ od Camp Mojache wypatruj słabej niebieskiej poświaty przy ziemi. Podejdź do niej i użyj Orwin’s Shovel z plecaka. Kliknij kopczyk, który się pojawi. Zbierz w ten sposób 12 sztuk kobaltu i wróć do Orwina.",
    },
    [3002] = { -- The Gordunni Orb
        description = "Rok umie ocenić działania Gordunni w walce. Po wyjaśnienie tego, czym dysponują ich magowie, wysyła kulę do Uthel’naya w Orgrimmarze.",
    },
    [3062] = { -- Dark Heart
        description = "Talo chce dopaść Edanę Hatetalon, królową Northspring. Róg harpii ma przywołać ją pod kamienie, gdzie spodziewa się usłyszeć sygnał od własnych poddanych.",
    },
    [3063] = { -- Vengeance on the Northspring
        description = "Zasadzka harpii przerwała karierę Talo jako łowcy. Nawet po latach pamięta ich krzyki i prosi, by ktoś w jego imieniu wrócił do ruin Northspring.",
    },
    [3121] = { -- A Strange Request
        description = "Uzer’i potrzebuje mikstury Neeru do przygotowania rytuału. W ramach zapłaty wysyła mu głowę krasnoluda, którego spotkał w lesie.",
    },
    [3122] = { -- Return to Witch Doctor Uzer'i
        description = "Neeru przyjmuje zapłatę i odsyła własną mieszankę ziół. Teraz Uzer’i może przystąpić do obrzędu, którego celu dotąd przed tobą nie zdradzał.",
    },
    [3123] = { -- Testing the Vessel
        description = "Uzer’i chce przetestować naczynie pozwalające zachować pokonane stworzenie, zanim uleci jego duch. Pierwszą próbę przeprowadzasz na sowobestiach z Hinterlands, które czarownik wiąże z Elune.",
    },
    [3124] = { -- Hippogryph Muisek
        description = "Uzer’i uważa duchy hipogryfów za wyjątkowo wierne i wytrwałe. Chce zachować muisek jednego gatunku, który od dawna towarzyszy nocnym elfom.",
    },
    [3125] = { -- Faerie Dragon Muisek
        description = "Uzer’i widzi siłę ducha w stworzeniach o delikatnych skrzydłach. Po hipogryfach zbiera muisek małych smoków, żeby użyć ich energii dla Hordy.",
    },
    [3126] = { -- Treant Muisek
        description = "Drzewce chronią las i wspierają nocne elfy. Uzer’i chce zamknąć w naczyniu ich moc, żeby udzielała ochrony jego własnym sojusznikom.",
    },
    [3127] = { -- Mountain Giant Muisek
        description = "Gdy pojawił się Płonący Legion, według Uzer’iego górskie olbrzymy wyszły z ukrycia, by wesprzeć nocne elfy. Czarownik kończy próby od zachowania muisek tych potężnych istot.",
    },
    [3128] = { -- Natural Materials
        description = "Do wykucia broni potrzeba też zwyczajnych materiałów. Uzer’i prosi, żeby razem z duchami zebrać odnalezione przy tych samych stworzeniach drewno, kamienie, ścięgna i metal.",
        tip = "Dwie Splintered Logs zbierz z Wandering Forest Walkerów. Patrolują m.in. okolice Frayfeather Highlands (57.4, 73.3), okolice Camp Mojache (73.9, 38.8 i 73.5, 54.6) i The Twin Colossals (44.0, 23.0).",
    },
    [3129] = { -- Weapons of Spirit
        description = "Czarownik ma już materiały i zebrane muisek. Na twoich oczach przygotowuje oręż, w który spróbuje przenieść moc stworzeń z Feralas i Hinterlands.",
    },
    [3130] = { -- Against the Hatecrest
        description = "Shandris nie może wysłać całego garnizonu przeciw nagom, bo Feathermoon zostałoby bez osłony. Powierza prowadzenie sprawy Latronicusowi, który od początku śledzi ich ruchy.",
    },
    [3445] = { -- The Sunken Temple
        description = "Angelas zna badacza, który interesuje się zatopioną świątynią tak samo, jak ona ruinami Feralas. Marvon opuścił Ratchet, by badać trolle z Tanaris, i od pewnego czasu nie było o nim wieści.",
    },
    [3567] = { -- To the Top
        description = "Marli pomaga dotrzeć na szczyt Bliźniaczych Kolosów. Wysoko nad lasem czeka widok na Feralas i zejście, które staje się osobną przygodą.",
    },
    [3841] = { -- An Orphan Looking For a Home
        description = "Kindal i Jer’kai uratowały gniazdo, ale dla jego matki zabrakło czasu. Powierzają ci jedno z jaj i odsyłają do Quentina, który wie, jak przygotować się do wyklucia.",
    },
    [3842] = { -- A Short Incubation
        description = "Quentin spodziewa się wkrótce wyklucia smoka. Chce wcześniej wykonać zaklęcie ochronne, do którego brakuje mu dwóch gotowych eliksirów.",
    },
    [3843] = { -- The Newest Member of the Family
        description = "Jajo jest już na tyle delikatne, że Quentin posyła cię prosto do doświadczonego opiekuna zwierząt z Aerie Peak. Masz dotrzeć do Agnara, zanim zabraknie czasu na jego pomoc.",
    },
    [3909] = { -- The Videre Elixir
        description = "Odzyskany miecz Linkena wciąż wymaga pracy. Donova zna kogoś, kto może go ukończyć, ale do nawiązania kontaktu potrzebujesz eliksiru od krasnoluda obozującego w Feralas.",
    },
    [4041] = { -- The Videre Elixir
        description = "Gregan zna przepis na Videre Elixir i zgodzi się go przygotować z Evoroot. Jak zwykle łatwo odciąga go od pracy okazja do opowiedzenia o własnych eksperymentach.",
    },
    [4120] = { -- The Strength of Corruption
        description = "Talo przywykł uczyć się od zwierząt, z którymi walczy. Chce sprawdzić, czy spaczenie w Felwood daje niedźwiedziom i wilkom siłę, której nie miały wcześniej.",
    },
    [4124] = { -- The Missing Courier
        description = "Raschal zaginął z przesyłką, a tygodniowe poszukiwania nie dały rezultatu. Ginro wciąż próbuje ustalić, co się stało z kurierem znającym te lasy od przybycia ekspedycji.",
    },
    [4125] = { -- The Missing Courier
        description = "Raschal chciał ominąć obóz Hordy, płynąc wzdłuż brzegu i przecinając południe Feralas. Szukasz łodzi, bo jej położenie może wskazać, gdzie kurier zszedł na ląd.",
    },
    [4127] = { -- Boat Wreckage
        description = "Przy wraku znajdujesz zadbany nóż. Ginro prosił o każdą wskazówkę, a coś poruszającego się w wodzie sugeruje, że łódź mogła zatonąć z konkretnej przyczyny.",
    },
    [4129] = { -- The Knife Revealed
        description = "Druid Quintis potrafi odczytać historię przedmiotu przez dotyk. Ginro gotów jest darować mu dług z gry w karty w zamian za sprawdzenie noża.",
    },
    [4130] = { -- Psychometric Reading
        description = "Quintis widzi Raschala, dwa plecaki, ślady spotkania z Woodpaw i żywiołaki zbierające się za plecami kuriera. Wizja urywa się, zanim można ustalić, co stało się później.",
    },
    [4131] = { -- The Woodpaw Gnolls
        description = "Ginro nie jest przekonany, że gnolle zgładziły kuriera. Wie jednak, że zbierają rzeczy znalezione po drodze, więc w ich obozach chce szukać plecaków z wizji.",
    },
    [4135] = { -- The Writhing Deep
        description = "Wśród rzeczy Raschala zachowała się notatka o istotach przypominających owady. Kurier zostawił zwykłą przesyłkę, by osobiście sprawdzić zagrożenie we Writhing Deep.",
    },
    [4265] = { -- Freed from the Hive
        description = "W kokonie Zukk’ash znajduje się oszołomiony, ale żywy Raschal. Uwięzienie wyjaśnia, czemu doświadczony kurier nigdy nie wrócił ze swojego wypadu.",
    },
    [4266] = { -- A Hero's Welcome
        description = "Shandris chce osobiście usłyszeć, co znaleźliście. Uratowanie kuriera zamyka poszukiwania Raschala, a otwiera sprawę rosnącej kolonii owadów.",
    },
    [4267] = { -- Rise of the Silithid
        description = "Raport Raschala zaczyna krążyć w Darnassus. Shandris chce, żeby osobny egzemplarz przeczytała Gracina, której doświadczenie może pomóc rozpoznać Zukk’ash.",
    },
    [4281] = { -- Thalanaar Delivery
        description = "Paczka znaleziona u Woodpaw wciąż ma na sobie nazwisko odbiorcy. Bez względu na przebieg poszukiwań Raschala możesz dokończyć zwyczajną dostawę do Thalanaar.",
    },
    [4297] = { -- Food for Baby
        description = "Agnar przejmuje na chwilę opiekę nad jajem. Wie, że mały smok je mięso i rośliny, więc przed wykluciem chce mieć pod ręką świeży posiłek.",
    },
    [4298] = { -- Becoming a Parent
        description = "Agnar spodziewał się dłuższego czekania. Gdy wracasz z jedzeniem, malec okazuje się gotów szybciej niż przewidywał doświadczony opiekun.",
    },
    [7003] = { -- Zapped Giants
        description = "Zorbin przerobił gnomi promień zmniejszający po goblińsku. Chce pozostać cały, więc woli, żeby pierwszą próbę na olbrzymie przeprowadził ktoś inny.",
    },
    [7721] = { -- Fuel for the Zapping
        description = "Morskie żywiołaki przeszkadzają Zorbinowi otworzyć warsztat na brzegu. Ich rdzenie mogą jednocześnie zasilić urządzenie, które zamierza udoskonalić.",
    },
    [7725] = { -- Again With the Zapped Giants
        description = "Pierwsza próba promienia okazała się na tyle udana, że Zorbin chce więcej osadu po zmniejszaniu olbrzymów. Tym razem podkreśla swoje kontakty z Kartelem i obiecuje rozpowiedzieć o twojej pomocy.",
    },
    [7726] = { -- Refuel for the Zapping
        description = "Zorbin nadal kompletuje sprzęt do własnego warsztatu przy brzegu. W zamian za kolejne rdzenie żywiołaków oferuje przychylność goblinów, którym poleci twoje usługi.",
    },
    [7730] = { -- Zukk'ash Infestation
        description = "Hadoken podejrzewa, że kolonia Zukk’ash ma związek z nasileniem ataków Woodpaw. Prosi cię o wyprawę do gniazda i pancerze owadów jako dowód, z czym macie do czynienia.",
    },
    [7731] = { -- Stinglasher
        description = "Zwiadowca wypatrzył w gnieździe wyjątkowo dużego owada, wokół którego czuć osobliwą aurę. Hadoken chce zbadać jego gruczoły i dowiedzieć się, co wyróżnia Stinglashera.",
    },
    [7732] = { -- Zukk'ash Report
        description = "Hadoken podsumowuje odkrycia w sprawie Zukk’ash. Raport trafia do Zilzibina w Orgrimmarze, który zna się na stworzeniach tak obcych jak owady z Writhing Deep.",
    },
    [7733] = { -- Improved Quality
        description = "Pratt dowiaduje się o jeszcze lepszym materiale z północy. W Rage Scar Hold żyją trudniejsze do pokonania yeti, których skóra pozwoli mu przekroczyć jakość poprzednich wyrobów.",
    },
    [7734] = { -- Improved Quality
        description = "Jangdor chce wypróbować skóry mocniejszych yeti z Rage Scar Hold. Tym razem Camp Mojache ma dostać materiał, po który trzeba zapuścić się poza znane dotąd łowiska.",
    },
    [7735] = { -- Pristine Yeti Hide
        description = "Skóra znaleziona wśród yeti wyróżnia się nawet na tle tych z Rage Scar. Pratt doceni okazję, żeby wypróbować w swoim warsztacie tak rzadki materiał.",
    },
    [7738] = { -- Perfect Yeti Hide
        description = "Do rąk trafia ci okaz wyjątkowo grubej skóry. Jangdor szuka takich materiałów, więc pojedyncza sztuka ma dla niego znaczenie osobno od zwykłych zapasów.",
    },
    [81855] = { -- Feralas Mission I: Defeat Children of Cenarius
        description = "Arunnel wysyła cię za portal w Dream Bough do dzieci Cenariusa, które oszalały w Koszmarze. Ich obecność pod Bliźniaczymi Kolosami pokazuje, że zepsucie sięga samych strażników lasu.",
    },
    [81856] = { -- Feralas Mission II: Defeat Harpies
        description = "W sennych ruinach Ravenwind harpie atakują tych, którzy próbują przejść przez skażony teren. Arunnel chce przerwać ich ataki i odzyskać miejsce dla swoich zwiadowców.",
    },
    [81857] = { -- Feralas Mission III: Defeat Dragonkin
        description = "Smocze istoty w Oneiros uległy wpływowi Koszmaru. Arunnel wysyła cię przeciw rozhukanym młodym smokom i wyrmkinom, które wciąż krążą po tej stronie portalu.",
    },
    [81858] = { -- Feralas Mission IV: Dragon Intelligence
        description = "Sheldryn obserwuje smocze istoty z wysuniętego stanowiska w południowej części Oneiros. Arunnel potrzebuje jego meldunku, by poznać sytuację w ruinach.",
    },
    [81859] = { -- Feralas Mission V: Cenarion Intelligence
        description = "Gorlas prowadzi rozpoznanie w pobliżu wodospadu pod Bliźniaczymi Kolosami. Jego raport ma pomóc Arunnel zrozumieć, co spotkało tam dzieci Cenariusa.",
    },
    [81860] = { -- Feralas Mission VI: Harpy Intelligence
        description = "Arunnel potrzebuje wiadomości od Anadelle, która dotarła do zniszczonej altany w Ravenwind. W tym rejonie Koszmaru strażniczka śledzi poczynania harpii.",
    },
    [81861] = { -- Feralas Mission VII: Recover Moonglow Dragonegg
        description = "W altanie w Oneiros zachowało się smocze jajo o księżycowej poświacie. Arunnel chce sprowadzić je poza obszar, gdzie krążą skażone smoki.",
    },
    [81863] = { -- Feralas Mission VIII: Recover Keeper's Notes
        description = "Na stoku zachodniego kolosa zostały notatki oszalałego strażnika. Arunnel chce się z nich dowiedzieć, co spotkało go we Śnie.",
    },
    [81864] = { -- Feralas Mission IX: Recover Harpy Screed
        description = "Przy południowo-zachodniej altanie w Ravenwind można znaleźć zapis pozostawiony przez harpie. Arunnel chce dowiedzieć się, co mówią o własnych działaniach we śnie.",
    },
    [81865] = { -- Feralas Mission X: Moonroot
        description = "Księżycowy korzeń rośnie w skażonym Śnie, a jego magia może posłużyć do odwracania szkód. Arunnel potrzebuje kogoś, kto zbierze roślinę bez uszkodzenia.",
    },
    [81866] = { -- Feralas Mission XI: Greater Moonstone
        description = "Większe kamienie księżycowe są kolejnym surowcem w walce z Koszmarem. Arunnel prosi o pomoc kogoś, kto potrafi wydobyć je ze skał po drugiej stronie portalu.",
    },
    [81867] = { -- Feralas Mission XII: Greater Moondragon Scales
        description = "Łuski smoczych istot ze snu zachowują własną magię. Arunnel chce użyć ich do odwrócenia skażenia i do ich zebrania potrzebuje pomocy skórownika.",
    },
    [81868] = { -- Feralas Mission XIII: Defeat Tyrannikus
        description = "Tyrannikus przebywa przy zrujnowanej świątyni w sennym Oneiros. Arunnel wysyła cię prosto do smoka, który należy do najgroźniejszych stworzeń w tej części Koszmaru.",
    },
    [81870] = { -- Feralas Mission XIV: Defeat Alondrius
        description = "Gajowy Alondrius krąży po drodze między Kolosami. Arunnel chce go zatrzymać, żeby jej ludzie mogli bezpiecznie korzystać ze szlaku.",
    },
    [81871] = { -- Feralas Mission XV: Defeat Slirena
        description = "Arunnel wskazuje Slirenę jako królową harpii grasujących w sennym Ravenwind. Jej siedziby trzeba szukać w pobliżu zigguratu.",
    },
    [81872] = { -- Feralas Mission XVI: Rescue Mellias Earthtender
        description = "Mellias śpi przy schodach nieopodal Jademir Lake. Arunnel prosi, by doprowadzić druida z Oneiros w bezpieczne miejsce, zanim zetknie się ze skażonymi smokami.",
    },
    [81873] = { -- Feralas Mission XVII: Rescue Nerene Brooksinger
        description = "Nerene utknęła w Koszmarze przy ognisku pod Bliźniaczymi Kolosami. Dla Arunnel liczy się dotarcie do niej i bezpieczna droga powrotna przez zajęty teren.",
    },
    [81874] = { -- Feralas Mission XVIII: Rescue Jamniss Treemender
        description = "Druidka Treemender śpi na północnym skraju ruin Ravenwind. W fali ataków harpii Arunnel szuka kogoś, kto odprowadzi ją stamtąd bezpiecznie.",
    },
    [84014] = { -- More Moonroot
        description = "Do oczyszczania Szmaragdowego Snu potrzeba dalszych dostaw księżycowego korzenia. Zadanie kieruje zielarzy ponownie przez portal w Dream Bough.",
        source = "https://legacyofwarcraft.com/db/forever/quest/84014.html",
    },
    [84015] = { -- More Greater Moonstones
        description = "Pojedynczy zbiór kamieni księżycowych nie wystarczy do odwrócenia skutków Koszmaru. Trzeba poszukać kolejnych w sennym Feralas.",
        source = "https://legacyofwarcraft.com/db/forever/quest/84015.html",
    },
    [84016] = { -- More Moondragon Scales
        description = "Łuski z pierwszej wyprawy nie zamykają sprawy. Zbieracze mogą wrócić po następne, by dostarczyć więcej magii pozyskanej od smoczych istot.",
        source = "https://legacyofwarcraft.com/db/forever/quest/84016.html",
    },
    [92858] = { -- WANTED: Ohk'zi
        description = "Shandris zajmuje się nagami, ale jej straż nie chce zostawić Gordunni bez kontroli. Latronicus wyznacza nagrodę za Ohk’ziego, którego widziano w ogrzym obozie na wschodzie.",
    },
    [92878] = { -- Lost for Words
        description = "Blaise stracił dolną szczękę w zasadzce Grimtotem. Wskazuje na kartkę jako jedyny sposób opowiedzenia o druidce Namidzie, którą obwinia za atak.",
        tip = "Za obozem Grimtotem znajdź ścieżkę pod górę w okolicy 68.5, 39.6. Idź nią do chaty na szczycie. Zabij Namidę Grimtotem, zabierz jej kopyto i wróć do Blaise’a w Camp Mojache.",
        approach = {area = 357, x = 68.5, y = 39.6},
    },
    [95555] = { -- Corrupted Nature
        description = "Znaleziona laska zaburza przepływ magii i nie daje się odłożyć. Odpowiada jej odległe źródło podobnej energii, za którą możesz podążyć w głąb Feralas.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95555.html",
    },
    [95556] = { -- Corrupted Nature
        description = "Gdy spaczone drewno laski rozpada się w dłoniach, uwolniona energia wraca do skamieniałego leśnego stworzenia. Teraz widać, co zareagowało na obecność przedmiotu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95556.html",
    },
    [95599] = { -- The Old Key
        description = "Gruba warstwa rdzy wskazuje, że klucz długo leżał w wodzie. Trop prowadzi do pobliskiej sadzawki, gdzie zamek mógł przetrwać razem ze skrzynią.",
    },
    [97378] = { -- Mirrorscale
        description = "Melor mówi o wężu skrzydlatym napadającym na ludzi przy nadmorskiej drodze. Uznaje Mirrorscale za drapieżnika, który zabija bez potrzeby, i wysyła do jego kryjówki przy wodospadzie.",
    },

    -- Tanaris.
    [10] = { -- The Scrimshank Redemption
        description = "Scrimshank zaginął w Gaping Chasm, gdzie widział kolejne dziwne owady. Fizzledowser chce odzyskać pomocnika albo chociaż jego sprzęt, zanim straci ostatni trop.",
    },
    [32] = { -- Rise of the Silithid
        description = "Wyniki badań z Tanaris trafiają do Zilzibina. Troll zna osobliwe gatunki Azeroth i ich historię, więc może powiązać ustalenia goblinów z innymi doniesieniami.",
    },
    [82] = { -- Noxious Lair Investigation
        description = "Stawy, z których korzystała wytwórnia wody, wysychają przy gnieździe Centipaar. Pestlezugg ma zbadać fragmenty stworzeń, żeby ustalić, co zajęło te źródła.",
    },
    [110] = { -- Insect Part Analysis
        description = "Fizzledowser zajmuje się odnalezionym sprzętem i rzeczami Scrimshanka. W międzyczasie chce sprawdzić u Pestlezugga, czy próbki z gniazda dały odpowiedź.",
    },
    [113] = { -- Insect Part Analysis
        description = "Pestlezugg ocenia zagrożenie jako poważniejsze niż kłopoty Gadgetzan. Chce, żeby mierniczy dostał oryginał raportu, a jego kopia trafiła do ludzi, którzy mogą pomóc.",
    },
    [162] = { -- Rise of the Silithid
        description = "Kopia analizy Pestlezugga ma trafić do Graciny w świątyni Darnassus. Jej wiedza o niezwykłych gatunkach może pomóc Przymierzu zrozumieć, co rośnie pod pustynią.",
    },
    [243] = { -- Into the Field
        description = "Badanie tkanek miejscowych zwierząt wymaga przenośnego zestawu. Bilgewhizzle dysponuje zgodnym źródłem zasilania i tylko od niego zależy, kiedy zaczniesz pomiary.",
    },
    [351] = { -- Find OOX-17/TN!
        description = "Głos Oglethorpe’a dobiega z metalowego nadajnika. Zaginiony robot rozbił się przy Gaping Chasm i potrzebuje urządzenia, które właśnie wpadło ci w ręce.",
    },
    [379] = { -- Slake That Thirst
        description = "Bilgewhizzle ma zasilacz, którego szukasz, i chętnie wymieni go na wodę. Według niego Wastewander ze wschodu mają jej pod dostatkiem, bo trzymają miejscowe studnie.",
    },
    [648] = { -- Rescue OOX-17/TN!
        description = "Robot może wystartować i włączyć kamuflaż dopiero po przygotowaniach. Oglethorpe wyznacza Steamwheedle Port na miejsce, do którego trzeba maszynę odprowadzić.",
    },
    [654] = { -- Tanaris Field Sampling
        description = "Po uruchomieniu zestaw świeci i drży. Próbki skorpionów, hien i bazyliszków trzeba sprawdzić, póki działa zasilacz, inaczej wyniki przepadną.",
    },
    [841] = { -- Another Power Source?
        description = "Bilgewhizzle przewidział, że ktoś przegapi czas badania albo zgubi zasilacz w piasku. Zastępstwo jest dostępne, ale tym razem inżynier żąda więcej wody.",
    },
    [992] = { -- Gadgetzan Water Survey
        description = "Gadgetzan Water Company szuka nowych zasobów, odkąd utraciła dostęp do studni. Fizzledowser wysyła cię ze swoim przyrządem do stawu, którego okolicy pilnują trolle.",
    },
    [1560] = { -- Tooga's Quest
        description = "Tooga wyszedł po obiad i zgubił drogę na pustyni. Torta czeka w pobliżu Steamwheedle Port, a żółw liczy, że odprowadzisz go do miejsca, które rozpoznaje.",
        tip = "Zanim dojdziesz z Toogą do Torty, zatrzymaj się przy małym stawie w obozie ogrów Dunemaul Compound (Tanaris 41.2, 54.3). Poczekaj, aż Tooga wejdzie do wody i zacznie pływać. Weź i od razu oddaj mu bonusowe Oasis, a potem idź dalej do Torty.",
        approach = toogaOasis,
    },
    [1690] = { -- Wastewander Justice
        description = "Wastewander przejęli studnie, od których zależy Gadgetzan. Bilgewhizzle nazywa odzyskanie kontroli nad wodą wymierzaniem sprawiedliwości i zaczyna od bandytów patrolujących pustynię.",
    },
    [1691] = { -- More Wastewander Justice
        description = "Pierwsze starcie uszczupliło szeregi Wastewander. Bilgewhizzle chce teraz pozbyć się ich magów, zabójców i łotrów, zanim gobliny spróbują odbić same studnie.",
    },
    [1707] = { -- Water Pouch Bounty
        description = "Luglunket uważa wodę znalezioną przy Wastewander za własność kompanii. Za odzyskane bukłaki rozdaje pakiety zaopatrzenia, żeby wędrowcom opłacało się szukać kolejnych.",
    },
    [1878] = { -- Water Pouch Bounty
        description = "Luglunket chętnie przyjmie kolejne bukłaki od kogoś, kto już pomagał kompanii. W zamian przygotowuje następną paczkę z zaopatrzeniem.",
    },
    [2605] = { -- The Thirsty Goblin
        description = "Marin od dawna nie może się porządnie napić. Słyszał, że stworzenia z kaktusowego ogrodu przechowują rosę w specjalnym gruczole i chce zrobić z niej napój.",
    },
    [2606] = { -- In Good Taste
        description = "Rosa jest tak niesmaczna, że Marin bez pomocy kucharki nie zamierza jej pić. Sprinkle ma zrobić coś zarówno ze smakiem, jak i z brakiem mocniejszego efektu.",
    },
    [2641] = { -- Sprinkle's Secret Ingredient
        description = "Sprinkle w dzieciństwie odkryła grzyb, dzięki któremu dało się zjeść potrawy jej siostry. Żeby poprawić napój Marina, szuka tego samego składnika pod wodą w Hinterlands.",
    },
    [2661] = { -- Delivery for Marin
        description = "Sprinkle przerobiła grzyba na proszek pasujący do napoju Marina. Na rachunek kucharki trafia kolejna przysługa, którą goblin będzie jej winny.",
    },
    [2662] = { -- Noggenfogger Elixir
        description = "Marin ma rosę i proszek Sprinkle. Teraz chce wypróbować własne proporcje i dokończyć eliksir, który przyjął jego nazwisko.",
    },
    [2741] = { -- The Super Egg-O-Matic
        description = "Curgle zbudowała maszynę, która mierzy, waży i pakuje jaja hipogryfów przyniesione z Feralas. Wynik oceny podpowie, które z nich warto jeszcze inkubować.",
        tip = "Zachowaj Hippogryph Egg z Feralas. W Gadgetzan użyj Egg-O-Matic (52.4, 27.0), żeby otrzymać Egg Crate.",
    },
    [2747] = { -- An Extraordinary Egg
        description = "Curgle niemal nigdy nie widzi jaj hipogryfów w tak dobrym stanie. Ten egzemplarz daje wyjątkowo dobre nadzieje na zdrowe wyklucie.",
    },
    [2748] = { -- A Fine Egg
        description = "Jajo dobrze zniosło warunki w Feralas. Curgle liczy, że przy właściwej opiece mały hipogryf wykluje się bez skutków zaklęć Gordunni.",
    },
    [2749] = { -- An Ordinary Egg
        description = "Zwyczajne jajo wymaga cierpliwej opieki po przyniesieniu z lasu. Curgle przyjmuje je, choć według jej doświadczenia tylko część takich okazów przetrwa.",
    },
    [2750] = { -- A Bad Egg
        description = "Maszyna rozpoznała jajo, którego nie da się już uratować. Curgle wciąż ocenia znalezisko, żeby oddzielić je od jaj, które warto przenieść do opiekunów.",
    },
    [2781] = { -- WANTED: Caliph Scorpidsting
        description = "Kompania wodna obwinia Calipha za śmierć pracowników i przejęcie jej dobytku. List gończy za przywódcą Wastewander obiecuje nagrodę temu, kto przedstawi dowód jego śmierci.",
    },
    [2872] = { -- Stoley's Debt
        description = "MacKinley założył się ze Stoleyem, gdzie robi się mocniejszy rum. Stoley obiecał dostarczyć butelkę z Tanaris, lecz w Booty Bay nikt nie doczekał się degustacji.",
    },
    [2873] = { -- Stoley's Shipment
        description = "Stoley chętnie dotrzyma zakładu, ale pirat Cuergo ukradł jego ostatnią dostawę. Żeby porównać trunki z obu portów, najpierw trzeba odzyskać skrzynię z pirackiej osady.",
    },
    [2874] = { -- Deliver to MacKinley
        description = "Po odzyskaniu dostawy Stoley może wysłać jedną butelkę do Booty Bay. Zdaniem barmana jej zawartość wystarczy, żeby zakończyć spór o to, który port robi lepszy rum.",
    },
    [2875] = { -- WANTED: Andre Firebeard
        description = "Steamwheedle i Gadgetzan wyznaczają nagrodę za Andre Firebearda. Goblini spisali nawet warunek, zgodnie z którym głowa pirata może go zastąpić na rozprawie.",
    },
    [2876] = { -- Ship Schedules
        description = "Piraci zaznaczyli na wykazie statków rejsy warte rabunku i te, przy których można spodziewać się oporu. Dla Steamwheedle to dowód, że ktoś wybiera cele z wyprzedzeniem.",
    },
    [2882] = { -- Cuergo's Gold
        description = "Wskazówki na mapie prowadzą na południe od Steamwheedle. Tam przy maszcie, fladze i kościach ma czekać skarb Cuerga, a sam dostęp do złota wymaga jeszcze klucza.",
    },
    [2954] = { -- The Stone Watcher
        description = "Dyski z Uldaman pozwalają nawiązać kontakt ze strażnikiem wejścia do Uldum. Konstrukcja Norgannona informuje, że do otwarcia kompleksu potrzebne są jeszcze płyty Uldum.",
    },
    [3022] = { -- Handle With Care
        description = "Curgle przekazuje ci starannie zapakowane jaja hipogryfów. Erelas w Rut’theran może pomóc młodym się wykluć, a później przygotować je do życia wśród elfów.",
    },
    [3161] = { -- Gahz'ridian
        description = "Marvon uważa, że dawne trolle wzorowały ozdoby na czczonej przez nie hydrze Gahz’rilli. Wynalazł przyrząd do szukania minerału, z którego je wykonano.",
    },
    [3362] = { -- Thistleshrub Valley
        description = "Tran’rek chciałby wrócić do doliny, ale omija poruszające się kaktusowe istoty. Potrzebuje kogoś, kto ograniczy ich liczebność i pozwoli mu bezpieczniej prowadzić swoje interesy.",
    },
    [3444] = { -- The Stone Circle
        description = "Podczas ucieczki ze świątyni Marvon minął komnatę z posągami węży. Okrągły kamień znaleziony później nosi podobny znak. Leży w jego warsztacie w Ratchet.",
    },
    [3520] = { -- Screecher Spirits
        description = "Yeh’kinya wierzy, że duchy skrzeczydeł z Feralas są związane z jednym z dawnych bogów trolli. Jego różdżka pozwala wydobyć esencję ptaków i zbadać to pokrewieństwo.",
        tip = "Zabij Vale Screecher lub Rogue Vale Screecher w Feralas. Użyj Yeh’kinya’s Bramble na ciele i porozmawiaj z duchem, który się pojawi. Zrób to z trzema duchami, a potem wróć do Yeh’kinyi w Steamwheedle Port po The Prophecy of Mosh’aru.",
    },
    [4496] = { -- Bungle in the Jungle
        description = "Pestlezugg sądzi, że kolonią Gorishi rządzi jedna królowa. Żeby ją wywabić, chce zrobić przynętę z zapachu robotnicy i ziemi z Un’Goro.",
    },
    [4504] = { -- Super Sticky
        description = "Tran’rek widzi interes w smole wyjątkowo lepkiej dzięki roślinnym stworzeniom z Un’Goro. Do jego pomysłu potrzeba właśnie ich wydzieliny, a takiej nie znajdzie w zwykłym dole ze smołą.",
    },
    [4507] = { -- Pawn Captures Queen
        description = "Pestlezugg podejrzewa, że kryształ w wylęgarni łączy członków kolonii. To przez niego zamierza zwabić królową i zdobyć materiał do dalszej analizy.",
    },
    [4508] = { -- Calm Before the Storm
        description = "Gadgetzan zdobyło wyniki badań w Un’Goro i potrzebuje kogoś, kto przekona Przymierze do działania. Pestlezugg powierza raport Gracinie ze względu na jej kontakty w Darnassus.",
    },
    [4509] = { -- Calm Before the Storm
        description = "Pestlezugg chce, żeby władze Hordy poznały wyniki wyprawy do gniazda. Raport ma dotrzeć do Zilzibina, zdolnego zanieść sprawę dalej w Orgrimmarze.",
    },
    [5801] = { -- Fire Plume Forged
        description = "Sam odlew klucza wymaga temperatury, której kuźnia nie zapewni. Lawą z Fire Plume Ridge można spoić kość z torium, a dalszą pracę wykona Arbington.",
    },
    [5802] = { -- Fire Plume Forged
        description = "Gorąco wulkanu w Un’Goro ma zespolić torium z kością w formie klucza. Wciąż potrzebujesz Dithersa, bo sam odlew to tylko część jego planu.",
    },
    [5863] = { -- The Dunemaul Compound
        description = "Andi Lynn obserwuje nowych przybyszów Dunemaul budujących obóz na pustyni. Ich oddziały dochodzą już do starych ruin trolli. Goblinka uważa, że trzeba powstrzymać dalszą ekspansję, zanim Gor’marok zbierze większą siłę.",
    },
    [8182] = { -- The Hand of Rastakhan
        description = "Yeh’kinya kieruje cię do wysłanników Zandalaru, którzy znają historię Hakkara. Molthor żyje na Yojamba Isle i może wiedzieć, jak powstrzymać boga krwi.",
    },
    [8365] = { -- Pirate Hats Ahoy!
        description = "Modystka ubiera wpływowych ludzi po obu stronach konfliktu. Tym razem chce wypromować pirackie kapelusze, a najpewniejszym źródłem nowej kolekcji jest obóz korsarzy.",
    },
    [8366] = { -- Southsea Shakedown
        description = "Southsea zaczęli ignorować opłaty, które Kartel płacił za spokój. Strażnik Steamwheedle musi zostać na posterunku, więc wysyła cię do Lost Rigger Cove jako swojego zastępcę.",
    },
    [8555] = { -- The Charge of the Dragonflights
        description = "Anachronos powierza ci zadanie odzyskania części berła potrzebnego do otwarcia bram Ahn’Qiraj. Poszczególne tropy są związane z różnymi smoczymi stadami, dlatego sprawa od razu rozchodzi się na kilka wypraw.",
        source = "https://questing.wiki/wow-forever/quests/8555/",
    },
    [8576] = { -- Translating the Ledger
        description = "Księga rachunkowa Azuregosa prowadzi do Naraina. Gnom potrafiłby odczytać jej zapiski, gdyby wciąż miał okulary, których potrzebuje do pracy.",
        source = "https://questing.wiki/wow-forever/quests/8576/",
    },
    [8577] = { -- Stewvul, Ex-B.F.F.
        description = "Narain jest przekonany, że okulary zabrał jego dawny najlepszy przyjaciel. Kryształowa kula podpowiada mu dwie skrajnie różne kryjówki, a sprawdzenie, która jest właściwa, zostawia tobie.",
    },
    [8584] = { -- Never Ask Me About My Business
        description = "Narain potrzebuje niezwykle ciężkiego ptaka, ale nie zdradza, co chce z nim zrobić. Po wskazówki wysyła cię do kucharza Dirge’a w Gadgetzan.",
    },
    [8585] = { -- The Isle of Dread!
        description = "Dirge zna stworzenie, które da się przygotować tak, by wyglądało jak gigantyczny kurczak. Szuka go na Isle of Dread, a dla własnej kuchni chce przy okazji dostać mięso miejscowych chimeroków.",
    },
    [8586] = { -- Dirge's Kickin' Chimaerok Chops
        description = "Dirge ma już mięso, ale do swojej receptury potrzebuje jeszcze soli i paliwa rakietowego. Narain liczy na to, że kucharz poradzi sobie z przygotowaniem wymagającej potrawy.",
    },
    [8587] = { -- Return to Narain
        description = "Dirge dotrzymuje umowy i przekazuje gotowego ptaka. Nadal próbuje zgadnąć, do czego Narainowi może się przydać tak nietypowa przesyłka.",
    },
    [8597] = { -- Draconic for Dummies
        description = "Książka do nauki smoczego języka leży w miejscu, do którego Narain długo nie mógł wrócić. Rozbity śmigłowiec na południu Tanaris wyznacza początek drogi do jego skrytki.",
    },
    [8598] = { -- rAnS0m
        description = "Na miejscu książki czeka list sklejony z różnych liter. Porywacze wyznaczają okup i chcą, żeby Narain stawił się po odbiór sam.",
    },
    [8599] = { -- Love Song for Narain
        description = "Meridith pamięta, jak wyciągnęła Naraina z wraku jego maszyny. Kiedy wreszcie pojawia się ktoś, kto może do niego dotrzeć, prosi o dostarczenie wyznania.",
    },
    [8606] = { -- Decoy!
        description = "Narain szykuje przebranie i worek kamieni udający zapłatę. Chce, żebyś zjawił się na spotkaniu w Winterspring jako on i zaskoczył ludzi przychodzących po okup.",
    },
    [8620] = { -- The Only Prescription
        description = "Doctor Weavil podarł podręcznik na osiem części i rozrzucił je po Azeroth. Narain daje ci oprawę, w której można złożyć odzyskane rozdziały i odtworzyć księgę.",
    },
    [8728] = { -- The Good News and The Bad News
        description = "Po odczytaniu zapisków Azuregosa Narain wie, jak zbudować arkanitową boję. Koszt jest jego złą wiadomością, bo projekt pochłonie rzadkie kruszce i kamienie.",
    },
    [8742] = { -- The Might of Kalimdor
        description = "Do Anachronosa wracasz po zdobyciu fragmentów powiązanych z różnymi smoczymi stadami. Ich połączenie kończy przygotowanie berła do działania przy gongu.",
        source = "https://questing.wiki/wow-forever/quests/8742/",
    },
    [8747] = { -- The Path of the Protector
        description = "Anachronos proponuje pierwszy sygnet ścieżki Obrońcy. Ten wybór wiąże przyszłe wzmocnienia z rolą kogoś, kto osłania innych w walce.",
    },
    [8748] = { -- The Path of the Protector
        description = "Pierwsze zaufanie Nozdormu pozwala Obrońcy wrócić po wzmocnienie. Anachronos chce zobaczyć dotychczasowy sygnet, który będzie podstawą nowej wersji.",
    },
    [8749] = { -- The Path of the Protector
        description = "Dalsza służba na ścieżce Obrońcy zyskuje szacunek smoczego stada. Anachronos obiecuje rozwinąć ochronne właściwości już zdobytego pierścienia.",
    },
    [8750] = { -- The Path of the Protector
        description = "Anachronos traktuje wytrwałą służbę Obrońcy jako powód do kolejnego zaklęcia sygnetu. Potrzebuje poprzedniego pierścienia, żeby zachować jego właściwości.",
    },
    [8751] = { -- The Protector of Kalimdor
        description = "Nozdormu osobiście poleca wykonać ostatnie wzmocnienie sygnetu Obrońcy. Anachronos uznaje w ten sposób wytrwałą służbę na całej ścieżce.",
    },
    [8752] = { -- The Path of the Conqueror
        description = "Ścieżka Zdobywcy zaczyna się od sygnetu dla wojowników nastawionych na natarcie. Kolejne etapy mają upamiętniać to, czego dokonasz przeciw wrogom Kalimdoru.",
    },
    [8753] = { -- The Path of the Conqueror
        description = "Smocze stado dostrzega pierwsze zasługi Zdobywcy. Anachronos przyjmuje sygnet zdobyty przy wyborze ścieżki i pozwala go po raz pierwszy rozwinąć.",
    },
    [8754] = { -- The Path of the Conqueror
        description = "Anachronos widzi w dotychczasowych starciach dowód, że Zdobywca traktuje swoją sprawę poważnie. Za kontynuowanie walki wzmacnia wcześniej ulepszony sygnet.",
    },
    [8755] = { -- The Path of the Conqueror
        description = "Anachronos zna zasługi Zdobywcy i chce wzmocnić pierścień przed ostatnim etapem drogi. Do wymiany przyjmuje sygnet, który ulepszył podczas poprzedniej wizyty.",
    },
    [8756] = { -- The Qiraji Conqueror
        description = "Brązowe stado przyznaje ostatnie zaklęcie dla Zdobywcy. To polecenie samego Nozdormu, przekazane przez Anachronosa w uznaniu walk przeciw Qiraji.",
    },
    [8757] = { -- The Path of the Invoker
        description = "Anachronos oferuje pierwszy sygnet także tym, którzy walczą zaklęciami. Wybór Przyzywającego otwiera odrębną drogę rozwijania mocy pierścienia.",
    },
    [8758] = { -- The Path of the Invoker
        description = "Sygnet Przyzywającego można po raz pierwszy wzmocnić dzięki zdobytemu zaufaniu. Anachronos prosi o pierścień, który wcześniej podarował przy wyborze tej ścieżki.",
    },
    [8759] = { -- The Path of the Invoker
        description = "Obrona Kalimdoru wystarczyła, by Anachronos zaproponował dalszy rozwój sygnetu Przyzywającego. Poprzednia wersja znów posłuży za podstawę zaklęcia.",
    },
    [8760] = { -- The Path of the Invoker
        description = "Anachronos uznaje długą służbę Przyzywającego i chce umocnić pierścień przed ostatnim etapem drogi. Do wymiany potrzebujesz sygnetu z poprzedniego progu.",
    },
    [8761] = { -- The Grand Invoker
        description = "Na polecenie Nozdormu Anachronos kończy pracę nad sygnetem Przyzywającego. To zwieńczenie ścieżki prowadzonej od pierwszego wyboru pierścienia.",
    },
    [8764] = { -- The Changing of Paths - Protector No More
        description = "Możesz odstąpić od ścieżki Obrońcy i wybrać inną. Anachronos prosi o dotychczasowy sygnet i skarabeusze zdobyte w Ahn’Qiraj.",
    },
    [8765] = { -- The Changing of Paths - Invoker No More
        description = "Anachronos zgadza się na wymianę nawet doskonałego sygnetu Przyzywającego. Żeby wybrać nowe przeznaczenie pierścienia, trzeba oddać dotychczasowy i dołożyć skarabeusze.",
    },
    [8766] = { -- The Changing of Paths - Conqueror No More
        description = "Zdobywca może oddać swój końcowy sygnet na rzecz odmiennej ścieżki. Smocze stado oczekuje dodatkowych skarabeuszy jako ceny za ponowny wybór.",
    },
    [8893] = { -- The Super Egg-O-Matic
        description = "Curgle pozwala sprawdzić następne jajo w tej samej maszynie. Wynik analizy pomaga zdecydować, czy znalezisko warto przekazać dalej do inkubacji.",
    },
    [8921] = { -- The Ectoplasmic Distiller
        description = "Muxowi zabrakło środków na maszynę do ujawniania duchów. Zanim uda się ją uruchomić, chce zbudować destylator, który zbierze samą substancję widm.",
    },
    [8922] = { -- A Supernatural Device
        description = "Sprawy Anthiona nie da się wyjaśnić zwykłą rozmową, bo został po nim duch. Zebrana krew ma opłacić pomoc inżyniera z Gadgetzan, który uważa, że potrafi nawiązać taki kontakt.",
    },
    [8923] = { -- A Supernatural Device
        description = "Wątek po stronie Hordy prowadzi do tego samego wynalazcy, ale zapłatą dla Muxa jest zebrany wcześniej jad. Zleceniodawca liczy, że dzięki urządzeniu uzyska wyjaśnienia od ducha Anthiona.",
    },
    [8924] = { -- Hunting for Ectoplasm
        description = "Mux uważa, że klimat zmienia konsystencję ektoplazmy. Żeby sprawdzić tę teorię, potrzebuje próbek z pustyni, śniegu i ziem opanowanych przez Plagę.",
    },
    [8925] = { -- A Portable Power Source
        description = "Mux chce utrzymać ektoplazmę w stanie aktywnym dzięki przenośnemu źródłu ciepła. Rdzeń żywiołaka z Burning Steppes zastąpi mu zasilanie z warsztatu.",
    },
    [8928] = { -- A Shifty Merchant
        description = "Rdzeń daje dostatecznie dużo energii, żeby stopić zwykły przewodnik. Mux żałuje, że wcześniej nie kupił odpowiedniej różdżki od impa mieszkającego w Winterspring.",
    },
    [9268] = { -- War at Sea
        description = "Gadgetzan daje szansę na odbudowanie zaufania tym, którzy narazili się Kartelowi. Materiały na żagle i uzbrojenie pomogą goblinom w walce z Bloodsail Buccaneers.",
    },
    [82209] = { -- Water Pouch Bounty
        description = "Luglunket wciąż potrzebuje bukłaków Wastewander do uzupełnienia zapasów. Za kolejne dostawy w jego imieniu przysługują paczki kompanii wodnej.",
        source = "https://legacyofwarcraft.com/db/forever/quest/82209.html",
    },
    [86444] = { -- The Only Prescription
        description = "Narain stracił egzemplarz podręcznika, z którego miał się nauczyć smoczej mowy. Powierza ci magiczną oprawę i wymaga odnalezienia wszystkich rozproszonych rozdziałów.",
        source = "https://legacyofwarcraft.com/db/forever/quest/86444.html",
    },
    [95144] = { -- Overseas Delivery
        description = "Fizzgrimble wysyła Friz paczkę do siostrzanego portu w Riverglades. Po jego wyliczeniu tego, czego nie wolno ze skrzynią robić, można zrozumieć, czemu zleca przewóz komuś innemu.",
    },
    [95586] = { -- Coded Messages
        description = "W wizjach czarownika pojawiły się szepty o nowym demonie. Wiadomości magów Wastewander są zaszyfrowane, a klucz do nich noszą zwykli złodzieje.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95586.html",
    },
    [95588] = { -- Party Crasher
        description = "Odczytane listy pokazują, że Wastewander odtworzyli dawne zaklęcie przywołania. Twój zleceniodawca chce ubiec ich w miejscu rytuału i pozbyć się stworzenia, zanim Wastewander wykorzystają je w swoich planach.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95588.html",
    },
    [97530] = { -- Dunemaul Dues
        description = "Kupcy rzucili część ładunku ogrom, żeby ujść z życiem. Ich powiązania z organizatorami rejsów sprawiają, że straż portowa ma szukać teraz nawet jednej zagubionej bransolety.",
    },
    [97534] = { -- Gritty Business
        description = "Quinn chce sprzedawać inżynierom części, które pogubili podczas prób na pustyni. Jeśli złom nadal świeci lub paruje, według niej łatwiej wmówić kupcowi, że przyda się do zasilania.",
    },
    [97536] = { -- Gnomish Garbage
        description = "Testy transportera zostawiły gnomowi odpady, przy których nie da się długo stać. Prosi cię o pozbycie się skrzyni pośród piasków, w bezpiecznej odległości od miasta.",
        source = "https://legacyofwarcraft.com/db/forever/quest/97536.html",
    },
    [97540] = { -- Oasis
        description = "Przy oazie Tooga może ugasić pragnienie i na chwilę odetchnąć. Po postoju żółw wciąż potrzebuje przewodnika, żeby wrócić do Torty na wybrzeże.",
        tip = "Podczas Tooga’s Quest doprowadź Toogę nad staw w Dunemaul Compound (Tanaris 41.2, 54.3). Gdy wejdzie do wody i zacznie pływać, zagadaj do niego, przyjmij Oasis i oddaj je na miejscu. Jeśli masz już zaliczoną eskortę, gracze Forever zgłaszają, że bonus można wziąć przy stawie podczas eskorty innego gracza.",
        endpoints = toogaOasis,
    },

    -- Badlands
    [692] = { -- The Lost Fragments
        description = "Theldurin boi się, że zwój pozwoli Myzrael wyjść na powierzchnię. Chce zobaczyć wszystkie strzępy, zanim oceni, czy zaklęcie da się jeszcze powstrzymać.",
    },
    [703] = { -- Barbecued Buzzard Wings
        description = "Rigglefuzz doskonali swój sos do pieczonych skrzydeł. Ma już wszystko do przyrządzenia dania poza skrzydłami sępów.",
    },
    [705] = { -- Pearl Diving
        description = "Rigglefuzz odstrasza drapieżniki bombami błyskowymi. W Badlands łatwiej o zwierzęta niż o błękitne perły potrzebne do wykonania następnej partii.",
    },
    [706] = { -- Fiery Blaze Enchantments
        description = "Sigrun zna sposób Feranora na zamknięcie ognia w broni. Do wykonania zaklęcia według tej techniki potrzebuje serca czarnego smoka.",
    },
    [708] = { -- The Black Box
        description = "Żołądek kondora niemal przeżarł czarną skrzynkę, lecz znak na spodzie nadal coś mówi o jej pochodzeniu. Pilot w Ironforge może go rozpoznać.",
    },
    [710] = { -- Study of the Elements: Rock
        description = "Lotwil chce związać silniejsze żywiołaki, niż pozwalają dotychczasowe metody. Drobne kawałki kamienia są jego pierwszą próbą doświadczalną.",
    },
    [711] = { -- Study of the Elements: Rock
        description = "Odłamki były dobrym początkiem. Teraz Lotwil potrzebuje całych płyt ze znacznie twardszych żywiołaków, by sprawdzić, z czym będzie musiał poradzić sobie jego wynalazek.",
    },
    [712] = { -- Study of the Elements: Rock
        description = "Żywiołaki zostawiły obręcze, które Lotwil może porównać z własnymi kajdanami. Ich wytrzymałość ma być ostatnim punktem odniesienia przed próbą.",
    },
    [713] = { -- Coolant Heads Prevail
        description = "Po pracy nad kamieniem Lotwil martwi się przegrzaniem mechanizmu. Olej mrozu ma jednocześnie chłodzić części i utrzymać je w ruchu.",
    },
    [714] = { -- Gyro... What?
        description = "Lotwilowi zostało do włożenia urządzenie, które pomoże zgrać ruch części. Zaproszenie do pracy w Kharanos pada akurat wtedy, gdy inżynier jest już pochłonięty montażem.",
    },
    [715] = { -- Liquid Stone
        description = "Lucien prowadzi własną próbę z miksturami. Z twojej pomocy w laboratorium korzysta chętnie, nawet jeśli w skuteczność wynalazku Lotwila wierzy znacznie mniej.",
    },
    [716] = { -- Stone Is Better than Cloth
        description = "Lucien chce użyć resztek kamienia z prób Lotwila do wykonania osłony. Wygląda na to, że własną ochronę uważa za rozsądniejszą niż obietnice kolegi.",
    },
    [717] = { -- Tremors of the Earth
        description = "Garek obawia się, że pieczęć w wąwozie dłużej nie utrzyma dwóch smoków. Znak ziemi pozwoli wyjąć kamienie z filarów i stawić im czoła.",
    },
    [718] = { -- Mirages
        description = "Podczas pospiesznego opuszczania Uldaman badacze porzucili wozy. Ogry z Camp Kosh rozebrały porzucone wyposażenie, ale Sigrun wciąż liczy na odzyskanie skrzyni.",
    },
    [719] = { -- A Dwarf and His Tools
        description = "Ryedol ocalał z napadu Dark Iron na wykopaliska. Zanim zbierze się do dalszej pracy, chce odzyskać kilof, który został za nim na stanowisku.",
    },
    [720] = { -- A Sign of Hope
        description = "Na zmiętej mapie oszczędnymi słowami zapisano, że Hammertoe żyje i jest w drodze do Uldaman. Dla Ryedola to powód, żeby wznowić poszukiwania.",
    },
    [723] = { -- Prospect of Faith
        description = "Hammertoe wierzy, że Ryedol rozpozna wagę jego amuletu. Obaj wiedzą, jakie pytania o pochodzenie krasnoludów sprowadziły ich do Uldaman.",
    },
    [724] = { -- Prospect of Faith
        description = "Ryedol szuka w Ironforge człowieka, który zrozumie amulet. Karnik pracował z Hammertoe nad artefaktami, w przeciwieństwie do obecnych gospodarzy zajętego wykopu.",
    },
    [725] = { -- Passing Word of a Threat
        description = "Karnik chce, żeby doradca króla usłyszał sprawę od świadka. Sam zostaje z amuletem, by dowiedzieć się więcej od Hammertoe.",
    },
    [726] = { -- Passing Word of a Threat
        description = "Belgrum jest poruszony treścią notatki i daje historykowi poparcie króla. Teraz Karnik może działać, mając za sobą kogoś z dworu.",
    },
    [727] = { -- To Ironforge for Yagyin's Digest
        description = "Theldurin zna księgę, która pozwoli dopowiedzieć to, czego nie mówi tablica. Pieczęć otwiera rozmowę z Gerrigiem w Forlorn Cavern.",
    },
    [728] = { -- To the Undercity for Yagyin's Digest
        description = "Po stronie Hordy ten sam ślad prowadzi do Bel’dugura w Undercity. Znak pozwala zagadnąć człowieka, który ma dostęp do pism Yagyina.",
    },
    [732] = { -- Tremors of the Earth
        description = "Uczeń Krasusa próbuje zatrzymać to, co dzieje się w Lethlor Ravine. Najpierw potrzebuje znaku, który zdążyły przywłaszczyć sobie ogry.",
    },
    [733] = { -- Scrounging
        description = "Sigrun chce zabezpieczyć obóz ekspedycji po utracie części zapasów. Nawet złom noszony przez okoliczne ogry może się przydać do wzniesienia osłon.",
    },
    [734] = { -- This Is Going to Be Hard
        description = "Na ostatnim etapie składania kajdan Lotwil dostrzega, że brakuje mu konkretnego trybu. Lucien wie, skąd go wziąć.",
    },
    [735] = { -- The Star, the Hand and the Heart
        description = "Gerrig ma zapasowy egzemplarz Digestu i sądzi, że działasz dla kogoś z jego kręgu. W zamian za księgę prosi o kilka przedmiotów przydatnych sobie.",
    },
    [737] = { -- Forbidden Knowledge
        description = "Przekazujący księgę wiedzą, jak niebezpieczna bywa treść pism Yagyina. Theldurin czeka właśnie na tę część historii, której brakuje w badanej tablicy.",
    },
    [738] = { -- Find Agmond
        description = "Ironband nie słyszał od Agmonda od tygodni. Potrzebuje jego raportu, lecz najpierw trzeba sprawdzić, co stało się na wysuniętym stanowisku.",
    },
    [739] = { -- Murdaloc
        description = "Ślady rannego badacza kończą się przy wydrapanym imieniu Murdaloca. To wskazówka dla kogoś, kto wraca do Loch Modan bez raportu Agmonda.",
    },
    [762] = { -- An Ambassador of Evil
        description = "Karnik dowiaduje się, że wysłannik Ragnarosa nadzoruje Shadowforge w Angor Fortress. Badania nad artefaktami stały się przez to sprawą władz Ironforge.",
    },
    [777] = { -- This Is Going to Be Hard
        description = "Lucien ma tryb, na którym zależy Lotwilowi. Wie także, gdzie chce sam stać, kiedy kolega po raz pierwszy uruchomi urządzenie.",
    },
    [778] = { -- This Is Going to Be Hard
        description = "Lotwil połączył alchemię, inżynierię i magię w jednych kajdanach. Przywołanie Fam’retora ma pokazać, kto po uruchomieniu będzie miał nad nimi kontrolę.",
    },
    [779] = { -- Seal of the Earth
        description = "Trzy wnęki w kamieniu odpowiadają ametystowemu, opalowemu i diamentowemu filarowi. To zapis mechanizmu, który ma trzymać smoki pod ziemią.",
        source = "https://legacyofwarcraft.com/db/forever/quest/779.html",
    },
    [782] = { -- Broken Alliances
        description = "Gorn pamięta układ dawnej Hordy z Deathwingiem i zna imiona dwóch smoków zamkniętych w wąwozie. Znak otwierający drogę do nich jest teraz u ogrów.",
        tip = "Szukaj Boss Tho’gruna i jego eskorty na trasie ogrów przy Camp Boff. Sign of the Earth wypada z samego Tho’gruna. Jeśli widzisz jedynie patrol Dustbelcher, sprawdź nazwę celu, zanim go zaatakujesz.",
    },
    [793] = { -- Broken Alliances
        description = "Odzyskany znak daje Gornowi sposób na wydobycie trzech kamieni z filarów. Horda chce wreszcie zamknąć sprawę dawnych sprzymierzeńców Deathwinga.",
    },
    [795] = { -- Seal of the Earth
        description = "Pieczęć otworzy się dopiero z całym zestawem kamieni runicznych. Gdy przyjdziesz tropem Gorna, to tutaj wykorzystasz kamienie z filarów.",
        source = "https://legacyofwarcraft.com/db/forever/quest/795.html",
    },
    [1419] = { -- Coyote Thieves
        description = "Neeka ma dość kojotów, które podchodzą pod Kargath i plądrują zapasy. Ich śmiałość może skończyć się, zanim posterunek utraci kolejne racje.",
    },
    [1420] = { -- Report to Helgrum
        description = "Świeże wieści z Kargath mają dotrzeć do Helgruma. Neeka powierza je tobie, bo droga przez wrogie ziemie wymaga ostrożnego posłańca.",
    },
    [2203] = { -- Badlands Reagent Run II
        description = "Po zebraniu zwykłych odczynników Jarkal każe wypróbować naczynia do przejmowania właściwości smoków. Dopiero po tej próbie gotów jest podzielić się recepturą.",
    },
    [2258] = { -- Badlands Reagent Run
        description = "Alchemik w Kargath musi odtworzyć zapasy odczynników. W ziemi i wśród zwierząt Badlands widzi materiał do pracy, którą trudno prowadzić z drugiego kontynentu.",
    },
    [3821] = { -- Dreadmaul Rock
        description = "Sha’ni wyjechała badać rytuały Firegut i zamilkła. Thal’trak chce, żebyś sprawdził, co stało się z nią i z całym wysłanym oddziałem.",
    },
    [4062] = { -- The Rise of the Machines
        description = "Grawer na odłamkach wygląda jak nazwa i oznaczenie rangi maszyny. Lotwil może odczytać z próbki coś więcej o sieci stojącej za golemami.",
    },
    [78823] = { -- Terror of the Desert Skies
        description = "Prymitywny rysunek przedstawia ptaka, który najwyraźniej zrobił wielkie wrażenie na autorze. Nesingwary słyszał o wielu niezwykłych łowach i może skojarzyć sylwetkę.",
        tip = "Użyj Primitive Drawing, żeby przyjąć zadanie. Zanieś rysunek do Hemeta Nesingwary’ego w obozie ekspedycji w Stranglethorn Vale. Od niego dostaniesz etap z przynętą.",
    },
    [78830] = { -- Terror of the Desert Skies
        description = "Hemet rozpoznaje ślad Gharrik, ogromnego ptaka drapieżnego. Gniazdo niedaleko Camp Cagg daje szansę sprawdzenia, jaką zdobyczą można ją wywabić.",
        tip = "Wybierz małe stworzenie, np. królika, i użyj na nim Empty Bait Cage. Dopiero z Trapped Critter idź do gniazda w Badlands przy 22.4, 67.7. Umieść przynętę, żeby wywabić Gharrik.",
    },
    [81900] = { -- The Burning Beast
        description = "Ryt przedstawia dwugłowego psa wychodzącego z Mrocznego Portalu. Przed walką z Calefactusem przyda się ktoś, kto naprawdę bada stworzenia po drugiej stronie gór.",
    },
    [97617] = { -- Safety Checks
        description = "Dorgaron chce zebrać zabytki, mimo że poprzednie prace badaczy skończyły się źle. Odzyskany hełm i narzędzie pomogą zabezpieczyć kolejną wyprawę.",
    },
    [97663] = { -- Supplies and Studies
        description = "Mus’hale znalazł ryty na kamieniach, ale ogry zabrały jego zapasy. Bez odzyskania przyborów nie może dokończyć odbitek, od których zależy odczytanie napisów.",
    },
    [97821] = { -- Mirage Mirror
        description = "Relikt z wnętrza żywiołaka stapia się z odbiciem otoczenia. Pęknięcie ujawnia, że to osobny przedmiot, który może rozpoznać miejscowy badacz.",
    },

    -- Blasted Lands
    [2521] = { -- To Serve Kum'isha
        description = "Kum’isha poświęcił lata szukaniu idealnych kul draenethystu. Skarb, który zadowoliłby zwykłego zbieracza, dla niego może okazać się jeszcze jednym odłamkiem do odrzucenia.",
        source = "https://www.wowhead.com/classic/quest=2521",
    },
    [2522] = { -- Kum'isha's Endeavors
        description = "Kolejne doskonałe kule są dla Kum’ishy równie cenne jak pierwsza. Jeśli znajdziesz następną, ma jeszcze starocie, które chętnie za nią odda.",
        source = "https://www.wowhead.com/classic/quest=2522",
    },
    [2581] = { -- Snickerfang Jowls
        description = "Drazial widział, z jaką siłą zaciskają się szczęki miejscowych hien. Chce wydobyć tę właściwość za pomocą odczynników z innych stworzeń pustkowia.",
    },
    [2582] = { -- Rage of Ages
        description = "Drazial jest zadowolony z przypływu siły, choć ostrzega przed skutkami swojej mikstury. Tych samych odczynników użyje do zrobienia następnej porcji.",
        source = "https://legacyofwarcraft.com/db/forever/quest/2582.html",
    },
    [2583] = { -- A Boar's Vitality
        description = "Drazial zauważył, że drapieżniki omijają odporne dziki. Ich płuca daje do mieszanki, która ma przenieść część tej wytrzymałości na pijącego.",
    },
    [2584] = { -- Spirit of the Boar
        description = "Szukasz kolejnej dawki wytrzymałości dzika, a Drazial twierdzi, że tego oczekiwał. Ponowne oddanie przypomina o apetycie, jaki według niego wzbudza mikstura.",
        source = "https://legacyofwarcraft.com/db/forever/quest/2584.html",
    },
    [2585] = { -- The Decisive Striker
        description = "Draziala interesuje szybkość, z jaką skorpoki przechodzą od bezruchu do ciosu. Ich szczypce trafiają do próby odtworzenia zwinności tych stworzeń.",
    },
    [2586] = { -- Salt of the Scorpok
        description = "Eksperyment dał Drazialowi podstawę do odmierzania kolejnych porcji soli. Po każdą trzeba wrócić z materiałem ze skorpoków i ich sąsiadów.",
        source = "https://legacyofwarcraft.com/db/forever/quest/2586.html",
    },
    [2601] = { -- The Basilisk's Bite
        description = "Lynnore dostrzegła, że bazyliszki zadomowiły się tam, gdzie wiele zwierząt sobie nie radzi. Ich mózgi chce wykorzystać w badaniach nad zdolnością skupienia.",
    },
    [2602] = { -- Infallible Mind
        description = "Lynnore jest ciekawa, jak długo utrzymuje się skupienie po jej badaniu. Kolejna mieszanka wymaga tych samych próbek co pierwsza.",
        source = "https://legacyofwarcraft.com/db/forever/quest/2602.html",
    },
    [2603] = { -- Vulture's Vigor
        description = "Sępy zjadają padlinę, która mogłaby zaszkodzić innym. Lynnore chce sprawdzić, ile z tej żywotności da się przenieść do przygotowanego przez nią środka.",
    },
    [2604] = { -- Spiritual Domination
        description = "Lynnore próbuje ocenić czas działania mieszanki z sępów. Jeśli chcesz jeszcze raz poczuć ten efekt, potrzebuje następnego kompletu ich żołądków.",
        source = "https://legacyofwarcraft.com/db/forever/quest/2604.html",
    },
    [2621] = { -- The Disgraced One
        description = "Duch oficera wini się za to, że ruszył przed nadejściem rozkazów. Ruag w Stonard może powiedzieć, jak jego zwierzchnicy zapamiętali tamten marsz.",
    },
    [2681] = { -- The Stones That Bind Us
        description = "Duch chce uwolnić podwładnych przywiązanych do kamieni. To sposób, by pomóc całemu oddziałowi znosić to, do czego demon przykuł go nawet po śmierci.",
    },
    [2701] = { -- Heroes of Old
        description = "Corporal Thund Splithoof zostawia ci przedmiot z czasów oddziału. Ma służyć następnym ludziom walczącym z Legionem, skoro wyprawa ducha dobiegła końca.",
    },
    [2702] = { -- Heroes of Old
        description = "Po pomocy uwięzionym żołnierzom duch odsyła cię do kaprala. To okazja, by jeden z ludzi oddziału sam podziękował za przerwanie klątwy.",
    },
    [2721] = { -- Kirith
        description = "Wśród żołnierzy wciąż brakuje porucznika Kiritha. Dawny dowódca prosi, żeby nie uznawać sprawy oddziału za zamkniętą, póki nie poznasz jego losu.",
    },
    [2743] = { -- The Cover of Darkness
        description = "Kirith zdążył poznać sposób, w jaki Razelikh zabezpiecza swoją pozycję. Informacja o trzech podwładnych jest ważniejsza od zabrania kolejnego dowodu z walki.",
    },
    [2744] = { -- The Demon Hunter
        description = "Razelikh związał części amuletu z życiem swoich sprzymierzeńców. Duch odsyła do Loramusa, by znaleźć sposób na przełamanie układu i sięgnięcie po demona.",
    },
    [2783] = { -- Petty Squabbles
        description = "Ardalan uważa, że obie frakcje źle wybierają przeciwnika. Wysyła cię do poległego członka Hordy, bo ten wie, co rośnie w siłę za ich pozycjami.",
    },
    [2784] = { -- Fall From Grace
        description = "Poległy oficer chce sam opowiedzieć, co zrobił po przekroczeniu granicy pustkowia. Rozmowa daje tło, którego zabrakło w meldunku ze Stonard.",
    },
    [2801] = { -- A Tale of Sorrow
        description = "Duch przy granicy bagien ma własną wersję katastrofy, na którą zwrócił uwagę Ardalan. Ta rozmowa pozwala spojrzeć na oddział oczami jego dowódcy.",
    },
    [3501] = { -- Everything Counts In Large Amounts
        description = "Niedoskonałe okruchy to dla Kum’ishy słabszy materiał, ale zbieracz ceni sobie powracających odkrywców. Pomniejsze znaleziska mogą jeszcze przynieść nagrodę.",
    },
    [3502] = { -- One Draenei's Junk...
        description = "Pozostała możliwość oddawania zwykłych fragmentów, choć sam Kum’isha traktuje je mniej poważnie niż idealne kule. Wymienia je na przedmioty, których ma pod dostatkiem.",
        source = "https://legacyofwarcraft.com/db/forever/quest/3502.html",
    },
    [3627] = { -- Uniting the Shattered Amulet
        description = "Żeby zbliżyć się do Razelikha, trzeba rozbić układ podtrzymywany przez Grola, Sevine i Allistarja. Każdy nosi część, bez której amulet nie zadziała.",
    },
    [3628] = { -- You Are Rakh'likh, Demon
        description = "Amulet pozwoli uruchomić runy prowadzące pod samą siedzibę Razelikha. Dla poległego oficera to wyprawa przeciw temu, kto uczynił z jego ludzi więźniów.",
    },
    [81917] = { -- Chains That Bind
        description = "Lynnore zna odporność Calefactusa na zwykłe ciosy. Z ogniw więzów, którymi interesują się kultyści, spróbuje zrobić własne narzędzie.",
    },
    [81919] = { -- Brought to Heel
        description = "Łańcuch Lynnore potrafi więzić istoty demoniczne. Badaczka chce sprawdzić na Calefactusie, czy jego pochodzenie zza Portalu czyni go podatnym na tę samą metodę.",
    },
    [87295] = { -- Deflective Surface
        description = "Bernie ogląda bazyliszki pod kątem ochronnych właściwości ich skóry. Szuka łusek, które przetrwały na zwierzęciu życie pośród zagrożeń pustkowia.",
    },
    [87451] = { -- Memories of Rockard
        description = "Kamienna figurka rodziny orków przetrwała w rękach ogrów. Dla Ruaga może być ostatnią pamiątką po ludziach, którzy mieszkali w dawnym Rockard.",
    },
    [91548] = { -- Vek'zol
        description = "Zevrost czyta schemat przywołania bez znajomości języka księgi. Podejrzewa, że jej właściciele chcieli czerpać energię z istoty, którą można przyzwać na ołtarzu.",
    },
    [91882] = { -- The Grand Alliance
        description = "Ardalan pamięta wspólną obronę przed Legionem. Chce odnaleźć ludzi, którzy pozostali na Hyjal po rozproszeniu oddziałów podczas odwrotu.",
    },
    [93572] = { -- To Serve The Draenei
        description = "Doskonała kula przyda się Kum’ishy do otwarcia szczeliny. Jej wartość dla draenei okaże się dopiero wtedy, gdy zdołają bezpiecznie przejść przez otwarte przejście.",
    },
    [93685] = { -- To Serve Kum'isha
        description = "Pierwsza doskonała kula draenethystu jest próbą, czy potrafisz znaleźć to, czego Kum’isha bezskutecznie szukał. Dla zbieracza stawką jest więcej niż zawartość skrzyni.",
    },
    [93686] = { -- Kum'isha's Endeavors
        description = "Po pierwszej próbie otwarcia szczeliny Kum’isha dalej potrzebuje bezbłędnych kul. Każda nowa kula daje mu szansę wznowienia pracy i podtrzymania nadziei uchodźców.",
        source = "https://legacyofwarcraft.com/db/forever/quest/93686.html",
    },
    [96797] = { -- The Orphan
        description = "Matrona Aria znalazła możliwego krewnego Randala wśród żołnierzy Nethergarde. Wysyła cię po odpowiedź, zanim obieca chłopcu, że ma kogoś do odnalezienia.",
    },
    [96798] = { -- Into the Darkness
        description = "Ranny żołnierz wrócił z patroli przy Serpent’s Coil bez reszty oddziału. Connar daje ci ostatni znany trop prowadzący do sierżanta.",
    },
    [96799] = { -- A Heavy Responsibility
        description = "Connar słyszy, że Danneth może mieć siostrzeńca w Dalaranie. To rozmowa, którą powinien odbyć sam sierżant, zanim ktokolwiek podejmie decyzję za niego.",
    },
    [96811] = { -- Escaping the Shadows
        description = "Danneth odzyskał dość sił, żeby spróbować wyjść z jaskiń. Bezpieczny powrót do Nethergarde pozwoli mu zająć się sprawami, które czekają na powierzchni.",
    },

    -- Alterac Mountains
    [500] = { -- Crushridge Bounty
        description = "Zwiad Redpatha widział ogry rozbudowujące kopiec i przejmujące ruiny. Marszałek chce zatrzymać Crushridge w górach, zanim zainteresują się gospodarstwami u podnóża.",
    },
    [504] = { -- Crushridge Warmongers
        description = "Po pierwszej wyprawie Redpath chce uderzyć w wojowników, którzy zajęli dawne miasto. Dla Southshore to sposób na powstrzymanie klanu przed zejściem na południe.",
    },
    [505] = { -- Syndicate Assassins
        description = "Maleb przejął urząd po człowieku, który zginął z ręki wynajętych zabójców. Ślady prowadzą do Syndicate i szlachty pozostałej po upadku Alteracu.",
    },
    [510] = { -- Foreboding Plans
        description = "Na liście zaopatrzenia obok żywności są maski i trucizna. Pośpiech zdradza, że Syndicate szykuje konkretne działanie, o którym Maleb powinien wiedzieć.",
    },
    [511] = { -- Encrypted Letter
        description = "Treść listu pozostaje nieczytelna, choć jego pochodzenie jest jasne. Dibbs może zacząć od tego, jakiego szyfru używają ludzie ukrywający plany przed Southshore.",
    },
    [512] = { -- Noble Deaths
        description = "Maleb podejrzewa, że w Strahnbrad spotyka się szlachta przewodząca Syndicate. Dawne sygnety Alteracu pomogą ustalić, czy uderzył we właściwych ludzi.",
    },
    [514] = { -- Letter to Stormpike
        description = "Dibbs kieruje cię do swojego kolegi w bibliotece Ironforge. Stormpike ma lepsze przygotowanie do rozszyfrowania listu przejętego od Syndicate.",
    },
    [522] = { -- Assassin's Contract
        description = "Pieczęć na kontrakcie może zidentyfikować zleceniodawcę. Najpierw trzeba pokazać dokument Malebowi, którego nazwisko wpisano jako cel zabójstwa.",
    },
    [523] = { -- Baron's Demise
        description = "Maleb rozpoznał podpis barona Vardusa, możnego dawnego Alteracu. Trop znów prowadzi do kryjówek Syndicate, gdzie Vardus może nadal przebywać.",
    },
    [525] = { -- Further Mysteries
        description = "Stormpike rozwiązał szyfr, lecz nadal nie wie, jak rozumieć treść. Maleb zna miejscowych lepiej i pierwszy poniesie skutki planów sporządzonych tak blisko miasta.",
    },
    [535] = { -- Valik
        description = "Ranny Valik spodziewa się śmierci i próbuje wynegocjować odrobinę piwa. W zamian gotów powiedzieć, co wie o własnych ludziach.",
    },
    [537] = { -- Dark Council
        description = "List Nagaza ujawnia związki Argus Wake z Syndicate. Maleb chce uderzyć w maga i jego krąg, nim zyskają więcej czasu na współpracę.",
    },
    [545] = { -- Dalaran Patrols
        description = "Gdy bariera nad Dalaranem osłabła, Voidglare dostrzegł szansę dotarcia do magicznych pozostałości. Przywoływacze i żywiołaki wciąż patrolują miejsca, które go interesują.",
    },
    [551] = { -- The Ensorcelled Parchment
        description = "Zaklęcie zasłania większość pergaminu, ale zostawia widoczne imię Nagaza. Dibbs może już powiązać przedmiot z kimś z otoczenia Syndicate.",
    },
    [554] = { -- Stormpike's Deciphering
        description = "Tym razem do Ironforge jedzie list zabezpieczony magią. Dibbs znów polega na Stormpike’u, któremu regularnie zleca takie zagadki.",
    },
    [8249] = { -- Junkboxes Needed
        description = "Fahrad szuka zamków wystarczająco trudnych dla bardziej doświadczonych łotrów. Zwykłe skrzynki od Zana przestały stanowić dla nich praktyczny sprawdzian.",
    },
    [92432] = { -- An Alarming Request
        description = "Jacques wie, że zakłócone linie magiczne doprowadziły do samowoli konstruktów. Rada chce trzymać sprawę w ciszy, choć ludzie Modery potrzebują pomocy.",
    },
    [92434] = { -- Blood in the Streets
        description = "Po osłabieniu patroli Voidglare każe sprawdzić kanały od strony jeziora. Klucz z obozu jeńców daje szansę zobaczenia, co dzieje się wewnątrz Dalaranu.",
    },
    [92459] = { -- Friend of the Kirin Tor
        description = "Modera chce, żeby Celindra usłyszała, dlaczego w mieście można wreszcie ograniczyć zabezpieczenia. Pozostałość magii pozwoli poprzeć meldunek namacalnym znaleziskiem.",
    },
    [93680] = { -- Key to the City
        description = "Voidglare przygląda się odtworzonemu Dalaranowi. Szuka klucza, dzięki któremu można dostać się bliżej miasta bez przechodzenia przez posterunki Kirin Toru.",
    },
    [95534] = { -- Strahnbrad Mystery
        description = "Nadpalona kartka wymienia miechy poruszające się podobno bez niczyjej pomocy. Jej autor jest przekonany, że w warsztacie Strahnbrad kryje się coś więcej niż plotka.",
        tip = "Przy kuźni w Strahnbrad (około 61, 47 w Alterac) zadaj obrażenia od ognia przy obu miechach, jeden po drugim. Możesz użyć dwóch Easy Throw Dynamite, celując bezpośrednio w miechy. Przygotuj się na walkę z przywołanym żywiołakiem.",
    },
    [95798] = { -- The Web of Magic
        description = "Dibbs wie, że Abra interesuje się magią trolli. Fetysz I’lalai jedzie do Dalaranu, gdzie ktoś może powiązać go z praktykami opisanymi w innych źródłach.",
    },
    [97287] = { -- Shrewd Negotiations
        description = "Voidglare uznaje, że po infiltracji lepiej wykorzystać wiedzę Kirin Toru w rozmowie. Posyła cię do Modery, choć przyznanie wyższości tutejszych uczonych przychodzi mu z trudem.",
    },
    [99191] = { -- A Donation of Wool
        description = "High Order zbiera wełnę na własne potrzeby. Pierwsza darowizna pozwala porozmawiać z ludźmi zakonu od strony ich codziennego zaopatrzenia.",
    },
    [99192] = { -- A Donation of Silk
        description = "Wyposażanie magów wyczerpało zapasy jedwabiu w High Order. Zakon chce je uzupełnić dzięki pomocy osób, które już wiedzą, gdzie oddawać tkaniny.",
    },
    [99193] = { -- A Donation of Mageweave
        description = "Sprowadzana z Azeroth tkanina mageweave zainteresowała uczonych High Order. Dla nich dostawa jest zarazem materiałem do badań i wsparciem dla zakonu.",
    },
    [99195] = { -- Additional Runecloth
        description = "High Order stale zużywa runiczny materiał. Dalsze oddania pozwalają wspierać pracę magów również po pierwszej dostawie.",
    },

    -- Burning Steppes
    [3822] = { -- Krom'Grul
        description = "Sha’ni chce, żeby Thal’trak dowiedział się, co zrobiono jej oddziałowi. Jej pierścień u Krom’Grula będzie dowodem dla ludzi, którzy wysłali ich z Kargath.",
    },
    [3823] = { -- Extinguish the Firegut
        description = "Firegut utrzymują dla Blackrock drogi do bogatego w surowce Dreadmaul Rock. Oralius chce zniszczyć osłonę, zanim orkowie skorzystają z tych samych szlaków.",
    },
    [3824] = { -- Gor'tesh the Brute Lord
        description = "Po uderzeniu w wojsko Firegut Oralius przenosi uwagę na Gor’tesha. Głowa przywódcy ma posłużyć w kolejnym etapie jego planu zastraszenia klanu.",
    },
    [3825] = { -- Ogre Head On A Stick = Party
        description = "Oralius chce, by ogry zobaczyły los swojego wodza z daleka. Dlatego miejsce dla pala wybrał na szczycie Dreadmaul Rock.",
    },
    [4022] = { -- A Taste of Flame
        description = "Cyrus słyszał o twoich działaniach w Searing Gorge. Wylinka otrzymana od Velaroka pozwoli mu sprawdzić, czy rzeczywiście przychodzisz z tamtej sprawy.",
    },
    [4023] = { -- A Taste of Flame
        description = "Cyrus żąda innego dowodu od kogoś, kto nie przynosi wylinki. Zanim podejdzie do rozmowy z czarnymi smokami, śmiałek musi wykazać się przed ich wysłannikiem.",
    },
    [4061] = { -- The Rise of the Machines
        description = "Ślady maszyn widzianych w Searing Gorge wiodą do Burning Steppes. Theodora potrzebuje odłamków, żeby ustalić, czy ich pochodzenie rzeczywiście da się powiązać z Blackrock.",
    },
    [4182] = { -- Dragonkin Menace
        description = "Helendis zwraca uwagę, że czarne smoki zasiedliły dawne ziemie Redridge. Najpierw trzeba ograniczyć liczebność ich stad, by rozpoznać powiązania z orkami.",
    },
    [4183] = { -- The True Masters
        description = "Helendis uważa, że to czarne smoki kierują działaniami Blackrock. W liście dla Solomona połączył to odkrycie z zagrożeniem dla sąsiedniego Lakeshire.",
    },
    [4184] = { -- The True Masters
        description = "Solomon nie wierzy, że Lakeshire utrzyma się podczas ataku orków i smoków naraz. Prosi Bolvara o pomoc, zanim osada stanie się odciętym posterunkiem.",
    },
    [4185] = { -- The True Masters
        description = "Bolvar potrzebuje potwierdzenia, zanim skieruje ludzi do Lakeshire. Odsyła do Lady Prestor ze względu na jej znajomość smoków.",
    },
    [4186] = { -- The True Masters
        description = "Bolvar wystawia dokument, na mocy którego możesz działać w imieniu stolicy. Solomon musi dowiedzieć się, jakie uprawnienia masz od tej chwili.",
    },
    [4223] = { -- The True Masters
        description = "Dekret wysyła cię znów do Burning Steppes. Maxwell może odtąd rozmawiać z tobą jak z wysłannikiem Stormwind, któremu powierzono zbadanie sprawy.",
    },
    [4224] = { -- The True Masters
        description = "Maxwell stracił Windsora razem z jego rozpoznaniem sił Blackrock. Ragged John ma wieści z czasu, gdy zaginął dowódca, i może przywrócić dochodzeniu kierunek.",
    },
    [4283] = { -- FIFTY! YEP!
        description = "Oralius uważa siebie za jedyną rozsądną osobę w obozie. Zamiast rozwodzić się nad rozkazami, wybiera medaliony Blackrock jako dowód wyparcia ich oddziałów.",
    },
    [4296] = { -- Tablet of the Seven
        description = "Maxwort przybył za legendą o Siedmiu, choć uczciwie przyznaje, że liczy przede wszystkim na bogactwo. Kopia inskrypcji da mu pierwszy materiał do szukania dalej.",
    },
    [4463] = { -- Libram of Rumination
        description = "Mathredis pobiera zapłatę i składniki za przemianę libramu w arcanum skupienia. Wiedza z tomu nabiera użytecznej formy dopiero w rękach kogoś, kto zna ten rytuał.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4463.html",
    },
    [4481] = { -- Libram of Constitution
        description = "Słowa libramu nabierają znaczenia przy wykonaniu arcanum zwiększającego żywotność. Wytwórca zachowuje część oddawanych mu materiałów jako zapłatę.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4481.html",
    },
    [4482] = { -- Libram of Tenacity
        description = "Libram Tenacity prowadzi do zaklęcia wzmacniającego osłonę. Mathredis uzależnia wykonanie swojej pracy od przyniesienia składników i pieniędzy.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4482.html",
    },
    [4483] = { -- Libram of Resilience
        description = "Mathredis potrafi z księgi Resilience wydobyć ochronę przed ogniem. Wymaga osobno odczynników, których sam tekst zaklęcia nie zastąpi.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4483.html",
    },
    [4484] = { -- Libram of Voracity
        description = "Libram Voracity można przemienić w różne wzmocnienia. Mathredis chce zobaczyć materiały i zapłatę, zanim pozwoli wybrać, na której właściwości ci zależy.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4484.html",
    },
    [4726] = { -- Broodling Essence
        description = "Tinkee chce pobrać esencję małych smoków przy pomocy własnego przyrządu. Dzięki temu może badać to, czego nie widać po samych łuskach i kościach.",
    },
    [4808] = { -- Felnok Steelspring
        description = "Wynik pomiarów podsunął Tinkee pomysł konserwowania smoczych jaj zimnem. Felnok z Everlook zna się na elementach potrzebnych do przetestowania tej metody.",
    },
    [5522] = { -- Leonid Barthalomew
        description = "Leonid twierdzi, że wie, czego chce Vectus. Tinkee decyduje się wysłać mu zamrożone jaja, bo posłaniec zna imię jej mistrza.",
    },
    [84211] = { -- Poacher's Den
        description = "Nami oczekuje materiałów potrzebnych do wymiany na książkę. Odszukana w obozie torba jest prawie pusta, więc trzeba jeszcze sprawdzić, co zabrali kłusownicy.",
    },
    [95497] = { -- Burning Trail
        description = "Według alianckich doniesień sterowiec rozbił się, próbując wykorzystać dym jako punkt orientacyjny. Wzgórza przemytników mogą kryć zapasy cenne dla Przymierza.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95497.html",
    },
    [95498] = { -- Poachers Past Due
        description = "Shadowsilk obrabowali świadka mimo zapłaty, którą próbował ich przekupić. Ty masz sprawdzić, co wzięli i gdzie trzymają rzeczy zabrane podróżnym.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95498.html",
    },
    [95499] = { -- Bad Lanterns
        description = "Straż Stormwind słyszy o odczynnikach ukrywanych na transportach latarni. Sprawa z pozoru zwykłych skrzyń okazuje się wątkiem dochodzenia w mieście.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95499.html",
    },
    [95500] = { -- Phial Play
        description = "Na próbkach znaleziono zarówno znak Cadryi, jak i sadzę z Burning Steppes. Ktoś próbuje otrzymać śluz, który zniesie mróz oraz żar.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95500.html",
    },
    [95501] = { -- Mojo No More
        description = "Ka’ya dostarczała kiedyś swojej wiosce rzadkie bestie. Horda rusza teraz za łowczynią, bo za cudze złoto zaczęła polować także na jej ludzi.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95501.html",
    },
    [95502] = { -- Head Off The Headhunter
        description = "Wieść o łowczyni przy Blackrock dotarła do rodzin jej ofiar. Dla ludzi po tej stronie konfliktu sprawa Ka’yi zaczęła się od jej wypraw na górskie drogi.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95502.html",
    },
    [95503] = { -- Flare for the Dramatic
        description = "W pochodni jest zatrzask zapalający ją bez pomocy ogniska. To może zainteresować inżyniera, który zastanowi się, jak przemytnicy robili własne race.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95503.html",
    },
    [95504] = { -- Steamboiled or Scrambled
        description = "Frazzi przerabia łup w obozie kłusowników na towar. Błyszczące części zbierane po drodze pokażą, co uznaje za godne dalszej sprzedaży.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95504.html",
    },
    [95505] = { -- Box and Found
        description = "Z obozu nie wróciła lista przesyłek ani pewna wiadomość o pilocie. Zanim sprawa ucichnie, zleceniodawca chce przejąć paczki i zobaczyć, co można odzyskać.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95505.html",
    },
    [95506] = { -- Pilot Light
        description = "Sterowiec z dostawami zniknął w dymie nad Blackrock. Zamawiającemu zależy na odnalezieniu nie tylko ładunku, ale i ludzi, którzy nim lecieli.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95506.html",
    },
    [95512] = { -- Wreck Recon
        description = "Podpytanie o wrak prowadzi na wzgórza mające już opinię przemytniczego schronienia. To kolejna okazja, by sprawdzić, co stało się z towarem przeznaczonym dla Przymierza.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95512.html",
    },

    -- Felwood
    [939] = { -- Flute of Xavaric
        description = "W drewnie fletu Xavarica wzory zdają się poruszać, a na sam jego widok ogarnia cię niepokój. Próbki od pozostałych satyrów mogą pomóc Eridanowi rozpoznać, co siedzi w instrumencie.",
    },
    [996] = { -- Corrupted Windblossom
        description = "Jagody Windblossom zgniły na krzewie i wyglądają na trujące. Maść Kręgu Cenariona pomaga oczyścić roślinę, w której owocach skupiło się skażenie lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/996.html",
    },
    [998] = { -- Corrupted Windblossom
        description = "Jagody Windblossom zgniły na krzewie i wyglądają na trujące. Maść Kręgu Cenariona pomaga oczyścić roślinę, w której owocach skupiło się skażenie lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/998.html",
    },
    [1514] = { -- Corrupted Windblossom
        description = "Jagody Windblossom zgniły na krzewie i wyglądają na trujące. Maść Kręgu Cenariona pomaga oczyścić roślinę, w której owocach skupiło się skażenie lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/1514.html",
    },
    [2523] = { -- Corrupted Songflower
        description = "Songflower wydziela niezdrowy, ostry zapach. Krąg Cenariona przygotował maść, dzięki której ten kwiat może odżyć pomimo skażenia Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/2523.html",
    },
    [3363] = { -- Corrupted Songflower
        description = "Songflower wydziela niezdrowy, ostry zapach. Krąg Cenariona przygotował maść, dzięki której ten kwiat może odżyć pomimo skażenia Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/3363.html",
    },
    [4101] = { -- Cleansing Felwood
        description = "Arathandris Silversky chce leczyć rośliny Felwood, które chłoną skażenie razem z wodą i ziemią. Zanim zdradzi, jak to robi, prosi o krwawy bursztyn jako dowód, że zależy ci na lesie.",
    },
    [4102] = { -- Cleansing Felwood
        description = "Maybess Riverbreeze wie, jak przywrócić do życia skażone rośliny Felwood. Swoją wiedzą dzieli się po okazaniu krwawego bursztynu przez kogoś gotowego pomóc lasowi.",
    },
    [4103] = { -- Salve via Hunting
        description = "Znak Kręgu Cenariona pozwala dostrzec okruchy skażonych dusz przy zwierzętach Felwood. Druidzi rozcierają te okruchy na składnik maści, która leczy rośliny.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4103.html",
    },
    [4104] = { -- Salve via Mining
        description = "Z Cenarion Beacon górnik dostrzeże skażony witriol w złożach metalu w Felwood. Po oczyszczeniu witriol służy druidom do przygotowania maści dla roślin.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4104.html",
    },
    [4105] = { -- Salve via Gathering
        description = "Zielarz z Cenarion Beacon zauważy przy roślinach pasożytniczy nalot zwany Fel Creep. Druidzi potrafią przerobić tę narośl na składnik maści do oczyszczania lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4105.html",
    },
    [4106] = { -- Salve via Skinning
        description = "Cenarion Beacon pozwala skórowaczowi wykryć skażone fragmenty skór. Druidzi robią z nich gęstą pastę, której używają do wyrobu maści dla roślin.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4106.html",
    },
    [4107] = { -- Salve via Disenchanting
        description = "Esencję z rozkładania zaklętych przedmiotów da się przerobić na składnik maści. Krąg Cenariona wykorzystuje w ten sposób magię z wyposażenia do leczenia lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4107.html",
    },
    [4108] = { -- Salve via Hunting
        description = "Znak Kręgu Cenariona pozwala dostrzec okruchy skażonych dusz przy zwierzętach Felwood. Druidzi rozcierają te okruchy na składnik maści, która leczy rośliny.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4108.html",
    },
    [4109] = { -- Salve via Mining
        description = "Z Cenarion Beacon górnik dostrzeże skażony witriol w złożach metalu w Felwood. Po oczyszczeniu witriol służy druidom do przygotowania maści dla roślin.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4109.html",
    },
    [4110] = { -- Salve via Gathering
        description = "Zielarz z Cenarion Beacon zauważy przy roślinach pasożytniczy nalot zwany Fel Creep. Druidzi potrafią przerobić tę narośl na składnik maści do oczyszczania lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4110.html",
    },
    [4111] = { -- Salve via Skinning
        description = "Cenarion Beacon pozwala skórowaczowi wykryć skażone fragmenty skór. Druidzi robią z nich gęstą pastę, której używają do wyrobu maści dla roślin.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4111.html",
    },
    [4112] = { -- Salve via Disenchanting
        description = "Esencję z rozkładania zaklętych przedmiotów da się przerobić na składnik maści. Krąg Cenariona wykorzystuje w ten sposób magię z wyposażenia do leczenia lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4112.html",
    },
    [4113] = { -- Corrupted Songflower
        description = "Songflower wydziela niezdrowy, ostry zapach. Krąg Cenariona przygotował maść, dzięki której ten kwiat może odżyć pomimo skażenia Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4113.html",
    },
    [4114] = { -- Corrupted Songflower
        description = "Songflower wydziela niezdrowy, ostry zapach. Krąg Cenariona przygotował maść, dzięki której ten kwiat może odżyć pomimo skażenia Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4114.html",
    },
    [4115] = { -- Corrupted Windblossom
        description = "Jagody Windblossom zgniły na krzewie i wyglądają na trujące. Maść Kręgu Cenariona pomaga oczyścić roślinę, w której owocach skupiło się skażenie lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4115.html",
    },
    [4116] = { -- Corrupted Songflower
        description = "Songflower wydziela niezdrowy, ostry zapach. Krąg Cenariona przygotował maść, dzięki której ten kwiat może odżyć pomimo skażenia Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4116.html",
    },
    [4117] = { -- Corrupted Whipper Root
        description = "Korzenie Whipper Root stwardniały i pokryły się śluzem. Właśnie takie rośliny Krąg Cenariona próbuje ratować maścią przygotowywaną z tego, co da się zebrać w Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4117.html",
    },
    [4118] = { -- Corrupted Songflower
        description = "Songflower wydziela niezdrowy, ostry zapach. Krąg Cenariona przygotował maść, dzięki której ten kwiat może odżyć pomimo skażenia Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4118.html",
    },
    [4119] = { -- Corrupted Night Dragon
        description = "Owoce Night Dragon wiszą na roślinie, ale wyglądają na zgniłe i trujące. Ich stan pokazuje, jak głęboko skażenie przeniknęło las. Maść pozwala odratować roślinę.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4119.html",
    },
    [4221] = { -- Corrupted Windblossom
        description = "Jagody Windblossom zgniły na krzewie i wyglądają na trujące. Maść Kręgu Cenariona pomaga oczyścić roślinę, w której owocach skupiło się skażenie lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4221.html",
    },
    [4222] = { -- Corrupted Windblossom
        description = "Jagody Windblossom zgniły na krzewie i wyglądają na trujące. Maść Kręgu Cenariona pomaga oczyścić roślinę, w której owocach skupiło się skażenie lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4222.html",
    },
    [4261] = { -- Ancient Spirit
        description = "Arei pamięta las sprzed najazdu Legionu. Według niego to właśnie Czaszka Gul’dana sprawiła, że skażenie sięgnęło każdego zakątka Felwood. Nawet po śmierci duch nie może sam wydostać się z lasu.",
    },
    [4343] = { -- Corrupted Windblossom
        description = "Jagody Windblossom zgniły na krzewie i wyglądają na trujące. Maść Kręgu Cenariona pomaga oczyścić roślinę, w której owocach skupiło się skażenie lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4343.html",
    },
    [4401] = { -- Corrupted Songflower
        description = "Songflower wydziela niezdrowy, ostry zapach. Krąg Cenariona przygotował maść, dzięki której ten kwiat może odżyć pomimo skażenia Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4401.html",
    },
    [4403] = { -- Corrupted Windblossom
        description = "Jagody Windblossom zgniły na krzewie i wyglądają na trujące. Maść Kręgu Cenariona pomaga oczyścić roślinę, w której owocach skupiło się skażenie lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4403.html",
    },
    [4421] = { -- The Corruption of the Jadefire
        description = "Eridan należy do Szmaragdowego Kręgu i chce uzdrowić las. Satyry Jadefire pod wodzą Xavathrasa umacniają miejscowe skażenie, bo czerpią z niego siłę.",
    },
    [4441] = { -- Felbound Ancients
        description = "Flet Xavarica wyrzeźbiono z jednego z pradawnych drzewnych sprzymierzeńców nocnych elfów. Eridan szuka wody poświęconej Elune w Darnassus, żeby ulżyć uwięzionej w drewnie istocie.",
    },
    [4442] = { -- Purified!
        description = "Eridan sięga po wodę Elune i próbuje oczyścić flet. To dla niego sposób na zakończenie cierpienia strażnika, z którego satyrzy zrobili instrument.",
    },
    [4443] = { -- Corrupted Whipper Root
        description = "Korzenie Whipper Root stwardniały i pokryły się śluzem. Właśnie takie rośliny Krąg Cenariona próbuje ratować maścią przygotowywaną z tego, co da się zebrać w Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4443.html",
    },
    [4444] = { -- Corrupted Whipper Root
        description = "Korzenie Whipper Root stwardniały i pokryły się śluzem. Właśnie takie rośliny Krąg Cenariona próbuje ratować maścią przygotowywaną z tego, co da się zebrać w Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4444.html",
    },
    [4445] = { -- Corrupted Whipper Root
        description = "Korzenie Whipper Root stwardniały i pokryły się śluzem. Właśnie takie rośliny Krąg Cenariona próbuje ratować maścią przygotowywaną z tego, co da się zebrać w Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4445.html",
    },
    [4446] = { -- Corrupted Whipper Root
        description = "Korzenie Whipper Root stwardniały i pokryły się śluzem. Właśnie takie rośliny Krąg Cenariona próbuje ratować maścią przygotowywaną z tego, co da się zebrać w Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4446.html",
    },
    [4447] = { -- Corrupted Night Dragon
        description = "Owoce Night Dragon wiszą na roślinie, ale wyglądają na zgniłe i trujące. Ich stan pokazuje, jak głęboko skażenie przeniknęło las. Maść pozwala odratować roślinę.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4447.html",
    },
    [4448] = { -- Corrupted Night Dragon
        description = "Owoce Night Dragon wiszą na roślinie, ale wyglądają na zgniłe i trujące. Ich stan pokazuje, jak głęboko skażenie przeniknęło las. Maść pozwala odratować roślinę.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4448.html",
    },
    [4461] = { -- Corrupted Whipper Root
        description = "Korzenie Whipper Root stwardniały i pokryły się śluzem. Właśnie takie rośliny Krąg Cenariona próbuje ratować maścią przygotowywaną z tego, co da się zebrać w Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4461.html",
    },
    [4462] = { -- Corrupted Night Dragon
        description = "Owoce Night Dragon wiszą na roślinie, ale wyglądają na zgniłe i trujące. Ich stan pokazuje, jak głęboko skażenie przeniknęło las. Maść pozwala odratować roślinę.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4462.html",
    },
    [4464] = { -- Corrupted Songflower
        description = "Songflower wydziela niezdrowy, ostry zapach. Krąg Cenariona przygotował maść, dzięki której ten kwiat może odżyć pomimo skażenia Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4464.html",
    },
    [4465] = { -- Corrupted Songflower
        description = "Songflower wydziela niezdrowy, ostry zapach. Krąg Cenariona przygotował maść, dzięki której ten kwiat może odżyć pomimo skażenia Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4465.html",
    },
    [4466] = { -- Corrupted Windblossom
        description = "Jagody Windblossom zgniły na krzewie i wyglądają na trujące. Maść Kręgu Cenariona pomaga oczyścić roślinę, w której owocach skupiło się skażenie lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4466.html",
    },
    [4467] = { -- Corrupted Windblossom
        description = "Jagody Windblossom zgniły na krzewie i wyglądają na trujące. Maść Kręgu Cenariona pomaga oczyścić roślinę, w której owocach skupiło się skażenie lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4467.html",
    },
    [4505] = { -- Well of Corruption
        description = "Winna Hazzard podejrzewa, że wodę ze skażonej studni księżycowej Jadefire można wykorzystać dla Hordy. Najpierw potrzebuje próbki, na której będzie mogła sprawdzić swoje przypuszczenie.",
    },
    [4506] = { -- Corrupted Sabers
        -- Questie triggerEnd is the return to Winna, not the carrier use point.
        -- https://utils.im/en/wowforever/quests/4506
        firstStop = {map = 1448, x = 32.3, y = 66.6, label = "quest.sabers_well", hint = "quest.sabers_step"},
        description = "Po kontakcie z wodą kotka Winny urosła i nabrała siły. Winna chce sprawdzić, jak zareaguje przy samej studni, oraz odzyskać ją po przemianie.",
    },
    [4521] = { -- Wild Guardians
        description = "Trull słyszał, że sowi strażnicy Winterspring strzegą sekretów. Każe zacząć od wściekłych i wychudzonych osobników za przejściem Timbermaw, żeby lepiej poznać ich tereny.",
    },
    [4721] = { -- Wild Guardians
        description = "Zwiadowcy Trulla znaleźli jaskinie sowich strażników na południu Winterspring. Kolejny etap jego wyprawy prowadzi pod te kryjówki, gdzie osiedliły się wyjątkowo agresywne osobniki.",
    },
    [4741] = { -- Wild Guardians
        description = "Najbardziej zaciekłe sowiaki Trull lokuje na północy Winterspring. Wysyła cię sprawdzić ziemie Moontouched Owlbeasts, domykając zwiad rozpoczęty po drugiej stronie gór.",
    },
    [4906] = { -- Further Corruption
        description = "Xavaric prowadzi drugi obóz Jadefire na północy Felwood. Wyprawa Eridana odsłania, że walka z Xavathrasem wygasiła tylko jedno z ognisk skażenia.",
    },
    [5155] = { -- Forces of Jaedenar
        description = "Greta chce się upewnić, że może ci zaufać w walce z Radą Cienia. Obrońcy i adepci Jaedenar dają sposobność, by pokazać, po której jesteś stronie.",
    },
    [5156] = { -- Verifying the Corruption
        description = "Infernale, które spadły tu podczas ostatniej wojny, zostawiły kratery pełne cuchnącej wody. Taronn chce wiedzieć, czy woda wciąż jest skażona i czy na pobojowisku nadal krążą entropiczne żywiołaki.",
    },
    [5157] = { -- Collection of the Corrupt Water
        description = "Rada Cienia chroni Shadow Hold za pomocą magicznych palenisk. Greta potrzebuje próbki ze studni w samym Jaedenar, żeby przygotować sposób na przełamanie tych zabezpieczeń.",
    },
    [5158] = { -- Seeking Spiritual Aid
        description = "Greta wysyła cię z wodą do Islen Waterseer, szamanki żyjącej na wybrzeżu na południe od Ratchet. Liczy na jej więź z duchami, gdyż sama nie zdoła oczyścić skażonej próbki.",
    },
    [5159] = { -- Cleansed Water Returns to Felwood
        description = "Islen przypisuje oczyszczenie studziennej wody duchom, które odpowiedziały na jej wezwanie. Oczyszczoną wodę odsyła do Grety, by druidka mogła ją wykorzystać w Shadow Hold.",
    },
    [5165] = { -- Dousing the Flames of Protection
        -- The outdoor markers sit above the tunnel. The quest log lists Malice second.
        approach = shadowHold({hint = "quest.braziers", order = {1, 4, 3, 2}}),
        description = "Oczyszczona przez Islen woda ma zgasić cztery płomienie ochronne Rady Cienia. Greta liczy, że wystarczy to do osłabienia osłony, którą kultyści otoczyli Shadow Hold.",
    },
    [5202] = { -- A Strange Red Key
        approach = shadowHold({turnInInside = true}),
        description = "Krwistoczerwony klucz wygląda, jakby wykonano go z kości. Ktoś z Rady Cienia nosił go przy sobie, więc trop prowadzi do tego, co jej ludzie trzymają pod zamknięciem w Jaedenar.",
    },
    [5203] = { -- Rescue From Jaedenar
        approach = shadowHold(),
        description = "Arko’narin chce uciec z Shadow Hold i zdać przełożonym sprawę z tego, co się tam dzieje. Najpierw prosi o pomoc w odzyskaniu własnego ekwipunku i Lightforge, miecza Treya.",
    },
    [5204] = { -- Retribution of the Light
        approach = shadowHold(),
        description = "Jessir widzi, jak śmierć Treya i wspomnienie jego tortur ciążą na Arko’narin. Prosi o rozprawienie się z Rakaiah i odnalezienie szczątków paladyna.",
    },
    [5242] = { -- A Final Blow
        approach = shadowHold(),
        description = "Po zgaszeniu ochronnych płomieni Greta postanawia uderzyć prosto w serce Shadow Hold. Śmierć Fel’dana i jego towarzyszek ma pozbawić Radę Cienia przywództwa w Jaedenar.",
    },
    [5249] = { -- To Winterspring!
        description = "Ivy Leafrunner zajmuje się Felwood, a na zbadanie elfich ruin za górami brakuje jej czasu. W Starfall Village czeka Wynd Nightchaser, który zna mroźne okolice Winterspring.",
    },
    [5385] = { -- The Remains of Trey Lightforge
        description = "Po odnalezieniu szczątków Treya możesz oddać je Jessir Moonbow. Chodzi o to, żeby paladyn, który zginął w niewoli w Jaedenar, wreszcie otrzymał godny pochówek.",
    },
    [5882] = { -- Salve via Hunting
        description = "Znak Kręgu Cenariona pozwala dostrzec okruchy skażonych dusz przy zwierzętach Felwood. Druidzi rozcierają te okruchy na składnik maści, która leczy rośliny.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5882.html",
    },
    [5883] = { -- Salve via Mining
        description = "Z Cenarion Beacon górnik dostrzeże skażony witriol w złożach metalu w Felwood. Po oczyszczeniu witriol służy druidom do przygotowania maści dla roślin.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5883.html",
    },
    [5884] = { -- Salve via Gathering
        description = "Zielarz z Cenarion Beacon zauważy przy roślinach pasożytniczy nalot zwany Fel Creep. Druidzi potrafią przerobić tę narośl na składnik maści do oczyszczania lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5884.html",
    },
    [5885] = { -- Salve via Skinning
        description = "Cenarion Beacon pozwala skórowaczowi wykryć skażone fragmenty skór. Druidzi robią z nich gęstą pastę, której używają do wyrobu maści dla roślin.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5885.html",
    },
    [5886] = { -- Salve via Disenchanting
        description = "Esencję z rozkładania zaklętych przedmiotów da się przerobić na składnik maści. Krąg Cenariona wykorzystuje w ten sposób magię z wyposażenia do leczenia lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5886.html",
    },
    [5887] = { -- Salve via Hunting
        description = "Znak Kręgu Cenariona pozwala dostrzec okruchy skażonych dusz przy zwierzętach Felwood. Druidzi rozcierają te okruchy na składnik maści, która leczy rośliny.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5887.html",
    },
    [5888] = { -- Salve via Mining
        description = "Z Cenarion Beacon górnik dostrzeże skażony witriol w złożach metalu w Felwood. Po oczyszczeniu witriol służy druidom do przygotowania maści dla roślin.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5888.html",
    },
    [5889] = { -- Salve via Gathering
        description = "Zielarz z Cenarion Beacon zauważy przy roślinach pasożytniczy nalot zwany Fel Creep. Druidzi potrafią przerobić tę narośl na składnik maści do oczyszczania lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5889.html",
    },
    [5890] = { -- Salve via Skinning
        description = "Cenarion Beacon pozwala skórowaczowi wykryć skażone fragmenty skór. Druidzi robią z nich gęstą pastę, której używają do wyrobu maści dla roślin.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5890.html",
    },
    [5891] = { -- Salve via Disenchanting
        description = "Esencję z rozkładania zaklętych przedmiotów da się przerobić na składnik maści. Krąg Cenariona wykorzystuje w ten sposób magię z wyposażenia do leczenia lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5891.html",
    },
    [6131] = { -- Timbermaw Ally
        description = "Timbermaw uniknęli skażenia, ale podróżni traktują ich jak pozostałe furbolgi. Grazle prosi o pomoc przeciw Deadwood, widząc w tym dowód, że rozróżniasz oba plemiona.",
        source = "https://legacyofwarcraft.com/db/forever/quest/6131.html",
    },
    [6162] = { -- A Husband's Last Battle
        description = "Mąż Dreki’Sur walczył z Radą Cienia w imię swojego klanu. Po ostatnim liście już nie wrócił. Dreka chce pazura Rora, który położył kres jego wędrówce.",
    },
    [8460] = { -- Timbermaw Ally
        description = "Grazle jest ostrożny. Obcy często atakują każdego furbolga, choć Timbermaw przetrwali bez skażenia. Obrona lasu przed Deadwood może przekonać go, że zasługujesz na zaufanie.",
    },
    [8462] = { -- Speak to Nafien
        description = "Po tym, jak pomagasz Grazle’owi, wysyła cię do Nafiena pilnującego wejścia do Timbermaw Hold. Jego ludzie mierzą się z kolejnym zagrożeniem w północnej części lasu.",
    },
    [8465] = { -- Speak to Salfa
        description = "Nafien obawia się zarówno skażonych Deadwood z Felwood, jak i Winterfall za górami. Każe przejść tunelem do Salfy, który strzeże wschodniego wyjścia do Winterspring.",
    },
    [8466] = { -- Feathers for Grazle
        description = "Grazle wierzy już w twoje zamiary, ale inni Timbermaw wciąż zachowują dystans. Pióra noszone przez Deadwood pozwalają mu pokazać plemieniu, jak pomagasz w obronie lasu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/8466.html",
    },
    [8467] = { -- Feathers for Nafien
        description = "Nafien przyjmuje pióra Deadwood, żeby móc przekonać ostrożnych krewnych do twoich zasług. Dla Timbermaw to ślad walki z furbolgami wciąż pogrążonymi w skażeniu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/8467.html",
    },
    [8469] = { -- Beads for Salfa
        description = "Salfa ufa ci po walkach w Winterspring. Korale noszone przez Winterfall dają mu argument, kiedy przekonuje resztę Timbermaw, że naprawdę bronisz ich przejścia.",
        source = "https://legacyofwarcraft.com/db/forever/quest/8469.html",
    },
    [8470] = { -- Deadwood Ritual Totem
        description = "Z totemu Deadwood bije rozpacz. Furbolgowie z Timbermaw Hold mogą rozpoznać znaczenie przedmiotu należącego do ich skażonych pobratymców.",
    },
    [82043] = { -- The Wild Gods
        description = "Potężne duchy opiekujące się Hyjal znikają jeden po drugim. Trop wiedzie od magii Amani do Razorfen, gdzie z jej pomocą można zapytać poległego Agamaggana, co spotkało pozostałe loa.",
        source = "https://legacyofwarcraft.com/db/forever/quest/82043.html",
    },
    [82044] = { -- The Wild Gods
        description = "Ciemność ze Szmaragdowego Snu przybrała postać lęku i obłędu dzikich bogów Hyjal. Ryk ma wywabić ich skażone formy, by walka mogła uwolnić uwięzione w nich duchy.",
        source = "https://legacyofwarcraft.com/db/forever/quest/82044.html",
    },
    [84369] = { -- Healing the Healer
        description = "Skażone drzewce z Irontree Woods skradły rannemu uzdrowicielowi fiolkę. Zioła pomogą mu dopiero po połączeniu z wodą z gorących źródeł Winterspring.",
        source = "https://legacyofwarcraft.com/db/forever/quest/84369.html",
    },
    [84777] = { -- Feathers for Nafien
        description = "Pióra Deadwood przydają się Nafienowi przy wejściu do Timbermaw Hold. Dzięki nim może wskazać plemieniu, kto rzeczywiście pomaga odpierać zagrożenie z Felwood.",
        source = "https://legacyofwarcraft.com/db/forever/quest/84777.html",
    },
    [86577] = { -- A Sampling of Putrescence
        description = "Kelek podejrzewa, że to spływająca z Hyjal woda przenosi skażenie na zwierzęta. Organy wilków i niedźwiedzi pozwolą mu zbadać, co dzieje się po wypiciu tej wody.",
    },
    [86611] = { -- Stag Lord's Bauble
        description = "Na dnie cuchnącego zbiornika leży posąg jelenia Malorne’a. Zielonkawy blask jego medalionu budzi podejrzenia, a Golhine w Talonbranch Glade może znać dzieje monumentu.",
    },
    [86612] = { -- Stag Lord's Bauble
        description = "Gnijąca woda zatarła rysy posągu Malorne’a, lecz w oprawie medalionu wciąż tkwi zielonkawy kamień. W Bloodvenom Post możesz pokazać znalezisko Winnie Hazzard.",
    },
    [91952] = { -- The Source of the Corruption
        description = "Greta widzi, jak skażenie spływa z Hyjal i wsiąka w glebę Felwood. Wyprawa do pustelnika Ketharasa ma pomóc ustalić, co psuje wodę u źródła.",
    },
    [93925] = { -- Beads for Brerufa
        description = "Korale zbierane przez Deadwood oznaczają rangę w ich plemieniu. Brerufa przyjmuje je jako świadectwo twoich czynów, by nakłonić nieufnych Timbermaw do okazania ci szacunku.",
        source = "https://legacyofwarcraft.com/db/forever/quest/93925.html",
    },
    [95560] = { -- The Mysterious Scroll
        description = "Pismo na zwoju przypomina darnassiański, ale znaki układają się inaczej. Słaby ślad magii ciągnie cię ku północy Felwood, skąd najpewniej ktoś próbuje wezwać pomoc.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95560.html",
    },

    -- Desolace
    [261] = { -- Down the Scarlet Path
        description = "Brat Anton uważa obecność nieumarłych w Desolace za część wojny z zarazą. Zanim zaufa komuś spoza Scarlet Crusade, sprawdza, jak poradzi sobie w dolinie.",
    },
    [1052] = { -- Down the Scarlet Path
        description = "Anton widzi w tobie osobę, której może udzielić rekomendacji. List dla Raleigha łączy walkę na drugim kontynencie z ośrodkami zakonu w Lordaeronie.",
    },
    [1361] = { -- Regthar Deathgate
        description = "Regthar szuka ochotników do misji w Desolace. Rozmowa w bunkrze w Barrens daje Hordzie okazję uprzedzić ludzi, którzy dopiero jadą na miejsce.",
    },
    [1362] = { -- The Kolkar of Desolace
        description = "Regthar wie, że problem Kolkar w Barrens bierze się z ich sił w Desolace. Felgur jest łącznikiem, który może przenieść działania Hordy na ziemie klanu.",
    },
    [1365] = { -- Khan Dez'hepah
        description = "Felgur widzi, że waśnie między klanami osłabiają centaury. Uderzenie w Dez’hepaha ma pogłębić to rozbicie, zanim któryś chan zyska przewagę.",
    },
    [1366] = { -- Centaur Bounty
        description = "Felgur chce teraz osłabić szeregi centaurów w całej krainie. Dowód z walki ma dla niego większe znaczenie niż to, do którego klanu należał przeciwnik.",
    },
    [1367] = { -- Magram Alliance
        description = "Gurda proponuje zbliżenie z Magram, żeby poznać wewnętrzny konflikt centaurów. Dopiero zdobyte uznanie klanu otworzy rozmowę z Warugiem.",
    },
    [1368] = { -- Gelkis Alliance
        description = "Przy współpracy z Gelkis kluczową osobą jest Uthek. Gurda liczy, że to, czego dowiesz się od przeciwników Magram, przyda się Hordzie.",
    },
    [1369] = { -- Broken Tears
        description = "Warug szydzi z wiary Gelkis w ochronę Theradras. Kradzież ich łez jest dla niego sposobem uderzenia w tę pewność, zanim wykorzysta kryształy we własnych próbach.",
    },
    [1370] = { -- Stealing Supplies
        description = "Uthek wie, ile znaczy pełna spiżarnia dla centaurów ruszających do walki. Zabranie suszonego mięsa ma zmusić Magram do rozdzielenia sił między wojnę a polowania.",
    },
    [1371] = { -- Gizmo for Warug
        description = "Warug pamięta przedmioty gnoma, które poruszały się bez życia. Chce sprawdzić, co dzisiejszy inżynier potrafi zrobić na podobnej zasadzie.",
        tip = "Przynieś Warugowi jeden Advanced Target Dummy. To wyrób inżynierski, który możesz kupić na aukcji. Zachowaj wymaganą reputację u Magramów do chwili oddania.",
    },
    [1373] = { -- Ongeku
        description = "Ziemia podpowiedziała Uthek, że daleko od wioski można znaleźć czerwony kryształ. Wysyła cię po draenethyst, choć Gelkis muszą na ten czas radzić sobie bez pomocy.",
        tip = "W Swamp of Sorrows szukaj Ongeku w Fallow Sanctuary, koło 62, 20. Z jego łupu weź Draenethyst Shard i zanieś go do Uthek the Wise w Gelkis Village, gdy masz wymaganą reputację.",
    },
    [1374] = { -- Khan Jehn
        description = "W starszym wariancie sporu Gelkis żądają dowodu rozprawienia się z Jehnem. Chcą dostać się do wodza, zanim sytuacja w dolinie ponownie się zmieni.",
        source = "https://www.wowhead.com/classic/quest=1374",
    },
    [1375] = { -- Khan Shaka
        description = "Warug każe uderzyć bezpośrednio w Shakę, którego Gelkis słuchają jako chana. To inny etap konfliktu niż zwykłe najazdy na szeregi rywalizującego klanu.",
        source = "https://www.wowhead.com/classic/quest=1375",
    },
    [1380] = { -- Khan Hratha
        description = "Uthek chce, by Gelkis przejęli fragment należący do chana Maraudine. Tym razem stawka walki wykracza poza granicę z Magram.",
        source = "https://www.wowhead.com/classic/quest=1380",
    },
    [1381] = { -- Khan Hratha
        description = "W wersji Magram to Warug czeka na część klucza z Doliny Włóczni. Hratha włada osobnym klanem, którego wpływy można osłabić niezależnie od walk z Gelkis.",
        source = "https://www.wowhead.com/classic/quest=1381",
    },
    [1382] = { -- Strange Alliance
        description = "Pentigast obawia się, co zrobiłyby zjednoczone klany. Przez Gelkis próbuje poznać sposób działania centaurów, zanim wspólna siła zwróci się przeciw jego placówkom.",
    },
    [1384] = { -- Raid on the Kolkar
        description = "Uthek drwi z magii Kolkar. Każe przynieść ich amulety, żeby pokazać rywalom, że zaklęte przedmioty nie uchronią ich przed Gelkis.",
    },
    [1385] = { -- Brutal Politics
        description = "Pentigast podejrzewa, że zwycięzca wojny klanów rozszerzy ją na ludzi. Zbliżenie z Magram ma dać mu wgląd w sprawy, o których nie dowie się z raportów straży.",
    },
    [1386] = { -- Assault on the Kolkar
        description = "Warug traktuje starcie z Kolkar jako próbę odwagi pomocnika. Chce, żebyś uderzył w ich zwiad i siły na północy tak, jak zrobiłby członek Magram.",
    },
    [1387] = { -- Centaur Bounty
        description = "Melkins uważa, że każdy klan z osobna utrudnia życie jego placówce. Nagroda za trofea jest sposobem Nijel’s Point na wykorzystanie ludzi spoza stałej załogi.",
    },
    [1433] = { -- Alliance Relations
        description = "Takata widzi w Burning Blade zagrożenie dla duchów i polityki Hordy. Maurin znalazł dowody, które mogą wyjaśnić, czego orkowie kultu szukają w Desolace.",
    },
    [1434] = { -- Befouled by Satyr
        description = "Takata uważa skażone ambicje za początek działalności demonów. Badając działania Hatefury, próbuje powstrzymać siłę, która pomaga demonom utrzymywać się w krainie.",
    },
    [1435] = { -- The Burning of Spirits
        description = "Maurin chce sięgnąć po coś więcej niż śmierć sług demonów. Kamień ma zebrać moc, której poszczególne istoty używają w służbie Legionu.",
    },
    [1437] = { -- Vahlarriel's Search
        description = "Ród Malem wysłał Vahlarriela na poszukiwanie dwójki zaginionych krewnych. Ich porzucony wóz to pierwszy ślad nadający się do sprawdzenia.",
    },
    [1438] = { -- Vahlarriel's Search
        description = "Poszukiwania rodziny przenoszą się pod mury twierdzy. Vahlarriel chce powiadomić przełożonych w Darnassus, podczas gdy ty szukasz więźniów.",
    },
    [1439] = { -- Search for Tyranis
        description = "Dalinda pamięta śmierć eskorty i uprowadzenie rodzeństwa. Wie tylko, że w twierdzy mają wobec nich dalsze plany, więc prosi o odnalezienie Tyranisa.",
    },
    [1440] = { -- Return to Vahlarriel
        description = "Dalinda dziękuje jeszcze przed wyjściem z twierdzy, bo nie wie, jak potoczy się ucieczka. Vahlarriel powinien otrzymać wiadomość, kiedy upora się z drogą do obozu.",
    },
    [1454] = { -- The Karnitol Shipwreck
        description = "Statek Karnitola zaatakowały morskie olbrzymy. Kreldig chce odnaleźć skrzynię na miejscu katastrofy, zanim cenny dobytek maga przepadnie bez śladu.",
    },
    [1455] = { -- The Karnitol Shipwreck
        description = "Na otwartej skrzyni zostały głębokie ślady pazurów. Dla Kreldiga to podpowiedź, że zawartości szukała inna istota niż załoga czy napastnicy ze statku.",
    },
    [1456] = { -- The Karnitol Shipwreck
        description = "Kreldig podejrzewa naga Slitherblade żyjących przy zatopionych ruinach. Wyprawa po własność Karnitola prowadzi teraz z plaży do ich podwodnych siedzib.",
    },
    [1457] = { -- The Karnitol Shipwreck
        description = "Odnaleziona torba domyka pracę wykonaną pod wodą. Roetten zajmuje się rozliczeniem przysługi w Ironforge, skąd wzięło się zamówienie Karnitola.",
    },
    [1458] = { -- Reagents for Reclaimers Inc.
        description = "Leftwitch potrzebuje części ciała satyrów do badań. Kreldig bierze na siebie zlecenie, bo firma i tak działa na ziemiach Hatefury.",
    },
    [1459] = { -- Reagents for Reclaimers Inc.
        description = "Leftwitch opisał jad i skórę na tyle dokładnie, żeby podkreślić znaczenie źródła. Firma zbiera kolejne próbki zamiast dawać mu pierwsze podobne materiały.",
    },
    [1465] = { -- Vahlarriel's Search
        description = "W wozie ocalał naszyjnik, a ślady prowadzą w stronę dymiącej twierdzy. To pierwszy dowód, że wyprawa Malemów skończyła się daleko od traktu.",
    },
    [1466] = { -- Reagents for Reclaimers Inc.
        description = "Ostatni wpis na liście Leftwitcha wymaga materiału pochodzącego od demonów. Kreldig od razu uprzedza, że tym razem nie będzie to zwykły wypad za składnikami.",
    },
    [1467] = { -- Reagents for Reclaimers Inc.
        description = "Kreldig skompletował zlecenie i odsyła do Roettena. W Ironforge można zakończyć kontrakt bez noszenia poszczególnych próbek osobno.",
    },
    [1480] = { -- The Corrupter
        description = "Demonia skóra jest dziwnie giętka mimo wysuszenia. Czerwone znaki mogą być pismem, które Maurin zna lepiej niż znalazca.",
    },
    [1481] = { -- The Corrupter
        description = "Maurin sądzi, że znalezienie demona wymaga dość silnych odczynników. Skalpy Shadowstalkerów mają pomóc mu zacząć działać od jego własnego rytuału.",
    },
    [1482] = { -- The Corrupter
        description = "Kryształy wyroczni wytwarzają naga przy wybrzeżu. Maurin chce skorzystać z narzędzia cudzego kultu, żeby namierzyć zagrożenie interesujące Hordę.",
    },
    [1484] = { -- The Corrupter
        description = "Próba Maurina ujawniła problem przekraczający jego wcześniejsze założenia. Takata powinien usłyszeć o niebezpieczeństwie od kogoś, kto pomagał w przygotowaniach.",
    },
    [1488] = { -- The Corrupter
        description = "Takata chce zatrzymać Azrethoca i maga, przez którego demon może zyskać wpływy w Burning Blade. Wyprawa łączy dwa zagrożenia wskazane podczas badań Maurina.",
    },
    [5381] = { -- Hand of Iruxos
        description = "Burning Blade używa dłoni Iruxosa do utrzymania przejść dla demonów. Żeby z nimi skończyć, Taiga najpierw chce przejąć przedmiot wrzucony do skrzyni.",
    },
    [5386] = { -- Catch of the Day
        description = "Nataka tęskni za rybą, ale sprawy centaurów nie pozwalają mu ruszyć na wybrzeże. W Shadowprey zna ludzi, którzy wiedzą, skąd wziąć właściwy gatunek.",
    },
    [5421] = { -- Fish in a Bucket
        description = "Jinar rozdysponował pułapki pod pomostem, lecz woli zlecić komuś wyjmowanie połowu. W Shadowprey ułatwienie życia rybakowi jest powodem do zwykłej wymiany.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5421.html",
        tip = "Zbierz pięć Shellfish z podwodnych Shellfish Traps albo z Drysnapów przy Shadowprey Village. Jinar’Zillen wymienia po pięć sztuk na Bloodbelly Fish. To powtarzalne oddanie.",
    },
    [5501] = { -- Bone Collector
        description = "Bibbly widzi klienta na wszystko, co da się zrobić z kości kodo. Cmentarzysko jest dla niego magazynem na przyszłe meble, instrumenty i wynalazki.",
    },
    [5561] = { -- Kodo Roundup
        description = "Smeed utrzymuje karawanę, bo potrafi odmładzać i sprowadzać stare kodo. Własny przyrząd daje mu sposób na zarabianie na żywych zwierzętach, podczas gdy Bibbly zbiera kości.",
    },
    [5581] = { -- Portals of the Legion
        description = "Odzyskana dłoń pozwala usunąć te same portale, które Burning Blade wzmacniało jej mocą. Taiga wysyła cię z nią do Mannoroc Coven.",
    },
    [5741] = { -- Sceptre of Light
        description = "Azore słyszał, że orkowie przejęli od naga berło. Legendy przypisują mu zdolność zatapiania miast, więc nie chce zostawić go w rękach Burning Blade.",
    },
    [5763] = { -- Hunting in Stranglethorn
        description = "Roon wspomina wspólne polowania z Hemetem mimo niezgody między ich ludami. Róg kodo ma przypomnieć dawnemu towarzyszowi o tym spotkaniu.",
    },
    [5821] = { -- Bodyguard for Hire
        description = "Cork zatrzymuje wozy, gdy z osady Kolkar dobiegają bębny. Szuka ochrony dla odcinka trasy, na którym karawana zwraca na siebie ich uwagę.",
        tip = "Cork oferuje tę eskortę, kiedy karawana zatrzyma się na drodze na wschód od Kormek’s Hut, przed Kolkar Village. Stań przy wozach podczas obrony. Po zaliczeniu odcinka oddaj zadanie Smeedowi w Scrabblescrew’s Camp.",
    },
    [5943] = { -- Gizelton Caravan
        description = "Rigger założył karawanę dla zysku, ale droga przez Mannoroc Coven wymaga eskorty. To drugi odcinek tej samej trasy, na którym gobliny proszą o ochronę.",
        tip = "To drugi etap trasy tej samej karawany. Szukaj postoju na drodze na wschód od Shadowprey Village, przed Mannoroc Coven. Po eskorcie oddaj zadanie u Smeeda w Scrabblescrew’s Camp.",
    },
    [6027] = { -- Book of the Ancients
        description = "Azore powierza ci klejnot, którym można zwrócić uwagę strażnika księgi na Ranazjar Isle. Ołtarz wiąże poszukiwania ze światem zatopionych ruin.",
        tip = "Zabierz Gem of the Serpent od Azore’a na Ranazjar Isle. Użyj go przy Serpent Statue, pokonaj przywołanego strażnika i zabierz Book of the Ancients. Na tej samej wyspie możesz też otworzyć skrzynię Rackmore’a, jeśli masz oba klucze.",
    },
    [6132] = { -- Get Me Out of Here!
        description = "Melizza chciała rozmawiać o interesach z Maraudine. Centaury okazały się zainteresowane trzymaniem jej w niewoli, więc teraz chce wrócić tylko do Hornizza.",
    },
    [6134] = { -- Ghost-o-plasm Round Up
        description = "Hornizz uważa, że duchy przydadzą się do badań i zniechęcają miejscowych do podchodzenia. Jego magnesy mają zwabić zjawy, które bez tego krążą po dolinie.",
    },
    [6141] = { -- Brother Anton
        description = "Crowley słyszał od Antona o nieumarłych na drugim kontynencie. Brat ruszył tam sam, a ludzie zakonu chcą podtrzymać kontakt z jego wyprawą.",
    },
    [6142] = { -- Clam Bait
        description = "Mai’Lahii ocenia miękkie małże po tym, jak dobrze wabią ryby. Prośba prowadzi na wybrzeże, gdzie o przynętę łatwiej niż przy samym pomoście.",
    },
    [6143] = { -- Other Fish to Fry
        description = "Drulzegar stracił spokój, z jakim dawniej wypływał w okolice Ranazjar. Walka z naga ma powstrzymać ataki na podobne wyprawy.",
    },
    [6161] = { -- Claim Rackmore's Treasure!
        description = "Płynący do Feralas Rackmore ukrył kufer przed napastnikami. Dwa zgubione klucze i zapiski wyznaczają drogę od wraku do skarbu.",
        tip = "Po srebrny klucz bij Drysnap Crawler lub Drysnap Pincer przy wraku. Złoty wypada z nag Slitherblade. Z oboma kluczami otwórz Rackmore’s Chest na Ranazjar Isle w okolicy 30, 9. Zbierz srebrny przed przepłynięciem na wyspę.",
    },
    [6568] = { -- The Testament of Rexxar
        description = "Rexxar uważa, że do czarnych smoków łatwiej zbliżyć się dzięki iluzji. Wysyła po pomoc do Myrandy, która potrafi przygotować wiarygodne przebranie.",
    },
    [79229] = { -- Highway Robbery
        description = "W obozie zostały ludzkie i krasnoludzkie szczątki, a zabrano zaopatrzenie. Złupione zapasy każą szukać kogoś, kto ma podobne doniesienia z dróg.",
    },
    [79235] = { -- On the Lam
        description = "Bibbly widział więcej splądrowanych obozowisk. Karawany obwiniają grupę związaną z Hordą, lecz znalezienie uczestnika napadów pozwoli ustalić, kto za nie płacił.",
    },
    [79236] = { -- Cherry for Your Thoughts?
        description = "Tokal potwierdza, że napady miały miejsce, choć inaczej opisuje ich związek z Hordą. Dopiero przy wiśniowym grogu jest gotowa powiedzieć więcej.",
    },
    [79242] = { -- No Honor Among Thieves
        description = "Tokal wskazuje Illari jako osobę, która wybierała cele napadów. Najrzadsze przedmioty zostały u zleceniodawczyni, więc dalszy trop prowadzi aż do Arathi.",
        tip = "Przy północnym końcu Thandol Span przejdź mały most linowy i zejdź do łódki przy 58.3, 91.6 w Arathi. Kliknij łódkę, porozmawiaj z Illari i zabierz klucz z jej sakiewki. Quest oddajesz w skrzyni na tamtejszym pomoście.",
    },
    [92743] = { -- A Conqueror's Crown
        description = "Warug uważa, że pospolity hełm nie dorasta do jego ambicji. Po nakrycie głowy godne zdobywcy każe szukać aż w Badlands.",
        tip = "W Badlands wejdź do krypty w okolicy 56, 41. Zejdź do sali z ołtarzem i zabierz Conqueror’s Helm przy tronie. Oddaj hełm Warugowi w Magram Village, zanim zmienisz sojusz.",
    },
    [92754] = { -- A New Need for Shadow Protection
        description = "Mirda przygotowuje ochronę dla ludzi idących głębiej w przeklętą dolinę. Potrzebuje mocniejszych mikstur, chociaż nadal nie chce wyjaśnić celu wszystkich wypraw.",
    },
    [92755] = { -- Mysterious Mysticism
        description = "Rabowane uzbrojenie coraz rzadziej daje Halei składniki do zaklinania. Czysta esencja może uzupełnić braki i pomóc utrzymać sprzęt klanu w użyciu.",
    },
    [92811] = { -- Economic Warfare
        description = "Gorhak traktuje rzeźbione totemy jak środek zapłaty uznawany przez różne klany. Kolejne dostawy mają pozwolić Magram skorzystać z handlu nawet pod nieobecność obecnych przeciwników.",
        source = "https://legacyofwarcraft.com/db/forever/quest/92811.html",
    },
    [92812] = { -- Economic Warfare
        description = "Molkar wykorzystuje rzeźbione zapisy czynów jako walutę, którą znają wszyscy centaurowie. Gelkis przyjmują nowe dostawy, żeby móc prowadzić własny handel mimo trwającej wojny.",
        source = "https://legacyofwarcraft.com/db/forever/quest/92812.html",
    },
    [92814] = { -- I Need a Tailor
        description = "Halea odpowiada za zaklinanie wyposażenia, ale Molkar musi dostarczyć jej coś, na czym może pracować. Maska jest przykładem materiału, którego sam nie wytwarza.",
    },
    [92817] = { -- Leather Technique
        description = "Talra widzi, że brak napierśników kosztuje Gelkis życie. Potrzebuje przykładu wytrzymałego skórzanego okrycia, które wciąż pozwala biegać i walczyć.",
    },
    [92818] = { -- Big, No, MASSIVE Iron Axes
        description = "Grolkar jest przekonany, że Magram potrzebują przede wszystkim cięższej broni. Zamawia wielkie topory i chce zobaczyć, co dostarczy ktoś spoza jego warsztatu.",
    },
    [93044] = { -- A Cleansing Cry
        description = "Uthek odsyła cię do Mulari po ostatnie zapasy łez. Kryształy mają się przydać Gelkis do walki ze skażeniem, a nie do wzmacniania nekromantów.",
    },
    [93045] = { -- Test Your Theory
        description = "Przyniesiona czaszka potrafi przeciągnąć swoją energię na sąsiednie kości. Uthek potrzebuje dowodu, że sporządzony przez nią środek umie przerwać ten proces.",
    },
    [93128] = { -- Khan Jehn
        description = "Nerlokh zauważa okazję do uderzenia na Jehna, nim wrócą siły rozproszone po dolinie. Nie chce czekać na przekazanie zgody z wioski.",
    },
    [93196] = { -- Khan Jehn
        description = "Orgrul dowiaduje się, że podczas walk poza wioską Gelkis zdołali dosięgnąć chana. Teraz chce wykorzystać praktykę zdobytą przy szkieletach do podniesienia własnego wodza.",
    },
    [93224] = { -- Carved Centaur Totems
        description = "Pentigast wie, że centaury nie ufają pomocy obcych. Prosi o wspólną walutę klanów, by zamiast dalszych negocjacji mieć dla nich rzecz, której warto użyć.",
    },
    [93225] = { -- Carved Centaur Totems
        description = "Gurda obserwowała nocne spotkania handlowe centaurów. Totemy mogą otworzyć rozmowę, której nie udało się prowadzić zwykłym językiem przysług.",
    },
    [93226] = { -- Buying Friendship: Magram
        description = "Pentigast widzi w Magram aktualnie silniejszy klan. Dar handlowy pozwoli wykorzystać tę przewagę w kontaktach z ludźmi Gorhaka.",
    },
    [93227] = { -- Buying Friendship: Gelkis
        description = "Pentigast rzadziej słyszy o Gelkis niż o ich sąsiadach, lecz uważa ich za liczącą się siłę. Molkar ma przyjąć dar rozpoczynający współpracę.",
    },
    [93465] = { -- Notes on Draenethyst
        description = "Azore podejrzewa, że Burning Blade wie więcej o pochodzeniu draenethystu. Notatki Gimashiego mogą dać dostęp do wiedzy, którą kultyści zachowali dla siebie.",
        tip = "Wejdź do czerwonego wąwozu w Desolace przy 76, 76. Przy wieży odbij w prawo, minij stajnie i wejdź na wzgórze. Zabierz Burning Keystone ze stołu przy Burning Blade Invokerze. Wróć do wieży, otwórz wejście kamieniem i spiralnymi schodami wejdź do Gimashi po notatki.",
        approach = {area = 405, x = 76.0, y = 76.0},
    },
    [93678] = { -- Abridged Notes on Draenethyst
        description = "Azore przepisał wnioski z badań, porównujące ułamki z mocą doskonałej kuli. Magtoor ma dowiedzieć się, czemu Burning Blade tak interesuje się kryształem.",
    },
    [94841] = { -- Lost Shipping Crate
        description = "Etykieta na skrzyni łączy uproszczony plan wybrzeża z nazwiskiem Friz. Pomylony transport trzeba wprowadzić z powrotem na szlak do Riverglades.",
    },
    [94872] = { -- Buying Friendship: Magram
        description = "Gurda widzi, że Magram poszerzają swoje wpływy w Desolace. Torba totemów może przekonać ich kwatermistrza do współpracy mimo wcześniejszej nieufności.",
    },
    [94873] = { -- Buying Friendship: Gelkis
        description = "Gurda ma osobne ostrzeżenie dla kogoś wybierającego Gelkis. Ich ostrożność sprawia, że przed rozmową z Molkarem dobrze jest mieć wiarygodną ofertę.",
    },
    [94895] = { -- Lost Shipping Crate
        description = "Drugi zapis zgubionej przesyłki prowadzi za tą samą mapką do Powderfuse. Friz może rozpoznać skrzynię, której zabrakło na goblińskim szlaku.",
    },
    [96222] = { -- Khan Hratha
        description = "Umarak uważa, że rywale zostawili Maraudine zbyt długo w spokoju. Część klucza Hrathy wykorzystałby jako argument w czasie negocjacji z klanami.",
        tip = "Zdobądź War Horn Mouthpiece z Maraudine w Valley of Spears. Użyj ustnika przy wielkim rogu na szczycie (około 29.7, 53.5), pokonaj fale i zabierz Maraudine Key Fragment od Hrathy. Po oddaniu Umarak może zaproponować jednorazową zmianę klanu. Jej osobne potwierdzenie ustawia stary klan na Hated i nowy na Honored, więc najpierw dokończ sprawy z obecnym klanem.",
    },
    [97265] = { -- Hate the Hatefury
        description = "Aka’rai zbyt późno zrozumiał, ile kosztują przysługi sprytnego satyra. Wyprawa do Sargeron wyrasta z jego własnego nieudanego układu.",
    },
    [97284] = { -- Vahlarriel's Vengeance
        description = "Vahlarriel zakłada, że Burning Blade spodziewa się ratunku dla Malemów. Woli, żeby straż twierdzy straciła część ludzi, zanim zorientuje się w całym planie.",
    },

    -- Un'Goro Crater
    [974] = { -- Finding the Source
        description = "Krakle chce ustalić, skąd bierze się ciepło gorących źródeł. Daje ci termometr, żeby sprawdzić, czy podejrzenie padło na właściwy wulkan.",
    },
    [980] = { -- The New Springs
        description = "Wieść o ciepłych źródłach w śniegach zaskoczyła Krakle’a. W pobliżu Winterspring nie widać wulkanu, więc pytanie o źródło ciepła jedzie teraz do Donovy.",
    },
    [3844] = { -- It's a Secret to Everybody
        description = "Rozbita tratwa wygląda na większą wyprawę niż podróż przez staw. Poziom wody mógł się zmienić, ale przy brzegu wciąż zostały ślady właściciela.",
    },
    [3845] = { -- It's a Secret to Everybody
        description = "Z rzeczy znalezionych obok tratwy można wyczytać więcej niż z miejsca katastrofy. Następny trop prowadzi do podróżnych, którzy schronili się w Marshal’s Refuge.",
    },
    [3881] = { -- Expedition Salvation
        description = "Ekspedycja Willidena straciła jedzenie i sprzęt w serii wypadków. Odzyskanie skrzyń pozwoli jej dalej badać krater i przetrwać kolejny dzień.",
    },
    [3882] = { -- Roll the Bones
        description = "Spark wcale nie lubi kopać, choć wszystkim przedstawia się jako naczelny kopacz. Kości dinozaurów mogą pomóc mu nadrobić prace porzucone w Terror Run.",
    },
    [3883] = { -- Alien Ecology
        description = "Hol’anyee uważa obecność Gorishi za odstępstwo od tego, jak działa reszta krateru. Próbka ze ściany wylęgarni da jej coś więcej niż obserwacje z zewnątrz.",
    },
    [3884] = { -- Williden's Journal
        description = "Dziennik ledwo się zachował, ale właściciel wciąż jest podpisany. Ostatnie czytelne zapiski wskazują, gdzie szukać Willidena i jego wyprawy.",
    },
    [3908] = { -- It's a Secret to Everybody
        description = "Odzyskane rzeczy przypominają Linkenowi o własnym mieczu. Zanim przypomni sobie całą podróż, potrzebuje kogoś w Winterspring, kto potrafi zbadać ostrze.",
    },
    [3912] = { -- Meet at the Grave
        description = "Donova wysyła cię z mieczem na cmentarz pod Gadgetzan. Videre Elixir ma umożliwić spotkanie z kimś, kogo zwykły podróżny nie mógłby tam zobaczyć.",
    },
    [3913] = { -- A Grave Situation
        description = "Gaeriyan zwraca uwagę na nagrobek wyróżniający się wśród innych. Żeby skorzystać ze wskazówki ducha, wrócisz do grobów już po odzyskaniu ciała.",
    },
    [3914] = { -- Linken's Sword
        description = "Błysk nad nagrobkiem odmienił miecz. Linken może teraz znów wziąć do ręki broń, która przeszła własną drogę przez Winterspring i Tanaris.",
    },
    [3941] = { -- A Gnome's Assistance
        description = "Linken nie ufa jeszcze własnej pamięci. J.D. przyjęła go po przybyciu do obozu i może pamiętać, o czym wtedy mówił.",
    },
    [3942] = { -- Linken's Memory
        description = "Spośród urywków wypowiadanych przez Linkena J.D. zapamiętała wzmiankę o podróży. Wysłanie cię do Eridan w Felwood jest jej najlepszym tropem.",
    },
    [3961] = { -- Linken's Adventure
        description = "J.D. wie już, co sprowadziło Linkena do krateru. Prosi, żebyś zaniósł mu totem, którego potrzebował do wyprawy na wulkan.",
    },
    [3962] = { -- It's Dangerous to Go Alone
        description = "Linken odzyskał pamięć i przekazuje ci zadanie, z którym przybył. Totem pomoże przełamać ochronę Blazerunnera, której zwykłe uderzenia nie ruszą.",
    },
    [4005] = { -- Aquementas
        description = "Eridan pamięta krąg wśród skał Tanaris, gdzie można przyzwać Aquementasa. Potrzebna jest istota zdolna przemienić zebrane rzeczy w narzędzie do walki na wulkanie.",
    },
    [4084] = { -- Silver Heart
        description = "Eridan nie zna Linkena, ale domyśla się, czego szukał. Pomoc w sprawie żywiołaka z Un’Goro zaczyna od przygotowania dwóch składników z Felwood.",
    },
    [4141] = { -- Muigin and Larion
        description = "Muigin zrzuca na Lariona winę za zgubienie drogi. Szykuje mu odwet z wykorzystaniem roślin, które obaj spotkali w kraterze.",
    },
    [4142] = { -- A Visit to Gregan
        description = "Rośliny zachowują się tak, jakby rozumiały coś z otoczenia. Muigin chce zobaczyć, czy jego znajomy z Feralas umie wyjaśnić ich zachowanie.",
    },
    [4143] = { -- Haze of Evil
        description = "Gregan nie widział wcześniej takich roślin. Wymyśla jednak, że opary ze świątyni Atal’ai mogą dać Muiginowi dokładnie taki efekt, jakiego szuka.",
    },
    [4144] = { -- Bloodpetal Sprouts
        description = "Muigin przygotował opary i chce poddać ich działaniu młode pędy. Badanie roślin jest dla niego także sposobem, by postawić na swoim w sporze z Larionem.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4144.html",
    },
    [4145] = { -- Larion and Muigin
        description = "Larion obwinia Muigina zarówno o kiepski skrót, jak i o rośliny, które teraz nie dają mu spokoju. Zabiera się do odparcia jego zaczepki.",
    },
    [4146] = { -- Zapper Fuel
        description = "Liv ma prototyp urządzenia do rażenia szkodników, zbudowany pod nieobecność Marvona. Odpowiednie paliwo pozwoli Larionowi wykorzystać je przeciw roślinom Muigina.",
    },
    [4147] = { -- Marvon's Workshop
        description = "Larion widzi, że Muigin naprawdę hoduje te rośliny. W warsztacie Marvona szuka wynalazku, który przywróci mu przewagę w ich sporze.",
    },
    [4148] = { -- Bloodpetal Zapper
        description = "Przyrząd potrzebuje próbki, żeby dostroić się do celów. Larion chce użyć pędów dokładnie tych roślin, które uprzykrzają mu życie.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4148.html",
    },
    [4243] = { -- Chasing A-Me 01
        description = "Karna zaprojektował mechaniczną małpę, żeby zbliżyć się do stada. Gdy A-Me przestała odpowiadać, sam wynalazek stał się celem wyprawy.",
    },
    [4244] = { -- Chasing A-Me 01
        description = "Pod panelem maszyny została krótka instrukcja naprawy. Nowa obudowa ma pozwolić sprawdzić, czy A-Me ruszy po zwykłym ponownym uruchomieniu.",
    },
    [4245] = { -- Chasing A-Me 01
        description = "Mechanizm A-Me daje się ponownie uruchomić. Teraz trzeba przeprowadzić ją przez teren prawdziwych goryli, zanim Karna odzyska wynalazek.",
    },
    [4284] = { -- Crystals of Power
        description = "J.D. uważa kolorowe kryształy za coś więcej niż ozdobę krateru. Potrzebuje próbek wszystkich barw, żeby ocenić, czy ich właściwości da się wykorzystać razem.",
    },
    [4285] = { -- The Northern Pylon
        description = "Doniesienia o północnym pylonie nie dają J.D. spokoju. Potwierdzenie, że stoi naprawdę, pozwoli przestać opierać doświadczenia na cudzych plotkach.",
    },
    [4287] = { -- The Eastern Pylon
        description = "J.D. słyszała o dużej konstrukcji, w której środku osadzono kryształy. Na wschodzie możesz porównać to, co znajdziesz, z jej opisem.",
    },
    [4288] = { -- The Western Pylon
        description = "Same próby łączenia kolorów nie przyniosły wyników. J.D. zastanawia się, czy to zachodni pylon od początku był brakującym narzędziem.",
    },
    [4289] = { -- The Apes of Un'Goro
        description = "Torwa widzi w miejscowych gorylach coś niezwykłego, co wiąże z Ziemią-Matką. Zanim powie więcej o największym z nich, chce zobaczyć, jakie podgatunki tropisz.",
    },
    [4290] = { -- The Fare of Lar'korwi
        description = "Lar’korwi śledził brata Torwy, gdy ten ukradł mięso z jego zdobyczy. Myśliwy chce sprowokować zwierzę w sposób, który już raz widział w działaniu.",
    },
    [4291] = { -- The Scent of Lar'korwi
        description = "Lar’korwi zignorował zabrane mięso. Torwa zamierza wykorzystać zapach, na który dominujący ravasaur powinien odpowiedzieć chętniej.",
    },
    [4292] = { -- The Bait for Lar'korwi
        description = "Torwa wie, gdzie ostatnio widział Lar’korwiego. Zapach i mięso z jego woreczka pomogą ułożyć tam przynętę tak, by drapieżnik sam wyszedł z ukrycia.",
    },
    [4301] = { -- The Mighty U'cha
        description = "Torwa widział goryla, który wyróżnia się nawet wśród największych zwierząt krateru. Tym razem dobrze znana jaskinia daje okazję do zupełnie innego polowania.",
    },
    [4321] = { -- Making Sense of It
        description = "Z obserwacji trzech pylonów J.D. może wreszcie wyprowadzić zasady ich działania. Potrzebuje chwili, żeby porównać dane i opisać swoje wnioski.",
    },
    [4381] = { -- Crystal Restore
        description = "Instrukcja Collie przypisuje zieleni i żółci zdolność leczenia. Pylon pozwala sprawdzić ją w praktyce i zatrzymać efekt w jednym krysztale.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4381.html",
    },
    [4382] = { -- Crystal Force
        description = "Para zielonego i niebieskiego kryształu wzmacnia ducha. To jeden z przykładów, w których receptura J.D. korzysta z łagodniejszego działania pylonów.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4382.html",
    },
    [4383] = { -- Crystal Ward
        description = "Zieleń i czerwień tworzą środek, który wzmacnia obronę fizyczną. Collie opisała tę parę z myślą o zagrożeniach, których nie można ominąć samym leczeniem.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4383.html",
    },
    [4384] = { -- Crystal Yield
        description = "Czerwień i błękit razem pozwalają osłabić ochronę przeciwnika. Pylon zmienia znajomo wyglądające kamienie w coś przydatnego nawet przeciw grubej skórze.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4384.html",
    },
    [4385] = { -- Crystal Charge
        description = "Gdy połączysz czerwień i żółć zgodnie z instrukcją, efekt wyzwoli się jako wybuch. To zupełnie inny wynik niż spokojna energia pozostałych połączeń.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4385.html",
    },
    [4386] = { -- Crystal Spire
        description = "Niebieski i żółty kamień dają osłonę zdolną oddać część ciosu. Taką reakcję Collie odróżnia w swoich zapiskach od zwykłego wzmocnienia pancerza.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4386.html",
    },
    [4491] = { -- A Little Help From My Friends
        description = "Ringo jest wyczerpany upałem na wulkanie. Woda od Spraggle pozwoli mu wracać do sił, gdy po drodze znów straci przytomność.",
    },
    [4492] = { -- Lost!
        description = "Spraggle martwi się, że Ringo za długo nie wraca z wulkanu. Powierza ci swoją manierkę na wypadek, gdyby jego przyjaciel potrzebował jej bardziej.",
    },
    [4501] = { -- Beware of Pterrordax
        description = "Wędrowcy mają problem z rosnącą liczbą latających drapieżników. Ogłoszenie kieruje do Spraggle’a każdego, kto pomoże odzyskać bezpieczną drogę do obozu.",
    },
    [4502] = { -- Volcanic Activity
        description = "Liv chce przeprowadzić samodzielne doświadczenie pod nieobecność Marvona. Popiół z żywiołaków pozwoli jej zbadać aktywność wulkanu z własnego warsztatu.",
    },
    [4503] = { -- Shizzle's Flyer
        description = "Shizzle nie wyobraża sobie powrotu na grzbiecie gryfa. Kombinuje własną maszynę latającą i przygląda się łuskom pokrytym błoną, które mogą pomóc w jej budowie.",
    },
    [5150] = { -- Dadanga is Hungry!
        description = "Dadanga patrzy na przychodzących tak, jakby oczekiwała jedzenia. Krater ma własną spiżarnię dla tak dużego roślinożercy, zwłaszcza jeśli ktoś zbiera pędy.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5150.html",
    },
    [82001] = { -- Require Gnomish Problems
        description = "Wieść o unoszącej się nad torem maszynie gnomów zmusza konkurencję do zmiany planu. Róg stegodontu może dostarczyć ładunku, który zadziała bez kontaktu z ziemią.",
        source = "https://legacyofwarcraft.com/db/forever/quest/82001.html",
    },
    [82009] = { -- Require Goblin Problems
        description = "Gnomi projekt zakłada ułożenie magnesów przy trasie wyścigu. Do pracy nad unoszącym się pojazdem potrzeba rozwiązania, które pozwoli wykorzystać różne bieguny.",
        source = "https://legacyofwarcraft.com/db/forever/quest/82009.html",
    },
    [82099] = { -- Haze of Evil
        description = "W tym zapisie Gregan również próbuje pomóc Muiginowi z niezwykłą rośliną. Jego trop prowadzi do oparów Atal’ai, nawet jeśli nie widział jeszcze krateru na własne oczy.",
        source = "https://legacyofwarcraft.com/db/forever/quest/82099.html",
    },
    [82101] = { -- Zapper Fuel
        description = "Liv zamierza przerobić własne urządzenie na potrzeby Lariona. Opary z Atal’ai mają sprawić, że prototyp będzie w stanie zwalczać żywe Bloodpetal.",
        source = "https://legacyofwarcraft.com/db/forever/quest/82101.html",
    },
    [87492] = { -- Uncanny Crystal
        description = "Torwa nie uważa wzrostu kryształów za zwykłe zjawisko geologiczne. Uszkodzona próbka pozwoli przyjrzeć się temu, co tak wyraźnie odstaje od otoczenia.",
    },
    [87494] = { -- Microcrystal Contamination
        description = "Na znalezionej łusce migoczą drobiny przypominające kryształ. Torwa może ocenić, czy zmiana dotyczy tylko znaleziska, czy sposobu życia stworzeń w kraterze.",
    },
    [92020] = { -- Hol'anyee's Big Book of Big Lizards
        description = "Hol’anyee sporządziła szkice miejscowych zwierząt i zaczęła rozsyłać kopie. Jedna jedzie do druidów na Hyjal, gdzie może przydać się ludziom badającym przyrodę Kalimdoru.",
    },
    [94399] = { -- Ravasaur Provisions
        description = "Mięso stanowi całą dietę ravasaurów. Gdy brakuje zdobyczy, ich potrzeby natychmiast odbijają się na pozostałych zwierzętach krateru.",
        source = "https://legacyofwarcraft.com/db/forever/quest/94399.html",
    },
    [94400] = { -- Silithid Intrusion
        description = "Nawet krater pełen wielkich drapieżników jest podatny na ekspansję roju. Jeden ocalały silithid może stać się początkiem kolejnego gniazda.",
        source = "https://legacyofwarcraft.com/db/forever/quest/94400.html",
    },
    [94401] = { -- Stomping Giants
        description = "Stegodonty przetrwały w głębi krateru, chociaż gdzie indziej ich miejsce zajęły między innymi kodo. W Terror Run można przyjrzeć się sile ich ostatnich stad.",
        source = "https://legacyofwarcraft.com/db/forever/quest/94401.html",
    },

    -- Moonglade
    [1124] = { -- Wasteland
        description = "Rabine przypomina o wojnie nocnych elfów z potęgą uwięzioną pod Silithus. Wysyła cię do tamtejszego zwiadowcy, bo Cenarion Circle obawia się, że ktoś próbuje obudzić dawne zagrożenie.",
    },
    [1185] = { -- Under the Chitin Was...
        description = "Umber zdołał rozpoznać znalezisko wydobyte spod chityny w Silithus. Chce wreszcie opowiedzieć ci o księdze, którą przyniosłeś, zanim trop pójdzie dalej.",
        source = "https://legacyofwarcraft.com/db/forever/quest/1185.html",
    },
    [5526] = { -- Shards of the Felvine
        description = "Owoc płodności w starym mieście elfów wyrodził się w Felvine. Rabine potrzebuje części skażonej rośliny, zanim zacznie oceniać skutki działań Alzzina.",
    },
    [5527] = { -- A Reliquary of Purity
        description = "Rabine najpierw chce zabezpieczyć osoby, które będą miały kontakt z Felvine. Odpowiednie relikwiarium może ocalało w ruinach elfiej wioski na drugim końcu szlaku.",
    },
    [6845] = { -- Uncovering Past Secrets
        description = "Umber bierze się do rozpoznania przedmiotu z Silithus. Odsyła cię w tym czasie do Rabine’a, którego też powinno zainteresować znalezisko z pancerza owada.",
    },
    [8735] = { -- The Nightmare's Corruption
        description = "Remulos potrzebuje śladów Koszmaru z czterech miejsc, gdzie Azeroth styka się ze Szmaragdowym Snem. Smoczy strażnicy tych portali noszą na sobie fragmenty skażenia.",
        source = "https://legacyofwarcraft.com/db/forever/quest/8735.html",
    },
    [8736] = { -- The Nightmare Manifests
        description = "Remulos zamierza ocalić Eranikusa przy pomocy Tyrande. Jej przybycie pozwoli zająć się smokiem, jeśli jego atak uda się utrzymać z dala od mieszkańców Nighthaven.",
        source = "https://legacyofwarcraft.com/db/forever/quest/8736.html",
    },
    [8741] = { -- The Champion Returns
        description = "Zielony fragment berła odzyskany w wątku Eranikusa trzeba powierzyć Anachronosowi. W ten sposób sprawa Szmaragdowego Snu wraca do wyprawy rozpoczętej pod Ahn’Qiraj.",
        source = "https://legacyofwarcraft.com/db/forever/quest/8741.html",
    },
    [79377] = { -- The Lost Saplings
        description = "Cztery sadzonki w Eastern Kingdoms zakorzeniły się daleko od opiekunów. Druidzi chcą je nawodnić, zanim wyrosną na drzewa równie niespokojne jak ziemia, która je przyjęła.",
        source = "https://legacyofwarcraft.com/db/forever/quest/79377.html",
    },
    [82020] = { -- Return to Moonglade
        description = "Zebrane wieści mają trafić do Loganaara. W tym czasie zwiadowca chce sam obejrzeć świątynię i sprawdzić, czy skontaktuje się ze smokami.",
        source = "https://legacyofwarcraft.com/db/forever/quest/82020.html",
    },
    [82021] = { -- A Fortuitous Turn of Events
        description = "Przypadkowy słuchacz wie o rozmowie na temat Koszmaru więcej, niż można sądzić po pierwszym powitaniu. Utrzymuje, że zna sposób na wyprawę przeciw tej sile.",
        source = "https://legacyofwarcraft.com/db/forever/quest/82021.html",
    },
    [82022] = { -- The Bad News...
        description = "Pomoc jest możliwa, jednak człowiek mający dostarczyć ochronny przedmiot nie wywiązał się z umowy. Trzeba wrócić jego śladem, zanim wyprawa ruszy dalej.",
        source = "https://legacyofwarcraft.com/db/forever/quest/82022.html",
    },
    [82023] = { -- The Lost Vambraces
        description = "Rycerz opowiada o pojedynku ze stworzeniem na wyspie. Na miejscu interesują cię zgubione karwasze, które są ważniejsze dla wyprawy niż jego wersja walki.",
        source = "https://legacyofwarcraft.com/db/forever/quest/82023.html",
    },
    [86443] = { -- The Nightmare Manifests
        description = "W obronie Nighthaven trzeba dać Tyrande czas na dotarcie do Eranikusa. Remulos liczy na takie powstrzymanie smoka, żeby nadal można było pomóc mu odzyskać siebie.",
        source = "https://legacyofwarcraft.com/db/forever/quest/86443.html",
    },
    [92612] = { -- Aid from Moonglade
        description = "Zaklęcie Ketharasa budzi reakcję między gałęzią a zielonym kryształem. Druid czuje, że znalezisko kryje coś jeszcze, i prosi o ocenę Dendrite’a w Nighthaven.",
    },

    -- Winterspring
    [969] = { -- Luck Be With You
        description = "Mau’ari przygotowuje amulet, dzięki któremu zdobycz z Winterspring nabierze nowej wartości. Materiał na talizman dają lodowi giganci z południowego kanionu.",
    },
    [975] = { -- Cache of Mau'ari
        description = "Mau’ari wyjaśnia, że skutki polowań będą inne, gdy nosisz amulet przy sobie. Dopiero wtedy możesz znajdować E’ko miejscowych stworzeń.",
    },
    [977] = { -- Are We There, Yeti?
        description = "Umi ma już czym przykryć mechanizm yeti. Pozostał kształt głowy, który chce odtworzyć z rogów największych Ice Thistle.",
    },
    [3783] = { -- Are We There, Yeti?
        description = "Umi po raz pierwszy ma pomysł na wynalazek, którym zaskoczy znajomych. Zanim pokaże im mechanicznego yeti, musi w czymś ukryć ruchome części.",
    },
    [4801] = { -- Frostsaber E'ko
        description = "Mau’ari widzi w E’ko frostsaberów sposób na wykorzystanie ich szybkości. Dla niej spryt kota można zatrzymać równie dobrze jak jego widoczny ruch.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4801.html",
    },
    [4802] = { -- Winterfall E'ko
        description = "Siła, której Winterfall szukają u wodza, może pozostać w ich E’ko. Mau’ari przetwarza tę pozostałość na krótką pomoc dla walczącego.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4802.html",
    },
    [4803] = { -- Shardtooth E'ko
        description = "Twarda skóra Shardtooth kojarzy się Mau’ari z odpornością na ogień. Kawałek ich ducha ma przekazać coś z tej ochrony.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4803.html",
    },
    [4804] = { -- Chillwind E'ko
        description = "Chillwind potrafią posługiwać się mrozem. Mau’ari używa ich E’ko do przygotowania ochrony przed właśnie taką magią.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4804.html",
    },
    [4805] = { -- Ice Thistle E'ko
        description = "Grube futro pomaga yeti znosić ciosy mimo powolnego ruchu. Z tego E’ko Mau’ari chce zachować ślad ich zdolności do przetrwania.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4805.html",
    },
    [4806] = { -- Frostmaul E'ko
        description = "Frostmaul mają moc, którą widać przy każdym uderzeniu. E’ko pozwala Mau’ari zatrzymać część siły lodowego giganta.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4806.html",
    },
    [4807] = { -- Wildkin E'ko
        description = "Magia wildkinów wygląda na wrodzoną. Mau’ari potrafi wykorzystać ich E’ko, żeby na krótko wyostrzyć zdolności umysłowe.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4807.html",
    },
    [4809] = { -- Chillwind Horns
        description = "Felnok ma prawie wszystko do schłodzenia smoczych jaj. Nieuszkodzone rogi zimowych chimer mają dostarczyć brakującego źródła chłodu.",
    },
    [4810] = { -- Return to Tinkee
        description = "Materiały są zapakowane na drogę z Everlook pod Blackrock. Felnok chce, żeby z paczką dotarła również pamięć o przysłudze.",
    },
    [4842] = { -- Strange Sources
        description = "Donova podejrzewa, że odpowiedź na pytanie o gorące źródła będzie groźniejsza od zwykłego wulkanu. Chce, żebyś porównał okolicę z jej obserwacjami.",
    },
    [4861] = { -- Enraged Wildkin
        description = "Jaron przeżył ucieczkę przed wildkinami, ale zostawił za sobą obóz. Podejrzewa, że sprowokował stworzenia, zbliżając się do czegoś, czego pilnowały.",
    },
    [4863] = { -- Enraged Wildkin
        description = "Rozbita skrzynia wygląda na cel napastników, nie na przypadkowe uszkodzenie. Ślady z miejsca napaści kierują cię do wozu Jarona.",
    },
    [4864] = { -- Enraged Wildkin
        description = "Narzędzia ocalały w śniegu, ale po amulecie nie ma śladu. Po odnalezieniu zapasów trzeba zwrócić uwagę na to, co wildkiny mogły zabrać.",
    },
    [4882] = { -- Guarding Secrets
        description = "Pióra na odzyskanym naszyjniku pulsują światłem. Trull może powiedzieć, co zna z opowieści o stworzeniach, które noszą takie przedmioty.",
    },
    [4883] = { -- Guarding Secrets
        description = "Trull zna sowokształtne bestie, lecz nie ich zaklęcia. Chce, żeby naszyjnik zbadała Nara Wildmane.",
    },
    [4901] = { -- Guardians of the Altar
        description = "Ranshalla sądzi, że nad jaskiniami ukrywa się ołtarz Elune. Potrzebuje ochrony przy zapalaniu pochodni, które dadzą jej dostęp do tego miejsca.",
    },
    [4902] = { -- Wildkin of Elune
        description = "Erelas chce przekazać do Darnassus to, czego nauczyło go spotkanie przy ołtarzu. Fandral powinien usłyszeć, jak wildkiny wiążą się z dawną wiedzą o Elune.",
    },
    [4970] = { -- Frostsaber Provisions
        description = "Rivern zaczyna ocenę pomocników od sprawdzenia, czy potrafią wyżywić koty. Mięso chimer i niedźwiedzi z okolicy jest podstawą pracy przy Frostsaber Rock.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4970.html",
    },
    [5054] = { -- Ursius of the Shardtooth
        description = "Ursius jest niedźwiedziem, którego Storm uważa za samodzielnego myśliwego. Przewaga śmiałka polega na zrozumieniu, że na stokach zwierzyna również kogoś tropi.",
    },
    [5055] = { -- Brumeran of the Chillwind
        description = "Brumeran potrafi niemal bezszelestnie przelecieć nad południowym śniegiem. Storm przypomina, że wdzięk chimery łatwo pomylić z łagodnością.",
    },
    [5056] = { -- Shy-Rotam
        description = "Shy-Rotam przewodzi kotom przy Frostsaber Rock. Dla Storma starcie z matriarchinią jest próbą mierzenia się z kimś więcej niż samotnym drapieżnikiem.",
    },
    [5057] = { -- Past Endeavors
        description = "Storm uznał twoje próby i chce podzielić się tym sądem z Melorem. Znak wraca do Thunder Bluff, skąd pamiętają twoje wcześniejsze polowania.",
    },
    [5063] = { -- Cap of the Scarlet Savant
        description = "Rzemieślnik potrzebuje wyjątkowo dobrze zachowanej skóry na czapkę przeznaczoną dla maga. Umiejętność połączenia jej z resztą składników jest częścią ceny.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5063.html",
    },
    [5067] = { -- Leggings of Arcana
        description = "Pomysł nasączenia spodni magiczną mocą jest od dawna znany. Wykonawca uważa, że godny rezultat zależy od zebrania właściwych rzeczy naraz.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5067.html",
    },
    [5068] = { -- Breastplate of Bloodthirst
        description = "Według opowieści podobny napierśnik miała kiedyś Garona. Zlecenie opiera się na próbie odtworzenia dzieła, które uchodzi za niemal niepowtarzalne.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5068.html",
    },
    [5082] = { -- Threat of the Winterfall
        description = "Donova przybyła zbadać dziwne właściwości wody, a Winterfall zaczęli zagrażać jej pracy. Rozpoznanie ich obozu daje pierwszą okazję zająć się obydwoma problemami.",
    },
    [5083] = { -- Winterfall Firewater
        description = "W butelce furbolga zostało kilka zielonych kropli. Donova może porównać płyn z tym, co widziała przy badaniu źródeł.",
    },
    [5084] = { -- Falling to Corruption
        description = "Zieleń mikstury przypomina Donovie osad z Felwood. Dostrzegła też biegaczy korzystających z Timbermaw, dlatego wysyła cię po trop do Deadwood.",
    },
    [5085] = { -- Mystery Goo
        description = "Zawartość kotła przypomina płyn z butelki Winterfall. Donova powinna wiedzieć, że po drugiej stronie tunelu znalazło się coś tak podobnego.",
    },
    [5086] = { -- Toxic Horrors
        description = "Próbka wydaje się skażona, ale Donova potrzebuje punktu odniesienia. Krople z Toxic Horrors pozwolą porównać oba płyny.",
    },
    [5087] = { -- Winterfall Runners
        description = "W połączeniu z wodą ze źródeł substancja zachowuje działanie bez pierwotnej toksyczności. Donova chce przeciąć drogę, którą Winterfall dostają następne porcje.",
    },
    [5121] = { -- High Chief Winterfall
        description = "Donova nadal nie wie, co skłoniło Winterfall do picia mieszanki. Wstrzymanie jej dystrybucji wymaga teraz uderzenia w przywódcę klanu.",
    },
    [5123] = { -- The Final Piece
        description = "Wodzowski dziennik jest obszerny, ale trudno odczytać jego niezgrabne pismo. Sam rozmiar notatek daje nadzieję, że ktoś zapisał więcej niż sposób przygotowania mikstury.",
    },
    [5124] = { -- Fiery Plate Gauntlets
        description = "Malyfous chętnie odkupi zapomniane plany, ale widzi też okazję do pracy w swoim fachu. Z właściwym metalem i ogniem może spróbować je wykonać.",
    },
    [5126] = { -- Lorax's Tale
        description = "Przy śnieżnej drodze satyr mówi do siebie, zamiast ruszać do ataku. Rozmowa pozwala się dowiedzieć, co sprowadziło Loraxa w okolice Winterspring.",
    },
    [5128] = { -- Words of the High Chief
        description = "Donova odsyła z nieczytelnym dziennikiem do Keleka. W Felwood może się znaleźć ktoś, kto rozpozna język i wyjaśni, dlaczego Winterfall potrzebowali mikstury.",
    },
    [5161] = { -- Wrath of the Blue Flight
        description = "Haleh chce powstrzymać działania czarnego stada, ale Blackrock chroni Nefariana. Rozmowa z nią otwiera drogę do wyprawy pod górę z polecenia błękitnych smoków.",
    },
    [5163] = { -- Are We There, Yeti?
        description = "Umi uprzedziła przyjaciół, że dostaną niespodziankę. Skonstruowany yeti ma zaprezentować wynalazek w praktyce, z dala od jej pracowni.",
    },
    [5201] = { -- Winterfall Intrusion
        description = "Rivern widzi w Winterfall coraz poważniejszy kłopot dla swoich podopiecznych. Dotychczas sam trzymał się z boku, ale szamani klanu utrudniają pracę nawet przy Frostsaber Rock.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5201.html",
    },
    [5244] = { -- The Ruins of Kel'Theril
        description = "Wynd pamięta opowieść o Highborne związanych z Kel’Theril po nieudanym rytuale. Jaron może wskazać, czego duchy nadal szukają w miejscu katastrofy.",
    },
    [5245] = { -- Troubled Spirits of Kel'Theril
        description = "Duchy nadal wracają do kawałków reliktu, który je zgubił. Kilof Jarona pomaga wydobyć fragmenty bez korzystania z metod ich dawnych właścicieli.",
    },
    [5252] = { -- Remorseful Highborne
        description = "Ten duch potrafi przyznać, że kradzież kryształu była błędem. Chce przerwać krążenie reliktu wśród ruin, powierzając dalsze decyzje Wynd.",
    },
    [5253] = { -- The Crystal of Zin-Malor
        description = "Świątynia, w której był kryształ, leży w gruzach. Wynd szuka mu więc opiekuna w Darnassus, gdzie może zostać przyjęty jako rzecz, której kolejna kradzież przyniosłaby kłopoty.",
    },
    [5981] = { -- Rampaging Giants
        description = "U Riverna polowanie na olbrzymy ma dawny precedens. Według miejscowej historii Tyrande ocaliła przed nimi królową kotów, od czego zaczęła się ich więź z nocnymi elfami.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5981.html",
    },
    [6028] = { -- The Everlook Report
        description = "Gregor reprezentuje Argent Dawn przy władzach Everlook. Po stronie Przymierza meldunek o tej placówce trafia do Pureheart w Chillwind Camp.",
    },
    [6029] = { -- The Everlook Report
        description = "W przypadku Hordy raport z Everlook bierze Garush przy Bulwark. Argent Dawn utrzymuje w ten sposób kontakt z posterunkiem po zachodniej stronie zagrożonych ziem.",
    },
    [6030] = { -- Duke Nicholas Zverenhoff
        description = "Umbranse przekazał Argent Dawn opracowanie o rozmowach z duchami. Gregor nie ufa wartości rękopisu, ale ostateczną ocenę zostawia księciu w Light’s Hope.",
    },
    [6603] = { -- Trouble in Winterspring!
        description = "Meggi słyszała o kłopotach poza Everlook i odsyła do badaczki źródeł. Donova ma lepszy widok na sytuację na zachodnich stokach.",
    },
    [6604] = { -- Enraged Wildkin
        description = "Harlo widział, co zostało z obozu po napadzie wildkinów. Kieruje cię do ocalałego w Starfall Village, byś usłyszał, czego sam nie mógł zobaczyć.",
    },
    [6605] = { -- A Strange One
        description = "W drodze przez Felwood Harlo spotkał Winnę Hazzard. Kobieta w Bloodvenom Post ma własny plan, który zaintrygował go podczas przejazdu.",
    },
    [6606] = { -- A Little Luck
        description = "Harlo uważa, że czasem wystarczy drobna przewaga. W Everlook zna szamankę, która rozumie szczęście znacznie bardziej dosłownie.",
    },
    [8471] = { -- Winterfall Ritual Totem
        description = "Rytualny przedmiot wygląda zwyczajnie, lecz budzi niepokój. W tunelu Timbermaw znajdzie się ktoś, kto odczyta, co oznacza dla ich krewnych.",
    },
    [8798] = { -- A Yeti of Your Own
        description = "Po pokazach z mechanicznym yeti Umi może podzielić się metodą wykonania spokojniejszej wersji. Szczegóły receptury kieruje do innych inżynierów.",
        source = "https://legacyofwarcraft.com/db/forever/quest/8798.html",
    },
    [9266] = { -- Making Amends
        description = "Everlook pozwala próbować odkupić wcześniejsze szkody wyrządzone Kartelowi. Na mrozie goblinom zawsze przyda się materiał na ogrzanie własnych ludzi.",
    },
    [84146] = { -- Red Bag Blues
        description = "Nami straciła cenne narzędzia do pracy z optyką podczas lotu nad Burning Steppes. Odzyskanie torby daje jej powód, żeby oddać poszukiwaną książkę.",
    },
    [84212] = { -- Bookin' it Back
        description = "Nami wydaje wreszcie książkę. Od tej chwili zadanie prowadzi z powrotem do laboratorium D.E.L.T.A., w którym czeka Jurgens.",
    },
    [84384] = { -- Demonic Deceptions
        description = "Loa ostrzegają o sile zbierającej się w miejscu, gdzie poległ Mannoroth. Ktoś sięga w Ashenvale po to, co z demona zostało.",
        source = "https://legacyofwarcraft.com/db/forever/quest/84384.html",
    },
    [84495] = { -- Fiery Plate Gauntlets
        description = "Plany zainteresowały Malyfousa wystarczająco, by wziąć się do pracy. W tym zapisie rzemieślnik również chce sporządzić rękawice z dostarczonego mu materiału.",
        source = "https://legacyofwarcraft.com/db/forever/quest/84495.html",
    },
    [92859] = { -- Shroud of the Winter Wilds
        description = "Evie próbuje znaleźć obejście problemu demonów w Darkwhisper Gorge. Myśli o miksturze z futra i piór zwierząt, które same umieją zniknąć w zimowym otoczeniu.",
    },
    [95570] = { -- Cleansing the Corruption
        description = "Zleceniodawca mówi wprost, że twoja dotychczasowa pomoc przyspieszyła skażenie. Powód, dla którego wcześniej cię potrzebował, właśnie staje się jasny.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95570.html",
    },
    [96265] = { -- Secret of the Barrow Deeps
        description = "Rozbite kawałki po złożeniu znów zawierają niepokojącą moc. Thera może rozpoznać, które zabezpieczenia Watchers mają z tym związek.",
    },
    [96266] = { -- Secret of the Barrow Deeps
        description = "Korupcja wypaczyła zabezpieczenia więzienia Vord’anaar. Watchers muszą znaleźć sposób wejścia przez własne zaklęcia ochronne, zanim ruszą do dawnego podziemia.",
        source = "https://legacyofwarcraft.com/db/forever/quest/96266.html",
    },
    [97235] = { -- A Ring of Gems
        description = "Jedna z osób tworzących wyposażenie dla Watchers słyszała o twojej pomocy w podziemiach. Zamówienie na pierścienie daje okazję, by takie wzmocnienie trafiło również do ciebie.",
        source = "https://legacyofwarcraft.com/db/forever/quest/97235.html",
    },
    [97252] = { -- Secret of the Barrow Deeps
        description = "Gotowe narzędzie pozwoli Watchers dostać się do Vord’anaar. Dla nich wyprawa jest konfrontacją z dawnymi siostrami, które straciły pod wpływem skażenia.",
        source = "https://legacyofwarcraft.com/db/forever/quest/97252.html",
    },
    [97264] = { -- Shardtooth Pulling
        description = "Niedźwiedzie walczą o pożywienie i coraz częściej napadają na ludzi Sarny. Najstarsze Shardtooth są dla tego obozu pierwszym zagrożeniem, któremu chce się przeciwstawić.",
    },
    [97266] = { -- First One's Free
        description = "Pierwszy zaklęty klejnot Nelanny stanowi część nagród Watchers za zdobyte u nich zaufanie. Kolejne przysługi mogą dotyczyć wyposażenia, w którym da się go osadzić.",
        source = "https://legacyofwarcraft.com/db/forever/quest/97266.html",
    },
    [97403] = { -- Two-Headed Ravagers
        description = "Rilan musi dzielić odsłoniętą polanę z wygłodzonymi chimerami. Gdy śnieżyce przerywają wyprawy, te same dwugłowe bestie podchodzą jeszcze bliżej.",
    },
    [97404] = { -- Too Bad to Bear
        description = "Sarna zna dwie stare matki stada, które dawno odchowały potomstwo. Kuroma i Kamuro podchodzą teraz do ludzi dość często, żeby obie stały się celem polowania.",
    },
    [98462] = { -- Shroud of the Winter Wilds
        description = "Evie może przygotować kolejną porcję mikstury maskującej zapach i obecność podróżnika. W tym wariancie przychodzisz po ponowny zapas, gdy składniki masz już zebrane.",
        source = "https://legacyofwarcraft.com/db/forever/quest/98462.html",
    },

    -- Shen'dralas
    [92841] = { -- Valley of Bones
        description = "Warug uznał, że Magram mogą ci wreszcie pokazać swoje odkrycie. Szczegóły zna Orgrul na południowym krańcu wioski i to on zdecyduje, ile ci powiedzieć.",
    },
    [92844] = { -- Mountain of Bones
        description = "Energia nekromantyczna nadała kościom w dolinie nową wartość. Orgrul chce przygotować materiał do prób wskrzeszania, żeby Magram mogli postawić obok wojowników własnych nekromantów.",
    },
    [92846] = { -- Outcast Necromancers
        description = "Część Gelkis ruszyła tropem Magram do doliny i zaczęła badać tę samą magię. Orgrul widzi w przybyszach konkurencję, niezależnie od tego, jakie mieli plany.",
    },
    [92847] = { -- Corrupting Tears
        description = "Kostury wygnańców zawierają kryształy podobne do łez skradzionych wcześniej dla Waruga. Orgrul chce skopiować ich pomysł, łącząc kryształy z drewnem przeklętych drzew.",
    },
    [92873] = { -- Proof of Concept
        description = "Z kości udało się złożyć dwa szkielety. Orgrul daje ci nowy kostur i chce się przekonać, czy za jego pomocą kości rzeczywiście przejmą dość magii, by się poruszyć.",
    },
    [92893] = { -- No Mercy for the Weak
        description = "Magram trzymają w dolinie jeńców Gelkis. Orgrul widział w nich pokarm dla robaków, a teraz wysyła cię, żeby pozbyć się więźniów.",
    },
    [92894] = { -- Bone Raising
        description = "Spod ziemi wystają szkielety, których Gelkis nie zdołali podnieść. Orgrul chce użyć udoskonalonego kostura, żeby dokończyć ich pracę i dać Magram kolejne posiłki.",
        tip = "Na południu Valley of Bones wypatruj dłoni szkieletów wystających z ziemi. Użyj otrzymanego Enhanced Necromancy Staff i nałóż okrąg celowania na takie kości. Pokonaj szkielety, które po przywołaniu atakują. Zaliczasz łącznie dziesięć przywołań lub walk.",
    },
    [92914] = { -- Strange Pylons
        description = "Pęknięty kryształ wciąż cicho wibruje, mimo że moc niemal z niego uszła. Inne pylony mogą wyjaśnić, po co elfy ustawiły te urządzenia pośród ruin.",
    },
    [93016] = { -- A Brief History Lesson
        description = "Po uruchomieniu pylonów zmieniło się niebo nad krainą. Mordent widzi, że najwyższy czas wyjaśnić, do czego służą kryształy i czemu tyle zależy od ich działania.",
    },
    [93034] = { -- Valley of Bones
        description = "Zwiad Gelkis wrócił z wieścią o ruchach Magram w przeklętej dolinie. Uthek wysyła cię do Nerlokha, żeby ustalić, co rywale znaleźli między kośćmi.",
    },
    [93035] = { -- Ravaging Ravagers
        description = "Nerlokh zwraca uwagę na dwie nogi szkieletów. To ślad, że Magram podnoszą szczątki dawnych mieszkańców doliny, starsze od obecności centaurów w Desolace.",
    },
    [93037] = { -- Outing Outcasts
        description = "Nerlokh widział wśród nekromantów kogoś, kogo podejrzewa o związki z własnym klanem. Zanim powie to głośno, chce pokazać dowód, który rozpoznają inni Gelkis.",
    },
    [93041] = { -- Facing the Truth
        description = "Uthek powinna poznać sprawę, zanim wiadomość rozchodzi się po wiosce. Nerlokh posyła jej szatę i czaszkę, które pokazują zarówno tożsamość wygnańców, jak i ich zajęcie.",
    },
    [93058] = { -- Saving Our Own
        description = "Nerlokh widział więźniów po krótkim starciu między nekromantami. Dzięki temu wie, że część zaginionych Gelkis trzeba odbić z niewoli, bo nigdy świadomie nie dołączyli do wygnańców.",
    },
    [93062] = { -- Bone Burying
        description = "Nerlokh rozpoznaje kostur Uthek i chce wykorzystać jego zdolność do rozpraszania magii. Możesz położyć kres nieudanym próbom, zanim kolejny nekromanta zajmie się uwięzionymi szkieletami.",
        tip = "W Valley of Bones szukaj dłoni szkieletów wystających z ziemi. Użyj Uthek’s Draenethyst Staff i ustaw okrąg celowania nad kośćmi. Uwolnij w ten sposób osiem Haggard Bones.",
    },
    [93066] = { -- Bristleback Retreat
        description = "Orgrul przygotowuje przejście w stronę lasu. Dzikoludy Bristleback zdążyły po drodze przejąć przedmiot ze świątyni, więc Magram chcą sprawdzić, ile daje im to przewagi.",
    },
    [93072] = { -- Long-Term Solutions
        description = "Hagiak uważa obóz wygnańców za zagrożenie dla przyczółka Magram. Wysyła cię przeciw kilku grupom naraz, by uderzyć w zwiad, wojowników i nekromantów.",
    },
    [93122] = { -- Checking Things Out
        description = "Nerlokh chce sprawdzić, ile sił Magram naprawdę zostawili na miejscu. Położenie straży i los ich chana interesują go teraz bardziej niż pierwsze doniesienia z wejścia do doliny.",
    },
    [93125] = { -- Going Home
        description = "Rokren przyszedł do kryjówki po obietnicy bezpieczeństwa. Widząc, jak jego współplemieńcy szukają przychylności Magram za pomocą nekromancji, chce się stąd wydostać.",
    },
    [93129] = { -- Threat of Starvation
        description = "Hagiak zauważył, że w obozie wygnańców są zapasy przydatne jego ludziom. Chce, żeby wyprawa przeciw nekromantom nakarmiła też tych, którzy utrzymują nowy przyczółek.",
    },
    [93188] = { -- Return to Orgrul
        description = "Hagiak uważa przyczółek za zabezpieczony. Meldunek dla Orgrula ma pokazać, że po przybyciu posiłków klan będzie mógł myśleć o zajęciu obozowiska wygnańców.",
    },
    [93341] = { -- Forlorn Gardens
        description = "Mithera powierzyła opiekę nad ogrodem drzewcom stworzonym dzięki naszyjnikowi od córki. Teraz chce wiedzieć, co zostało z jej pracy i z magii ukrytej w podarunku.",
    },
    [93362] = { -- What They've Done to My Peonies
        description = "Rośliny w ogrodzie cierpią i atakują przybyszów. Mithera prosi o oszczędzenie im dalszych mąk i nie chce słyszeć więcej o tym, jak mocno je wypaczono.",
    },
    [93394] = { -- Meeting the Magister
        description = "Mordent kieruje cię do starego znajomego po wejściu do świątyni. Kirandis zna sprawy Shen’dralar od środka i może okazać się bardziej rozmowny od swoich sąsiadów.",
    },
    [93450] = { -- Phantasmal Problems
        description = "Vindael umarł, zanim dokończył ostrze na kowadle. Duch potrzebuje kogoś, kto przeniesie stary miecz na jego stronę, żeby znowu mógł się zabrać za robotę.",
        tip = "Najpierw podnieś Unfinished Masterwork Sword z kowadła obok Vindaela. Ostrze zmieni się w Phantasmal Blade po śmierci postaci. Wskrześ się i oddaj miecz Vindaelowi.",
    },
    [93451] = { -- Phantasmal Problems
        description = "Ktoś już zgodził się pomóc Vindaelowi, po czym zniknął wraz z niedokończonym mieczem. Duch prosi o odzyskanie ostrza.",
    },
    [93546] = { -- Spectral Iron Ore
        description = "Kowadło wreszcie znów służy Vindaelowi do pracy. Po wiekach przerwy brakuje mu żelaza, które może obrabiać jako duch.",
    },
    [93568] = { -- Partially Digested Collar
        description = "Starannie uszyta obroża przetrwała w brzuchu stworzenia. Napis przypomina elfie pismo, ale dopiero ktoś, kto znał właściciela, nada przedmiotowi znaczenie.",
        tip = "Użyj Partially Digested Collar w plecaku, żeby przyjąć zadanie. Zanieś obrożę Liranne w Shen’dralas.",
    },
    [93574] = { -- Corpsefeeder's Carapace
        description = "Ogromny robak zostawił pokaźny kawał pancerza. Z wyglądu to trofeum, które może zainteresować miejscowych myśliwych lub zbieraczy.",
    },
    [93594] = { -- Word of the Woods
        description = "Mithera pamięta drzewca, który za dnia pielęgnował kwiaty, a w nocy służył za schronienie małym stworzeniom. Jeśli ktoś ocalał w ogrodzie, jej zdaniem mógł to być właśnie Woodwyrd.",
    },
    [93601] = { -- Passing the Blame
        description = "Woodwyrd twierdzi, że widział Bristleback odchodzących z podarunkiem Mithery. Chce, żebyś poszukał odpowiedzi wśród dzikoludów, obwiniając ich za los ogrodu.",
    },
    [93606] = { -- Not on Squealing Terms
        description = "Kog’thug widzi, że spór o kradziony naszyjnik poróżnił go z Quolgą. Prosi o podarunek, który pozwoli zacząć rozmowę z tkaczką cierni.",
    },
    [93609] = { -- Forlorn Necklace
        description = "W odzyskanym naszyjniku nie ma już dawnej mocy. Dla Mithery nadal może mieć znaczenie jako pamiątka od córki i odpowiedź na pytanie, co spotkało ogród.",
    },
    [93644] = { -- Tattered Journal
        description = "Z przemoczonego dziennika trudno odczytać całe słowa. Nazwisko Evenshade daje trop do kogoś, kto może przywrócić zapiskom sens.",
        tip = "Oddaj zniszczony dziennik Mordentowi Evenshade. Osobne Journal Entries z łupów w okolicy wkładaj do dziennika przy postaci Mordenta. Kliknij leżący tam dziennik, żeby dodawać strony.",
    },
    [96010] = { -- Fragments of the Pylons
        description = "Po uszkodzeniu dwóch pylonów ich fragmenty trafiły w ręce rywalizujących klanów. Mordent potrzebuje części z obu osad, choć sam wie o wojnie centaurów niewiele.",
    },
    [96018] = { -- Powering the Pylons
        description = "Świetliste drobiny unoszą się po krainie od uszkodzenia pylonów. Mordent chce zebrać uchodzącą moc za pomocą sita ze świątyni i wrócić z nią do urządzeń.",
        tip = "Zabierz Mana Sieve z górnej kondygnacji świątyni, około 46.2, 78.0. Mając sito, łap niebieskie kule wylatujące z Unstable Mana Rifts, wchodząc w nie. Zbierz osiem Coalesced Mana Crystals. Oba pylony potrzebują po cztery kryształy.",
    },
    [96060] = { -- Tempered Expectations
        description = "Vindael umiał używać broni, którą sam kuł. Jako duch chce zobaczyć, ile odzyskane ostrze może zdziałać przeciw żywym stworzeniom, zanim uzna swoją pracę za skończoną.",
    },
    [99257] = { -- A Heart of Crystal
        description = "Biraxas obawia się, że ostatni strażnicy pylonów w końcu zgasną. Serce jednego z nich może podpowiedzieć, czy nadal da się stworzyć następnych.",
    },
    [99258] = { -- Mana Mania
        description = "Historyk chce sprawdzić, ile wolnej many pozostało w Shen’dralas. Próba z sercem strażnika ma wyjaśnić, czy szczelina wystarczy do powołania nowego żywiołaka.",
        tip = "Użyj Depleted Crystal Heart na Unstable Mana Rift, żeby przywołać Nascent Pylon Protector. Pokonaj go i zabierz dowód do Historian Biraxasa w świątyni.",
    },

    -- Wetlands
    [275] = { -- Blisters on the Land
        description = "Rethiel widzi w Fen Creepers objaw choroby mokradeł. Ich pojawienie się mówi mu, że coś zaburzyło równowagę, choć przyczyny na razie nie zna.",
    },
    [276] = { -- Tramping Paws
        description = "Rethiel pamięta, że przez lata znosił obecność Mosshide. Teraz gnolle się rozrosły, depczą rośliny i zbyt szybko wycinają drzewa.",
    },
    [277] = { -- Fire Taboo
        description = "Gnolle palą drewnem z okolicznych drzew, a Rethiel odczuwa każde takie cięcie. Zabierając im krzemienie, próbuje pozbawić Mosshide sposobu na rozpalanie ognisk.",
    },
    [279] = { -- Claws from the Deep
        description = "Bluegill wychodzą z głębin i zakładają osady wzdłuż brzegu. Boran chce chronić rybaków i kupców, którzy padają ofiarą najazdów prowadzonych przez Gobblera.",
    },
    [281] = { -- Reclaiming Goods
        description = "Murloki zaatakowały kupiecki statek Blind Princess i wciągnęły część ładunku do wody. Boranowi zależy szczególnie na figurce, którą mogły ukryć w nadmorskich chatach.",
    },
    [284] = { -- The Search Continues
        description = "Pierwsze obozowisko murloków nie kryje figurki. Śladu ładunku z Blind Princess trzeba szukać w kolejnych chatach przy brzegu.",
    },
    [285] = { -- Search More Hovels
        description = "Druga grupa murloczych chat także nie daje odpowiedzi. Szukanie ocalałego ładunku prowadzi dalej na północ, do następnych schowków Bluegill.",
    },
    [286] = { -- Return the Statuette
        description = "W beczce ukryto srebrzystą postać młodego paladyna z uniesionym młotem. Boran może teraz potwierdzić, że to poszukiwana figurka z Blind Princess.",
    },
    [288] = { -- The Third Fleet
        description = "Fitzsimmons pływał w Trzeciej Flocie Kul Tiras. Pamięta czerwone smoki użyte przez orków i chce się napić, zanim opowie, co tamtego dnia stało się z jego ludźmi.",
    },
    [289] = { -- The Cursed Crew
        description = "Fitzsimmons jako jedyny z całej floty ocalał z ataku smoków. Opowiada, że załogi wraków wciąż krążą po wybrzeżu, przywiązane do niego przez skarb schowany na pokładzie.",
    },
    [290] = { -- Lifting the Curse
        description = "Fitzsimmons podejrzewa, że oczyszczenie znaleziska da odpocząć załodze. Skrzynia na Intrepid pozostaje zamknięta, a klucz ma jego poległy kapitan.",
    },
    [292] = { -- The Eye of Paleth
        description = "W zamkniętej skrzyni bije światło poczerniałego Oka Paletha. Symbol wskazuje przedmiot, o którym opowiadał Fitzsimmons, a Glorin może znać sposób na jego oczyszczenie.",
    },
    [293] = { -- Cleansing the Eye
        description = "Glorin rozpoznaje pracę ludzkich kapłanów, ale sam nie potrafi zdjąć klątwy. Sprawa zatopionej floty prowadzi do katedry w Stormwind.",
    },
    [294] = { -- Ormer's Revenge
        description = "Zespół Ormera odsłonił kości podczas wykopalisk, gdzie wkrótce pojawiły się raptory. Badacz chce pomścić ludzi, którzy zginęli podczas ataku.",
    },
    [295] = { -- Ormer's Revenge
        description = "Ormer wciąż widzi drapieżniki tuż pod obozem. Drugie uderzenie ma usunąć silniejsze Scytheclaw i Razormaw, które wypchnęły badaczy z wykopu.",
    },
    [296] = { -- Ormer's Revenge
        description = "W trakcie walk Ormer wypatrzył wyjątkowo dużego raptora. Podejrzewa, że Sarltooth ściągnął pozostałe bestie na wykopaliska.",
    },
    [299] = { -- Uncovering the Past
        description = "Whelgar odczytał wzmianki o boskim planie i złowrogiej przepowiedni. Żeby zrozumieć sens tablicy Goaz, musi odzyskać cztery na razie brakujące fragmenty.",
    },
    [303] = { -- The Dark Iron War
        description = "Kiedy wielu krasnoludów walczy pod sztandarami Przymierza daleko od domu, Dark Iron zajmują ich własne ziemie. Motley chce odeprzeć żołnierzy, którzy umocnili się wokół Dun Modr.",
    },
    [304] = { -- A Grim Task
        description = "Longbraid stracił brata przy zniszczeniu mostu i wielu ludzi w bitwie o Dun Modr. Kieruje gniew na Balgarasa, jednego z odpowiedzialnych za napaść.",
    },
    [305] = { -- In Search of the Excavation Team
        description = "Odkąd Merrin dołączyła do wykopalisk, Tarrel dostawał od niej listy co tydzień. Kiedy korespondencja ustała, poprosił o sprawdzenie, co stało się z jej ekipą.",
    },
    [306] = { -- In Search of the Excavation Team
        description = "Merrin przeżyła napad, choć nie mogła wysłać wieści z obozu. Jej list do Tarrela ma wyjaśnić ciszę i uspokoić go po tygodniu bez wiadomości.",
    },
    [455] = { -- The Algaz Gauntlet
        description = "Dragonmaw rozszerzyli wpływy z Wetlands na Dun Algaz. Rockgar chce utrzymać przejście otwarte, bo bez niego Loch Modan może utracić drogę do Menethil.",
    },
    [463] = { -- The Greenwarden
        description = "Fitzsimmons przestrzega przed szukaniem Greenwardena. Wie jednak, gdzie można spotkać tajemniczego opiekuna w głębi mokradeł.",
    },
    [464] = { -- War Banners
        description = "Niedobitki Dragonmaw po przegranej wojnie znów zbierają siły w Wetlands. Stoutfist przyjmuje ich sztandary jako dowód, że można jeszcze powstrzymać odbudowę klanu.",
    },
    [465] = { -- Nek'rosh's Gambit
        description = "Stoutfist dowiedział się o katapultach Nek’rosha. Gdy wojsko trzyma przejście w Dun Algaz, ktoś musi powstrzymać ostrzał, zanim orkowie sięgną Menethil.",
    },
    [468] = { -- Report to Mountaineer Rockgar
        description = "Kadrell słyszał o wyprawie przez Dun Algaz. Rockgar zbiera ochotników do pomocy przy drodze prowadzącej z Loch Modan w stronę Wetlands.",
    },
    [469] = { -- Daily Delivery
        description = "Einar wysyła zdobyte skóry do Menethil, gdzie przerabia je James Halloran. Dla myśliwego to zwykła dostawa, na której opiera się handel portu.",
    },
    [470] = { -- Digging Through the Ooze
        description = "Szlam zaatakował Sidę, gdy odwiedzała grób Ironbearda. Rzuciła w niego torbą, która zamiast odstraszyć stwora zniknęła w jego ciele.",
    },
    [471] = { -- Apprentice's Duties
        description = "Uczeń Hallorana nie wrócił z polowania na wielkie krokoliski. Garbarz po odnalezieniu śladu jego losu nadal próbuje zdobyć skóry dla warsztatu.",
    },
    [472] = { -- Fall of Dun Modr
        description = "Dark Iron uderzyli na Dun Modr, zanim regiment zdołał się przegrupować po wybuchu na moście. Ranny Harlo posyła cię do Longbraida po dalsze wieści.",
    },
    [473] = { -- Report to Captain Stoutfist
        description = "Valstag rozumie już, że ruchy Dragonmaw sięgają dalej niż Dun Algaz. Odsyła ochotników do Stoutfista, który koordynuje dalsze działania w porcie.",
    },
    [474] = { -- Defeat Nek'rosh
        description = "Spalenie katapult ograniczyło możliwość oblężenia Menethil. Teraz można uderzyć w Nek’rosha, który zamierzał wykorzystać maszyny przeciw miastu.",
    },
    [484] = { -- Young Crocolisk Skins
        description = "Przez Menethil przechodzą wysyłki skór do portów na całym świecie. Halloran przyjmuje też skóry od młodych krokolisków, by uzupełnić dostawę od Einara.",
    },
    [631] = { -- The Thandol Span
        description = "Po wybuchu na Thandol Span nie wiadomo, kto z obrońców przeżył. Rhag chce, żeby najpierw ustalić los starego Rustlocke’a.",
    },
    [632] = { -- The Thandol Span
        description = "Przy ciele Rustlocke’a leży pergamin. Zawarte w nim wiadomości mogą pomóc Rhagowi ustalić, kto odpowiadał za zasadzkę.",
    },
    [633] = { -- The Thandol Span
        description = "Dokument znaleziony przy Rustlocke’u wskazuje na Kam Deepfury’ego. Rhag próbuje pokrzyżować kolejny ruch jego ludzi przez zniszczenie zapasu ładunków.",
    },
    [634] = { -- Plea to the Alliance
        description = "W oczekiwaniu na żołnierzy Ironforge Rhag szuka pomocy za Thandol Span. Nials z Refuge Pointe w Arathi może wesprzeć obrońców Dun Modr.",
    },
    [647] = { -- MacKreel's Moonshine
        description = "MacKreel przesadził z własnym bimbrem podczas warty. Wysyła próbkę do piwowara Bilgera, zanim Longbraid usłyszy, dlaczego jego strażnik zasnął.",
    },
    [943] = { -- The Absent Minded Prospector
        description = "Flagongut podejrzewa, że kamień z Relu jest kluczem do tajemnicy skamieniałości. Oryginał trzyma teraz Whelgar na wykopaliskach i oba znaleziska trzeba ze sobą zestawić.",
    },
    [1132] = { -- Fiora Longears
        description = "Red Jack z nostalgią myśli o morzu i cieszy się, że możesz ruszyć dalej. Odsyła cię do Fiorii w Theramore, która wie więcej o wyprawie na Kalimdor.",
    },
    [1302] = { -- James Hyal
        description = "Vincent stracił kontakt z bratem, gdy James wyruszył za Jainą. Słyszał, że po walkach brat chciał prowadzić gospodę, a o jego los może zapytać urzędnika w Theramore.",
    },
    [87318] = { -- Hearts of the Lost
        description = "Comar uciekła Dark Iron na Thandol Span, ale straciła z oczu Essene. Każdy ślad pomoże zawęzić poszukiwania po obu stronach uszkodzonej przeprawy.",
        source = "https://legacyofwarcraft.com/db/forever/quest/87318.html",
    },
    [87491] = { -- Spark of Freedom
        description = "Dark Iron zamknęli wezwanego żywiołaka ognia we własnym obozie. Chce się uwolnić i przy okazji rozniecić ogień wśród swoich strażników.",
    },
    [88756] = { -- Bring Back a Bang
        description = "Obozy Dark Iron na Direforge Hill przechowują materiały ukradzione z budowy. Ashlan chce je odzyskać, zanim jego sprzęt zostanie wykorzystany przez przeciwnika.",
    },
    [88757] = { -- Accessories of the Lost
        description = "Essene uszła krasnoludom, porzucając bukłak, księgę zaklęć i naszyjnik. Odzyskanie tych rzeczy da jej szansę wyruszyć spod mostu z własnym wyposażeniem.",
        source = "https://legacyofwarcraft.com/db/forever/quest/88757.html",
    },
    [88758] = { -- Sentiments of the Lost
        description = "Essene pakuje odzyskane rzeczy i chce uspokoić osobę, z którą rozdzieliła się na moście. Kartka do Comar ma powiedzieć jej, że Essene żyje i wkrótce wróci.",
        source = "https://legacyofwarcraft.com/db/forever/quest/88758.html",
    },
    [97171] = { -- Your First Horse
        description = "Unger prezentuje konie wywodzące się z hodowli Lordaeronu i miejscowych stad. Na pierwszą wyprawę masz do wyboru cztery wierzchowce, w tym czarnego ogiera.",
        source = "https://legacyofwarcraft.com/db/forever/quest/97171.html",
    },
    [98072] = { -- Crocs of the Sky
        description = "Halloran zarabia na krokoliskach, ale widzi większą okazję w szkarłatnych łuskach. Chce sprawdzić, jakie zainteresowanie w porcie wzbudzą łuski od młodych smoków.",
    },
    [98166] = { -- Your First Horse
        description = "Przed wyborem pierwszego konia hodowca opowiada, skąd pochodzą jego stada. Wśród zaprezentowanych wierzchowców zwraca uwagę na ich spokój w obliczu zagrożenia.",
        source = "https://legacyofwarcraft.com/db/forever/quest/98166.html",
    },
    [98189] = { -- Return the Statuette
        description = "Boran rozpoznaje rzeźbę, ale to Stoutfist miał pokwitować odbiór dostawy. Uratowana część ładunku wreszcie trafia pod właściwy adres w Menethil Keep.",
    },
    [98197] = { -- Spoils of War
        description = "Valstag wspomina, jak Stara Horda użyła portu jako bazy do najazdu na Hillsbrad i budowała flotę z surowców Khaz Modan. Pozostałe zapasy mają dziś posłużyć obronie Menethil przed Dragonmaw.",
    },
    [98208] = { -- Bloom of the Heavens
        description = "Sylessa przypłynęła z Auberdine po kwiat ważny dla jej ludu. Nord’el zaginął przy katastrofie elfiego statku Flying Osprey niedaleko portu.",
    },
    [98209] = { -- Bloom of the Heavens
        description = "Ocalony Nord’el ma trafić do starszego w Auberdine. Sylessa prosi o jeszcze jedną przysługę i wskazuje łódź, która może szybko zawieźć cię do Darkshore.",
    },
    [98216] = { -- Understanding Our Present
        description = "Przekład Goaz Stone wspomina Starych Bogów i powiązanego z tablicą strażnika. Whelgar chce sprawdzić, czy zabranie zabytku do tej istoty wywoła odpowiedź.",
    },
    [98221] = { -- From the Ashes
        description = "Stoutfist przypomina flotę Dragonmaw, którą w Drugiej Wojnie przygotowano tu do ataku na Hillsbrad. Ze zniszczenia nowych planów w Angerfang chce zrobić pierwszy krok, by historia się nie powtórzyła.",
    },
    [98223] = { -- Old Habits
        description = "Z nadpalonej księgi zachowały się urywki rytuałów. Stoutfist może zbadać, czy to ślad zaklęć, na których Dragonmaw opierają swoje dawne i obecne działania.",
    },
    [98230] = { -- This Land Was Their Land
        description = "Po wojnie trzech młotów Wildhammer założyli w tych górach Grim Batol. Howin ma własne powody, by szukać prawdy o fortecy, która kiedyś do nich należała.",
    },
    [98240] = { -- Crimson Crate Delivery
        description = "Halloranowi udało się znaleźć odbiorcę łusek, zanim skończył je pakować. Howin na drodze pod Menethil czeka na pierwszą dostawę towaru z handlu smoczymi łuskami.",
    },
    [98245] = { -- Razormaw Needling
        description = "Przywrócenie krasnoludom tego, co Howin uważa za ich ziemię, wymaga przygotowań. Zęby Razormaw mają posłużyć mu w planie, który dopiero składa w całość.",
    },
    [98246] = { -- Trying Times
        description = "Gryfon Bassbeak ma przed wyprawą porządnie się najeść. Howin potrzebuje całych jaj, bo o powodzeniu planu może zdecydować humor jego wierzchowca.",
    },
    [98282] = { -- Alchemical Hazards
        description = "Caitlin szuka składnika, którego zwykli ludzie nie zdobędą bez ryzyka. Gruczoł z Thelgen Rock musi dotrzeć do niej w całości, żeby mogła zbadać jego zawartość.",
    },
    [98283] = { -- Carnage
        description = "Rethiel uważa, że raptory kiedyś pomagały utrzymać równowagę w mokradłach. Dziś ich stado terroryzuje własny przywódca, którego druid nazywa Carnage.",
    },
    [98291] = { -- Death to the Dragonmaw
        description = "Howin chce rozpoznać drogę do Grim Batol i sprawdzić, co Dragonmaw robią przy dawnej fortecy Wildhammer. Na początek prosi o walkę z trzema grupami orków na podejściu.",
    },
    [98293] = { -- Forced Disarmament
        description = "Dragonmaw gromadzą broń do wyposażenia większego oddziału. Stoutfist powinien zobaczyć przejęty zapas, żeby poznać skalę przygotowań do kolejnych działań klanu.",
    },
    [98297] = { -- Stopping the Cycle
        description = "Pancerz Bassbeaka wytrzymał lot próbny, podczas którego Howin zobaczył ujarzmione smocze istoty. Dla niego to znak, że Dragonmaw szukają sposobu na powrót do praktyk z dawnych wojen.",
    },
    [98310] = { -- Gleaning Our Future
        description = "Imiona na większych golemach pokrywają się z nazwami znalezionymi na tablicy. Whelgar chce sprawdzić, czy ich serca powiedzą mu więcej o przeznaczeniu tych strażników.",
    },
    [98459] = { -- A Lack of Virtue
        description = "Tom oskarża Barta o pozowanie na kapitana, choć uważa jego morskie wyprawy za popis. Do portu posyła cię z podarunkiem, którego Bart zapewne się nie spodziewa.",
    },
    [98461] = { -- Unrequited Love
        description = "Hollee pamięta, jak szybko Tarrel uczył się pracy przy wykopaliskach, gdy razem chodzili do szkoły. Do dawnego kolegi w Menethil chce wysłać wiadomość przy okazji twojej podróży.",
    },

    -- Dustwallow Marsh
    [1133] = { -- Journey to Astranaar
        description = "Fiora kieruje świeżo przybyłych z Menethil do Astranaar. Shindrell Swiftfire może znaleźć zastosowanie dla pomocy Przymierza w głębi Kalimdoru.",
    },
    [1135] = { -- Highperch Venom
        description = "Orkowie oswajają wiwerny jako wierzchowce, a Fiora ma na oku coś innego. Jad z Highperch bywa dla jej odbiorców cenniejszy od samego zwierzęcia.",
    },
    [1166] = { -- Overlord Mok'Morokk's Concern
        description = "Rexxar powierzył Mok’Morokkowi przywództwo Stonemaul. Po ucieczce przed smokami ogr każe ci wrócić do dawnego domu klanu po swój dobytek.",
    },
    [1168] = { -- Army of the Black Dragon
        description = "Tharg stracił żonę podczas najazdu czarnych smoków. Ma dość ucieczki zarządzonej przez Mok’Morokka i prosi o uderzenie w oddziały, które zajęły tereny klanu.",
    },
    [1169] = { -- Identifying the Brood
        description = "Kłótnia o przywództwo odciąga ogrów od sprawy smoków. Draz’Zilb chce zbadać serca i języki Firemane, żeby zrozumieć, z jakim pomiotem mają do czynienia.",
    },
    [1170] = { -- The Brood of Onyxia
        description = "Draz’Zilb nie pojmuje, po co córka Deathwinga przysłała swoje potomstwo na ziemie Stonemaul. Chce, żeby Mok’Morokk ustosunkował się do napaści.",
    },
    [1171] = { -- The Brood of Onyxia
        description = "Mok’Morokk uważa, że przenosiny do Brackenwall rozwiązały sprawę smoków. Draz’Zilb ma usłyszeć, że wódz zamierza zostać na miejscu.",
    },
    [1172] = { -- The Brood of Onyxia
        description = "Draz’Zilb spodziewa się, że Onyxia założyła legowisko w Wyrmbog. Wysyła cię po jej jaja, bo odzyskanie wioski Stonemaul będzie trudniejsze, dopóki okolica służy smokom za lęgowisko.",
    },
    [1173] = { -- Challenge Overlord Mok'Morokk
        description = "Mok’Morokk powołuje się na przywództwo nad Stonemaul i wierzy, że rozstrzygnie spór siłą. Gdy przyjmiesz wyzwanie, Draz’Zilb dowie się, jak skończył się pojedynek o władzę.",
    },
    [1177] = { -- Hungry!
        description = "Mudcrushowi burczy w brzuchu i uważa Mirefin za odpowiedni posiłek. Zamiast samemu zapolować na murloki, ogr spodziewa się, że ktoś go nakarmi.",
    },
    [1201] = { -- Theramore Spies
        description = "Nazeer traktuje rozejm z Theramore jako okazję do prowadzenia działań po cichu. Uważa, że infiltratorzy Przymierza właśnie wykorzystują podobną swobodę.",
    },
    [1202] = { -- The Theramore Docks
        description = "Dwaj szpiedzy Hordy zdobyli papiery z okrętu Theramore. Po wykryciu wyrzucili je do wody i Nazeer próbuje odzyskać to, co udało im się wynieść.",
        tip = "Podpłyń pod wschodni pomost Theramore. Zanurkuj po Captain’s Footlocker w okolicy 71, 51. Dokumenty oddaj Nazeerowi w Brackenwall Village.",
    },
    [1203] = { -- Jarl Needs a Blade
        description = "Jarl mówi, że ma coś do przecięcia, ale nie zdradza czego. Upiera się przy Moonsteel Broadsword, który trzeba zdobyć od kowala lub na rynku.",
    },
    [1204] = { -- Mudrock Soup and Bugs
        description = "Morgan planuje zupę, jakiej nie podaje się w miejskich gospodach. Do przepisu chce języków miejscowych żółwi, choć sam woli nie przedzierać się przez bagno.",
    },
    [1205] = { -- Deadmire
        description = "Melor uważa, że stary Deadmire zasługuje na śmierć godną wyjątkowej bestii. Chce zęba prastarego krokoliska, który nadal wlecze się przez mokradła.",
    },
    [1206] = { -- Jarl Needs Eyes
        description = "Jarl ceni sok z oczu Darkmist i ma całkiem konkretny gust. Pająki mają odpowiednio dużo oczu, ale do jego napoju nadają się tylko całe.",
    },
    [1218] = { -- Soothing Spices
        description = "Jarl chce dodać ulubionych przypraw do potrawy z mokradeł. Z ochotą podzieli się gulaszem, kiedy będzie mógł doprawić go tak, jak lubi.",
    },
    [1219] = { -- The Orc Report
        description = "W płytkiej ziemi spoczywa odcięta ręka zaciskająca się na pojemniku z meldunkiem. Orkowe pismo na pergaminie może zainteresować straż Theramore.",
    },
    [1220] = { -- Captain Vimes
        description = "Porucznik chce, by meldunek przejął Vimes, który lepiej zna język orków. Z tekstu kapitan może dowiedzieć się, czego szpiedzy Hordy szukają pod Theramore.",
    },
    [1222] = { -- Stinky's Escape
        description = "Morgan polecił Ignatzowi pomóc przy nowym przepisie, ale bagno pełne jest stworzeń gotowych go zjeść. Eskorta daje mu szansę dokończyć poszukiwania i zdać sprawę kucharzowi.",
    },
    [1238] = { -- The Lost Report
        description = "W grudach ziemi koło posiadłości tkwi ręka orka z pojemnikiem na meldunek. Nazeer może ustalić, czy pergamin należy do jednego ze zwiadowców Hordy.",
    },
    [1239] = { -- The Severed Head
        description = "Po meldunku ziemia odsłania głowę orka. Dla Nazeera to szansa na ustalenie, który ze zwiadowców zginął i co przydarzyło mu się na bagnach.",
    },
    [1240] = { -- The Troll Witchdoctor
        description = "Nazeer chce dowiedzieć się, jak zginął Marg, skoro świadkowie milczą. Kin’weelay w Stranglethorn ma znać sposób, by zapytać o wydarzenia samego poległego.",
    },
    [1251] = { -- The Black Shield
        description = "Czarna tarcza została na kominie po pożarze Shady Rest. Krog może sprawdzić, czy na przedmiocie przetrwał znak pozwalający rozpoznać właściciela.",
    },
    [1252] = { -- Lieutenant Paval Reethe
        description = "Pod popiołem w gospodzie połyskuje odznaka z kotwicą. Vimes może rozpoznać odznakę Pavala Reethe’a i powiązać go z pożarem.",
    },
    [1253] = { -- The Black Shield
        description = "Na resztce komina wisi tarcza poczerniała od ognia. Dla Vimesa to ślad człowieka, który mógł być przy gospodzie tuż przed pożarem.",
    },
    [1258] = { -- ... and Bugs
        description = "Morgan chce wykorzystać nogi wielkich krabów w drugiej części przepisu. Muckshelle z mokradeł nie odpowiadają jego wymaganiom, więc składnika szuka dalej od Theramore.",
    },
    [1259] = { -- Lieutenant Paval Reethe
        description = "Nazwisko Reethe nie mówi Vimesowi wiele. Kapitan odsyła cię do Tesorana, który ma dostęp do spisów ludzi w służbie Theramore.",
    },
    [1260] = { -- Morgan Stern
        description = "Angus układa w Stormwind nowe menu inspirowane mokradłami. Wysłał siostrzeńca do Theramore, aby sprawdził, jakich składników używa się w tej okolicy.",
    },
    [1261] = { -- Marg Speaks
        description = "Duch Marga chce dokończyć zadanie. Tuż przed śmiercią zabrał ludziom klejnot, a teraz wisiorka trzeba szukać wśród krabów Muckshell.",
    },
    [1262] = { -- Report to Zor
        description = "Nazeer zastanawia się, dlaczego żołnierze mieli tak cenny wisiorek. Posyła cię do Zora w Orgrimmarze, by ktoś z odpowiednią wiedzą rozpoznał znalezisko.",
    },
    [1268] = { -- Suspicious Hoofprints
        description = "Od spalonych zabudowań odchodzi kilka rzędów odcisków kopyt. Krog powinien poznać ten trop, bo pożar mógł mieć świadków, którzy opuścili gospodę.",
    },
    [1269] = { -- Lieutenant Paval Reethe
        description = "Pod gruzem leży oznaka Theramore z nazwiskiem Reethe’a. Zanieś ją Krogowi, który zbiera wskazówki o tym, kto pojawił się w ruinach Shady Rest.",
    },
    [1270] = { -- Stinky's Escape
        description = "Ignatz podjął się pracy dla Meboka z Ratchet i utknął wśród stworzeń bagna. Chce pomocy przy wydostaniu się, żeby móc zdać goblinowi sprawę z wyprawy.",
    },
    [1271] = { -- Feast at the Blue Recluse
        description = "Morgan opowiedział w domu o twojej pomocy przy badaniach. Jego krewny Angus urządza ucztę w Blue Recluse, żeby podziękować w imieniu rodziny.",
    },
    [1273] = { -- Questioning Reethe
        description = "Ogron odszukał ukrywającego się Reethe’a. Podejrzewa, że czas spędzony na mokradłach odcisnął na nim piętno, więc prosi o towarzystwo podczas przesłuchania.",
    },
    [1276] = { -- The Black Shield
        description = "Krog kojarzy nazwisko Mosarn z kowalem z Thunder Bluff. Specjalista może rozpoznać znak na zwęglonej tarczy i wskazać następny ślad.",
    },
    [1282] = { -- They Call Him Smiling Jim
        description = "Ludzie Theramore znają Smiling Jima sprzed czasów, gdy stracił gospodę. Byron, który pamięta, jak bardzo zmienił się Jim, odsyła cię z tą sprawą do Vimesa.",
    },
    [1284] = { -- Suspicious Hoofprints
        description = "Od krawędzi spalonej gospody odchodzą ślady kopyt, część ledwo widoczna w ziemi. Kapitan Vimes może zestawić ten trop z resztą śladów po pożarze.",
    },
    [1285] = { -- Daelin's Men
        description = "Tesoran znajduje Reethe’a w księgach rekrutów, którzy przybyli zza morza z Jainą Proudmoore. Vimes może teraz powiązać nazwisko z konkretnym oddziałem.",
    },
    [1286] = { -- The Deserters
        description = "Kapitan szuka dalszego tropu wśród żołnierzy, którzy porzucili posterunki. Balos Jacken może pamiętać, czy Reethe przyłączył się do dezerterów za murami Theramore.",
    },
    [1287] = { -- The Deserters
        description = "Balos twierdzi, że Reethe’a wyrzucono za naleganie na napad na zapasy ogrów. Przy ich liczebności dezerterzy woleli unikać wojny z Brackenwall.",
    },
    [1288] = { -- Vimes's Report
        description = "Vimes uznał, że śledztwo zaszło dość daleko, by powiadomić Jainę Proudmoore. Jej kapitan chce przekazać wyniki przez osobę, która odkryła część śladów.",
    },
    [1319] = { -- The Black Shield
        description = "Vimes nie umie rozpoznać zwęglonej tarczy. Caz pracuje w kuźni Theramore i może wypatrzyć coś, co przeoczył kapitan.",
    },
    [1320] = { -- The Black Shield
        description = "Po obejrzeniu mocowania Caz podejrzewa, że tarczę wykonano dla kogoś większego od człowieka, być może taurena. To kolejna informacja, którą trzeba zestawić z resztą śladów.",
    },
    [1321] = { -- The Black Shield
        description = "Krog nie znajduje na tarczy niczego, co rzucałoby się w oczy. Prosi o opinię kowala Do’gola, który potrafi lepiej odczytać cechy wykutego przedmiotu.",
    },
    [1322] = { -- The Black Shield
        description = "Do’gol wypatrzył znaki na brzegu tarczy, ale zasłania je spalenizna. Jad Darkfang ma oczyścić obręcz i odsłonić napis.",
    },
    [1323] = { -- The Black Shield
        description = "Po oczyszczeniu tarczy Do’gol odczytuje napis jako Mosarn. Kowal nie zna tego nazwiska, a Krog może skojarzyć je z właściwą osobą.",
    },
    [6570] = { -- Emberstrife
        description = "Myranda zaklęła medalion, by oszukał wzrok starego smoka. W legowisku Emberstrife’a ma cię wziąć za kogoś, komu czarne stado powierza swoje próby.",
    },
    [6582] = { -- The Test of Skulls, Scryer
        description = "Emberstrife chce dowodu przewagi nad potomstwem innych Aspektów. Jako przeciwnika wskazuje Scryera, czempiona błękitnego stada.",
    },
    [6583] = { -- The Test of Skulls, Somnus
        description = "Smok uznaje pokonanie strażnika zielonego stada za próbę odwagi. Wysyła cię przeciw Somnusowi, który według niego wiecznie czuwa.",
    },
    [6584] = { -- The Test of Skulls, Chronalis
        description = "Emberstrife celuje w jednego z opiekunów Jaskiń Czasu. Chronalis strzeże ich jako potomek Nozdormu, więc jego czaszka ma dowieść siły czarnego stada.",
    },
    [6585] = { -- The Test of Skulls, Axtroz
        description = "Smok przywołuje walkę Deathwinga z innymi Aspektami nad Grim Batol. W tym samym rejonie każe szukać Axtroza, czempiona stada Alexstraszy.",
    },
    [6601] = { -- Ascension...
        description = "Emberstrife kazał przedstawić medalion w Blackrock Spire, gdzie iluzja Myrandy nie zadziała. O dalszy plan trzeba zapytać Rexxara, który zna prawdziwy cel wyprawy.",
    },
    [7541] = { -- Service to the Horde
        description = "Wisiorek Marga jest już w rękach Hordy, a uczeni potrzebują czasu, by go zbadać. Zor dziękuje ci za doprowadzenie sprawy od meldunku na bagnach do Orgrimmaru.",
    },
    [79348] = { -- The Lost Ancient
        description = "Po wędrownym pradawnym drzewcu zostało cuchnące nasiono. Jak na przedstawiciela swego rodzaju był młody, a przyczyn jego wędrówki przez bagno może dociec ktoś znający pradawnych.",
        source = "https://legacyofwarcraft.com/db/forever/quest/79348.html",
    },
    [81570] = { -- Jarl Needs a Blade
        description = "Jarl chce Moonsteel Broadsword, bo ma coś do przecięcia. Nalega na pośpiech, choć nikomu nie zdradza, co zamierza zrobić z mieczem.",
    },
    [95194] = { -- Our Man in Theramore
        description = "Shaw dostał od agenta z Theramore doniesienie o rozbitku przyprowadzonym przez marines Jainy. Wysyła cię z ramienia SI:7, żeby sprawę zbadać na miejscu.",
    },
    [95196] = { -- Watch Yer Back
        description = "Sully nie chce umawiać się w miejscu pełnym świadków i straży. Każe odczekać po jego wyjściu, a potem spotkać się za cmentarzem poza miastem.",
    },
    [95198] = { -- The Return of the King?
        description = "SI:7 przygotowało przebranie kul tiraskiego żołnierza. Sully chce w ten sposób wprowadzić cię do wieży, w której Jaina rozmawia ze swoim najbliższym otoczeniem.",
    },
    [95283] = { -- The Missing Kor'kron
        description = "Eitrigg wysłał Kor’kron na tajne zadanie na mokradłach i stracił z nimi kontakt. Nazeer w Brackenwall może wiedzieć, kiedy i gdzie widziano oddział po raz ostatni.",
    },
    [95284] = { -- The Elite of the Elite
        description = "Zaginieni Kor’kron zatrzymali się w Brackenwall po zapasy i odpoczynek. Nie zdradzili celu podróży, więc Nazeer daje ci tylko ślad, od którego należy zacząć.",
        tip = "Z Brackenwall Village rusz na Alcaz Island i znajdź Sergeant Ulkę na zewnątrz więzienia. Rozmowa odbywa się przed portalem. Po oddaniu sprawdź u niej Right Place, Wrong Time.",
    },
    [95285] = { -- Right Place, Wrong Time
        description = "Sierżant Ulka jest ranna i niechętnie przyjmuje pomoc, ale zna wynik wyprawy Kor’kron. Z jej meldunku dowiesz się, jak w sprawę zniknięcia oddziału wplątała się wyspa Alcaz.",
        tip = "Zostań przy Sergeant Ulce i przejdź jej dialog o Alcaz. Potem sprawdź No Orc Left Behind, A Little Payback i Blood Red Bandanas przed wejściem do instancji.",
    },
    [98192] = { -- Skin Careful, Skin Sharp
        description = "Krak próbuje pozyskać raptorze skóry, lecz rozcina je za każdym razem. Prosi kogoś o drobniejszych rękach, żeby na następnych nie zostały dziury.",
    },
    [98205] = { -- Whelps are the Worst!
        description = "Drazzit widzi w bagnach miejsce na nową placówkę. Zanim on i Gizzix mogą ją postawić, trzeba odgonić młode smoki krążące po okolicy.",
    },
    [98215] = { -- Dragon Scales, Post Burnt Tails
        description = "Po spotkaniu z ziejącymi ogniem smoczętami Drazzit chce znaleźć sposób na ochronę przed poparzeniem. Zrzucone łuski mogą wskazać, czemu smoki same nie boją się płomieni.",
    },
    [98231] = { -- Active Ingredient
        description = "Po ataku młodych smoków Melly jest poparzona i nie chce ruszyć z miejsca. Gizzix podejrzewa, że składnik starego eliksiru może pomóc jego podopiecznej.",
    },
    [98233] = { -- Sword in the Slime
        description = "Koledzy namówili Jamesona w gospodzie, żeby sam stawił czoło szlamowi. Teraz strażnik musi odzyskać zostawiony po tej próbie miecz treningowy.",
    },

    -- Azshara
    [3141] = { -- Loramus
        description = "Loramus widzi, że chcesz stanąć do walki z demonami. Najpierw prosi, żebyś wysłuchał historii kogoś, kto poluje na nie od dawna.",
    },
    [3381] = { -- A Meeting with the Master
        description = "Sanath osobiście decyduje, kto dotrze do jego mistrza. Za wprowadzenie do wieży żąda nieuszkodzonych piór hipogryfów i nie kryje, że bawi go stawianie warunków.",
    },
    [3382] = { -- A Crew Under Fire
        description = "Horizon Scout szukał kotwicowiska, kiedy z wody wyszli naga. Beltis chroni załogę i pasażerów, potrzebuje jednak pomocy, by odeprzeć napaść na wybrzeżu.",
    },
    [3421] = { -- Return Trip
        description = "Po wizycie u mistrza masz możliwość powrotu do obozu Sanatha. Osoba odsyłająca cię z wieży dobrze zna jego złośliwe maniery i prosi, by się nimi nie przejmować.",
    },
    [3503] = { -- Meeting with the Master
        description = "Sanath kiedyś mógł żądać od gości dowolnej przysługi. Polecenie mistrza pozbawiło go tej rozrywki, więc teraz pozostaje mu przenieść gościa do wieży.",
    },
    [3505] = { -- Betrayed
        description = "Rimtori przekonała ludzi Belgroma do wyprawy po skarby Azshary, po czym wymordowała obóz. Ag’tor szuka źródła mocy czarodziejki, która zdradziła Hordę.",
    },
    [3508] = { -- Breaking the Ward
        description = "Loramus chce rozpoznać zaklęcia chroniące sługi Razelikha. Najpierw odprawia rytuał, który ma mu pomóc przygotować broń zdolną przebić ich ochronę.",
    },
    [3509] = { -- The Name of the Beast
        description = "Żeby zranić demona i jego sługi, Loramus chce wykuć broń opatrzoną prawdziwym imieniem przeciwnika. Tajemnicę może zdradzić morski władca Arkkoroc.",
    },
    [3510] = { -- The Name of the Beast
        description = "Arkkoroc oskarża Hetaerę o zabijanie jego poddanych. Obiecuje wyjawić poszukiwane imię w zamian za dowód, że pokonałeś hydrę, która ogłasza się panią tych wód.",
    },
    [3511] = { -- The Name of the Beast
        description = "Arkkoroc zdradza imię Razelikha i przygotowuje składnik do wykonania broni. Loramus może użyć obu informacji, by nadać ostrzu moc przeciw demonowi.",
    },
    [3517] = { -- Stealing Knowledge
        description = "Przeniesienie do Azshary miało być dla Jedigi karą, ale pozwoliło jej poznać wartość tutejszych ruin. Ma własnych odbiorców na cztery tablice wysokorodnych.",
    },
    [3518] = { -- Delivery to Magatha Grimtotem
        description = "Jediga kieruje pierwszą tablicę do Magathy w Thunder Bluff. Starsza Grimtotem od dawna miała zdanie na temat sojuszu z orkami, a teraz korzysta z jego sieci kontaktów.",
    },
    [3541] = { -- Delivery to Jes'rimon
        description = "Jes’rimon załatwia dla Jedigi interesy w Orgrimmarze. Odszukaj go wysoko ponad ulicami The Drag, gdzie prowadzi sprawy z dala od przypadkowych oczu.",
    },
    [3542] = { -- Delivery to Andron Gant
        description = "Andron zaciekawił Jedigę tym, jak swobodnie mówił o zamiarach wobec tablicy. Jego odbiór zaplanowano w Undercity, w pobliżu siedziby aptekarzy.",
    },
    [3561] = { -- Delivery to Archmage Xylem
        description = "Jediga ufa Xylemowi najmniej ze wszystkich odbiorców. Mimo to jemu przeznacza ostatnią tablicę i ostrzega, by przy oddaniu nie lekceważyć niebezpiecznego maga.",
    },
    [3562] = { -- Magatha's Payment to Jediga
        description = "W liście do Jedigi Magatha potwierdza, że zapłata za tablicę będzie czekała w Thunder Bluff.",
    },
    [3563] = { -- Jes'rimon's Payment to Jediga
        description = "Jes’rimon chce, by Jediga wróciła do Orgrimmaru po zapłatę. Jego list zamyka tę część interesów.",
    },
    [3564] = { -- Andron's Payment to Jediga
        description = "W zamian za tablicę Markri Andron przekaże ci wiadomość dla Jedigi. O swoich planach wobec znaleziska mówi niewiele.",
    },
    [3565] = { -- Xylem's Payment to Jediga
        description = "Xylem niemal zapomniał, że za tablicę trzeba się rozliczyć. Odprawia cię z notatką, która ma uregulować jego część umowy z Jedigą.",
    },
    [3601] = { -- Kim'jael Indeed!
        description = "Elfy wynajęły gnoma do zwiadu, a ich przezwisko zostało mu na dłużej. Kim’jael chce odzyskać zgubiony sprzęt z obozu swoich dawnych zleceniodawców.",
    },
    [3602] = { -- Azsharite
        description = "Loramus potrzebuje tworzywa pozostawianego przez olbrzymy po zjedzeniu skał. Kryształy z południa Azshary nadają się do obróbki potrzebnej przy tworzeniu broni.",
    },
    [3621] = { -- The Formation of Felbane
        description = "Przygotowaną azsharytową przesyłkę trzeba dostarczyć kowalowi, który potrafi okiełznać spaczoną energię. Loramus zna takiego mistrza w Stranglethorn.",
    },
    [5534] = { -- Kim'jael's "Missing" Equipment
        description = "Kim’jael szybko zmienia temat z odzyskanego sprzętu na zarobek. Jego następny interes wymaga runy, którą naga znaleźli w Eldarath.",
    },
    [5535] = { -- Spiritual Unrest
        description = "Loh’atu przypomina dawną potęgę wysokorodnych w magii. W Azsharze po jednych mistrzach zostały zjawy, z którymi nadal mierzą się żywi.",
    },
    [5536] = { -- A Land Filled with Hatred
        description = "Haldarrowie zasiedlili ziemie, po których kiedyś wędrował Cenarius. Dla Loh’atu ich obecność jest kolejnym śladem spaczenia, jakie dotknęło te okolice.",
    },
    [6804] = { -- Poisoned Water
        description = "Zwiad Wodnych Władców wrócił z wyprawy na wschód Lordaeronu skażony. Hydraxis uważa, że trzeba zatrzymać chore żywiołaki, zanim ich stan zagrozi pozostałym.",
        source = "https://legacyofwarcraft.com/db/forever/quest/6804.html",
    },
    [6805] = { -- Stormers and Rumblers
        description = "Hydraxis chce, żebyś wybrał stronę w sporze między żywiołami. Pierwszą próbą dla sprzymierzeńca wody jest uderzenie w żywiołaki powietrza i ziemi na południu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/6805.html",
    },
    [6821] = { -- Eye of the Emberseer
        description = "Po wykonaniu zadań na powierzchni Hydraxis wyznacza ci poważniejszego przeciwnika. Oko Emberseera ma dowieść, że sprawdzisz się również przeciw silniejszym sługom ognia.",
        source = "https://legacyofwarcraft.com/db/forever/quest/6821.html",
    },
    [6822] = { -- The Molten Core
        description = "Pod twierdzą krasnoludów jest przejście do siedziby sług ognia. Hydraxis chce zobaczyć, czy zdołasz uderzyć w żywiołaki, które mają tam własną twierdzę.",
        source = "https://legacyofwarcraft.com/db/forever/quest/6822.html",
    },
    [6823] = { -- Agent of Hydraxis
        description = "Po pierwszych próbach Hydraxis oczekuje stałego wsparcia przeciw wrogim żywiołom. Zaufanie Wodnych Władców buduje się przez walkę z siłami powietrza, ziemi i ognia.",
        source = "https://legacyofwarcraft.com/db/forever/quest/6823.html",
    },
    [6824] = { -- Hands of the Enemy
        description = "Wodni Władcy uważają cię za ważnego sojusznika i zlecają niebezpieczną misję. Chcą dowodów zwycięstwa nad czterema dowódcami w Molten Core.",
        source = "https://legacyofwarcraft.com/db/forever/quest/6824.html",
    },
    [7486] = { -- A Hero's Reward
        description = "Hydraxis uznaje, że twoja pomoc przewyższyła oczekiwania Wodnych Władców. Żywiołak przyjmuje zwyczaj odpłacania za zasługi i kieruje cię do własnej skrzyni.",
        source = "https://legacyofwarcraft.com/db/forever/quest/7486.html",
    },
    [8575] = { -- Azuregos's Magical Ledger
        description = "Księgi Azuregosa nie da się przeczytać na pierwszy rzut oka, nawet język pozostaje zagadką. Narain może rozpoznać, co zapisano w magicznym rejestrze.",
        source = "https://legacyofwarcraft.com/db/forever/quest/8575.html",
    },
    [8729] = { -- The Wrath of Neptulon
        description = "Narain wreszcie wyjawia, że w morskiej wyprawie bierze udział olbrzymi rekin zwany Maws. Od spotkania z nim zależy odzyskanie błękitnego fragmentu berła.",
        source = "https://legacyofwarcraft.com/db/forever/quest/8729.html",
    },
    [84545] = { -- A Hero's Reward
        description = "Żywiołaki rzadko rozliczają się z pomocą tak, jak robią to śmiertelnicy. Hydraxis chce odwdzięczyć się za służbę Wodnym Władcom przez przekazanie nagrody.",
        source = "https://legacyofwarcraft.com/db/forever/quest/84545.html",
    },
    [86445] = { -- The Wrath of Neptulon
        description = "Olbrzymi Maws był szczegółem, który Narain wygodnie przemilczał. Jego wizja wskazuje tę bestię jako przeszkodę na drodze do błękitnej części berła.",
        source = "https://legacyofwarcraft.com/db/forever/quest/86445.html",
    },
    [86746] = { -- The Legashi Threat
        description = "Legashi weszli do siedziby Blackmaw i odcięli ocalałych od Timbermaw. Ekkal chce osłabić satyry, zanim więcej jego pobratymców padnie ofiarą skażenia.",
    },
    [86747] = { -- Legashi Horns
        description = "Ekkal widział już, że można ci ufać, ale inni Blackmaw nadal zachowują dystans. Rogi Legashi mogą poświadczyć, że dalej walczysz z wrogami plemienia.",
        source = "https://legacyofwarcraft.com/db/forever/quest/86747.html",
    },
    [86752] = { -- Report to Rageroar
        description = "Ekkal wysyła cię do obozów w Ursolan, bo sprawa jego plemienia wykracza poza ruiny Eldarath. Rageroar wie, jak włączyć się w kolejne działania przeciw satyrom.",
    },
    [86777] = { -- Master Feardred
        description = "Satyrzy wypędzili pobratymców Korsy z ich nor. Jednym z celów, które chce teraz dosięgnąć, jest mistrz Feardred strzegący amuletu.",
    },
    [86791] = { -- Missing Blackmaw Scouts
        description = "Rageroar wysłał zwiadowców w stronę Legashi, żeby zdobyli informacje i poszukali wodza. Brak ich powrotu sprawia, że teraz sami muszą stać się celem wyprawy.",
    },
    [86792] = { -- Thinning Their Forces
        description = "Wewnątrz siedziby Legashi zwiadowcy trafili na znacznie silniejszych strażników. Korsa chce ich osłabić, by wyrównać szanse po utracie jednego z członków własnego oddziału.",
    },
    [86796] = { -- Later, Satyr
        description = "Legashi schwytali Graala podczas zasadzki na Blackmaw. Więzień chce wrócić do pozostałych, nim satyry zdecydują, co z nim zrobić.",
    },
    [86797] = { -- Return to Rageroar
        description = "Po osłabieniu pozycji Legashi zwiadowcy mogą wrócić do Ursolan. Rageroar czeka na wiadomość o tym, czego dowiedzieli się w siedzibie satyrów.",
    },
    [86799] = { -- Encroaching Corruption
        description = "Furze czuje, jak obca choroba odbiera mu siły, i prosi o rozmowę ze starszym. Bramblesnap może rozpoznać, dlaczego jego stan różni się od zwykłego osłabienia.",
    },
    [86804] = { -- An Unlikely Source
        description = "Bramblesnap widział podobny przebieg choroby u innych Blackmaw. Próba dotarcia do źródła wiedzie do napoju sporządzanego przez satyry Legashi.",
    },
    [86812] = { -- Transmuted Tincture
        description = "Starszy przemienił trunek Legashi w nalewkę, która powinna odwrócić skażenie. Zanim użyje jej na furbolgu, chce sprawdzić, czy działa na stworzeniach z Azshary.",
    },
    [86813] = { -- Potential Panacea
        description = "Wynik próby dał Bramblesnapowi nadzieję na leczenie Blackmaw. Pierwszym chorym, któremu zamierza pomóc gotową miksturą, jest Furze.",
    },
    [86814] = { -- Blackmaw Counter-Offensive
        description = "Timbermaw obiecali posiłki dla Ursolan. Z ich chorągwią można wyzwać Halanoxa przy kręgu przywołań i wspólnie uderzyć w dowództwo Legashi.",
    },
    [86925] = { -- Toil and Trouble
        description = "W obozie Legashi stoi kocioł, w którym dałoby się odtworzyć poszukiwany trunek. Sposobu przygotowania trzeba się dowiedzieć od satyrów, którzy już go warzą.",
    },
    [86926] = { -- Felfire Burn, Cauldron Bubble
        description = "Wyrwany satyrom przepis każe dodać do kotła Satyrweed i odrobinę demonicznej mocy. Bramblesnap chce zobaczyć rezultat warzenia według wskazówek Legashi.",
    },
    [86927] = { -- Running Firewater
        description = "Z kotła buchnął gryzący opar, ale udało się zabrać próbkę. Teraz Bramblesnap może porównać jej właściwości z chorobą, która pustoszy plemię.",
    },
    [87346] = { -- Chieftain Bloodmaw
        description = "Timbermaw zamknęli przejście po ataku Legashi, sądząc, że Blackmaw przepadli. Wieść o uchodźcach ich zaskoczyła, lecz Gorn chce jeszcze rozstrzygnąć sprawę wodza Blackmaw.",
    },
    [88807] = { -- Slay the Spitelash
        description = "Truesong ostrzega, że urodziwe wybrzeże skrywa wrogów przychodzących z głębin. Chce odeprzeć najbliższe oddziały Spitelash, zanim naga umocnią się na lądzie.",
    },
    [88809] = { -- Preserving Eldarath
        description = "Truesong pamięta znaczenie Eldarath dla dawnych kaldorei. Z reliktów noszonych przez naga próbuje ocalić to, co pozostało po świetności miasta.",
    },
    [88812] = { -- Reclaiming Ravencrest
        description = "Z rodu Ravencrest został w tych okolicach niszczejący pomnik. Truesong chce odzyskać dostęp do niego i wyłączyć magiczne kamienie rozstawione przez naga.",
    },
    [88813] = { -- The Head of the Serpent
        description = "Po uderzeniach na oddziały Spitelash zostaje ich przywódca. Krelliana chronią strażnicy świątyni Zin-Malor, w której naga urządzili sobie siedzibę.",
    },
    [88821] = { -- Making Contact
        description = "Zwiad wypatrzył na plaży nocną elfkę, która nie należy do oddziału Truesong. Dowódczyni chce ustalić, czego kobieta szuka sama pod klifami.",
    },
    [88857] = { -- Saving a Sentinel
        description = "Keldara udaje ranną przed strażnikami Haldarr, czekając na okazję ucieczki. Musi się wymknąć i przekazać dowódczyni wiadomość o tym, co widziała w obozie.",
    },
    [88884] = { -- Highborne Tablets
        description = "Saria szuka trzech tablic poświęconych badaniom nad magią. Zachowały się w ruinach na plaży, gdzie mogą przeleżeć kolejne lata albo przepaść w czasie walk.",
    },
    [88917] = { -- Slithering Looters
        description = "Saria zbiera zabytki wysokorodnych, zanim zabiorą je naga. Kostur arcymaga z Eldarath ma dla niej większą wartość niż luźno porozrzucane szczątki miasta.",
    },
    [89001] = { -- Home on the Range
        description = "Berdun szuka materiału na odnowienie namiotu, w którym chce gościć podróżnych. Skóry Mosshoof przydadzą mu się przy reperowaniu zajazdu na skraju dziczy.",
    },
    [89013] = { -- Gettin' Buzzed
        description = "Berdun potrafi uwarzyć własny miód pitny, lecz trudniej mu wędrować po surowiec. Po miód pszczeli trzeba sięgnąć do gniazd nad jego obozem.",
    },
    [89014] = { -- Summer Frontier Fishery
        description = "Berdun chce wzbogacić kartę zajazdu o rybę, którą łatwo złowić u wybrzeży Azshary latem. Jako gospodarz woli polegać na czyjejś wędce.",
        source = "https://legacyofwarcraft.com/db/forever/quest/89014.html",
    },
    [89015] = { -- Deadliest Catch
        description = "Berdun szuka składnika, którego nie wyciągnie się z wody zwykłą wędką. Rekiny mamucie żerują w głębinach, więc stek ma być prawdziwym popisem dla kogoś odważnego.",
    },
    [89037] = { -- Murloc Thieves
        description = "Saria zauważyła przy wieży Eldara murloka z osobliwym kryształem. Wysokorodni używali takich kryształów do zapisywania swoich dziejów i wspomnień.",
    },
    [89038] = { -- A Monumental Task
        description = "Według legendy królowa Azshara wyróżniła ród Ravencrest godłem obdarzonym magiczną mocą. Saria wierzy, że ślad podarunku nadal można znaleźć przy pomniku rodu.",
    },
    [89053] = { -- Your Final Reward
        description = "Saria wzywa cię po odzyskaniu dla niej zabytków. Chce w końcu pokazać, do czego doprowadziły poszukiwania, które zaczęły się od zwykłego rozpoznania przy plaży.",
    },
    [89228] = { -- Winter Frontier Fishery
        description = "Zimą Berdun chce wprowadzić do menu kalmary łowione u brzegu Azshary. Sam pilnuje zajazdu i chętnie przyjmie połów, który urozmaici gościom posiłki.",
    },
    [89470] = { -- Ill Tidings
        description = "Torba Sarii zawiera odzyskane zabytki. Gdy wychodzą na jaw jej zamiary, to Truesong powinna przejąć znaleziska wraz z meldunkiem.",
    },
    [90813] = { -- Pay Dirt!
        description = "Kryształ jest cięższy, niż sugeruje jego wygląd. Ktoś znający miejscową geologię może rozpoznać pochodzenie bryły wygrzebanej przy dawnych ruinach.",
    },
    [91488] = { -- Home on the Range
        description = "W starciu z krwawymi elfami Kurll stracił osłonę przed pogodą. Skóry miejscowych Mosshoof pozwolą mu naprawić namiot w Valormok.",
    },
    [91497] = { -- Seals of the Sin'dorei
        description = "Znaki przy kryształach Rimtori wskazują różne umiejętności potrzebne do kierowania ich mocą. Odzyskane pieczęcie dają sposób na przecięcie tego połączenia.",
    },
    [91500] = { -- An Explosive Gambit
        description = "Zaklęcia mocują każdy kryształ do osobnej pieczęci. Uwolnienie związanej z nimi mocy naraz może obrócić zabezpieczenia Rimtori przeciw niej samej.",
    },
    [91538] = { -- Sin'dorei Tome of Summoning
        description = "Po walce księga Rimtori pozostała na cokole. Jediga powinna przejąć ją, zanim ktoś ponownie skorzysta z zaklęć pozostawionych w obozie.",
    },
    [91547] = { -- Sin'dorei Tome of Summoning
        description = "Jediga uznała przejęcie księgi za najlepsze zabezpieczenie przed odwetem. Zevrost w Orgrimmarze może ustalić, do czego służą zapisane w niej zaklęcia.",
    },
    [91568] = { -- Long Walks on the Beach
        description = "Izvi liczy na wartość drobiazgów zakopanych pod piaskiem, choć widoczne ruiny dawno przeszukano. Daje ci narzędzie do wydobywania tego, po co inni jeszcze nie sięgnęli.",
    },
    [91569] = { -- Blue Gold
        description = "Wszyscy dookoła prześcigają się w szukaniu starożytnej magii, a Izvi chce na tym zarobić. Różdżka odprowadzająca manę pomoże mu postawić na interes zamiast kolejnej walki o zabytki.",
    },
    [91607] = { -- Pay Dirt!
        description = "Na oko trudno ustalić wartość ogromnego kryształu. Ktoś obeznany z handlem kosztownościami może powiedzieć, czy opłaca się go taszczyć z wybrzeża.",
    },
    [91608] = { -- Gettin' Buzzed
        description = "Kurll zna przepis na dobry trunek i chciałby ożywić nastroje w obozie. Zanim go przygotuje, prosi o miód z gniazd leżących poza Valormok.",
    },
    [91609] = { -- Summer Frontier Fishery
        description = "Kurll chce urozmaicić racje rybą, która pojawia się u wybrzeży Azshary latem. Sam nigdy nie przepadał za łowieniem, więc zadanie przypada chętnemu z wędką.",
        source = "https://legacyofwarcraft.com/db/forever/quest/91609.html",
    },
    [91610] = { -- Winter Frontier Fishery
        description = "Kurll ma w obozie dość mięsa, lecz uważa, że na podobnej diecie wojownicy szybko się znudzą. Zimą proponuje uzupełnić zapasy miejscowymi kalmarami.",
    },
    [91611] = { -- Deadliest Catch
        description = "Kurll mierzy wprawę wędkarską na swój sposób. Wskazuje na rekiny, które pływają z dala od płytkiej wody i nie dadzą się złapać samą wędką.",
    },
    [91685] = { -- Ley of the Land
        description = "Podczas poszukiwań surowców Izvi wypatrzył w jeziorze Mennar uskok linii mocy. Zamierza użyć zdobytej różdżki, żeby wydobyć z niego coś, co można wykorzystać.",
    },
    [91734] = { -- Remote Contact
        description = "Andron próbuje sobie przypomnieć szczegóły interesu i mówi tyle, ile musi. Jediga ma usłyszeć, że w Undercity czekają na jej ważną dostawę.",
    },
    [91735] = { -- Remote Contact
        description = "Jes’rimon nie chce przyjmować gości na dłużej, ale przyda mu się posłaniec. Kieruje cię do Jedigi, która wie więcej o tym, na co czeka w Orgrimmarze.",
    },
    [91737] = { -- Remote Contact
        description = "Magatha nie może opuścić Thunder Bluff za każdym razem, gdy potrzebuje rzadkich składników. Wysyła cię do swojej zaufanej osoby w Valormok.",
    },
    [91877] = { -- Demon Hunter's Hunter
        description = "Loramus zna niewielu łowców demonów, którzy wciąż działają w Azeroth. Maerion ruszył badać Hyjal, więc to tam trzeba szukać śladu jego wyprawy.",
    },
    [92345] = { -- Beneath Nordrassil
        description = "Truesong dostrzegła, że nora, o którą walczą furbolgi i satyry, może prowadzić pod Nordrassil. O tym, jak zbadać przejście, chce powiadomić druidów w Darnassus.",
    },
    [92346] = { -- Beneath Nordrassil
        description = "Jedigę interesuje to, co oba obozy próbują zdobyć na dole. Jeśli ich nora prowadzi pod Nordrassil, Nara w Thunder Bluff może wyjaśnić znaczenie tego odkrycia.",
    },
    [98096] = { -- Sisters In Duty
        description = "Dalia poszła do straży śladem starszej siostry. Dawno jednak nie widziała Keldary i liczy na informacje od dowódczyni sprawującej pieczę nad Talrendis Point.",
    },

    -- Blackrock Mountain
    [3906] = { -- Disharmony of Flame
        description = "Starszyzna wyczuła, że krasnoludy Dark Iron ściągnęły do Blackrock ducha ognia. Thunderheart chce zgasić Pyrona, zanim zakłócenie równowagi żywiołów przyniesie okolicom suszę.",
    },
    [4262] = { -- Overmaster Pyron
        description = "Magowie Jalindy wracają spod Blackrock poparzeni albo wcale. Kazała potraktować Pyrona, strażnika kamieniołomu, jako przeszkodę w dostaniu się do krasnoludów Dark Iron.",
    },
    [8960] = { -- Bodley's Unfortunate Fate
        description = "Deliana szuka Bodleya, który poszedł po dalszą część medalionu i zniknął. Jeśli wyprawa pod Blackrock Spire skończyła się źle, zwykłe oczy mogą już go nie dostrzec.",
    },
    [8961] = { -- Three Kings of Flame
        description = "Bodley planuje rozniecić ogień trzema śladami potężnych istot ognia. Odpowiednie palenisko zbliży go do odzyskania rozdzielonych części amuletu Valthalaka.",
    },
    [8962] = { -- Components of Importance
        description = "Szczątki druida mają dostroić płomień do konkretnego ducha. Bodley liczy, że palenisko rozpalone odpowiednimi węglami pozwoli odnaleźć jednego z posiadaczy amuletu.",
    },
    [8963] = { -- Components of Importance
        description = "Relikt ze Starbreeze Village jest ogniwem pomiędzy paleniskiem a istotą, którą Bodley próbuje przyciągnąć. Bez takiego punktu zaczepienia ogień nie wskaże mu właściwego ducha.",
    },
    [8964] = { -- Components of Importance
        description = "Bodley potrzebuje świetlistego miecza jako przedmiotu skupiającego moc paleniska. Ogień dostrojony za jego pomocą ma przyciągnąć ducha związanego z amuletem.",
    },
    [8965] = { -- Components of Importance
        description = "Popioły dusz wygnanych są składnikiem, dzięki któremu Bodley chce skierować działanie paleniska na odpowiednie widmo. Sam płomień to dopiero początek przywołania.",
    },
    [8985] = { -- More Components of Importance
        description = "Bodley wie już, gdzie szukać ostatniego fragmentu amuletu. Relikt ze Starbreeze Village ma dostroić palenisko tak, by pozwoliło dotrzeć do jego posiadacza.",
    },
    [8986] = { -- More Components of Importance
        description = "Po ustaleniu losu ostatniej części amuletu Bodley prosi o szczątki druidów. Mają nadać palenisku moc potrzebną przy drugim przywołaniu.",
    },
    [8987] = { -- More Components of Importance
        description = "Do przywołania strażnika ostatniego fragmentu Bodley szuka Brilliant Sword of Zealotry. Zaklęcie wiąże jego ogień z konkretnym duchem za pomocą tego miecza.",
    },
    [8988] = { -- More Components of Importance
        description = "Do drugiego przywołania Bodley użyje popiołów dusz wygnanych. Wie już, gdzie trafiła ostatnia część amuletu, a palenisko trzeba jeszcze dostroić do jej strażnika.",
    },
    [8994] = { -- Final Preparations
        description = "Po odzyskaniu części medalionu Bodley może się zająć samym Valthalakiem. Karwasze Blackrock i potężna mikstura posłużą mu do ostatniego dostrojenia ognia.",
    },
    [8996] = { -- Return to Bodley
        description = "Valthalak odzyskał skradzioną część własnego ducha. Zanieś palenisko Bodleyowi, który od początku szukał sposobu na odwrócenie tego, co stało się z amuletem.",
    },
    [9032] = { -- Bodley's Unfortunate Fate
        description = "Mokvar słyszy, że medalion przechowywał duszę Valthalaka. Bodley ruszył po więcej informacji pod Blackrock Spire i tam najlepiej zacząć poszukiwania za pomocą wykrywacza duchów.",
    },

    -- Western Plaguelands
    [105] = { -- Alas, Andorhal
        description = "Derrington jest gotów uderzyć w lisza władającego Andorhal. Odłamek filakterium ma potwierdzić, że Araj, dowódca Plagi w ruinach, został pokonany.",
    },
    [211] = { -- Alas, Andorhal
        description = "Ashlam chce odbić Andorhal, uderzając w przywoływacza, który nim włada. Odłamek filakterium Araja ma poświadczyć zwycięstwo nad liszem.",
    },
    [838] = { -- Scholomance
        description = "Na Caer Darrow badania Scholomance wzmacniają Plagę w bezpiecznym dla niej miejscu. Derrington kieruje cię do Dithersa, który może poszukać sposobu na wejście do szkoły.",
    },
    [964] = { -- Skeletal Fragments
        description = "Dithers chce odtworzyć klucz Scholomance z kości kilku szkieletów. To początek pracy nad przedmiotem, którego nie da się zastąpić zwykłym kluczem do zamka.",
    },
    [4971] = { -- A Matter of Time
        description = "W Andorhal ktoś zaczął manipulować czasem. Chromie powstrzymuje rozchodzenie się zaburzeń, a przy miejskich silosach można odnaleźć pasożyty wykorzystujące zakłócenie.",
    },
    [4972] = { -- Counting Out Time
        description = "Pokój Chromie trzyma się innego rytmu niż ulice Andorhal. Smoczyca zbiera zegarki z ruin, żeby odzyskać punkt odniesienia do pracy nad miejskim czasem.",
    },
    [4973] = { -- Counting Out Time
        description = "Nawet po pierwszej dostawie Chromie przyjmie zegarki, które ocalały w ruinach. Ułatwiają jej dalsze pilnowanie czasu w mieście.",
        source = "https://legacyofwarcraft.com/db/forever/quest/4973.html",
    },
    [4984] = { -- The Wildlife Suffers Too
        description = "Mulgris przybył leczyć ziemię, choć sam niewiele może zrobić przeciw armii Plagi. Zaczyna od chorych wilków, które również cierpią od zakażenia.",
    },
    [4985] = { -- The Wildlife Suffers Too
        description = "Mulgris pamięta, jakie zwierzęta żyły na wschodnim krańcu okolicy, zanim dotarła tam Plaga. Niedźwiedzie boleśnie pokazują, że skażenie sięga poza uprawy i ludzkie osady.",
    },
    [4986] = { -- Glyphed Oaken Branch
        description = "W dłoni poległego Mulgrisa została gałązka, która wygląda zdrowo pośród skażonej ziemi. Druidyczne znaki mogą odczytać członkowie Kręgu Cenariona w Darnassus.",
    },
    [4987] = { -- Glyphed Oaken Branch
        description = "Dębowa gałąź nosi ślady magicznej pracy Mulgrisa. Nara Wildmane w Thunder Bluff może wyjaśnić sens glifów i zrozumieć, co próbował ocalić druid.",
    },
    [5021] = { -- Better Late Than Never
        description = "Z piętra dochodzi szept Janice, która panicznie boi się zostać w domu. Wciąż czeka na wysłanie paczki zostawionej między rzeczami domowników.",
    },
    [5022] = { -- Better Late Than Never
        description = "Na przesyłce Janice widnieje nazwisko Emmy Felstone ze Stormwind. Królewski urzędnik w stolicy może odszukać adresatkę w spisie mieszkańców.",
    },
    [5023] = { -- Better Late Than Never
        description = "Na zapylonej paczce zapisano imię Jeremiaha Felstone’a z Lordaeronu. Jeśli przetrwał gdzieś po upadku królestwa, jego śladu można szukać w aktach Undercity.",
    },
    [5050] = { -- Good Luck Charm
        description = "Przesyłka Janice zawierała rzeczy osobiste, w tym połowę jej amuletu na szczęście. Krewny nadawczyni oddaje ci tę pamiątkę, żeby wróciła z tobą do Felstone Field.",
    },
    [5051] = { -- Two Halves Become One
        description = "Janice wciąż prosi Johna o część amuletu, którą nosił przy sobie. Połączenie obu połówek może pomóc duchowi przestać odtwarzać ostatnie chwile przed nadejściem Plagi.",
    },
    [5058] = { -- Mrs. Dalson's Diary
        description = "W ostatnim wpisie pani Dalson opisuje, gdzie zamknęła przemienionego Harolda. Wspomina też o kluczu i rodzinnych rzeczach, których szukała przed próbą ucieczki.",
    },
    [5059] = { -- Locked Away
        description = "Ktoś wielokrotnie próbował otworzyć drzwi wychodka od środka. Ślady pasują do wzmianki z dziennika o miejscu, w którym pani Dalson zamknęła Harolda.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5059.html",
    },
    [5060] = { -- Locked Away
        description = "Na mocnej szafce zostały głębokie zadrapania. Jeśli wierzyć dziennikowi, to właśnie tutaj leżał dobytek, z którym pani Dalson zamierzała uciec.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5060.html",
    },
    [5092] = { -- Clear the Way
        description = "Ashlam ocenia, że Plaga słabiej broni wschodniej drogi do Andorhal. Żeby otworzyć to podejście, chce najpierw oczyścić Sorrow Hill z nieumarłych.",
    },
    [5093] = { -- A Call to Arms: The Plaguelands!
        description = "Gorlach przekazuje w Orgrimmarze wezwanie do walki z Plagą. Na granicy Tirisfal zbiera ochotników Derrington, który potrzebuje wsparcia dla załogi Bulwark.",
    },
    [5094] = { -- A Call to Arms: The Plaguelands!
        description = "Balthazad przekazuje w Undercity pilne wezwanie dla sprzymierzeńców Hordy. Ochotnicy z miasta mają zgłaszać się do Derringtona na wschód od Tirisfal.",
    },
    [5095] = { -- A Call to Arms: The Plaguelands!
        description = "Windstrider niesie do Thunder Bluff wieści o ruchach Plagi. Wzywa wojowników do punktu dowodzenia na wschodnim skraju ziem Forsaken.",
    },
    [5096] = { -- Scarlet Diversions
        description = "Ze strony Hearthglen napiera Szkarłatna Krucjata. Derrington chce zniszczyć jej stanowisko dowodzenia, żeby oddziały z Bulwark nie musiały walczyć na dwóch frontach pod Andorhal.",
    },
    [5097] = { -- All Along the Watchtowers
        description = "Ashlam podejrzewa, że Plaga wykorzystuje wieże Andorhal do utrzymania kontroli nad ruinami. Oznaczenie wejść daje jego żołnierzom cele do przyszłego uderzenia.",
    },
    [5098] = { -- All Along the Watchtowers
        description = "Derrington po rozproszeniu oddziału Krucjaty skupia się na Andorhal. Magia pochodni ma umożliwić oznaczenie wież, które chce później zaatakować.",
    },
    [5154] = { -- The Annals of Darrowshire
        description = "Chromie sięga po dzieje Josepha Redpatha, żeby dowiedzieć się, w którym momencie można mu pomóc. Zapis jego przeszłości leży w ratuszu Andorhal.",
    },
    [5162] = { -- Wrath of the Blue Flight
        description = "Haleh oddaje cię pod opiekę Jeziby, który zna dalsze zadanie. Błękitna smoczyca przenosi rozmowę o walce ze smokami aż do ruin Andorhal.",
    },
    [5164] = { -- Catalogue of the Wayward
        description = "Jeziba każe zacząć od lektury katalogu. Zostawione w nim zapisy wyjaśniają między innymi, czego potrzeba do stworzenia uzbrojenia przeciw chromatycznym smokom.",
    },
    [5166] = { -- Breastplate of the Chromatic Flight
        description = "Jeziba zamierza wykorzystać łuski wrogiego stada do wykucia napierśnika. Pancerz ma dzięki temu wytrzymać uderzenia bestii, z których pochodzi materiał.",
    },
    [5167] = { -- Legplates of the Chromatic Defier
        description = "Skorupa dojrzałego smoka daje początek nagolennikom, które wzmocnią chromatyczne łuski. Jeziba zna sposób na zaklęcie materiału i zamknięcie go w pancerzu.",
    },
    [5215] = { -- The Scourge Cauldrons
        description = "Osiem kotłów w dawnym Lordaeronie podtrzymuje rozsiewanie Plagi. Ashlam chce zacząć od czterech zachodnich i kieruje cię z tą sprawą do kapłanki MacDonnell.",
    },
    [5216] = { -- Target: Felstone Field
        description = "MacDonnell wybiera Felstone Field jako pierwsze podejście do kotłów. Oddział Plagi jest tam mniej doświadczony, ale klucz nadal pozostaje przy strażniku.",
    },
    [5217] = { -- Return to Chillwind Camp
        description = "Z Felstone Field udało się zabrać pierwszą próbkę. Kapłanka w Chillwind ma dzięki niej dowiedzieć się, co rozprzestrzenia kocioł nad tym polem.",
    },
    [5218] = { -- Felstone Field Cauldron
        description = "Pod platformą kotła w Felstone znajduje się panel pozwalający sięgnąć do zawartości. To miejsce, w którym można wykorzystać badania trucizny wykonane po pierwszej wyprawie.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5218.html",
    },
    [5219] = { -- Target: Dalson's Tears
        description = "Kolejny kocioł umieszczono przy gospodarstwie Dalsonów. MacDonnell chce odebrać strażnikowi klucz, żeby pobrać próbkę także stamtąd.",
    },
    [5220] = { -- Return to Chillwind Camp
        description = "Naczynie zawiera próbkę silnie skażonej cieczy z Dalson’s Tears. MacDonnell może zestawić ją z tym, co zebrano już w Felstone Field.",
    },
    [5221] = { -- Dalson's Tears Cauldron
        description = "Kocioł stoi na ziemi dawnej rodziny Dalsonów i nadal zatruwa powietrze. Jego panel daje dostęp do urządzenia, które można wykorzystać przy pracy nad próbkami Plagi.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5221.html",
    },
    [5222] = { -- Target: Writhing Haunt
        description = "Po uzyskaniu dostępu do dwóch kotłów MacDonnell wybiera Writhing Haunt. Otworzenie następnego da Przymierzu możliwość działania także na tym odcinku.",
    },
    [5223] = { -- Return to Chillwind Camp
        description = "W szkle z Writhing Haunt przelewa się gęsta zawartość kotła. W Chillwind można ją zbadać, zanim rozlanie próbki utrudni dalszą pracę.",
    },
    [5224] = { -- Writhing Haunt Cauldron
        description = "W Writhing Haunt toksyny wydostają się spod wielkiej platformy. Dostęp do panelu odsłania możliwość ingerencji w pracę miejscowego kotła.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5224.html",
    },
    [5225] = { -- Target: Gahrron's Withering
        description = "Ostatniego zachodniego kotła strzegą głównie duchy i widma. MacDonnell wysyła cię do Gahrron’s Withering, by zamknąć etap rozpoznania groźniejszej placówki Plagi.",
    },
    [5226] = { -- Return to Chillwind Camp
        description = "Próbka z Gahrron’s Withering jest ostatnią, której MacDonnell potrzebuje z zachodniej części krainy. Zamknięcie zaworu pozwala ruszyć do obozu z napełnioną butelką.",
    },
    [5227] = { -- Gahrron's Withering Cauldron
        description = "Przy kotle w Gahrron’s Withering można od strony podstawy dostać się do zbiornika. To najbardziej strzeżone z urządzeń, które Plaga rozstawiła na zachodnich polach.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5227.html",
    },
    [5228] = { -- The Scourge Cauldrons
        description = "Derrington wie o czterech kotłach na zachodzie i czterech na wschodzie. Kapłanka Vandis zbada, jak posłużyć się ich zawartością przeciw sługom Plagi.",
    },
    [5229] = { -- Target: Felstone Field
        description = "Vandis szuka słabszego ogniwa w ochronie kotłów. Zaczyna od Felstone Field, gdzie dostęp do zbiornika zależy od odebrania klucza jego strażnikowi.",
    },
    [5230] = { -- Return to the Bulwark
        description = "Z Felstone udało się zabrać dość trucizny do badań. Vandis czeka na pierwszą partię w Bulwark, skąd Forsaken organizują wyprawy na kolejne pola.",
    },
    [5231] = { -- Target: Dalson's Tears
        description = "Vandis wybiera gospodarstwo Dalsonów jako następny punkt dochodzenia. Konfrontacja ze strażnikiem pozwoli jej dowiedzieć się, co tamten kocioł rozsiewa po polach.",
    },
    [5232] = { -- Return to the Bulwark
        description = "Z kotła u Dalsonów sączy się próbka dla Vandis. Druga dostawa pomaga zorientować się, czy Plaga używa na obu farmach tej samej substancji.",
    },
    [5233] = { -- Target: Writhing Haunt
        description = "Vandis chce przejąć dostęp również do dwóch dalszych kotłów. Trzeci stoi w Writhing Haunt, gdzie nadal trzeba odszukać członka Plagi z kluczem.",
    },
    [5234] = { -- Return to the Bulwark
        description = "Z Writhing Haunt zabierasz porcję lepkiego osadu. Vandis może porównać ją z poprzednimi próbkami po twoim powrocie do Bulwark.",
    },
    [5235] = { -- Target: Gahrron's Withering
        description = "Gahrron’s Withering pozostaje ostatnim zachodnim polem pod ochroną Plagi. Vandis ostrzega, że dostępu do kotła strzegą tam silniejsze widma.",
    },
    [5236] = { -- Return to the Bulwark
        description = "Zamyka się zawór ostatniego z zachodnich kotłów, ale jego trucizna jest teraz dostępna do zbadania. Vandis oczekuje w Bulwark zebranej próbki z Gahrron’s Withering.",
    },
    [5237] = { -- Mission Accomplished!
        description = "Ashlam uznaje przejęcie zachodnich kotłów za wielkie zwycięstwo Przymierza. W Chillwind wręcza wyróżnienie za zmianę tego, jak działały urządzenia Plagi.",
    },
    [5238] = { -- Mission Accomplished!
        description = "Derrington chce uhonorować zdobycie i przerobienie kotłów Plagi. Odznaczenie w Bulwark zamyka serię wypraw na zachodnie gospodarstwa.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5238.html",
    },
    [5342] = { -- The Last Barov
        description = "Alexi odzyskał już dokumenty dotyczące majątku Barovów. Teraz chce pozbyć się Weldona, który jako żyjący brat może nadal kwestionować jego prawa do spadku.",
    },
    [5344] = { -- The Last Barov
        description = "Weldon nadal obawia się Alexiego i ludzi gotowych wykonać jego rozkazy. Dokumenty rodzinne niczego nie rozstrzygną, dopóki rywal z Bulwark może po nie sięgnąć.",
    },
    [5401] = { -- Argent Dawn Commission
        description = "Oficer Pureheart wręcza znak Srebrnego Świtu osobie gotowej walczyć z Plagą. Znak pozwala zbierać odznaki nieumarłych, którymi zakon rozlicza służbę.",
    },
    [5402] = { -- Minion's Scourgestones
        description = "Kamienie szeregowych sług Plagi mówią o miejscu ich właściciela w armii. Oficer Świtu przyjmuje je jako potwierdzenie walki z oddziałami na zewnątrz.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5402.html",
    },
    [5403] = { -- Invader's Scourgestones
        description = "Insygnia najeźdźców noszą silniejsi żołnierze Plagi. Ich przejęcie dowodzi, że zakonowi pomagasz także w uderzeniach na elitę wrogiej armii.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5403.html",
    },
    [5404] = { -- Corruptor's Scourgestones
        description = "Znaki spaczycieli należą do istot sprawujących władzę w imieniu Plagi. Dla oficera Srebrnego Świtu nawet jeden taki znak świadczy o poważnym zwycięstwie.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5404.html",
    },
    [5405] = { -- Argent Dawn Commission
        description = "Garush wręcza znak Srebrnego Świtu w Bulwark. Dzięki niemu można zdobywać insygnia Plagi i oddawać je zakonowi jako świadectwo kolejnych walk.",
    },
    [5406] = { -- Corruptor's Scourgestones
        description = "Kamień spaczyciela przechodzi w ręce Świtu dopiero po pokonaniu dowódcy Plagi. Tak oficjalnie uznaje się udział w walce z jej najsilniejszymi sługami.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5406.html",
    },
    [5407] = { -- Invader's Scourgestones
        description = "Kamienie najeźdźców pochodzą od elitarnych wojsk Plagi. Garush przyjmuje je w Bulwark jako dowody udziału w walkach z jej silniejszymi oddziałami.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5407.html",
    },
    [5408] = { -- Minion's Scourgestones
        description = "Kamienie zebrane wśród szeregów Plagi można oddawać po udziale w walkach na skażonych terenach. Dla Garusha są dowodem pomocy w odpieraniu najliczniejszych oddziałów wroga.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5408.html",
    },
    [5461] = { -- The Human, Ras Frostwhisper
        description = "Marduke uważa, że żywa przeszłość bywa dla nieumarłych równie groźna, jak dla żywych śmierć. W Stromgarde może leżeć pamiątka wiążąca Ras Frostwhispera z dawnym życiem.",
    },
    [5462] = { -- The Dying, Ras Frostwhisper
        description = "Według Marduke’a Ras oddał życie Królowi Liszowi na ziemi Stratholme. Leonid pomoże ustalić, jak wykorzystać tę historię do przemiany znalezionej pamiątki.",
    },
    [5465] = { -- Soulbound Keepsake
        description = "Przygotowany przedmiot ma teraz więź z przeszłością Rasa. Znaczenie tej więzi i sposób użycia pamiątki wyjaśni Marduke po powrocie na Caer Darrow.",
    },
    [5504] = { -- Mantles of the Dawn
        description = "Hasana otrzymała zgodę na udostępnienie jednego z cenniejszych płaszczy zakonu. Żetony odwagi pozwalają ocenić zasługi osoby, która się po niego zgłasza.",
    },
    [5505] = { -- The Key to Scholomance
        description = "Arbington ukończył klucz do Scholomance po powrocie z dowodem pokonania Araja. Wydaje go, żeby Przymierze mogło wejść do szkoły nekromancji na Caer Darrow.",
    },
    [5507] = { -- Mantles of the Dawn
        description = "Lightspark uznaje twoją długoletnią służbę na rzecz Srebrnego Świtu. Po oddaniu żetonów może odstąpić nagrodę dotąd zarezerwowaną dla zaufanych sprzymierzeńców.",
    },
    [5511] = { -- The Key to Scholomance
        description = "Dithers przekazuje gotowy Skeleton Key. Pozostało sprawdzić, czy przedmiot, nad którym pracowano od pierwszej dostawy kości, otwiera drzwi Scholomance.",
    },
    [5514] = { -- Mold Rhymes With...
        description = "Dithers zna rzemieślnika, który może wykonać formę z dostarczonymi fragmentami. Krinkle pracuje w Gadgetzan i spodziewa się zapłaty za specjalne zamówienie.",
    },
    [5521] = { -- Chromatic Mantle of the Dawn
        description = "Lightspark ma do zaoferowania chromatyczny płaszcz. Daje do niego dostęp w uznaniu za szczególnie długą służbę Srebrnemu Świtowi.",
    },
    [5524] = { -- Chromatic Mantle of the Dawn
        description = "Hasana może zrewanżować się za pomoc jednym z chromatycznych płaszczy zakonu. Oddane żetony mają poświadczyć, ile wypraw odbyło się dla Świtu.",
        source = "https://legacyofwarcraft.com/db/forever/quest/5524.html",
    },
    [5533] = { -- Scholomance
        description = "Ashlam nie chce zostawić Scholomance swobody prowadzenia badań na Caer Darrow. Arbington z Chillwind ma pomysł, jak otworzyć wejście do siedziby nekromantów.",
    },
    [5537] = { -- Skeletal Fragments
        description = "Arbington potrzebuje szczątków nieumarłych jako tworzywa na przyszły klucz. Zanim będzie można go utwardzić, trzeba zebrać kości z co najmniej kilku szkieletów.",
    },
    [5538] = { -- Mold Rhymes With...
        description = "Krinkle Goodsteel w Gadgetzan specjalizuje się w zamówieniach, których inni rzemieślnicy się nie podejmują. Arbington posyła cię do niego po formę do klucza.",
    },
    [5803] = { -- Araj's Scarab
        description = "Araj opuścił Scholomance, by przejąć Andorhal. Według Arbingtona nosi przedmiot, który zapewni gotowemu odlewowi moc potrzebną do otworzenia dawnej siedziby lisza.",
    },
    [5804] = { -- Araj's Scarab
        description = "Dithers dowiedział się, że dawny zarządca Scholomance rządzi w ruinach Andorhal. Jego skarabeusz pozwoli uzupełnić ostatni brak w przygotowanym już kluczu.",
    },
    [5861] = { -- Find Myranda
        description = "Tirion chce przekazać synowi zgromadzone pamiątki. Wejście do Hearthglen wymaga pomocy Myrandy, która czeka przy grobie Uthera.",
    },
    [5862] = { -- Scarlet Subterfuge
        description = "Myranda może sprawić, że dla strażników Hearthglen będziesz wyglądać jak ktoś z Krucjaty. Iluzja ma pozwolić zbliżyć się do Taelana w sprawie daru jego ojca.",
    },
    [5903] = { -- A Plague Upon Thee
        description = "Dumah próbował wypierać Szkarłatnych zwykłą walką bez większego skutku. Teraz chce wykorzystać termity, by uderzyć w zaplecze, bez którego trudniej utrzymać Hearthglen.",
    },
    [5904] = { -- A Plague Upon Thee
        description = "Dumah zamknął termity w wzmocnionej beczce. Trzeba wynieść ją do Northridge Lumber Mill na południe od Hearthglen, gdzie Krucjata gromadzi drewno.",
    },
    [5944] = { -- In Dreams
        description = "Taelan wspomina ojca i lata posłuszeństwa wobec dowództwa Szkarłatnych. Potrzebuje eskorty z Hearthglen, żeby spróbować wyjść spod ich wpływu.",
    },
    [6004] = { -- Unfinished Business
        description = "Zwiadowczyni Kirsta bada znaczenie Hearthglen z rozkazu Przymierza. Prosi o osłabienie wysuniętych sił Krucjaty, zanim dojdzie do właściwego rozpoznania.",
    },
    [6023] = { -- Unfinished Business
        description = "Kirsta wciąż nie może sama wrócić na zwiad. Wskazuje dwoje szkarłatnych oficerów z przełęczy, których brak może ułatwić późniejsze wejście do Hearthglen.",
    },
    [6025] = { -- Unfinished Business
        description = "Po osłabieniu oddziałów Kirsta chce poznać stan całego garnizonu. Wysokie miejsce w Hearthglen pozwoli ocenić siły Krucjaty bez kolejnej bitwy.",
    },
    [6184] = { -- Flint Shadowmore
        description = "Shaw nie wie, czy Blightcaller stoi za śmiercią Nathanosa i zaginięciem zwiadowców. Flint czeka w Chillwind z tropami zdobytymi podczas własnego rozpoznania.",
    },
    [6389] = { -- A Plague Upon Thee
        description = "Czas otworzyć beczkę w składzie drewna Krucjaty. Po wypuszczeniu termitów Dumah będzie chciał usłyszeć, czy udało się przeprowadzić jego plan.",
    },
    [6390] = { -- A Plague Upon Thee
        description = "Po rozwiezieniu termitów do Northridge trzeba jeszcze uwolnić je wśród zapasów. O tym, jak przebiegła wyprawa przeciw Krucjacie, dowie się Mickey Levine.",
    },
    [82002] = { -- Whats Red and Smells like Paint?
        description = "Kierowcy chcą zadbać o własne maszyny po pierwszych próbach sabotażu rywali. Szukają jaskrawego barwnika z Hearthglen, wierząc, że czerwone maszyny wyglądają na szybsze.",
        source = "https://legacyofwarcraft.com/db/forever/quest/82002.html",
    },
    [82010] = { -- Watering Down the Competition
        description = "Gnomy mają dość oglądania, jak konkurencja wygrywa na łatwo dostępnym paliwie. Szukają w Hearthglen kwiatu używanego do barwienia szat, by po cichu popsuć mieszankę rywali.",
        source = "https://legacyofwarcraft.com/db/forever/quest/82010.html",
    },
    [92842] = { -- A Cousin Abroad
        description = "Pureheart od dawna nie dostał wieści od kuzyna, który chciał odwiedzić Hyjal. Na pograniczu Plaguelands przypadkowy podróżny może dotrzeć do Quintusa prędzej niż list.",
    },
    [97319] = { -- A Cousin Abroad
        description = "Garush od dawna ma na Kalimdorze kuzyna szukającego trudnych starć. Słuch po Tharku zaginął po wyprawie w stronę Hyjal, gdzie może potrzebować towarzystwa.",
    },

    -- Loch Modan
    [161] = { -- A Dark Threat Looms
        description = "Hinderweir podejrzewa, że próbka spod tamy jest materiałem wybuchowym. Ashlan Stonesmirk ma rozpoznać, co znaleziono i jak poważne jest zagrożenie.",
    },
    [199] = { -- A Dark Threat Looms
        description = "W podejrzanej beczce przy tamie znajdziesz proszek o niezwykłym zapachu. Hinderweir może ustalić, czy to ślad sabotażu, którego się obawia.",
    },
    [217] = { -- In Defense of the King's Lands
        description = "Zwiad Rugelfussa dowiedział się, że troggi działają pod rozkazami Grawmuga. Kapitan chce zaatakować wodza wraz z jego strażą i rozbić zorganizowany najazd.",
    },
    [224] = { -- In Defense of the King's Lands
        description = "Wielu żołnierzy króla wysłano na odległe fronty, a troggi przebijają się tunelami. Cobbleflint prosi o pomoc przy południowej wieży, gdzie brakuje ludzi do obrony.",
    },
    [237] = { -- In Defense of the King's Lands
        description = "Po pierwszej obronie Cobbleflint polecił cię Gravelgawowi. Jego cel to utrzymanie nacisku na silniejszych Stonesplinter, żeby troggi nie odbiły utraconego terenu.",
    },
    [250] = { -- A Dark Threat Looms
        description = "Po zniszczeniu Thandol Span i splądrowaniu Dun Modr Hinderweir obawia się o Stonewrought Dam. Śladów kolejnego uderzenia każe szukać przy jej wschodniej rampie.",
    },
    [255] = { -- Mercenaries
        description = "Ironforge zapowiada zaledwie kilku żołnierzy i każe na nich czekać miesiącami. Bluntnose zatrudnia więc najemników do obrony Thelsamar przed Mo’grosh.",
    },
    [256] = { -- WANTED: Chok'sul
        description = "Chok’sulowi przypisuje się najazdy na Thelsamar, tamę i wykopaliska. Magistrat wyznaczył nagrodę za ogra, którego uważa za organizatora wszystkich tych ataków.",
    },
    [257] = { -- A Hunter's Boast
        description = "Daryl przezywa się Śmiałym i chce wyznaczać warunki rywalizacji. Na pierwszy sprawdzian wybiera górskie sępy, a wynik ma potwierdzić powrót w wyznaczonym czasie.",
    },
    [258] = { -- A Hunter's Challenge
        description = "Zwycięstwo w pierwszej próbie nie robi na Darylu wrażenia. Za kolejną miarę umiejętności bierze polowanie na stare górskie dziki pod większą presją czasu.",
    },
    [263] = { -- In Defense of the King's Lands
        description = "Rezerwy Ironforge wzmacniają front, a Wallbangowi wciąż brakuje rąk. Chce odeprzeć kolejną falę Stonesplinter, tym razem z udziałem ich szamanów.",
    },
    [267] = { -- The Trogg Threat
        description = "Rugelfuss próbuje utrzymać obronę, gdy rezerwy Ironforge walczą gdzie indziej. Kamienne zęby mają poświadczyć, że w okolicach wieży ubyło groźnych troggów.",
    },
    [271] = { -- Vyrin's Revenge
        description = "Vyrin pamięta niedźwiedzia, który już raz był celem polowania Farstriderów. Prosi cię o zdobycie głowy Ol’ Sooty i pokazanie jej zarozumiałemu Darylowi.",
    },
    [273] = { -- Resupplying the Excavation
        description = "Huldar poszedł ze swoimi ludźmi po zaopatrzenie dla wykopalisk. Jern liczy, że dogonisz ich z powodu ciężaru beczek utrudniającego szybki marsz.",
    },
    [274] = { -- A Dark Threat Looms
        description = "Srebrne drobiny i zapach zdradzają Ashlanowi, że to proszek Seaforium. Hinderweir musi dowiedzieć się, z czym mają do czynienia, zanim ktoś użyje ładunku.",
    },
    [278] = { -- A Dark Threat Looms
        description = "Poznawszy skład ładunku, Hinderweir dobiera środek do jego rozbrojenia. Potrzebuje składników z miejscowych pająków, krokolisków i od ogrów Mo’grosh.",
    },
    [280] = { -- A Dark Threat Looms
        description = "Krasnoludy Dark Iron popłynęły pod tamę z dużą beczką. Hinderweir chce udaremnić wysadzenie konstrukcji w miejscu, do którego straż nie zdążyła dotrzeć.",
    },
    [283] = { -- A Dark Threat Looms
        description = "Po dodaniu mieszaniny beczka lekko syczy. Teraz Hinderweir czeka na wiadomość, że ładunek umieszczony przy podstawie tamy stracił moc.",
    },
    [297] = { -- Gathering Idols
        description = "Zanim troggi wyparły badaczy z wykopu, Magmar odkrył rzeźbione figurki. Zebrane przedmioty pozwolą mu wrócić do badań przerwanych przez napad.",
    },
    [298] = { -- Excavation Progress Report
        description = "Ironband wysyła do Thelsamar raport z wykopalisk. Liczy, że Jern po lekturze zrozumie, dlaczego prace w ruinach potrzebują kolejnej dostawy prochu.",
    },
    [301] = { -- Report to Ironforge
        description = "Lokalny koordynator nie może sam zwolnić dostawy. Raport Ironbanda ma trafić do Stormpike’a w siedzibie Ligi Odkrywców w Ironforge.",
    },
    [302] = { -- Powder to Ironband
        description = "Poszukiwacz Stormpike zatwierdził przydział materiałów. Zgodę wysłał przed tobą, żeby po twoim powrocie Jern mógł już przygotować wysyłkę.",
    },
    [307] = { -- Filthy Paws
        description = "Ze starej kopalni rudy zrobiono magazyn dla górników. Koboldy opanowały korytarze, więc Stormpike chce odzyskać sprzęt, który tam po nich został.",
    },
    [309] = { -- Protecting the Shipment
        description = "Miran wyrusza z prochem do obozu Ironbanda. W lesie czekają maruderzy, a po wcześniejszych zajściach z Dark Iron tragarz chce mieć eskortę.",
    },
    [385] = { -- Crocolisk Hunting
        description = "W Loch Modan krokoliski są równie dobrze znane kupcom, co myśliwym. Marek zbiera mięso i skóry, po które do jego loży zgłaszają się rzemieślnicy.",
    },
    [414] = { -- Stout to Kadrell
        description = "Barleybrew rozsmakował się w piwie warzonym przez brata. Beczka jest prezentem dla Kadrella, znajomego strażnika patrolującego okolice Thelsamar.",
    },
    [416] = { -- Rat Catching
        description = "Koboldy Tunnel Rat założyły legowiska na zachód od Thelsamar. Kadrell chce ograniczyć ich wypady z nowych nor na ziemie osady.",
    },
    [418] = { -- Thelsamar Blood Sausages
        description = "Pracownicy wykopalisk i dzieci wciąż zaglądają do Vidry po jedzenie. Przyrządza dla nich kiełbaski, z których słynie Thelsamar, jeśli dostanie świeże składniki.",
    },
    [436] = { -- Ironband's Excavation
        description = "Jern posyła cię do wykopu na wschód od jeziora. Liga od dawna dostarcza Ironbandowi sprzęt, ale prace przy starożytnych ruinach nadal posuwają się powoli.",
    },
    [454] = { -- After the Ambush
        description = "Po napaści tragarze dzielą pracę, żeby nie stracić reszty zaopatrzenia. Huldar zostaje pilnować pozostałych, a Miran przejmuje beczki z prochem.",
    },
    [531] = { -- Vyrin's Revenge
        description = "Daryl brzydzi się trofeum, które miało mu dowieść, kto upolował Ol’ Sooty’ego. Odbierz jego reakcję jako odpowiedź i wróć z głową do Vyrin.",
    },
    [912] = { -- Stonesplinter Trogg Disguise
        description = "Po przebraniu się za Stonesplintera łatwiej wejść pomiędzy troggi. Pomysł opiera się na tym, że z bliska można zadać im szkody, zanim rozpoznają obcego.",
        source = "https://legacyofwarcraft.com/db/forever/quest/912.html",
    },
    [1338] = { -- Stormpike's Order
        description = "Stormpike ma już upatrzonego płatnerza do wykonania nowej tarczy. Podziwia pracę Furena Longbearda i posyła cię z zamówieniem aż do Stormwind.",
    },
    [1339] = { -- Mountaineer Stormpike's Task
        description = "Kadrell słyszał, że przy północnej wieży Stormpike szuka gońca. To on może wyjaśnić szczegóły podróży, której sam nie może podjąć na służbie.",
    },
    [2038] = { -- Bingles' Missing Supplies
        description = "Po katastrofie nad jeziorem Binglesa obrabowały troggi z wyspy. Bez narzędzi i zaprojektowanego przez siebie ładunku gnom ma niewielkie szanse naprawić żyrokopter.",
    },
    [2039] = { -- Find Bingles
        description = "Gnoarn stracił kontakt z Binglesem po wylocie gnoma na zwiad nad Gnomeregan. Na jego powrót nie ma co liczyć bez sprawdzenia, gdzie zniknęła maszyna.",
    },
    [2500] = { -- Badlands Reagent Run
        description = "W laboratorium Ghaka ubyło odczynników. W Badlands kilka różnych stworzeń daje składniki, których alchemik potrzebuje do uzupełnienia zapasów.",
    },
    [2501] = { -- Badlands Reagent Run II
        description = "Ghak chce udostępnić recepturę podanej wcześniej mikstury. Najpierw prosi o pobranie próbek z przypalonych smoczych strażników do specjalnie przygotowanych naczyń.",
    },
    [3182] = { -- Proof of Deed
        description = "Pebblebitty nie wierzy, że przyniesiony róg pochodzi od Margola. Jej złamany topór powinien zostawić ślad, więc w sprawie autentyczności odsyła cię do kustosza w Ironforge.",
    },
    [6387] = { -- Honor Students
        description = "Brock chce nagrodzić przyszłych górników własnymi kilofami. Lista uczniów ma trafić najpierw do mistrza gryfów w Thelsamar, który pomoże zorganizować wysyłkę.",
    },
    [6388] = { -- Gryth Thurden
        description = "Golnir wydał honorowe kilofy przeznaczone dla uczniów Brocka. Do lotu w stronę Thelsamar pokieruje cię Gryth Thurden w Ironforge.",
    },
    [6391] = { -- Ride to Ironforge
        description = "Thorgrum oferuje przewóz do Ironforge. Z listą młodych górników trzeba się tam zgłosić do Golnira w gildii górniczej.",
    },
    [6392] = { -- Return to Brock
        description = "Gryth może wysłać cię do Thelsamar po poznaniu tamtejszego mistrza gryfów. Brock czeka na kilofy, które zamówił, żeby wyróżnić swoich uczniów.",
    },
    [86585] = { -- Banner of the Fallen
        description = "Sztandar Ylvy leży zdeptany przy ciele strażniczki. Podniesienie go rzuca wyzwanie troggowi Headsplitterowi i pozwala osadzie odzyskać symbol Ironforge.",
    },
    [86613] = { -- Excavation Tools
        description = "Badacze porzucili narzędzia, kiedy troggi wtargnęły na wykopaliska. Sprzęt wciąż się nadaje i przyda się przy wznowieniu prac.",
    },
    [86614] = { -- Silver of the Waves
        description = "Wśród rupieci rybackich leży ozdobna srebrna spinka z literami K.D. To wskazówka, z którą możesz szukać właścicielki u brzegu Loch Modan.",
    },
    [86667] = { -- Snowbound
        description = "Grenhild dostała dziwne zlecenie od dawnego nauczyciela. Norric wysłał po słoik śniegu małego żywiołaka, a do czego użyje śniegu, wie chyba tylko on sam.",
    },
    [86758] = { -- Twisting the Knife
        description = "Marek uszedł z życiem, zaklinowawszy nóż w paszczy krokoliska. Daggerfang pływa gdzieś w jeziorze razem z pamiątką po tym spotkaniu.",
    },
    [86776] = { -- Ingredients for the Forge
        description = "Morhan nie ma pod ręką zaplecza Ironforge i zużywa brąz szybciej, niż może go dostać. Prosi o materiał na narzędzia dla mieszkańców Thelsamar.",
    },

    -- Redridge Mountains
    [19] = { -- Tharil'zun
        description = "Marszałek Marris próbuje otworzyć drogę między Lakeshire i Stonewatch. Tharil’zun dowodzi oddziałem Blackrock, który zastawia tam zasadzki na ludzi.",
    },
    [20] = { -- Blackrock Menace
        description = "Orkowie Blackrock zeszli z Burning Steppes i zajęli Stonewatch Keep. Z tej pozycji plądrują ziemie na północ od Lakeshire, a Marris chce dowodu, że ich oddziały ponoszą straty.",
    },
    [34] = { -- An Unwelcome Guest
        description = "Martie znów zastała zryty ogródek. Wskazuje na Bellygruba, dzika, któremu mieszkańcy zdążyli już nadać przezwisko.",
    },
    [89] = { -- The Everstill Bridge
        description = "Podczas inwazji osada zużyła własne żelazo na uzbrojenie. Materiały przysłane na remont mostu wpadły w łapy gnolli, więc Oslow próbuje je odzyskać.",
    },
    [91] = { -- Solomon's Law
        description = "Za terrorem w okolicach Lakeshire stoi mag, który przyciągnął do siebie gnolle Shadowhide. Conacher przyjmuje ich wisiorki jako dowody uderzenia w jego ludzi.",
    },
    [92] = { -- Redridge Goulash
        description = "Breanna nakarmiła cały oddział Stormwind i wyczerpała zapasy. Klasyczny gulasz Redridge znów trafi na stół, gdy kucharka dostanie mięso z miejscowej zwierzyny.",
    },
    [94] = { -- A Watchful Eye
        description = "Mag Theocritus znalazł sposób na podglądanie rywala z wieży Ilgalar. Umieszczenie glifu przy posągu lwa pomoże mu obserwować Morgantha z dala od jego siedziby.",
    },
    [115] = { -- Shadow Magic
        description = "Czarownicy Blackrock używają Midnight Orbs, by wzmocnić ataki na obrońców Lakeshire. Marris chce odebrać im narzędzie, które zdążyło wyrządzić sporo szkód.",
    },
    [116] = { -- Dry Times
        description = "Danielsowi kończą się trunki, bo transport po inwazji wciąż nie przyjechał. Żeby znów mieć co postawić na ladzie, szynkarz liczy na dostawy z innych osad.",
    },
    [118] = { -- The Price of Shoes
        description = "Żelazo Vernera idzie na wyposażenie straży. Podkowy dla stajni musi tym razem zamówić u Argusa w Goldshire, do którego posyła cię z własną notatką.",
    },
    [119] = { -- Return to Verner
        description = "Argus skompletował zamówioną partię podków. Do skrzyni dorzucił wiadomość, którą Verner ma przeczytać po odebraniu dostawy.",
    },
    [120] = { -- Messenger to Stormwind
        description = "Solomon obawia się, że Lakeshire przegra bez posiłków. Pilny raport dla generała Jonathana ma uświadomić dowództwu w Stormwind, jak blisko porażki jest miasteczko.",
    },
    [121] = { -- Messenger to Stormwind
        description = "Generał Jonathan czeka na decyzję króla. W tym czasie odsyła do Solomona odpowiedź, którą masz dostarczyć z powrotem do oblężonego Lakeshire.",
    },
    [122] = { -- Underbelly Scales
        description = "Verner chce spłacić Argusa za podkowy łuskami czarnych smocząt. Nadwyżka przyda się także samemu kowalowi, który właśnie oddał żelazo na uzbrojenie straży.",
    },
    [124] = { -- A Baying of Gnolls
        description = "Gnolle krążą po zboczu nad stajnią i porywają konie, które odejdą od zabudowań. Verner chce odpędzić ich, zanim straci następne zwierzęta.",
    },
    [125] = { -- The Lost Tools
        description = "Wóz z narzędziami z Goldshire trafił nad zniszczony most. Skrzynka Oslowa leży teraz na dnie Everstill, a odbudowa stoi bez jego sprzętu.",
    },
    [126] = { -- Howling in the Hills
        description = "Wycie Yowlera niesie się ze wzgórz nawet po pierwszej walce z gnollami. Verner prosi o uderzenie w ich przywódcę, którego głos rozpoznaje z Lakeshire.",
    },
    [127] = { -- Selling Fish
        description = "Słonecznice z Everstill mają stałych kupców, lecz Barenowi skończył się towar. Przyjmie świeżą partię ryb, za które może zapłacić z własnego handlu.",
    },
    [128] = { -- Blackrock Bounty
        description = "Strażnik Howe uważa wtargnięcie Blackrock za zajęcie ziem króla Stormwind. Celuje w ich czempionów, którzy zostali rozstawieni do utrzymania przewagi nad mieszkańcami.",
    },
    [129] = { -- A Free Lunch
        description = "Darcy ugotowała obiad Parkerowi, który patroluje drogę do Darkshire. Z powodu zagrożenia na szlaku prosi, żeby ktoś dostarczył mu posiłek.",
    },
    [130] = { -- Visit the Herbalist
        description = "Parker chce podziękować Darcy bukietem. Wysyła cię do zielarki Martie, która potrafi dobrać kwiaty, kiedy on sam nadal ma służbę.",
    },
    [131] = { -- Delivering Daffodils
        description = "Martie wybrała swoje ulubione żonkile na prezent od Parkera dla Darcy. Zostało zanieść jej bukiet do Lakeshire.",
    },
    [143] = { -- Messenger to Westfall
        description = "Posiłki ze Stormwind nadal nie dotarły, a Solomon obawia się utraty Lakeshire. Wysyła prośbę do Westfall, gdzie Gryan Stoutmantle dowodzi miejscową milicją.",
    },
    [144] = { -- Messenger to Westfall
        description = "Gryan rozumie prośbę Lakeshire, lecz jego oddział już walczy o Westfall. Odpowiedź dla Solomona tłumaczy, dlaczego milicja nie może opuścić własnej ziemi.",
    },
    [145] = { -- Messenger to Darkshire
        description = "Po braku wsparcia od Stormwind Solomon zwraca się do Lorda Ebonlocke’a. Liczy na strażników Night Watch z sąsiedniego Darkshire.",
    },
    [146] = { -- Messenger to Darkshire
        description = "Ebonlocke przypomina, że Night Watch powstała właśnie po to, by bronić Darkshire, kiedy zabrakło pomocy stolicy. Z jego listem wracasz do Solomona.",
    },
    [150] = { -- Murloc Poachers
        description = "Murloki zaczęły łowić na brzegach Everstill całymi grupami. Baren chce je przegonić, bo ich połowy uderzają w ludzi, którzy żyją z jeziora.",
    },
    [169] = { -- WANTED: Gath'Ilzogg
        description = "Gath’Ilzogg koordynuje wypady Blackrock z zajętego Stonewatch. Solomon wyznaczył nagrodę za przywódcę orkowych najazdów na Lakeshire.",
    },
    [178] = { -- Theocritus' Retrieval
        description = "Z wisiora odzywa się Theocritus z wieży Azora. Chce obejrzeć przedmiot znaleziony u gnolli, żeby wykorzystać połączenie z magią ich patrona.",
    },
    [180] = { -- WANTED: Lieutenant Fangore
        description = "Fangore prowadzi Shadowhide w służbie Morgantha. Dla Solomona rozprawienie się z gnollem oznacza również osłabienie czarownika z Ilgalar.",
    },
    [219] = { -- Missing In Action
        description = "Oddział Keeshana wpadł w ręce orków, a kapral pamięta z zasadzki głównie uderzenie w głowę. Liczy na eskortę do Marrisa, zanim strażnicy zauważą ucieczkę.",
    },
    [244] = { -- Encroaching Gnolls
        description = "Na drodze Parkera panuje chwilowy spokój, ale ze szlaku widać nowe obozowiska gnolli. Strażnik chce, żeby Feldon wiedział o tym, zanim obozów przybędzie.",
    },
    [246] = { -- Assessing the Threat
        description = "Feldon nie ma ludzi na rozpoznanie południa Redridge. Wysyła cię przeciw gnollom, o których doniósł Parker, żeby sprawdzić, jak szeroko się rozlokowały.",
    },
    [248] = { -- Looking Further
        description = "Theocritus zauważył, że Morganth i orkowie ze Stonewatch weszli ze sobą w konflikt. Przenosi obserwację bliżej twierdzy, licząc na wyjaśnienie, o co obie strony walczą.",
    },
    [249] = { -- Morganth
        description = "Obserwacja Ilgalar ujawniła, że Morganth szuka Kosy Elune. Theocritus chce odzyskać naszyjnik rywala, zanim ten wykorzysta to, do czego doprowadziły jego poszukiwania.",
    },
    [3741] = { -- Hilary's Necklace
        description = "Hilary i Shawn łowili razem ryby. Kiedy zniknął naszyjnik dziewczynki, przeszukali brzeg, ale Shawn podejrzewa, że wpadł do wody.",
    },
    [95816] = { -- Sign Me Up!
        description = "Wniosek dotyczy zgody na ustawianie szyldów reklamujących twoje usługi. Elaine reprezentuje urząd, który w Lakeshire próbuje ująć nawet handlarzy w ramy regulaminu.",
    },
    [95999] = { -- WANTED: Incinerator Gar'im
        description = "Gar’im dowodzi orkami z Render’s Valley i według ogłoszenia współpracuje ze Stonewatch. W Lakeshire chcą się pozbyć jego oddziału, nim rozrośnie się na południu.",
    },
    [98247] = { -- Shipping Label
        description = "Z rozdartej etykiety zniknął adres odbiorcy, ale widać pochodzenie skrzyni. Urząd handlowy w Redridge może rozpoznać, czyj ładunek dotarł w to miejsce.",
    },
    [98386] = { -- Alther's Mill
        description = "Oslow ma kolejny problem z odbudową mostu. Tarantule zalęgły się przy młynie, od którego Lakeshire zależy w dostawach drewna.",
    },
    [98387] = { -- Blackrock Blockade
        description = "Marris zamierza osłabić Blackrock, odbierając im broń i zapasy. Okradanie magazynów ma dać obrońcom trochę czasu między kolejnymi atakami.",
    },
    [98407] = { -- Show of Force
        description = "Gnolle zakładają obozy coraz bliżej mieszkańców. Feldon chce odstraszyć je uderzeniem w Redridge Thrashers, zanim zdążą przesunąć się pod same zabudowania.",
    },

    -- Arathi Highlands
    [635] = { -- Crystal in the Mountains
        description = "Wisiorek próbuje przekazać ci obraz kryształu wbitego w zbocze na północy Arathi. Czujesz w nim czyjąś prośbę o pomoc, choć wciąż nie wiesz, do kogo należy głos.",
        tip = "Jeśli wypadnie Pendant of Myzrael, użyj go w plecaku, żeby przyjąć zadanie. Oddaj wisiorek przy Iridescent Shards na północnym zboczu Arathi Highlands, na zachód od Hammerfall.",
    },
    [639] = { -- Sigil of Strom
        description = "Zengu zna opowieść o Ignaeusie Trollbane, który walczył z trollami w szeregach Arathoru. Chce użyć pieczęci Strom, by dostać się do miecza, którego bały się plemiona jego przodków.",
    },
    [640] = { -- The Broken Sigil
        description = "Jedną pieczęć zdobyto od Syndicate, a kolejnych bronią ludzie Stromgarde. Tor’gan może odtworzyć pieczęć Thoradina z fragmentów noszonych przez obrońców miasta.",
    },
    [641] = { -- Sigil of Thoradin
        description = "Tor’gan złożył kawałki pieczęci Thoradina. Gdy przyniesiesz ją Zengu, Horda będzie o krok bliżej złamania zabezpieczeń grobu Trollbane’a.",
    },
    [642] = { -- The Princess Trapped
        description = "Myzrael przedstawia się jako księżniczka ziemi więziona przez olbrzymy. Może mówić przez odłamki, a do uruchomienia następnego kryształu potrzebuje okruchów od koboldów Drywhisker.",
    },
    [643] = { -- Sigil of Arathor
        description = "Galen ma pod rozkazami resztki kawalerii, która wciąż jeździ po Arathi w barwach Stromgarde. Zengu szuka pieczęci Arathoru wśród ludzi podległych księciu.",
    },
    [644] = { -- Sigil of Trollbane
        tip = "Wejdź główną bramą Stromgarde i przejdź pod mostem. Skręć w prawo do dzielnicy milicji i trzymaj się prawej strony, aż wejdziesz na ten sam most. Za nim idź prosto do kaplicy (28, 58). Pieczęć ma Prince Galen Trollbane. Spróbuj najpierw odciągnąć strażników.",
        description = "Galen Trollbane osobiście strzeże ostatniej pieczęci potrzebnej do otwarcia grobowca ojca. Wyprawa po nią prowadzi do kaplicy w części miasta zajętej przez milicję.",
    },
    [645] = { -- Trol'kalar
        description = "Cztery pieczęcie złączyły się w jedną. Zengu spodziewa się, że jej moc pozwoli otworzyć grobowiec Thorasa i odzyskać Trol’kalar, miecz zapamiętany przez trolle z dawnych wojen.",
    },
    [646] = { -- Trol'kalar
        description = "Pieczęcie zwolniły kamienną oprawę Trol’kalaru. Miecz Trollbane’ów można teraz zanieść Zengu, który wysłał cię po rodowe zabezpieczenia grobowca.",
    },
    [651] = { -- Stones of Binding
        description = "Według Myzrael jej więzienie podtrzymują cztery kamienie. Trzy klucze z rozrzuconych po Arathi kręgów pozwolą dostać się do najpotężniejszego z nich.",
    },
    [652] = { -- Breaking the Keystone
        description = "Zewnętrzne kamienie poluzowały więzy Myzrael, ale najgłębsza blokada wciąż trzyma. Różdżka Porządku Fozruka ma otworzyć także ten zamek.",
    },
    [653] = { -- Myzrael's Allies
        description = "Myzrael potrzebuje czasu, żeby odzyskać siłę po wyjściu spod ziemi. Prosi cię o odszukanie Gerriga w Ironforge, który zna sprawy związane z jej więzieniem.",
    },
    [655] = { -- Hammerfall
        description = "Gor’mul pamięta lata niewoli i dzień, w którym zobaczył Doomhammera. Przeszłość Hammerfall powraca w słowach orka, który sam był więźniem w tym miejscu.",
    },
    [656] = { -- Summoning the Princess
        tip = "Zbierz grupę przed użyciem Scroll of Myzrael przy kryształach Shards of Myzrael (62.6, 34.1). Podczas walki pojawią się kolejne żywiołaki. Skupcie się na Myzrael, zabierzcie Eldritch Shackles i wróćcie do kryształów. Jeśli po walce brakuje zwoju i Myzrael zniknęła, wróć do Theldurina w Badlands po zadanie.",
        description = "Theldurin ostrzega, że Myzrael odzyskuje siłę. Prosi o sprowadzenie jej przed kryształy i użycie kajdan, zanim będzie dość potężna, by rzucić wyzwanie dawnym strażnikom.",
    },
    [662] = { -- Deep Sea Salvage
        description = "O’Breen doprowadził trzy statki do zatoki, ale do brzegu dobił tylko Harbinger. Dzienniki i mapy z pozostałych dwóch mogą pokazać, gdzie załogi szukały skarbu.",
    },
    [663] = { -- Land Ho!
        description = "Lolo miał wypatrywać gości przez parę godzin, aż kapitan znajdzie skarb. Obóz Blackwater Raiders został w zatoce na dłużej i O’Breen wciąż potrzebuje pomocy.",
    },
    [664] = { -- Drowned Sorrows
        description = "Steelgut nie pogodził się z utratą Maiden’s Folly i załogi. Przy ognisku prosi o rozprawienie się z Daggerspine, którzy uderzyli na statki.",
    },
    [665] = { -- Sunken Treasure
        description = "Phizzlethorpe chce pokazać Blackwater Raiders, że badacze przydają się na wyprawie. Szuka w jaskini sposobu, by odnaleźć elfie klejnoty nawet w ciemnej wodzie.",
    },
    [666] = { -- Sunken Treasure
        description = "Elfie kamienie pokrył morski osad i gołym okiem trudno odróżnić je od skał. Draxlegauge daje ci okulary, które potrafią wskazać prawdziwe klejnoty.",
    },
    [667] = { -- Death From Below
        description = "Daggerspine szykują atak na ocalałych w zatoce, a O’Breen spodziewa się, że rzucą się na niego. Kapitan prosi cię o osłonę przed kolejnymi falami naga.",
    },
    [668] = { -- Sunken Treasure
        description = "Draxlegauge obejrzał wydobyte kamienie i chce, by kapitan też zobaczył znalezisko. To po te klejnoty cała wyprawa przypłynęła do zatoki.",
    },
    [669] = { -- Sunken Treasure
        description = "Załoga O’Breena utknęła przez niski stan wody i nacisk naga. Kapitan posyła cię z próbką elfiego skarbu do Seahorna w Booty Bay, zamiast czekać na odpłynięcie.",
    },
    [670] = { -- Sunken Treasure
        description = "Seahorn uzupełnia zapasy przed dalszymi wyprawami. Korzysta z okazji, żeby powierzyć ci wiadomość dla O’Breena i utrzymać kontakt z załogą w Arathi.",
    },
    [671] = { -- Foul Magics
        description = "Tor’gan poczuł coś niepokojącego w powietrzu i wyśledził źródło w Northfold Manor. Z amuletów Syndicate zamierza dowiedzieć się, jaka magia stamtąd promieniuje.",
    },
    [672] = { -- Raising Spirits
        description = "Historie o Thrallu i Orgrimmarze nie podniosły Gor’mula na duchu. Tor’gan próbuje innego podejścia i szuka oczu raptorów do przygotowania amuletu.",
    },
    [673] = { -- Foul Magics
        description = "Niepokojące zjawiska w Stromgarde Tor’gan przypisuje czarownicy korzystającej z zaklętej kuli. Po próbkach z Northfold chce już zbadać przedmiot Marez Cowl.",
    },
    [674] = { -- Raising Spirits
        description = "Tor’gan chce, żeby siła raptora wróciła Gor’mulowi dawną wolę walki. Pierwszą próbę kryje w amulecie, który masz zanieść orkowi osobiście.",
    },
    [675] = { -- Raising Spirits
        description = "Gor’mul rzuca amulet na ziemię. Rozgoryczenie po latach niewoli jest silniejsze od pierwszej próby Tor’gana i właśnie z taką odpowiedzią wracasz do szamana.",
    },
    [677] = { -- Call to Arms
        description = "Drum Fel uważa, że Witherbark działają wspólnie z ogrami Boulderfist. Atak na trolle ma osłabić pierwszy oddział zdolny zagrozić Hammerfall.",
    },
    [678] = { -- Call to Arms
        description = "Po walce z Witherbark Drum Fel wysyła cię do legowiska Boulderfist w pobliżu krasnoludzkiego mostu. Ogry są drugim partnerem w atakach na Hammerfall.",
    },
    [679] = { -- Call to Arms
        description = "Drum Fel chce zakończyć wyprawę uderzeniem w silniejszych przywódców i szamanów Boulderfist. To kolejny krok po atakach na ich słabsze oddziały.",
    },
    [680] = { -- The Real Threat
        description = "Korin podejrzewa, że Or’Kalar atakuje Hammerfall z nienawiści do Druma. Chce dotrzeć do ogra w Stromgarde, by przeciąć osobisty spór stojący za napaściami.",
    },
    [681] = { -- Northfold Manor
        description = "Nials widzi w Stromgarde trójstronną wojnę milicji, Syndicate i ogrów. Uderzenie na ludzi Syndicate w Northfold ma ograniczyć ich zaplecze poza murami.",
    },
    [682] = { -- Stromgarde Badges
        description = "Przywódcy Syndicate płacą swoim ludziom za walkę z regularną milicją. Nials przyjmuje odznaki jako świadectwo, że w ruinach ubywa przeciwników jego oddziału.",
    },
    [684] = { -- WANTED: Marez Cowl
        description = "Marez Cowl jest jedną z osób pomagających Syndicate rządzić zajętą częścią Stromgarde. Nials ściga ją jako ważną doradczynię ich dowództwa.",
    },
    [685] = { -- WANTED: Otto and Falconcrest
        description = "Falconcrest prowadzi działania Syndicate w Arathi, a pilnuje go Otto. Milicja chce wyeliminować ich obu i odebrać organizacji kierownictwo w Stromgarde.",
    },
    [687] = { -- Theldurin the Lost
        description = "Zerwawszy z Twilight’s Hammer, Theldurin zniknął ze zwojem dotyczącym Myzrael. Osoba znająca jego historię posyła cię za nim, żeby wyjaśnić los więzionej księżniczki.",
    },
    [688] = { -- Myzrael's Allies
        description = "Po poluzowaniu więzów Myzrael chce zebrać siły z dala od swoich strażników. Trop dla Hordy prowadzi do Zaruka, który zajmuje się sprawami kultu w Hammerfall.",
    },
    [691] = { -- Worth Its Weight in Gold
        description = "Malin wysłał swoich pomocników po reagenty Witherbark. Kryten ma listę, ale potrzebuje kogoś, kto zdoła dostać się do plemienia i wrócić z materiałami.",
    },
    [693] = { -- Wand over Fist
        description = "Różdżkę Trelane’a zabrał Kor’gresh do Boulderfist Hall. Skuerto odnalazł ten trop i chce w ten sposób zacząć odzyskiwać wyposażenie maga.",
    },
    [694] = { -- Trelane's Defenses
        description = "Ogry otoczyły Tower of Arathor, a droga do pozostawionego dobytku Trelane’a wymaga uruchomienia obrony. Kryten może przygotować do tego agat.",
    },
    [695] = { -- An Apprentice's Enchantment
        description = "Kryten zaklął kamień, który trzeba przyłożyć do cokołu przy wieży. Skuerto czeka na wiadomość, że będzie można skorzystać z dawnych zabezpieczeń budowli.",
    },
    [696] = { -- Attack on the Tower
        description = "Skuerto wskazuje trzy przedmioty Trelane’a przechowywane w skrzyniach wieży. Po uruchomieniu jej obrony można spróbować odzyskać jego magiczny dobytek.",
    },
    [697] = { -- Malin's Request
        description = "Skuerto i Kryten nie zostaną już długo w Arathi. Zapieczętowany list ma wyjaśnić Malinowi w Stormwind, jak skończyła się praca zlecona jego ludziom.",
    },
    [701] = { -- Guile of the Raptor
        description = "Pierwszy amulet nie odmienił Gor’mula, ale Tor’gan nie rezygnuje. Serce raptora ma nadać następnemu przedmiotowi przebiegłość i żywotność zwierzęcia.",
    },
    [702] = { -- Guile of the Raptor
        description = "Tor’gan nasyca kulę mocą raptora. Liczy, że Gor’mul po kontakcie z nią odzyska cel, którego nie zdołał mu przywrócić sam amulet.",
    },
    [847] = { -- Guile of the Raptor
        description = "Po doświadczeniu mocy kuli Gor’mul po raz pierwszy jest skłonny posłuchać Tor’gana. Zanieś szamanowi wiadomość o tym, że ork przynajmniej zgadza się spróbować dalej.",
    },
    [8384] = { -- Claiming Arathi Basin
        description = "Przymierze potrzebuje zapasów płynących przez Arathi Basin. Udział w walce o gospodarstwa, kopalnię i inne punkty pomaga zabezpieczyć ich dopływ na front.",
        source = "https://legacyofwarcraft.com/db/forever/quest/8384.html",
    },
    [8438] = { -- Conquering Arathi Basin
        description = "Konflikt w Arathi przerodził się w otwartą wojnę. Przedstawiciele Hordy proszą o znaki honoru z Arathi Basin jako świadectwo udziału w walce.",
    },
    [79624] = { -- Anyone Can Cook
        description = "Nieczytelny przepis wygląda na instrukcję przyrządzenia mięsa. Możesz poszukać ogra, który rozpozna pismo i wyjaśni, do czego służy wykaz składników.",
    },
    [79677] = { -- A Quick Grocery Run
        description = "Inne ogry wyśmiewały Skonka, bo jest od nich mniejszy i woli gotować. Teraz potrzebuje dostawy produktów, żeby zrobić danie z przepisu, który mu pokazałeś.",
    },
    [79678] = { -- Taste Testing
        description = "Skonk rozpalił już ogień i może wreszcie przygotować znalezioną potrawę. Chce podzielić się nią z osobą, dzięki której poznał przepis i dostał składniki.",
    },
    [79990] = { -- Stranglethorn Lumber
        description = "Przymierzu brakuje drewna do utrzymania pozycji w Arathi Basin. Liga Arathoru przyjmuje ładunki sprowadzane z tak daleka, jak dżungla Stranglethorn.",
        source = "https://legacyofwarcraft.com/db/forever/quest/79990.html",
    },
    [79991] = { -- Stranglethorn Lumber
        description = "Defilers potrzebują drewna do dalszej walki w Arathi Basin. Horda rozgląda się za zapasami aż w Stranglethorn i nagradza dostarczenie ładunku.",
        source = "https://legacyofwarcraft.com/db/forever/quest/79991.html",
    },
    [92519] = { -- Ward Restocking
        description = "Lekarze z Hammerfall czekają na antidota i eliksiry od Jorella. Gregory podejrzewa, że aptekarz zasiedział się przy pracy na farmie Go’shek i ktoś musi odebrać dostawę.",
    },
    [92707] = { -- The Giant in the Den
        description = "Karwasze goliata są na tyle szerokie, że mógłbyś wsunąć do środka całe ramię. Drum Fel może po tym znalezisku ocenić, co czai się przy ziemiach Boulderfist.",
    },
    [92867] = { -- Ground to Keep
        description = "Lomar chce uchronić resztki dziedzictwa Stromgarde. Obecność Syndicate, ogrów i trolli zagraża miejscom, których strażnicy starają się nie zdradzać intruzom.",
    },
    [92872] = { -- Dutiful Steps
        description = "Alaric pilnuje podziemi razem z dawnymi obrzędami pogrzebowymi Stromgarde. Rozsypanie pyłu w Wielkim Morzu jest pierwszą czynnością, do której dopuszcza przybysza.",
    },
    [95143] = { -- Finding Tan'jani
        description = "Tor’gan szuka brata, który wędrował za czymś, czego nie umiał nazwać. Ostatni trop prowadzi do Rog’mar w Riverglades, gdzie można odszukać Tan’janiego.",
    },
    [95315] = { -- The Riverglades Report
        description = "Nials dowiedział się o sprzymierzonej placówce za mokradłami i o skupiskach wrogów wokół niej. List dla Demara ma nawiązać kontakt z garnizonem Farholde.",
    },
    [97539] = { -- Silky Sutures
        description = "Gregory patrzy na zaniedbane mury Hammerfall i odmawia zgody, żeby podobny los spotkał izbę chorych. Potrzebuje nici do szycia ran w swojej placówce.",
    },

    -- Silverpine Forest
    [99] = { -- Arugal's Folly
        description = "Dalar jest coraz bliżej odtworzenia sposobu, w jaki Arugal podporządkował sobie worgeny. Kajdany z Pyrewood to następna próbka potrzebna do sprawdzenia jego teorii.",
    },
    [421] = { -- Prove Your Worth
        description = "Sylvanas chce rozszerzyć wpływy na południe, ale w Silverpine swoje porządki narzuca Arugal. Dalar zaczyna od sprawdzenia, czy poradzisz sobie z wilkołakami Moonrage.",
    },
    [422] = { -- Arugal's Folly
        description = "Dalar nie rozumie, jak Arugal dostał się kiedyś do Kirin Tor. W dokumentach jego lekarstwa szuka odpowiedzi na pytanie o pochodzenie miejscowej klątwy.",
    },
    [423] = { -- Arugal's Folly
        description = "Lektura zapisków Arugala wzmocniła podejrzenia Dalara. Kajdany noszone przez dwa rodzaje worgenów pomogą zbadać, czym mag związał je ze sobą.",
    },
    [424] = { -- Arugal's Folly
        description = "Dalar potrzebuje więcej czasu na rozpoznanie zaklęć. W międzyczasie zleca ci pozbycie się Grimsona, żeby silny worgen nie przeszkodził w badaniach.",
    },
    [425] = { -- Ivar the Foul
        description = "Rane i Quinn wyruszyli na zwiad razem, ale Ivar zaatakował ich na farmie. Rane chce najpierw powstrzymać ghula, który ciężko zranił jego brata.",
    },
    [428] = { -- Lost Deathstalkers
        description = "Dwaj zwiadowcy mieli rozpoznać północ Silverpine i wrócić z meldunkiem. Hadrec stracił z nimi kontakt i wysyła cię ich śladem.",
    },
    [429] = { -- Wild Hearts
        description = "Rane martwi się, że rana zadana Quinnowi przez ghula nie zagoi się sama. Ze skażonych serc worgów Renferrel może przyrządzić lek.",
    },
    [430] = { -- Return to Quinn
        description = "Renferrel przygotował miksturę dla rannego zwiadowcy. Quinn czeka na nią na farmie, podczas gdy aptekarz wraca już do swoich badań.",
    },
    [435] = { -- Escorting Erland
        description = "Erland ukrył się przed wilkami, które oblegają jego kryjówkę. Musi zdać meldunek Rane’owi, więc liczy, że odprowadzisz go przez las.",
    },
    [437] = { -- The Dead Fields
        description = "Nieumarłe gnolle używają opuszczonej farmy jako bazy, a wysłane tam patrole odpędza zjawa. Hadrec chce uderzyć w Nightlash, która broni Dead Fields.",
    },
    [438] = { -- The Decrepit Ferry
        description = "Na starym promie roi się od sług Plagi. Hadrec chce ustalić, co skłoniło nieumarłych do zajęcia tego konkretnego brzegu jeziora.",
    },
    [439] = { -- Rot Hide Clues
        description = "Wśród ciał zgromadzonych na łodzi widać rękę kobiety z pierścieniem. Ozdoba może pozwolić ustalić, kim była ofiara i skąd Plaga ją zabrała.",
    },
    [440] = { -- The Engraved Ring
        description = "O pierścieniu Deliah Hadrec wie tylko tyle, ile mówi grawerunek. Sevren w Brill może dopasować imię do wpisu o niedawno zmarłej osobie.",
    },
    [441] = { -- Raleigh and the Undercity
        description = "Sevren odnalazł męża kobiety pasującej do tropu z pierścienia. Raleigh mieszka teraz w Undercity i może potwierdzić, czy ozdoba należała do jego Deliah.",
    },
    [442] = { -- Assault on Fenris Isle
        description = "Hadrec jest gotów uderzyć w twierdzę Plagi na Fenris Isle. Celem jest Thule Ravenclaw, który wykorzystał wyspę jako oparcie dla swoich nieumarłych.",
    },
    [443] = { -- Rot Hide Ichor
        description = "Zanim Forsaken zaatakują Fenris Isle, muszą ustalić, kto stworzył rot hide. Renferrel podejrzewa, że odpowiedź kryje się w płynie krążącym w ich żyłach.",
    },
    [444] = { -- Rot Hide Origins
        description = "Rozłożenie płynu na składniki ujawniło ślady nekromancji oraz magii czarnoksięskiej. Renferrel odsyła próbkę do Bethora, który może rozpoznać autora.",
    },
    [446] = { -- Thule Ravenclaw
        description = "Bethor rozpoznał dzieło dawnego kolegi, Thule’a Ravenclawa. Utalentowany mag zwrócił się wcześniej przeciw swoim towarzyszom, a jego metody obciążają go również teraz.",
    },
    [447] = { -- A Recipe For Death
        description = "Renferrel chce stworzyć plagę zdolną uderzyć w ludzi i w armię Arthasa. Pierwsze próbki z lasu wysyła przełożonemu z Królewskiego Towarzystwa Aptekarskiego.",
    },
    [448] = { -- Report to Hadrec
        description = "Renferrel przekazuje sprawę Fenris Isle wojskowym. Przed wyprawą Hadrec może uzupełnić wieści aptekarza o informacje z patroli.",
    },
    [449] = { -- The Deathstalkers' Report
        description = "Quinn dochodzi do siebie, ale Rane nie chce dłużej przetrzymywać wyniku rozpoznania. Hadrec potrzebuje raportu o lesie do dalszych działań Forsaken.",
    },
    [450] = { -- A Recipe For Death
        description = "Klątwa Arugala dosięgła także aptekarza Berarda w Pyrewood. Faranell chce odzyskać jego dziennik, by Towarzystwo nie straciło jego badań.",
    },
    [451] = { -- A Recipe For Death
        description = "W zapiskach Berarda pojawia się sugestia, że mchy z potworów Lordamere mogą przydać się przy pracy nad nową plagą. Renferrel każe sprawdzić to na wyspach jeziora.",
    },
    [452] = { -- Pyrewood Ambush
        description = "Arugal zajmuje się sprawami twierdzy i kieruje Pyrewood przez miejscową radę. Faerleia chce wykorzystać jej zebranie, żeby odebrać magowi pośredników.",
    },
    [460] = { -- Resting in Pieces
        description = "Alaric służył Thule’owi jako ochroniarz, a teraz została po nim gadająca głowa. Prosi o zaniesienie do własnego grobu, zanim znajdą go nieumarłe gnolle.",
    },
    [461] = { -- The Hidden Niche
        description = "Alaric pamięta wnękę w twierdzy Thule’a. Chce naprowadzić cię na schowany przedmiot, który łączył Ravenclawa z jego dawnymi towarzyszami.",
    },
    [477] = { -- Border Crossings
        description = "Magowie Dalaranu wspierają ludzi z Ambermill i wysyłają skrzynie w stronę Pyrewood. Allister chce dowiedzieć się, co przewożą przed kolejną dostawą.",
    },
    [478] = { -- Maps and Runes
        description = "W skrzyni z transportu czarodziejów znalazł się wisiorek zapisany znakami. Allister może zlecić zbadanie przedmiotu i odczytać z niego zamiary Dalaranu.",
    },
    [479] = { -- Ambermill Investigations
        description = "Dalar szuka źródła magii używanej w Ambermill. W tym czasie Allister każe zabrać wisiorki miejscowym magom i strażnikom, żeby spowolnić ich pracę.",
    },
    [480] = { -- The Weaver
        description = "Kirin Tor próbuje obudzić węzeł energii przy Ambermill. Allister chce odebrać magom przywódcę ich prac, arcymaga zwanego Weaverem.",
    },
    [481] = { -- Dalar's Analysis
        description = "Allister rozpoznał w wisiorku trop, ale kieruje cię do Dalara po odczytanie run. Od tego, co mag zobaczy na przedmiocie, zależy dalszy ruch Forsaken.",
    },
    [482] = { -- Dalaran's Intentions
        description = "Dalar przypomina sobie, że Kirin Tor znał uśpiony węzeł magii w Ambermill. Przemycane przedmioty nabierają sensu, jeśli magowie zamierzają go obudzić.",
    },
    [491] = { -- Wand to Bethor
        description = "Trójka młodych magów splotła kiedyś swoje różdżki na znak przyjaźni. Odnaleziony przedmiot jest dla Bethora pamiątką po tym, kim Thule był przed zdradą.",
    },
    [493] = { -- Journey to Hillsbrad Foothills
        description = "Towarzystwo Aptekarskie naciska na postępy w pracach nad plagą. Renferrel wysyła wyniki z Silverpine do Lydona w Tarren Mill, by mógł je wykorzystać.",
    },
    [516] = { -- Beren's Peril
        description = "Allister spodziewa się ataku grupy nieumarłych ukrywającej się w Beren’s Peril. Chce zaskoczyć ich pierwszym uderzeniem, zanim zbiorą siły przeciw Sepulcher.",
    },
    [530] = { -- A Husband's Revenge
        description = "Raleigh poznał sprawcę śmierci żony. Za życia Valdred był jego przyjacielem, a teraz Raleigh chce odzyskać choć tyle sprawiedliwości, ile może mu dać zemsta.",
    },
    [3221] = { -- Speak with Renferrel
        description = "Po pomocy dwóm zwiadowcom wzywa cię Renferrel. Hadrec nie zna szczegółów, ale aptekarz chce wrócić do sprawy serc użytych w leczeniu rannego.",
    },
    [6321] = { -- Supplying the Sepulcher
        description = "Hadrec kazał sprawdzić zapasy strażników Sepulcher. Podrig prosi o dostarczenie zamówienia do mistrza nietoperzy, by w lesie nie zabrakło wyposażenia.",
    },
    [6322] = { -- Michael Garrett
        description = "Gordon spakował zaopatrzenie dla Sepulcher. Michael Garrett w stolicy może przygotować lot powrotny z przesyłką.",
    },
    [6323] = { -- Ride to the Undercity
        description = "Karos organizuje lot do Undercity. Tam Gordon Wendham przyjmuje zamówienie Podriga i kompletuje sprzęt dla straży z Silverpine.",
    },
    [6324] = { -- Return to Podrig
        description = "Dostawa Gordona jest gotowa do powrotu do Sepulcher. Michael może wysłać ją wraz z tobą do Karosa, skąd odbierze ją Podrig.",
    },
    [91920] = { -- Wild Eyes
        description = "Pierwsza mikstura nie przyniosła Quinnowi wyraźnej ulgi. Zwiadowca wskazuje na miejscowe murloki, których oczy mogą się przydać przy kolejnej próbie.",
    },
    [91921] = { -- Return to Quinn (Again)
        description = "Renferrel przygotował drugą miksturę i sam wspomina o zużytych sercach. Quinn nadal czeka na pomoc na Ivar Patch.",
    },
    [95883] = { -- The Tortured Soul
        description = "Przy ołtarzu ktoś zostawił niemal wszystkie składniki. Notatka wskazuje, że do ukończenia przygotowań w Beren’s Peril brakuje jeszcze udręczonej duszy.",
    },
    [95884] = { -- The Offering Stone
        description = "Większość zapisków jest nieczytelna, ale zachowała się wzmianka o kamieniu ofiarnym. W Beren’s Peril można dzięki niej odnaleźć miejsce rozpoczętego rytuału.",
    },
    [95885] = { -- The Offering of Blood
        description = "Rytuał przy kamieniu wymaga ostatniego daru. Wzmianka o dobrowolnej ofierze brzmi znacznie groźniej, gdy masz już udręczoną duszę przy sobie.",
    },
    [95981] = { -- Watching the Roads
        description = "Wisiorki to dla Allistera tylko jeden ślad dostaw Kirin Tor. Chce uderzyć w ich patrole na drogach, którymi relikty trafiają do Ambermill.",
    },
    [98298] = { -- Arugal's Folly
        description = "Po własnych próbach Dalar coraz bardziej wątpi, by Arugal sam stworzył worgeny. Ślady z ich ciał mają pozwolić sprawdzić, jak daleko naprawdę sięgała jego magia.",
    },
    [98299] = { -- Stop the Spread
        description = "Po zbadaniu worgenów Dalar zastanawia się, którędy klątwa przechodzi na kolejnych ludzi. Uchodźcy z Silverpine stają się częścią jego śledztwa.",
        source = "https://legacyofwarcraft.com/db/forever/quest/98299.html",
    },

    -- Hillsbrad Foothills
    [494] = { -- Time To Strike
        description = "Lesh prowadzi rozpoznanie w pobliżu ludzkiej osady. Prosi o dostarczenie meldunku Darthalii, bo musi zostać na stanowisku i nadal obserwować Hillsbrad.",
    },
    [496] = { -- Elixir of Suffering
        description = "Lydon prowadzi próby, które mają przyspieszyć działania Forsaken przeciw ludziom. Pierwszy eliksir w Tarren Mill wymaga próbek z niedźwiedzi i pająków.",
    },
    [498] = { -- The Rescue
        description = "Krusk przybył sprawdzić Syndicate i odzyskać przedmiot dla wodza. Jego towarzysze wpadli podczas zwiadu w Durnholde, więc pierwszeństwo ma odbicie Drulla i Tog’thara.",
    },
    [499] = { -- Elixir of Suffering
        description = "Lydon zmieszał składniki i nazwał wynik Eliksirem Cierpienia. Chce sprawdzić go na Umpim, zanim uzna próbę za zakończoną.",
    },
    [501] = { -- Elixir of Pain
        description = "Spokój Hillsbrad drażni Lydona, który ma już pomysł na następną próbę. Tym razem do przyrządzenia mikstury potrzeba mu krwi górskich lwów.",
    },
    [502] = { -- Elixir of Pain
        description = "Z krwi lwów Lydon sporządził Eliksir Bólu. Do prób wybiera Stanleya, psa z gospodarstwa pod Hillsbrad, którego los zainteresuje później śledczych Przymierza.",
    },
    [503] = { -- Gol'dir
        description = "Dokumenty z infiltracji wskazują, że Syndicate przenieśli Gol’dira do większej bazy. Krusk posyła cię na północ, gdzie wciąż może być trzymany pod kluczem.",
        tip = "Klucz ma Syndicate Jailor w kryjówce Syndykatu w Strahnbrad. Zabierz Rusted Iron Key, podejdź do więzionego Gol’dira i oddaj mu klucz.",
    },
    [506] = { -- Blackmoore's Legacy
        description = "Aliden Perenolde wyjawił jeńcowi część planu dotyczącego orków. Po uwolnieniu Gol’dir chce, żeby Krusk poznał zamiary człowieka, który nazywa siebie panem tych ziem.",
    },
    [507] = { -- Lord Aliden Perenolde
        description = "Zeznania Gol’dira skłaniają Kruska do działania przeciw Alidenowi. W posiadłości rodu masz też odnaleźć Elysę, która wie, co stało się z wisiorkiem Tarethy.",
    },
    [508] = { -- Taretha's Gift
        description = "Elysa chce się pozbyć wisiorka i wszystkiego, co przypomina jej o Alidenie. Krusk czeka na pamiątkę po Tarecie, której imię wciąż coś dla orków znaczy.",
    },
    [509] = { -- Elixir of Agony
        description = "Sylvanas chce postępów, choć Lydon wolałby przyglądać się starciom ludzi z Plagą z daleka. Kwiaty Mudsnout mają się stać podstawą następnego eliksiru.",
    },
    [513] = { -- Elixir of Agony
        description = "Lydon zamienia kwiaty w mieszaninę, ale potrzebuje wkładu Faranella. Próbkę trzeba zanieść do Undercity, gdzie zwierzchnik Towarzystwa może dodać własny składnik.",
    },
    [515] = { -- Elixir of Agony
        description = "Faranell dodał do preparatu składnik rozkładu. Ukończenie mieszaniny wymaga jeszcze eliksiru oraz próbek od stworzeń z wybrzeża przy Hillsbrad.",
    },
    [517] = { -- Elixir of Agony
        description = "Lydon chce przetestować gotową miksturę na ludziach, którym nie trzeba będzie jej podawać siłą. Beczka piwa z Dun Garok ma posłużyć mu za kamuflaż.",
    },
    [518] = { -- The Crown of Will
        description = "Mug’Thol z ogrami Crushridge zajął ruiny Alteracu. Melisara zaczyna od osłabienia jego oddziałów, bo wśród tylu obrońców trudno byłoby dosięgnąć wodza.",
    },
    [519] = { -- The Crown of Will
        description = "Melisara zna trzech dowódców, na których opiera się władza Mug’Thola. Chce odebrać mu ich wsparcie przed ostatecznym uderzeniem w ogry.",
    },
    [520] = { -- The Crown of Will
        description = "Po pokonaniu podwładnych można spróbować odebrać Mug’Tholowi Koronę Woli. Dla Melisary to cel starcia, które zaczęło się od szeregowych ogrów w ruinach.",
    },
    [521] = { -- The Crown of Will
        description = "Melisara chce przekazać Koronę Woli Sylvanas za pośrednictwem Sharlindry. Jej ostrzeżenie pokazuje, że odzyskany przedmiot nie jest zwyczajnym insygnium.",
    },
    [524] = { -- Elixir of Agony
        description = "Darthalia podejrzewała, że wśród więzionych farmerów jest strateg ze Stormwind. Lydon chce wykorzystać ludzi zatrzymanych obok do przetestowania napoju z zatrutej beczki.",
    },
    [527] = { -- Battle of Hillsbrad
        description = "Darthalia wykonuje rozkazy Varimathrasa, który chce zdławić ludzką obecność w Hillsbrad. Pierwsze uderzenie wyznacza na północnych gospodarstwach.",
    },
    [528] = { -- Battle of Hillsbrad
        description = "Po napaści na farmy mieszkańcy uciekają na południowe pola. Zwiadowcy zdali relację Darthalii, która każe ścigać właśnie tych uciekających ludzi.",
    },
    [529] = { -- Battle of Hillsbrad
        description = "Osada stawia opór, bo miejscowa kuźnia zbroi mieszkańców. Wyprawa Darthalii ma odebrać ludziom zapas żelaza i powstrzymać kowali przed dalszym uzbrajaniem obrońców.",
    },
    [532] = { -- Battle of Hillsbrad
        description = "Po osłabieniu osady Darthalia każe uderzyć w ratusz. Spis mieszkańców i publiczne obwieszczenie mają trafić w ręce napastników albo zostać zniszczone.",
    },
    [533] = { -- Infiltration
        description = "Krusk dowiedział się, że Syndicate przenoszą Gol’dira między kryjówkami. Potrzebuje dokumentów, żeby z plotek przejść do poszukiwań w konkretnym miejscu.",
    },
    [536] = { -- Down the Coast
        description = "Farrena przeniesiono ze straży Stormwind do portu, którego zapachu nie znosi. Murloki z Western Strand są pierwszym wyzwaniem, przy którym może się wykazać na nowym stanowisku.",
    },
    [539] = { -- Battle of Hillsbrad
        description = "Z ksiąg ratusza wynika, że Azureload zaopatruje zbrojownie Przymierza w rudę. Po uderzeniu na kowali Darthalia chce uderzyć w źródło żelaza.",
    },
    [540] = { -- Preserving Knowledge
        description = "Dibbs martwi się o zbiory pozostałe w ruinach Alteracu, które zajęły ogry. Szczególnie zależy mu na oprawionym egzemplarzu historii o ramieniu Gri’leka.",
    },
    [541] = { -- Battle of Hillsbrad
        description = "Krasnoludzkie Dun Garok wspiera ludzi walczących w Hillsbrad. Darthalia chce złamać ten sojusz, atakując załogę twierdzy razem z kapitanem Ironhillem.",
    },
    [544] = { -- Prison Break In
        description = "Czterech Forsaken porzuciło Undercity, a ślady prowadzą do okolic Dalaranu. Wordeen odkłada własne badania, żeby odzyskać związane z ich ucieczką kamienie.",
    },
    [546] = { -- Souvenirs of Death
        description = "Samsa zazdrości wyprawy przeciw ludziom i chce choć trofeów z samej walki. Dlatego zbieranie czaszek można połączyć z wcześniejszymi rozkazami Darthalii.",
    },
    [547] = { -- Humbert's Sword
        description = "Humbert stracił miecz, gdy obserwował Dun Garok z ukrycia. Nie chce wracać do przełożonej bez wyposażenia i prosi cię o odzyskanie go z krasnoludzkiego posterunku.",
    },
    [549] = { -- WANTED: Syndicate Personnel
        description = "Darthalia ogłosiła polowanie na ludzi Syndicate w imieniu Sylvanas. Rozkaz obejmuje ich szpiegów i strażników, którzy działają wokół dawnych posiadłości Alteracu.",
    },
    [550] = { -- Battle of Hillsbrad
        description = "Po uderzeniach na gospodarstwa, miasteczko i krasnoludzki garnizon Darthalia wystawiła ci pochwałę. To Varimathras w Undercity ma otrzymać meldunek o kampanii.",
    },
    [552] = { -- Helcular's Revenge
        description = "Helcularowi przerwano rytuał, który miał uczynić z niego lisza. Thaivand próbuje odtworzyć dzieło mistrza i najpierw potrzebuje jego berła zabranego z gór.",
    },
    [553] = { -- Helcular's Revenge
        description = "Thaivand wysyła cię do trzech ognisk, które Helcular przygotował do rytuału. Naładowane berło ma dokończyć zaklęcie przy grobie w Southshore.",
        tip = "Naładuj Helcular’s Rod przy płomieniach Azel i Veraz w jaskini yeti w Hillsbrad, a potem przy Flame of Uzel w Growless Cave w Alterac. Uzel to też miejsce przywołania Frostmawa. Z naładowanym kosturem idź do grobu Helculara w Southshore.",
    },
    [555] = { -- Soothing Turtle Bisque
        description = "Jessen uważa swój krem z żółwia za wizytówkę kuchni Southshore. Chętnie go przyrządzi, jeśli ktoś dostarczy świeże mięso i przyprawy.",
    },
    [556] = { -- Stone Tokens
        description = "Bel’varil wie, że Kirin Tor używa kamiennych znaków do kierowania żywiołakami. Chce zbadać te, które magowie wykorzystują w pobliżu Hillsbrad.",
    },
    [557] = { -- Bracers of Binding
        description = "Zebrane wcześniej kamienie były tylko częścią systemu Dalaranu. Bel’varil szuka teraz obręczy noszonych przez żywiołaki, żeby mag mógł porównać obie strony więzi.",
    },
    [559] = { -- Farren's Proof
        description = "Redpathowi nie wystarcza doniesienie o pokonanych murlokach. Farren prosi o namacalny dowód z Western Strand, bo inaczej dowódca wciąż widzi tę sprawę jako nierozwiązaną.",
    },
    [560] = { -- Farren's Proof
        description = "Farren zebrał dowody, o które upominał się Redpath, i nie chce ich dłużej trzymać. Zanosząc worek marszałkowi, kończysz jego spór o meldunek z wybrzeża.",
    },
    [561] = { -- Farren's Proof
        description = "Redpath po obejrzeniu dowodów przenosi uwagę na wschodni brzeg. Farren ma się zająć naga i następnym razem złożyć raport osobiście.",
    },
    [562] = { -- Stormwind Ho!
        description = "Dawny przełożony Farrena ostrzega, że dowództwo Przymierza interesuje się naga. Wyprawa na Eastern Strand ma pomóc ocenić, co planują przy lądzie.",
    },
    [563] = { -- Reassignment
        description = "Po zbadaniu naga Farren może wysłać raport do Stormwind. Jego dawny nauczyciel, major Samuelson, to człowiek, który dopilnuje, by dokument przeczytano.",
    },
    [564] = { -- Costly Menace
        description = "Malvew już tracił konie przez Forsaken i Syndicate. Drapieżniki ze wzgórz pogarszają sytuację, więc stajenny z Southshore prosi o ograniczenie ich liczby.",
    },
    [565] = { -- Bartolo's Yeti Fur Cloak
        description = "Bartolo zachwala sławę swoich peleryn w całym Przymierzu. Do płaszcza z yeti potrzebuje zarówno futra ze wzgórz, jak i zwykłych materiałów krawieckich.",
    },
    [566] = { -- WANTED: Baron Vardus
        description = "Darthalia wyznaczyła nagrodę za Vardusa jako wysokiego rangą członka Syndicate. Ostatnie doniesienia o baronie prowadzą na północ od Tarren Mill, w stronę Alteracu.",
    },
    [567] = { -- Dangerous!
        description = "Darthalia wyznaczyła nagrody za czworo ludzi z Hillsbrad. Forsaken obwiniają Whitesteeda, Wilkesa i Hacketta o śmierć swoich ludzi, a Kalabę o zasadzkę na transport z Undercity.",
    },
    [657] = { -- Hints of a New Plague?
        description = "W przejętej teczce są ślady eksperymentów aptekarza Jorella na farmie Go’shek. Quae chce, żeby Kinelory poznała ten trop przed dalszym działaniem.",
    },
    [658] = { -- Hints of a New Plague?
        description = "Quae i Kinelory obserwują farmę w Arathi. Ujrzały kurierkę wychodzącą z jednego z domów i chcą przejąć dokumenty przed dotarciem posłańca do celu.",
    },
    [659] = { -- Hints of a New Plague?
        description = "Nagła przemiana psa Stanleya zwróciła uwagę Phina. Wysyła cię do dwojga zwiadowców w Arathi, którzy szukają powiązania między takim zdarzeniem a pracą aptekarzy.",
    },
    [660] = { -- Hints of a New Plague?
        description = "Kinelory chce zdobyć na farmie próbki, do których dotąd nie dotarła. Osłaniając jej powrót do Quae, pomagasz ochronić wynik dochodzenia.",
    },
    [661] = { -- Hints of a New Plague?
        description = "Kinelory wróciła z farmy, a zebrane znaleziska dają Quae trop w sprawie nowej plagi. O tym, czego dowiedział się zwiad, trzeba teraz powiadomić Phina w Southshore.",
    },
    [676] = { -- The Hammer May Fall
        description = "Tallow ma wiadomości o problemach Hammerfall i szuka kogoś, kto poradzi sobie z ogrami. Z pierwszym dowodem walki posyła cię prosto do Druma w Arathi.",
    },
    [95993] = { -- Useless Lump of Coal
        description = "W skrzyni leżał tylko zimny kawałek węgla. Znalezisko wygląda na bezwartościowe, choć opis sugeruje, że ktoś może mieć wobec niego inne plany.",
        source = "https://legacyofwarcraft.com/db/forever/quest/95993.html",
    },
    [98059] = { -- Hillsbrad's Hoard
        description = "Kapitan McManus chce odpowiedzi miejscowej rady, która ignoruje kolejne listy. Zostawiając podanie na stole w ratuszu, docierasz do ludzi omijających jego pośredników.",
    },
    [98071] = { -- Brewer's Trade
        description = "Bilger wynegocjował wymianę trunków z krasnoludami w Dun Garok. Zapas cenionego wina Fallrook ma mu pomóc sprowadzić z twierdzy potrzebne zaopatrzenie.",
    },
    [98094] = { -- Scout Support
        description = "Po udanym meldunku Darthalia wysyła cię z nowymi rozkazami na pozycję kolejnego Deathstalkera. Masoj obserwuje teren na południe od Tarren Mill.",
    },
    [98095] = { -- Valuable Vantages
        description = "Patrole na nietoperzach potrzebują punktów orientacyjnych przy przerzucaniu oddziałów. Masoj prosi o odtworzenie sygnałów na trzech wzniesieniach za pomocą fiolek aptekarza.",
    },
    [99326] = { -- Your First Horse
        description = "Hodowca przedstawia konie z linii wywodzących się z Lordaeronu i miejscowych stad. Zanim zdecydujesz, który ma ci towarzyszyć, możesz obejrzeć każdego z osobna.",
        source = "https://legacyofwarcraft.com/db/forever/quest/99326.html",
    },
    -- Darkspear Islands
    [98887] = {description = "Posiłki z Theramore utrzymują przyczółek na wyspach. Chorąży Hordy zbiera znaki honoru od graczy wspierających Darkspear Raiders w walce o archipelag."},
    [98888] = {description = "Posiłki z Theramore utrzymują przyczółek na wyspach. Chorąży Hordy zbiera znaki honoru od graczy wspierających Darkspear Raiders w walce o archipelag."},
    [98889] = {description = "Posiłki z Theramore utrzymują przyczółek na wyspach. Chorąży Hordy zbiera znaki honoru od graczy wspierających Darkspear Raiders w walce o archipelag."},
    [98890] = {description = "Posiłki z Theramore utrzymują przyczółek na wyspach. Chorąży Hordy zbiera znaki honoru od graczy wspierających Darkspear Raiders w walce o archipelag."},
    [98891] = {description = "Posiłki z Theramore utrzymują przyczółek na wyspach. Chorąży Hordy zbiera znaki honoru od graczy wspierających Darkspear Raiders w walce o archipelag."},
    [98892] = {description = "Posiłki z Theramore utrzymują przyczółek na wyspach. Chorąży Hordy zbiera znaki honoru od graczy wspierających Darkspear Raiders w walce o archipelag."},
    [98893] = {description = "Posiłki z Theramore utrzymują przyczółek na wyspach. Chorąży Hordy zbiera znaki honoru od graczy wspierających Darkspear Raiders w walce o archipelag."},
    [98894] = {description = "Posiłki z Theramore utrzymują przyczółek na wyspach. Chorąży Hordy zbiera znaki honoru od graczy wspierających Darkspear Raiders w walce o archipelag."},
    [98895] = {description = "Ekspedycja Theramore próbuje utrzymać pozycje zdobyte na wyspach. Jej oficer przyjmuje znaki honoru jako dowód udziału w walkach z Darkspear Raiders."},
    [98896] = {description = "Ekspedycja Theramore próbuje utrzymać pozycje zdobyte na wyspach. Jej oficer przyjmuje znaki honoru jako dowód udziału w walkach z Darkspear Raiders."},
    [98897] = {description = "Ekspedycja Theramore próbuje utrzymać pozycje zdobyte na wyspach. Jej oficer przyjmuje znaki honoru jako dowód udziału w walkach z Darkspear Raiders."},
    [98898] = {description = "Ekspedycja Theramore próbuje utrzymać pozycje zdobyte na wyspach. Jej oficer przyjmuje znaki honoru jako dowód udziału w walkach z Darkspear Raiders."},
    [98899] = {description = "Ekspedycja Theramore próbuje utrzymać pozycje zdobyte na wyspach. Jej oficer przyjmuje znaki honoru jako dowód udziału w walkach z Darkspear Raiders."},
    [98900] = {description = "Ekspedycja Theramore próbuje utrzymać pozycje zdobyte na wyspach. Jej oficer przyjmuje znaki honoru jako dowód udziału w walkach z Darkspear Raiders."},
    [98901] = {description = "Ekspedycja Theramore próbuje utrzymać pozycje zdobyte na wyspach. Jej oficer przyjmuje znaki honoru jako dowód udziału w walkach z Darkspear Raiders."},
    [98902] = {description = "Ekspedycja Theramore próbuje utrzymać pozycje zdobyte na wyspach. Jej oficer przyjmuje znaki honoru jako dowód udziału w walkach z Darkspear Raiders."},
    [98903] = {description = "Z Northwatch Hold Brelinda McFarry wysyła żołnierzy, by wzmocnili ekspedycję Theramore. O wyniku meldujesz jej po zwycięstwie na polu bitwy."},
    [98904] = {description = "Z Northwatch Hold Brelinda McFarry wysyła żołnierzy, by wzmocnili ekspedycję Theramore. O wyniku meldujesz jej po zwycięstwie na polu bitwy."},
    [98905] = {description = "Z Northwatch Hold Brelinda McFarry wysyła żołnierzy, by wzmocnili ekspedycję Theramore. O wyniku meldujesz jej po zwycięstwie na polu bitwy."},
    [98906] = {description = "Nizook Boof chce przełamać impas na wyspach, których bronią trolle Darkspear. Z wiadomością o zwycięstwie wróć do niego na Merchant Coast."},
    [98907] = {description = "Nizook Boof chce przełamać impas na wyspach, których bronią trolle Darkspear. Z wiadomością o zwycięstwie wróć do niego na Merchant Coast."},
    [98908] = {description = "Nizook Boof chce przełamać impas na wyspach, których bronią trolle Darkspear. Z wiadomością o zwycięstwie wróć do niego na Merchant Coast."},
    [98910] = {description = "Podstawowa paczka zaopatrzenia dla walczących po stronie Darkspear. Ten wariant odpowiada najniższemu przedziałowi pola bitwy."},
    [98911] = {description = "Standardowa paczka zaopatrzenia dla walczących po stronie Darkspear. Przeznaczono ją dla środkowego przedziału pola bitwy."},
    [98912] = {description = "Najwyższy z trzech pakietów zaopatrzenia Darkspear Raiders. To wariant dla graczy w najwyższym przedziale pola bitwy."},
    [98913] = {description = "Podstawowa paczka zapasów ekspedycji Theramore dla najniższego przedziału pola bitwy."},
    [98914] = {description = "Standardowy pakiet ekspedycji Theramore dla uczestników w środkowym przedziale pola bitwy."},
    [98915] = {description = "Zaawansowane zaopatrzenie ekspedycji Theramore przeznaczone dla najwyższego przedziału pola bitwy."},
    [98917] = {description = "Brelinda chce złamać opór Hordy na całym archipelagu. Jej zadanie wymaga zwycięstwa z jednoczesną kontrolą wszystkich czterech posterunków."},
    [98918] = {description = "Przymierze chce utrzymać większość przyczółków i wygrać starcie. Brelinda uzna zwycięstwo z co najmniej trzema posterunkami jednocześnie."},
    [98919] = {description = "Nizook chce pokazać, że Darkspear mogą utrzymać większość wysp. Wygraj dla Hordy, mając pod kontrolą co najmniej trzy posterunki naraz."},
    -- Darnassus
    [730] = {description = "Krasnoludzkie znaleziska z Khaz Modan przekonały badaczy, że warto szukać śladów dawnej cywilizacji także w Darkshore. Wieści o ekipie urywają się przy Auberdine."},
    [1047] = {description = "Cenarion Circle szuka ludzi do zbadania pustkowi na zachód od Tanaris. W Darnassus pierwszy meldunek o wyprawie składasz Fandralowi Staghelmowi."},
    [2518] = {description = "Kiedyś srebrne nici Lady Sathrah zbierały leczniczą rosę dla świątyni Elune. Od kiedy wielka pajęczyca oszalała, kapłanka A’moora potrzebuje jej kądziołków do rytuału."},
    [2519] = {description = "Siostra Aquinne kieruje cię do kapłanki A’moory. Chodzi o leśne stworzenie, które kiedyś służyło świątyni, a teraz wymaga interwencji."},
    [2520] = {description = "W świątynnej fontannie składasz Elune ofiarę z kądziołków Lady Sathrah. Obrzęd ma pozwolić spocząć stworzeniu, które niegdyś przynosiło świątyni cenny dar."},
    [3763] = {description = "Druidzi z Darnassus szukają doświadczonych podróżników do prac badawczych. Szczegóły przedsięwzięcia zatrzymał dla siebie archidruid Fandral."},
    [3764] = {description = "Fandral chce ustalić, czy ziemia z krateru Un’Goro faktycznie ma niezwykłe właściwości. Jenal w Cenarion Enclave przyjmuje próbki do badań."},
    [3781] = {description = "Z nasion Tharlendris hodowanych na glebie Un’Goro wyrastają różne zioła, w tym tajemnicze morrowgrain. Zaświadczenie Fandrala pozwala zacząć doświadczenia u Mathrengyla."},
    [3785] = {description = "Mathrengyl przekazuje ci wyposażenie do uprawy ziół na glebie z krateru. Potrzebuje zapasu morrowgrain, by druidzi mogli dalej badać tę roślinę."},
    [3803] = {description = "Po próbie uprawy możesz nadal dostarczać morrowgrain do Cenarion Enclave. Druidzi zużywają kolejne porcje w ramach tego samego programu badań."},
    [4493] = {description = "Podobieństwa między rojami z różnych części Kalimdoru niepokoją Fandrala. Alchemik Pestlezugg w Gadgetzan ma pomóc wyjaśnić, skąd silithidy się biorą i co napędza ich ekspansję."},
    [4510] = {description = "Ślady z Un’Goro podważyły teorię Fandrala o pochodzeniu silithidów. W czasie gdy druidzi oceniają wyniki, możesz odebrać wynagrodzenie u Idriany."},
    [5091] = {description = "Wieści o Pladze docierają do stolicy nocnych elfów. Stormwind wzywa ochotników do Chillwind Camp, skąd wyprawą dowodzi Ashlam Valorfist."},
    [6344] = {description = "Nessa Shadowsong handluje przy porcie Rut’theran i potrzebuje przewoźnika dla przesyłki do Darkshore. Z Darnassus do wioski prowadzi portal."},
    [6761] = {description = "Fandral przekazuje wezwanie z Moonglade Mathrengylowi. Jego chłodna reakcja zdradza napięcie między kierownictwem w Darnassus a druidami skupionymi wokół Remulosa."},
    [6762] = {description = "Rabine Saturna organizuje w imieniu Remulosa rekonesans dalej na zachód od Un’Goro. Mathrengyl wysyła cię do Nighthaven po przydział."},
    [7792] = {description = "Pierwsza zbiórka tkanin na rzecz Darnassus dotyczy wełny. Przyjmując ją, kwatermistrz uznaje twój wkład w zapasy miasta."},
    [7798] = {description = "W drugiej zbiórce Darnassus prosi o jedwab. To kolejny gatunek tkaniny przyjmowany przez tego samego kwatermistrza."},
    [7799] = {description = "Po podstawowych tkaninach Darnassus zbiera mageweave. Każdy materiał ma osobne zlecenie i własny próg dostępności."},
    [7800] = {description = "Pierwszą darowiznę z runecloth Darnassus rozlicza jako osobne zadanie. Potem można dokładać kolejne partie materiału."},
    [7801] = {description = "Kwatermistrz Darnassus przyjmuje następne partie runecloth, kiedy pierwsza darowizna została rozliczona. To powtarzalny sposób wspierania miasta."},
    [95511] = {description = "Pierwszego szablastozębnego wierzchowca wybierasz spośród kotów hodowanych przez nocne elfy. Lelanai pozwala ci obejrzeć zwierzęta przed podjęciem decyzji."},
    [97074] = {description = "Jartsam uczy podstaw jazdy na szablastozębnym kocie. Po szkoleniu Lelanai pomaga dobrać pierwszego wierzchowca."},
    [98067] = {description = "Sentinel Dalia Sunblade prosi o rozstawienie sów w ważnych punktach stolicy. Dla strażniczek Elune obserwacja miasta jest częścią służby obok wart i modlitwy."},
    [98391] = {description = "Siostra Aquinne reprezentuje kapłanki Elune. To do niej należy zgłosić się po zadanie związane ze świątynią w Darnassus."},
    [99205] = {description = "Jartsam szkoli doświadczonego jeźdźca w jeździe na opancerzonym sabercacie. Po nauce hodowlą i wyborem kota zajmuje się Lelanai."},
    [99214] = {description = "Po zaawansowanym szkoleniu możesz związać się z jednym z opancerzonych kotów Darnassus. Najpierw obejrzyj dostępne zwierzęta u Lelanai."},
    -- Thunder Bluff
    [264] = {description = "Clarice została sama, gdy Yuriv wybrał krucjatę. Po jego śmierci nadal chce mu coś przekazać, a rodzinny medalion trzeba zanieść na grób w Silverpine."},
    [742] = {description = "Horda umacnia placówki w Ashenvale i szuka myśliwych dla Senani Thunderheart. Zgłoszenie kieruje cię do Splintertree Post, skąd ruszają próby łowieckie."},
    [744] = {description = "Brat Eyahn wkrótce stanie przed wodzem Bloodhoofem. Gdy ona kończy przygotowywać skórzane pasy jego nakrycia głowy, ty pomagasz zdobyć dwa rodzaje piór."},
    [768] = {description = "Veren Tallstrider wyrabia odzież i pancerze dla mieszkańców Thunder Bluff. Łowcy zaopatrują jego warsztat w lekkie skóry z równin."},
    [769] = {description = "Wytrzymałość kodo jest dla taurenów wzorem dobrego rzemiosła. Veren pokazuje, jak wykorzystać skórę na torbę, gdy dostarczysz materiały do pracy."},
    [1000] = {description = "Cenarion Circle szuka ochotników do wyprawy na pustkowia daleko na zachód od Tanaris. W Thunder Bluff za przydział odpowiada Hamuul Runetotem."},
    [1064] = {description = "Taureni szukają sposobu na powstrzymanie Venture Co. niszczącej Stonetalon. Sojusz z Forsaken pozwala poprosić o pomoc aptekarkę Zamah z Pools of Vision."},
    [1065] = {description = "Zamah uważa, że jej kolega z Tarren Mill może przygotować środek przeciw Venture Co. Musisz przenieść korespondencję do drugiego laboratorium na innym kontynencie."},
    [1066] = {description = "Lydon proponuje toksynę, która osłabi robotników Venture Co. Wśród składników wymienia krew niewinnych, co odsłania, jaką cenę ma jego metoda."},
    [1067] = {description = "Lydon sporządził toksynę. Zamah ma w Thunder Bluff przystosować preparat do użycia w terenie."},
    [1086] = {description = "Venture Co. korzysta z małego lotniska do przewozu poczty i lekkich ładunków. Zamah chce rozpylić tam preparat przygotowany na podstawie pracy Lydona."},
    [1123] = {description = "Z polecenia Hamuula masz odszukać Rabine’a Saturnę w Nighthaven. To on prowadzi rozmowy z ochotnikami na wyprawę Cenarion Circle."},
    [1130] = {description = "Melor Stonehoof słyszał o twoich dotychczasowych wyczynach. W Hunter’s Rise chce zaproponować ci następną próbę."},
    [1131] = {description = "Melor uważa Steelsnapa za zwierzę, które wypadło z porządku Matki Ziemi. Trop prowadzi do hieny w Thousand Needles."},
    [1136] = {description = "Ostatnia próba Melora prowadzi w śniegi Alteracu. Frostmaw zlewa się z otoczeniem i rzadko wychodzi z ukrycia, więc trzeba go wywabić."},
    [1195] = {description = "Galak strzegą reliktu związanego z początkiem ich ludu. Zangen zamierza zacząć od zdobycia wody z księżycowej studni nocnych elfów."},
    [1196] = {description = "Napełniona fiolka trafia do Rau w Freewind Post. Dopiero tam dowiadujesz się, do czego ma posłużyć podczas wejścia do siedziby Galaków."},
    [1197] = {description = "Rau wysyła cię do Splithoof Crag. Woda uciszy płomień osłaniający Cloven Hoof tylko na krótko, więc relikt trzeba podjąć od razu."},
    [2440] = {description = "Mędrzec zostaje z dyskami, żeby zbadać zapis pozostawiony przez tytanów. Kupon dokumentuje nagrodę, którą wydaje Bena Winterhoof."},
    [2965] = {description = "Odczyt z Uldamanu każe mędrcom zastanowić się nad innym zamkniętym kompleksem tytanów. Truthseeker prosi, byś omówił trop z Narą Wildmane."},
    [2966] = {description = "Nara chce sprawdzić, czy dyski z Uldamanu pozwolą porozumieć się z urządzeniami przy bramie Uldum. Efekt eksperymentu pozostaje otwarty do chwili dotarcia na miejsce."},
    [2967] = {description = "Po rozmowie ze strażnikiem Uldum odzyskujesz dyski. Nara potrzebuje przede wszystkim wiadomości o tym, czego wymaga brama."},
    [2968] = {description = "Otwarcie Uldum zależy od odnalezienia płyt dostępu. Truthseeker ma przejąć dalsze poszukiwania na podstawie twojego meldunku."},
    [3761] = {description = "Cenarion Circle chce gruntownie zbadać niezwykle żyzną ziemię z krateru Un’Goro. Próbki gromadzi Ghede na Elder Rise."},
    [3762] = {description = "Hamuul potrzebuje podróżników do prac badawczych Cenarion Circle. Zanim otrzymasz właściwe zadanie, wysłuchaj archidruida na Elder Rise."},
    [3782] = {description = "W glebie Un’Goro druidom udało się wyhodować morrowgrain. Z kuponem Hamuula trafiasz do Bashany, która opiekuje się dalszą uprawą."},
    [3786] = {description = "Bashana zleca ci własne próby wysiewu nasion przy użyciu Evergreen Pouch. Interesuje ją morrowgrain spośród różnych ziół otrzymanych w doświadczeniu."},
    [3804] = {description = "Taureni kontynuują zbiórkę morrowgrain po pierwszym eksperymencie. Kolejne partie można dostarczać do Thunder Bluff w miarę uzyskiwania plonów."},
    [7662] = {description = "Historyczny wpis dotyczący wymiany dawnego wierzchowca Teal Kodo na nowy wariant. Katalog zachowuje go jako osobne zadanie."},
    [7663] = {description = "Historyczny wpis dotyczący wymiany dawnego Green Kodo na nowy wariant. Ma własny rekord, bo dotyczy innego przedmiotu niż Teal Kodo."},
    [7671] = {description = "Archiwalny wpis o wymianie starych wodzy Frostsabera. Dotyczy dawnego modelu wierzchowca nocnych elfów."},
    [7672] = {description = "Archiwalny wpis o wymianie dawnych wodzy Nightsabera na szybkiego szablastozębnego kota. Katalog zachowuje osobny wariant dla tego modelu."},
    [7820] = {description = "Kwatermistrz Thunder Bluff zbiera wełnę od przyjaciół miasta. Jest to pierwsza z darowizn materiału na potrzeby taurenów."},
    [7821] = {description = "Zbiórka jedwabiu uzupełnia zapasy na równinach po pierwszej darowiźnie wełny. Kwatermistrz prowadzi je jako oddzielne zadania."},
    [7822] = {description = "W kolejnym etapie zbiórki Thunder Bluff przyjmuje mageweave. Każdy materiał ma własny próg i jednorazowe oddanie."},
    [7823] = {description = "Pierwsza darowizna runecloth jest finałem podstawowej serii zbiórek dla Thunder Bluff i otwiera regularne dostawy."},
    [7825] = {description = "Kwatermistrz nadal przyjmuje runecloth od podróżnych, którzy rozliczyli już pierwszą partię. Kolejne oddania są powtarzalne."},
    [97485] = {description = "Do przygotowania tradycyjnych wyrobów Thunder Bluff potrzebne są towary z trzech różnych warsztatów. Zioła, cedrowe gałązki i nić pokazują, jak rzemieślnicy miasta uzupełniają się nawzajem."},
    [98251] = {description = "Va’xug Firefure szuka pomocy w ostępach Ashenvale. Tym razem wysyła cię za jeleniami i niedźwiedziami w okolicy Fallen Sky Lake."},
    -- Undercity
    [232] = {description = "Zinge widzi obiecujący trop w badaniach Keevera. By sprawdzić jego wyniki na własnych warunkach, najpierw potrzebuje wyposażenia od dostawcy Alessandro Luki."},
    [238] = {description = "Alessandro przygotował zestaw do pobierania próbek i zapisuje koszt na rachunku królewskich aptekarzy. Teraz Zinge może uruchomić własne badanie w terenie."},
    [357] = {description = "Na wyspie Brightwater Lake żyje lisz przekonany, że inni nieumarli służą Pladze. Bethor chce poznać jego tożsamość z księgi zaklęć i zrozumieć, dlaczego unika Forsaken."},
    [495] = {description = "Mug’Thol miał przynieść koronę Sylvanas, lecz sam ją założył. Melisara w Tarren Mill wie, jak odzyskać relikt i opanować skutki tej decyzji."},
    [736] = {description = "Keeper Bel’dugur zgadza się przekazać ci Yagyin’s Digest w zamian za trzy osobliwe przedmioty mocy. Chodzi o układ między badaczami zakazanej wiedzy."},
    [864] = {description = "Po pomiarach w Tanaris gobliński technik zabezpiecza wyniki w zapieczętowanym zestawie. Zinge chce przeanalizować je w pracowni Undercity."},
    [1004] = {description = "Cenarion Circle ogłasza nabór nawet w Undercity. Zgłoszenie tej postaci prowadzi do Hamuula Runetotema, który rozdziela zadania wyprawy z Thunder Bluff."},
    [1164] = {description = "Genavie Callow obwinia rodzinę Dabyrie o utratę majątku po upadku Lordaeronu. Jej osobista zemsta za śmierć bliskich prowadzi cię na farmę w Arathi."},
    [1358] = {description = "Wilcze serca zebrane w Lordaeronie mogą przydać się Helbrimowi. Bada on w Crossroads działanie tamtejszych toksyn na zwierzęta Kalimdoru."},
    [1359] = {description = "W próbkach Helbrim znajduje związki, które powinny być zabójcze również dla samych wilków. Zinge dostaje materiał do dalszych badań nad ich odpornością."},
    [2995] = {
        description = "Elfy z Quel’Danil Lodge dzielą się wiadomościami o trollach Witherbark z potencjalnymi sojusznikami. Oran chce zniszczyć dokumenty, zanim wiedza opuści placówkę.",
        tip = "W The Hinterlands idź do Quel’Danil Lodge i kliknij trzy zestawy dokumentów: Highvale Records, Highvale Report i Highvale Notes. Wróć do Orana w Undercity.",
    },
    [3568] = {description = "Thersa zachorowała po starciu z nagami i odpoczynku przy sadzawkach Eldarath. Cuely chce porównać wodę z kilku miejsc, by ustalić źródło choroby."},
    [3569] = {description = "Cuely sporządził preparat z próbek z Azshary. Nie zna jeszcze jego działania, a Thersa ma zostać pierwszą osobą, która go wypije."},
    [3570] = {description = "Po podaniu eliksiru Cuely chce usłyszeć, jak szybko zadziałał. Dla aptekarza wynik jest punktem wyjścia do kolejnych doświadczeń."},
    [3784] = {description = "Nabór Cenarion Circle do programu badań dociera do Undercity. Dalsze szczegóły tego skierowania przekazuje Hamuul w Thunder Bluff."},
    [4293] = {description = "Fuely bada śluzy z sadzawek skażonych fel w Felwood. Z tego materiału wybiera w laboratorium najsilniej zmienione próbki."},
    [4294] = {description = "Do porównania z materiałem skażonym chemik wykorzystuje śluzy z odizolowanego Un’Goro. W laboratorium trzeba wyłowić próbki o najwyższej czystości."},
    [4561] = {description = "To etap analizy śluzu z Un’Goro na stanowisku badawczym Fuely’ego. Otwórz otrzymaną próbkę, żeby się przekonać, czy spełnia jego kryteria."},
    [4642] = {description = "Po osobnym zbadaniu śluzów z obu krain Fuely chce zobaczyć, co powstanie po ich połączeniu. Doświadczenie przenosi się z pracowni z powrotem do krateru Un’Goro."},
    [4661] = {description = "Stanowisko Fuely’ego przetwarza próbki z Felwood i zamyka wynik w naczyniu. Dopiero oględziny pokażą, czy próbka jest dostatecznie skażona."},
    [5049] = {description = "Ślad zostawionej przez Janice paczki prowadzi do handlarza karaluchami w Undercity. Trzeba ustalić, czy Jeremiah Payson i Jeremiah Felstone to ta sama osoba."},
    [5961] = {description = "Nathanos należał do pierwszych czempionów Sylvanas. Królowa wysyła do niego doświadczonych wojowników, którzy zgłaszają się do służby Forsaken."},
    [7813] = {description = "Kwatermistrz Undercity zbiera wełnę, pierwszy materiał z miejskiej serii darowizn."},
    [7814] = {description = "W kolejnym etapie zbiórki dla Undercity dostarczasz jedwab. Każdy rodzaj tkaniny rozliczany jest osobno."},
    [7817] = {description = "Po podstawowych tkaninach kwatermistrz Forsaken potrzebuje mageweave. To osobna partia zapasów dla miasta."},
    [7818] = {description = "Pierwsze oddanie runecloth zamyka podstawowe darowizny. Po nim Undercity przyjmuje dalsze partie tego materiału."},
    [7819] = {description = "Kwatermistrzowi można nadal dostarczać runecloth, gdy pierwsza darowizna jest już załatwiona. To powtarzalna zbiórka."},
    [78124] = {description = "Tom almanachu Nar’thalas jest znaleziskiem do kolekcji Owena Thadda. Tytuł wiąże go z dawną szkołą magii nocnych elfów."},
    [78127] = {description = "Kolejny tom przeglądu Dalaranu uzupełnia zbiór świadectw o mieście magów prowadzony przez Owena Thadda."},
    [78142] = {description = "Owen gromadzi także opracowania o subtelniejszych odmianach magii. Ten tom dotyczy uroków i magicznych pozorów."},
    [78143] = {description = "Księga o śniących trafia do biblioteki Undercity z okolic Wailing Caverns. Jej tytuł dobrze pasuje do wyprawy w ślad za druidami Naralexa."},
    [78145] = {description = "Instrukcja systemów arkanicznych pokazuje praktyczną stronę zbioru Owena Thadda. Biblioteka przyjmuje ją jako osobne znalezisko."},
    [78146] = {description = "Zwoje Goaza są kolejnym rękopisem w zbiorze Owena. Oddanie ich zachowuje ten tekst w kolekcji Undercity."},
    [78147] = {description = "Wśród podręczników magii trafiają się też pisma o nadużyciach związanych z anatomią. Ten tom dopisujesz do katalogu Owena Thadda."},
    [78148] = {description = "Znalezisko poświęcone runom dawnych królów-czarowników. Owen kataloguje je wśród tekstów o historii magii."},
    [78149] = {description = "Tom o gniewie ziemi rozszerza kolekcję Owena poza pisma typowo arkaniczne. To osobny tytuł do odszukania i oddania."},
    [78150] = {description = "Pierwsze dziesięć książek zamyka próg Friend of the Library. Każdy egzemplarz możesz przekazać Owenowi przy osobnej wizycie."},
    [79091] = {description = "Autobiografia Antonidasa daje bibliotece głos samego arcymaga z Dalaranu. To jedna z ksiąg, które Owen chce zebrać od podróżników."},
    [79092] = {description = "Dziennik Theocritusa zachowuje robocze notatki arcymaga obok innych traktatów w kolekcji. Owen zalicza to znalezisko jako osobny tom."},
    [79093] = {description = "Zbiór pism Rumi z Gnomereganu jest gnomim wkładem w księgozbiór. Dla Owena liczy się konkretny komplet zatytułowany The Collected Works."},
    [79094] = {description = "Nauki Ta’zo poszerzają zbiór biblioteki o perspektywę trolli. Zapiski przyjmuje Owen Thadd."},
    [79095] = {description = "Elementarz metafizyki aptekarzy łączy księgozbiór z profesją charakterystyczną dla Undercity. Dostarczenie tomu wpisuje go do kolekcji Owena."},
    [79096] = {description = "Ataeric poświęcił swój tom niezwykłym zjawiskom magii arkanicznej. Owen szuka go jako kolejnego odrębnego opracowania."},
    [79097] = {description = "Baxtan zajmuje się niszczycielską stroną magii. Jego rozprawa jest jednym z konkretnych tytułów poszukiwanych przez Owena."},
    [79535] = {description = "Tom o bazyliszkach stawia pytanie o ich zdolność petryfikacji. Owen przyjmuje go wśród przyrodniczych ciekawostek."},
    [79536] = {description = "To kolejny próg bibliotecznej zbiórki z licznikiem dwudziestu oddanych książek. Pojedyncze tomy nadal można dostarczać po drodze."},
    [79947] = {description = "Książka o geomancji poszerza bibliotekę o spojrzenie na magię związaną z kamieniem i ziemią."},
    [79948] = {description = "Podręcznik magii obronnej jest podstawowym opracowaniem wśród tomów o praktyce czarowania. Zbieraniem zajmuje się Owen."},
    [79949] = {description = "Ten tom podchodzi sceptycznie do obiegowych legend. Owen gromadzi go obok ksiąg, które same te historie przekazują."},
    [79950] = {description = "Demons and You to jeden z tomów o demonach szukanych przez Owena Thadda. Książkę można dostarczyć w ramach kolekcji bibliotecznej."},
    [79951] = {description = "Przewodnik po mumiach dotyczy jednego z mniej swojskich rodzajów nieumarłych. Owen kataloguje go jako osobną pozycję."},
    [79952] = {description = "Tytuł naśladuje odgłos murloków. W kolekcji Owena jest to osobny wolumin, który łatwo skojarzyć dzięki nietypowej nazwie."},
    [79953] = {description = "Poradnik dla opiekuna demonicznego towarzysza dopisuje do kolekcji inną perspektywę niż traktaty o przyzywaniu. Tom przyjmuje Owen Thadd."},
    [81947] = {description = "Sanguine Sorcery uzupełnia dział ksiąg o magii krwi. To jeden z kolejnych tytułów poszukiwanych dla Owena."},
    [81949] = {description = "Legendy tidesage’ów reprezentują w bibliotece tradycję związaną z morzem. Znalezisko przyjmuje Owen Thadd."},
    [81951] = {description = "Ten traktat łączy zagadnienia magii arkanicznej ze zjawiskami na pograniczu znanego świata. Owen szuka go jako odrębnego tomu."},
    [81952] = {description = "Biblioteka gromadzi też książki o codziennych zwyczajach. Ten poradnik etykiety wnosi do zbioru temat zupełnie inny od zaklęć i demonów."},
    [81953] = {description = "Stonewrought Design zachowuje temat krasnoludzkiej inżynierii w zbiorze Undercity. Owen kataloguje egzemplarz jako osobne znalezisko."},
    [81954] = {description = "Venomous Journeys należy do tytułów w bibliotecznym zbiorze wiedzy o jadach i niebezpiecznych podróżach. Książkę przyjmuje Owen."},
    [81955] = {description = "A Mind of Metal to kolejna z pozycji o metalowych wynalazkach w spisie bibliotecznym. Tom oddajesz Owenowi w Undercity."},
    [81956] = {description = "Kodeks kuglarzy i przyzywaczy uzupełnia część kolekcji związaną z praktyką magii. Owen potrzebuje egzemplarza opatrzonego właśnie tym tytułem."},
    [82208] = {description = "Ten próg docenia dostarczenie dwudziestu pięciu ksiąg. Biblioteka zalicza pojedyncze oddania dokonane w ramach zbiórki."},
    [84395] = {description = "Undead Potatoes pokazuje, że zbiór Orana Snakewrithe’a obejmuje nawet codzienność Forsaken. To osobny tytuł do odnalezienia."},
    [84396] = {description = "Stary spór o nazwy lawy i magmy dostał własny tom. W Undercity przyjmuje go Oran."},
    [84397] = {description = "Przewodnik po północnym Kalimdorze jest geograficzną pozycją w zbiorze Orana. Zanieś konkretny egzemplarz, żeby uzupełnić katalog."},
    [84398] = {description = "Traktat o Świetle trafia do miasta Forsaken jako tekst do zachowania i zbadania. W tej części zbiórki przyjmuje go Oran Snakewrithe."},
    [84399] = {description = "Nazwa Ka-Boom! pasuje do działu poświęconego wybuchowym wynalazkom Azeroth. Tom rozlicza Oran."},
    [84400] = {description = "Opowieść o rycerzu i damie wnosi do zbioru Orana tradycyjny romans rycerski obok traktatów i przewodników."},
    [84401] = {description = "Sam tytuł prowokuje do dyskusji o Pladze. Oran zbiera tę książkę w mieście ludzi, którzy sami wyrwali się spod jej władzy."},
    [84402] = {description = "Elementarz nekromancji trafia w ręce Orana Snakewrithe’a. Dla Forsaken temat jest częścią własnej historii, bo zostali wskrzeszeni i poddani woli Plagi."},
    [97290] = {description = "Sprawę niekończącej się udręki trzeba przedłożyć Master Apothecary Faranellowi. To on może zbadać wyniki w Undercity."},
    [97891] = {description = "Preparat traci użyteczność w drodze na drugą stronę kanału. Lekarz Martin Felben musi odebrać go w Apothecarium, zanim upłynie czas."},
    [97985] = {description = "Z notatek o tworzeniu abominacji wynika, że potrzebne jest wyjątkowo wielkie serce. Aptekarz upatruje go u Stormhearta w Thousand Needles."},
    -- Tirisfal Glades and Deathknell
    [8] = {description = "Calvin Montague przekazuje ci list do karczmarki Renee w Brill. Woli nie tłumaczyć, co ma z nim wspólnego i dlaczego nie dostarczy go sam."},
    [354] = {description = "Coleman pracował w młynach Agamandów, zanim Plaga zmieniła Tirisfal. Prosi o szczątki trojga dawnych gospodarzy, którzy po śmierci stali się częścią zagrożenia."},
    [355] = {description = "Osobisty rachunek Colemana z Agamandami jest zamknięty. Sevren potrzebuje teraz kogoś, kto zajmie się całym przyczółkiem Plagi."},
    [356] = {description = "Obrońcy Bulwark patrzą w stronę Plaguelands, więc Linnea zabezpiecza ich tyły. Krążący po Tirisfal nieumarli mogliby odciąć posterunek od Brill."},
    [358] = {description = "Do masowych grobów w Tirisfal trafili zmarli z pierwszych dni zarazy. Rot Hide rozkopują mogiły w poszukiwaniu ciał dla Plagi."},
    [359] = {description = "Sevren chce ustalić, ilu nieumarłych przedostało się przez straże Bulwark. Najświeższe meldunki ma Linnea na wschodniej placówce Deathguard."},
    [360] = {description = "Linnea przekazuje wyniki patrolu dla magistratu. Sevren potrzebuje aktualnej oceny sytuacji zanim podejmie dalsze decyzje o obronie Brill."},
    [361] = {description = "Wśród szczątków Thurmana przetrwał list do Yvette Farthing. Wojna, która zniszczyła obie rodziny, przerwała także tę zwykłą korespondencję."},
    [362] = {description = "Devlin był młodszym z synów Agamandów. Coleman wysyła cię do dawnych młynów, gdzie wieść o przemianie Devlina w nieumarłego nikogo z jego znajomych nie zdziwiła."},
    [363] = {description = "Mordo odkrywa, że po przebudzeniu w krypcie zachowujesz własną wolę. Odsyła świeżo wskrzeszoną postać do kapłana cienia w kaplicy Deathknell."},
    [364] = {description = "Gdy jedni z wskrzeszonych wyrwali się spod władzy Króla Lisza, inni pozostali bezmyślnymi sługami Plagi. Sarvis wysyła cię przeciw nim na północny skraj wioski."},
    [365] = {description = "Johaan każe zdobyć dynie z gospodarstwa pod obserwacją Scarlet Crusade. Plony z farmy okażą się użyteczne dla aptekarza w następnym etapie."},
    [366] = {description = "Bethor znał Gunthera jeszcze z czasów studiów w Kirin Tor. Zwrot księgi to próba odnowienia znajomości sprzed pojawienia się Plagi w Lordaeronie."},
    [367] = {description = "Sylvanas zleciła królewskim aptekarzom prace nad zarazą przeciw Arthasowi. Johaan zaczyna swój projekt od badania krwi ogarów z Tirisfal."},
    [368] = {description = "Johaan potrzebuje czegoś, co wspomoże rozprzestrzenianie nowej zarazy. Następny składnik zamierza przetestować na łuskach nadbrzeżnych murloków Vile Fin."},
    [369] = {description = "W starych zapiskach Johaan znalazł opis dawnej epidemii. Według jego lektury czynnik chorobotwórczy przetrwał dzięki właściwościom jadu pająków Night Web."},
    [370] = {description = "Dokumenty z Deathknell wskazały pierwszy oddział Scarlet Crusade pod dowództwem kapitana Perrine’a. Krzyżowcy zajęli zrujnowaną wieżę na południowy zachód od Brill."},
    [371] = {description = "Vachon wykorzystuje wieżę niedaleko Balnir Farmstead jako bazę wypadową. Zygand chce przerwać kolejne wypady krzyżowców z tej części Tirisfal."},
    [372] = {description = "Kolejnym celem Zyganda jest kapitan Melrache, który dowodzi wyprawami z wieży za Faol’s Rest. Przy dowódcy stale są jego dwaj ochroniarze."},
    [374] = {description = "Burgess zbiera pierścienie z insygniami krzyżowców, żeby potwierdzić straty zadane oddziałom Scarlet Crusade."},
    [375] = {description = "Gretchen szyła worki dla poległych Forsaken. Teraz zimno i perspektywa utraty rozumu skłaniają ją do uszycia okrycia z futer nietoperzy."},
    [376] = {description = "Elreth wspiera kaplicę, opatruje rannych i szyje odzież dla Forsaken. Wysyłając cię po skrzydła i łapy, zabezpiecza surowce do dalszej pracy."},
    [380] = {description = "Deathknell potrzebuje wydobycia z pobliskiej kopalni złota. Arren chce odzyskać dostęp, bo podziemia zarosły pajęczynami i roją się od Night Web."},
    [381] = {description = "Świeże opaski zdobyte od rekrutów Scarlet Crusade potwierdzą doniesienia o obozie krzyżowców na południowy wschód od Deathknell."},
    [382] = {description = "Meven Korgal przybył ze Scarlet Monastery z poufnymi dokumentami. Przechwycenie posłańca daje Forsaken szansę poznać plany oddziałów w Tirisfal."},
    [383] = {description = "U Arrena kończy się terenowy etap rozpoznania. Dokumenty jednego posłańca mają teraz posłużyć Zygandowi do skoordynowanej odpowiedzi z Brill."},
    [398] = {description = "Maggot Eye kradnie ciała na potrzeby armii Króla Lisza. List gończy każe odnaleźć gnolla i przynieść Zygandowi dowód jego śmierci."},
    [404] = {description = "Straż z Brill chce zatrzymać sługi Plagi, które pojawiły się przy starym moście. Dillinger płaci za dowody oczyszczenia tej drogi."},
    [405] = {description = "Sevren poleca cię magowi Bethorowi Iceshardowi jako sprawdzonego agenta. W Undercity dowiesz się, dlaczego prosił o kogoś z doświadczeniem w walce z Plagą."},
    [407] = {description = "Johaan zamienia zwykłą dynię w nośnik preparatu. Miejscem pierwszej próby jest piwnica pod karczmą w Brill, gdzie Deathguard trzyma więźnia."},
    [408] = {description = "Kapitan Dargol wykorzystuje kryptę Agamandów jako kwaterę i podnosi pochowanych tam przodków rodziny. Sevren chce rozbić ten przyczółek od środka."},
    [409] = {description = "Księga przekonała Gunthera, że warto cię wysłuchać. Pokonanie Lillith Nefary przy ołtarzu będzie dla niego dowodem, że naprawdę występujesz przeciw Pladze."},
    [410] = {description = "Stary stół przy wyspie Gunthera jest miejscem wezwania ducha. Zapalenie na nim Candle of Beckoning rozpoczyna spotkanie z Lillith."},
    [411] = {description = "Gunther przekazuje Nether Gem, by móc znów porozumiewać się z Bethorem. Przenosisz pierwszą wiadomość od czasu, gdy Plaga rozdzieliła dawnych znajomych."},
    [426] = {description = "Młyny dają Pladze dogodne miejsce do organizowania kolejnych ataków. Dillinger chce oczyścić teren zanim wojska Króla Lisza umocnią tam pozycje."},
    [427] = {description = "Z mapą oddziałów zdobytą w Deathknell Zygand może zacząć systematycznie odpierać krzyżowców. Pierwsze uderzenie dotyczy zwykłych Scarlet Warriors."},
    [431] = {description = "W skrzyni w pobliżu Gunthera leżą świece potrzebne do rytuału. Zabranie jednej to przygotowanie do próby wierności na pobliskim ołtarzu."},
    [445] = {description = "Johaan przekazuje wyniki królewskich aptekarzy koledze w Silverpine. Renferrel będzie mógł wykorzystać je do następnych prac nad zarazą."},
    [492] = {description = "Johaan ma gotową porcję specjalnego napoju. Za obiekt doświadczenia wybiera krasnoluda, którego Deathguard zamknęła w piwnicy karczmy."},
    [590] = {description = "Gdy wracasz z wiadomością od karczmarki, Calvin próbuje obrócić sprawę listu w pojedynek. To ta sama znajomość, która zaczęła się od przysługi pocztowej."},
    [3901] = {description = "Pokonanie pierwszych zombie było wstępem do szkolenia Sarvisa. Tym razem wysyła cię przeciw znacznie twardszym szkieletom."},
    [3902] = {description = "Dla kolejnych świeżo wskrzeszonych brakuje wyposażenia. Saltain kieruje rekrutów do porzuconych skrzyń, w których można znaleźć jeszcze użyteczne zapasy."},
    [5481] = {description = "Gordo dostał polecenie zbierania ziół dla Hollanda, ale dłonie abominacji kiepsko nadają się do szukania drobnych roślin. Prosi, byś go wyręczył."},
    [5482] = {description = "Holland odkrywa, że Gordo zbierał zły chwast. Tym razem od razu zleca ci dostarczenie właściwego doom weed."},
    [5847] = {description = "Pamiątkowy kupon zaprowadzi posiadacza edycji kolekcjonerskiej do Claire Willower. Wręcza ona towarzysza na pierwsze wyprawy z Deathknell."},
    [5901] = {description = "Mickey Levine chce pozbawić Scarlet Crusade dostaw drewna z Northridge. Środek do sabotażu zbiera się w kopcach termitów w Eastern Plaguelands."},
    [5902] = {description = "Zgromadzone termity trafiają do wzmocnionej beczki. Trzeba dostarczyć ją w samo serce tartaku, który ma stracić zdolność zaopatrywania krzyżowców."},
    [6395] = {description = "Marla nie mogła pożegnać męża, gdy Plaga odebrała mu rozum. Elreth prosi, by sprowadzić jego szczątki na jej grób i spełnić ostatnie życzenie przyjaciółki."},
    [86784] = {description = "Eleanor Shackleton uczy podróżników zwykłych umiejętności przetrwania. Nawet przy bezpiecznym obozowisku pierwsza praktyczna lekcja zaczyna się od suchego opału."},
    [93030] = {description = "Zmarły rycerz nadal czuwa nad miejscem związanym z niedopełnioną przysięgą. Rozmowa ma wyjaśnić, co wciąż wiąże go z Tirisfal."},
    [95314] = {description = "Shadowvale słynęło z eliksiru wyrabianego z roślin Tyr’s Fall, zanim zaraza dotarła w te okolice. Carolai Anise szuka resztek dawnej produkcji."},
    [95328] = {description = "Po stworzeniu z Shadowvale zostaje niespokojna materia, którą możesz zanieść Father Lankesterowi. Ten trop łączy miejscowe zagrożenie z badaczami w Undercity."},
    [96895] = {description = "Brill przygląda się poczynaniom wysłanników Argent Dawn. Masz odszukać jednego z nich przy wejściu do Undercity i dowiedzieć się, czego szuka w Tirisfal."},
    [96896] = {description = "Danitha i Leonid wspominają wspólną obronę Undercity przed Naxxramas. Ich rozmowa wyjaśnia, kim był Garek Bandarion i dlaczego jego los obchodzi obie strony."},
    [96897] = {description = "Kult Potępionych jest żywym zapleczem Plagi. Rozbicie komórek kultu ma odciążyć mieszkańców Tirisfal walczących już na kilku frontach."},
    [96898] = {description = "Po obronie Undercity zostały odłamki nekrotycznego kryształu używanego przez Plagę. Argent Dawn chce zebrać pozostałości po bitwie."},
    [96899] = {description = "Leonid wraca do planów spotkania z paladynami z Bandarion Keep. Po wspólnej walce z kultem prosi, byś dołączył do rozmów w twierdzy."},
    [96997] = {description = "Forsaken dosiadają szkieletowych koni podobnych do rumaków, jakie znali za życia. Przy hodowli wybierasz pierwszego wierzchowca."},
    [97203] = {description = "Velma Warnam prowadzi podstawowe szkolenie jazdy na szkieletowym rumaku. Po nim Zachariah pokazuje dostępne wierzchowce."},
    [97558] = {description = "Shelene tłumaczy, że skóra Forsaken sama się nie regeneruje. Do naprawy ciała potrzebne są błony i skóry żywych stworzeń z okolicznych lasów i brzegu."},
    [98389] = {description = "Aramis wysyła cię ponownie do Night’s Web Hollow. W pajęczynach wciąż tkwią ofiary, które można zabrać z jaskini żywe."},
    [98545] = {description = "Leonid ma w Undercity znajomego goblina Glixa. Przekazuje list tobie, bo sam woli nie zwracać na siebie uwagi dworu Sylvanas."},
    [99134] = {description = "Zygand utrzymuje dyscyplinę, pilnując podwładnych równie surowo jak wrogów. Wysyła cię do upomnienia Deathguards, których zaniedbania trafiły na jego listę."},
    [99141] = {description = "Do Zyganda nie dotarły sprawozdania Dillinger, Kristofa i Gorda. Za wykonanie rozkazów odpowiada przed Sylvanas, więc potrzebuje kompletu meldunków."},
    [99142] = {description = "Holland opracował własną metodę przerabiania doom weed. Po pierwszych doświadczeniach chce porównać je z roślinami rosnącymi koło Balnir Farmstead."},
    [99144] = {description = "Bareth Dawnstone potrzebuje pomocy w ucieczce z placówki krzyżowców. Shari czeka w Brill na wieść, czy udało mu się dotrzeć w bezpieczne miejsce."},
    [99152] = {description = "Hilda przygotowuje rekrutów w Bandarion Keep na walkę z nieumarłymi. Ty sprawdzasz piwnice Shadowvale, skąd Plaga mogłaby ponownie zaatakować."},
    [99153] = {description = "Jeden z kultystów zdołał uciec z wciąż aktywnym odłamkiem kryształu Naxxramas. Ephram szuka go w podziemiach Shadowvale."},
    [99156] = {description = "Abominacja Riptear pojawia się blisko Venomweb Vale, choć taki przeciwnik powinien zostać zauważony na granicy. Linnea prosi o ciche sprawdzenie doniesienia."},
    [99208] = {description = "Velma szkoli doświadczonych jeźdźców w prowadzeniu szybkiego szkieletowego konia bojowego. Po ostatniej lekcji możesz wrócić do Zachariaha."},
    [99211] = {description = "Po szkoleniu oglądasz opancerzone konie bojowe Forsaken. Wybór nowego rumaka kończy wątek zaawansowanej jazdy w Tirisfal."},
    -- Durotar and Valley of Trials
    [784] = {description = "Po śmierci admirała Proudmoore’a część jego ludzi nadal trzyma Tiragarde Keep. Gar’Thok chce usunąć załogę, której działania podważają porozumienie Thralla z Jainą."},
    [785] = {description = "Trolle Darkspear są sojusznikami orków, a Sen’jin leży blisko granicy z centaurami. Lar Prowltusk odpowiada tam za praktyczną stronę obrony."},
    [786] = {description = "Lar wykradł się pod obóz centaurów i dostrzegł przygotowania do dalszych rajdów. Zniszczenie planów ma utrudnić atak Kolkarów na Sen’jin."},
    [787] = {description = "Eitrigg pamięta czasy, kiedy odszedł z Hordy z powodu jej ówczesnego przywództwa. Teraz pod rządami Thralla pilnuje, by świeżo zaciągnięci rekruci znaleźli miejsce w nowej Hordzie."},
    [788] = {description = "Gornek zaczyna szkolenie od polowania na dziki w dolinie. Młody rekrut ma najpierw opanować podstawy, zanim zostanie wysłany dalej."},
    [789] = {description = "Jadowite skorpiony są następną próbą po polowaniu na dziki. Gornek ocenia zdolność do walki po ogonach przyniesionych z doliny."},
    [790] = {description = "Ranny Hana’zua walczył ze skorpionem, który okazał się wyjątkowo groźny. Odnajdź Sarkotha i przynieś szczypce, zanim stworzenie zagrozi kolejnym myśliwym."},
    [791] = {description = "Furl służy w wieży obserwacyjnej, choć jest już za stary na walkę. Chce wykorzystać płótno znalezione w okolicy do pracy na rzecz posterunku."},
    [792] = {description = "Zureetha zauważyła, że w pobliskiej jaskini pojawili się słudzy Burning Blade. Pierwsze oględziny doliny przeradzają się w walkę z przywołanymi chowańcami."},
    [794] = {description = "Wróżby Zureethy wskazują przedmiot mocy ukryty w głębi siedzibie kultystów. Zdobycie medalionu daje jej pierwszy uchwytny ślad działalności Burning Blade."},
    [804] = {description = "Śmierć Sarkotha dodaje rannemu Hana’zua otuchy. Sam nie dojdzie do siedziby rekrutów, więc prosi o przekazanie wiadomości Gornekowi."},
    [805] = {description = "Po rozbiciu kryjówki w dolinie Zureetha wysyła meldunek do trolli. Gadrin ma ustalić, czy działania kultu sięgają okolic Sen’jin."},
    [806] = {description = "Orgnil wytropił w Burning Blade goblińskiego czarnoksiężnika Fizzle’a Darkstorma. Jego szczypce są dowodem, że kolejny trop kultu został sprawdzony."},
    [808] = {description = "Gadrin słyszy w snach głos brata, którego porwał Zalazane. Czaszka w kręgu rytualnym na Echo Isles pozwoli zabrać Minshinę spod wpływu wiedźmowego doktora."},
    [809] = {description = "Demoniczny kołnierz potwierdza obawy Neeru o wpływy Burning Blade. Po dalsze informacje odsyła do Ak’Zelotha w Barrens."},
    [812] = {description = "Rhinag przeżył walkę ze skorpionami, lecz jad nadal działa. Po odtrutkę trzeba szybko zwrócić się do Kor’ghana w Orgrimmarze."},
    [813] = {description = "Kor’ghan przygotowuje odtrutkę dla Rhinaga z worków jadowych Venomtail. To krok pośredni między znalezieniem rannego a powrotem z lekarstwem."},
    [815] = {description = "Kucharz Torka próbuje przygotować śniadanie dla Razor Hill. Wyprawa po jaja na wyspach przydaje się także komuś, kto już tam pomaga trollom."},
    [816] = {description = "Kron nie wrócił z polowania nad Southfury River. Misha szuka jakiegokolwiek śladu, który wyjaśni, co stało się z jej synem."},
    [817] = {description = "Vel’rin pozyskuje z tygrysich skór materiał na namioty, odzież i pancerze. W Sen’jin polowanie jest częścią zaopatrzenia całej wioski."},
    [818] = {description = "Vornal z wiekiem coraz częściej wspomaga swoją magię alchemią. Do przygotowania preparatu potrzebuje części skorupiaków żyjących przy brzegu."},
    [823] = {description = "Gadrin docenia pomoc na wyspach, ale wieści o kulcie dotyczą całego Durotaru. Orgnil w Razor Hill przejmuje sprawę Burning Blade."},
    [825] = {description = "Wraki floty Proudmoore’a wciąż leżą przy Tiragarde Keep. Gar’Thok chce odzyskać narzędzia, które zatopione okręty przywiozły z Kul Tiras."},
    [826] = {description = "Zalazane przejął rodzinne wyspy Darkspear i posyła na ląd trolle pod wpływem swoich zaklęć. Gadrin chce przerwać jego wyprawy u źródła."},
    [827] = {description = "W Skull Rock członkowie kultu noszą demoniczne kołnierze wypalające skórę. Margoz potrzebuje przedmiotów do zbadania tego rytuału."},
    [828] = {description = "Orgnil dowiedział się o kryjówce Burning Blade tuż przed Orgrimmarem. Przed zejściem do Skull Rock kieruje cię do szamana, który zna okolicę."},
    [829] = {description = "Margoz widzi w kołnierzach wpływ demonów. Z wyszczególnieniem znaleziska wysyła cię do czarnoksiężnika Neeru, który potrafi je zbadać."},
    [830] = {description = "Zachowane rozkazy noszą pieczęć admirała Proudmoore’a. To dowód, który powinien najpierw ocenić dowódca Razor Hill."},
    [831] = {description = "Gar’Thok przekazuje sprawę dokumentów wyżej. Nazgrel w Orgrimmarze ma zdecydować, jak potraktować pozostawione rozkazy Kul Tiras."},
    [832] = {description = "W znalezionym oku odzywa się głos, który próbuje skontaktować się z Gazz’uzem. Wzmianka o Neeru podsuwa miejsce, gdzie można zbadać przedmiot."},
    [834] = {description = "Gazlowe wysłał Rezlaka, żeby wspierał Durotar, ale ataki na karawany utrudniają dostawy. Goblin chce odzyskać przynajmniej pozostawione worki."},
    [835] = {description = "Po odzyskaniu towaru Rezlak chce zabezpieczyć przyszłe transporty. Problem leży w wąwozie, gdzie grasują oddziały Dustwind."},
    [837] = {description = "Razormane stracili część ziem po osiedleniu się orków w Durotarze. Gar’Thok widzi w nowych obozach szczeciniaków zagrożenie dla Razor Hill."},
    [840] = {description = "Z posterunku w Razor Hill trafiasz na szlak rekrutów Hordy. Pierwszy meldunek składasz Kargalowi po drugiej stronie mostu nad Southfury."},
    [842] = {description = "Kargal podpisuje list rekrutacyjny. Dalszy przydział dostaniesz u Sergra Darkthorn w Crossroads, głównej placówce na rozstajach Barrens."},
    [924] = {description = "Ak’Zeloth chce zniszczyć źródło mocy kultu w Dreadmist Peak. Przygotowany kamień działa krótko, więc od momentu zabrania trzeba ruszyć prosto do ołtarza."},
    [926] = {description = "To etap pobrania kamienia, który pozwala przeprowadzić zadanie The Demon Seed. Właściwa próba czeka przy ołtarzu ognia."},
    [2161] = {description = "Ukor niósł zaopatrzenie przez dolinę, ale pomylił miejsce dostawy. Prosi o dostarczenie ładunku karczmarzowi w Razor Hill."},
    [4402] = {description = "Galgar chce zrobić własny deser z jabłek kaktusowych znalezionych w suchej dolinie. To jego sposób na upał w Valley of Trials."},
    [4641] = {description = "Kaltunk odsyła dorastającego rekruta do Gorneka. Jego obowiązki wobec Hordy zaczynają się od meldunku w Den."},
    [5441] = {description = "Thazz’ril odpowiada za dostawy drewna, a robotnicy zasypiają mu między kolejnymi kursami. Daje ci narzędzie do przywracania peonów do pracy."},
    [5843] = {description = "Kupon edycji kolekcjonerskiej wymienia się u Maggi na towarzysza. To pamiątkowe zadanie dla postaci rozpoczynającej w dolinie."},
    [6394] = {description = "Nadzorca pozostawił ulubiony kilof, gdy szukał minerałów w północnej jaskini. Powrót po narzędzie wymaga wejścia na teren zajęty przez Burning Blade."},
    [7664] = {description = "Archiwalny wpis o wymianie dawnego wierzchowca Ivory Raptor. To jeden z osobnych wariantów dotyczących starych modeli raptorów."},
    [7665] = {description = "Archiwalna wymiana dawnego Red Raptora. Czerwony wariant ma w katalogu osobny rekord."},
    [96821] = {description = "Gar’Thok zauważa, że ruch w stronę Razor Hill zamarł, odkąd przy drodze pojawiły się pająki. Oczyszczenie szlaku ma przywrócić przejazd zwykłym podróżnym."},
    [96822] = {description = "W walce o Tiragarde Keep zginęli wojownicy Hordy, a ich broń i tarcza zostały na pobojowisku. Turroc chce odzyskać te przedmioty po tym, jak ludzie ponownie zajęli ruiny."},
    [96825] = {description = "Torka przygotowuje coś słodkiego dla żołnierzy. Na terenach Razormane można znaleźć owoce kaktusa, które urozmaicą zapasy kuchni."},
    [96873] = {description = "Wisiorki noszone przez zaklęte trolle zachowały część magii Zalazane’a. Pa’zula chce zbadać pozostałości uzyskane podczas rozłożenia amuletów."},
    [96874] = {description = "Ug’thok widzi w kolcach bestii z Thunder Ridge materiał na nietypowe ostrze. Kamienie szlifierskie mają pomóc przygotować je do obróbki."},
    [96875] = {description = "Orgrimmar stale buduje, a robotnicy potrzebują wytrzymałych skór do wykańczania budynków. Kamari kieruje cię po surowce do Thunder Ridge."},
    [96876] = {description = "Na klapie zguby widnieje nieporadnie wyszyte imię Ukora. Możesz oddać pakunek właścicielowi w południowym Durotarze."},
    [96877] = {description = "Kopyto Halikora dokumentuje pokonanie wielkiego stworzenia z Thunder Ridge. Dowód trzeba dostarczyć do Orgrimmaru."},
    [96989] = {description = "U hodowczyni w Sen’jin możesz obejrzeć raptory odchowane jako wierzchowce. Wybór przypieczętowuje twoje pierwsze szkolenie w jeździe."},
    [97223] = {description = "Xar’Ti sama trenuje swoje raptory. Na Echo Isles poluje na pochodzące z silnej linii jaja matriarchini Bloodtalon do przyszłej hodowli."},
    [97225] = {description = "Kiedy Darkspear uciekali z wysp, zostawili przedmioty związane z kultem loa. Gadrin chciałby odzyskać je z ziemi wciąż okupowanej przez ludzi Zalazane’a."},
    [97279] = {description = "Napływ rekrutów wyczerpał zapas broni ćwiczebnej. Kzan wykorzysta sprzęt pozostawiony przez poprzednie grupy szkoleniowe."},
    [97281] = {description = "Matowa kula nadal gromadzi niewielki ładunek. Rezlak może ocenić, czy w znalezisku kryje się coś, co da się wykorzystać."},
    [97282] = {description = "Rezlak uważa, że kula wciąż jest sprawna. Organy jaszczurów piorunowych mają pomóc sprawdzić, jaki potencjał został w środku."},
    [99048] = {description = "Zwiadowczyni Shattered Hand obserwowała ludzi w Tiragarde Keep. Brak kolejnego meldunku każe sprawdzić jej pozycję osobno od sprawy załogi."},
    [99049] = {description = "Ślady w miejscu zasadzki zdradzają, że napastnik również ucierpiał. Dowody z pobojowiska pozwolą Orgnilowi ustalić, z czym starła się Heglan."},
    [99051] = {description = "Trop ze skraju Durotaru prowadzi do zwiadowców nag. Orgnil chce powstrzymać ich przed założeniem trwałego obozu na wybrzeżu."},
    [99052] = {description = "Patrole zauważyły, że wraz z nagami pojawił się morski olbrzym. Po zabezpieczeniu brzegu trzeba usunąć to osobne zagrożenie."},
    [99123] = {description = "Pal’juh wybrał się do wąwozu Kolkarów na własną rękę. Gdy zabrakło osłony magicznej, musiał ukryć się i czekać na pomoc w odwrocie."},
    [99218] = {description = "Po opanowaniu szybkiej jazdy hodowla udostępnia opancerzone raptory. Oględziny pozwalają wybrać nowego wierzchowca."},
    -- Mulgore and Red Cloud Mesa
    [743] = {description = "Ruul Eagletalon przygotowuje młodych taurenów do prób na równinach. Harpie Windfury stanowią przeciwnika, z którym uczeń musi sobie poradzić przed dalszą drogą."},
    [745] = {description = "Baine chce ograniczyć rajdy Palemane na tereny łowieckie jego ludzi. Choć nie cieszą go kolejne konflikty o ziemię, musi powstrzymać tych, którzy zagrażają wiosce."},
    [746] = {description = "Krasnoludowie szukają pod ziemią śladów własnego pochodzenia. Dla Baine’a ich wykopaliska naruszają równiny, więc chce zatrzymać prace przez zniszczenie narzędzi."},
    [747] = {description = "Grull uczy, że polowanie zapewnia plemieniu żywność i materiały. Pierwszą próbą młodego łowcy jest zdobycie mięsa i piór z równin."},
    [748] = {description = "Zanieczyszczone studnie zagrażają wspólnemu zapasowi wody. Mull Thunderhorn potrzebuje składników z równin, by sporządzić pierwszy totem oczyszczenia."},
    [749] = {description = "Patrol Morina odkrył karawanę Venture Co. przy Stonebull Lake. Zawartość skrzyń ma ujawnić, co spółka przewoziła przez Mulgore pod strażą."},
    [750] = {description = "Grull wysyła młodego myśliwego za górskimi pumami. Ich skóry mają praktyczną wartość dla plemienia i sprawdzają umiejętności zdobyte w pierwszej próbie."},
    [751] = {description = "Wśród rudy zalegają dokumenty Venture Co. Ich treść pomoże Morinowi ocenić skalę wydobycia i plany spółki."},
    [752] = {description = "Wódz Hawkwind uczy odpowiedzialności za pozostałych członków plemienia. Na początek wysyła cię do swojej matki przy studni, gdzie przyda się pomoc."},
    [753] = {description = "Starsza taurena od lat nosi wodę dla Narache. Dziś prosi, byś przejął dzban i dokończył tę codzienną pracę."},
    [754] = {description = "Pierwszy totem Mulla przeznaczony jest dla studni Winterhoof. Z nim możesz rozpocząć rytuał na południe od wioski."},
    [755] = {description = "Pomoc przy studni pokazała, że rozumiesz obowiązki wobec plemienia. Wódz kieruje cię do jasnowidza po pierwszą lekcję obrzędów Matki Ziemi."},
    [756] = {description = "Do oczyszczenia studni Thunderhorn potrzeba nowego totemu. Mull użyje w nim pazurów dwóch drapieżników żyjących na równinie."},
    [757] = {description = "Próba Siły to pierwszy właściwy obrzęd na drodze do uznania przez starszyznę. Wódz kieruje cię przeciw Bristlebackom w wąwozie."},
    [758] = {description = "Kiedy Mull kończy totem Thunderhorn, możesz powtórzyć rytuał przy studni na północ od Bloodhoof Village."},
    [759] = {description = "Została studnia nazwana po klanie Wildmane. Według Mulla do jej oczyszczenia ziemia musi ofiarować kły wilków alfa."},
    [760] = {description = "Wieść o oczyszczeniu dwóch studni dotarła już do duchów. Ostatni rytuał przy studni Wildmane dopełnia przywracania źródeł wody Mulgore."},
    [761] = {description = "Harken uważa zdobycie pióra swoopa za dowód cierpliwości i sprytu. Ptaki z równin trudno wypatrzyć i łatwo spłoszyć."},
    [763] = {description = "Po pierwszej próbie wódz powierza ci totem Hawkwindów. Baine w Bloodhoof Village poprowadzi dalsze obrzędy Matki Ziemi."},
    [764] = {description = "Dokumenty potwierdziły, że Venture Co. sprowadza robotników i sprzęt, by poszerzać wydobycie. Morin chce zatrzymać ekspansję zanim spółka zajmie kolejne tereny."},
    [765] = {description = "Plany spółki wskazują, że Fizsprocket odpowiada za nacisk na mieszkańców równin. Morin chce dostać dokumentację, którą nadzorca nosi przy sobie."},
    [766] = {description = "Maur pamięta opowieści dziadka o striderze z nienaturalnie czerwonymi oczami. Z prośbą o części zwierząt wraca do tej dawnej historii Mazzranache."},
    [767] = {description = "Po Próbie Siły Baine kieruje cię do Zarlmana. Rytuał Widzenia ma nauczyć szukania odpowiedzi w ziemi, z której żyje plemię."},
    [770] = {description = "Skóra Ghost Howla wciąż nosi ślad starcia z Burning Legion. W Bloodhoof Village ktoś może pamiętać, co oznacza blizna legendarnego wilka."},
    [771] = {description = "Zarlman potrzebuje kamieni i owoców z równin do przygotowania Wody Jasnowidzów. Zwykłe składniki stanowią początek obrzędu."},
    [772] = {description = "Zarlman podaje gotowy napar. Po wypiciu go przy ognisku masz podążyć za wizją, zamiast samodzielnie wybierać drogę."},
    [773] = {description = "Po Rytuale Widzenia pora wysłuchać przodków w Red Rocks. Ich obecność wiąże Próbę Mądrości z miejscem pochówku zasłużonych taurenów."},
    [775] = {description = "Duch przodka uznaje wykonane obrzędy i kieruje cię do wodza Taurenów. Cairne przyjmuje cię już w samym Thunder Bluff."},
    [776] = {description = "Cairne przypomina, że uznanie starszych wiąże się z dalszą odpowiedzialnością. Polowanie na Arra’cheę jest próbą po ukończeniu rytuałów."},
    [780] = {description = "Dziki szkolone przez Bristlebacków wchodzą na łowiska Narache. Grull chce chronić teren, od którego zależą zapasy wioski."},
    [781] = {description = "Mapa zdradza zamiar dłuższego oblężenia Narache przez Bristlebacków. Wódz powinien zobaczyć ją zanim przeciwnik przygotuje atak."},
    [833] = {description = "W Red Rocks spoczywają wojownicy, którzy bronili taureńskiego domu na równinach. Raintotem prosi o wypędzenie Bristlebacków z ich miejsca pochówku."},
    [854] = {description = "Jasnowidz uważa, że nadszedł czas opuścić rodzinne równiny. W Crossroads czeka Thork, u którego zaczniesz służbę w Barrens."},
    [861] = {description = "Polowanie jest dla taurenów okazją do nauki i sposobem służby plemieniu. Pierwszym krokiem do nauki u Melora są pazury drapieżników z równin."},
    [1656] = {description = "Młody tauren jest zajęty Próbą Siły, lecz ojciec powierzył mu dostawę futer. Możesz wyręczyć go w drodze do karczmy w Bloodhoof Village."},
    [3376] = {description = "Sharptusk Thornmantle dowodzi wrogimi szczeciniakami na Red Cloud Mesa. Brave Windfeather chce powstrzymać ich działania, uderzając bezpośrednio w wodza."},
    [5844] = {description = "Posiadacz kuponu kolekcjonerskiego może odebrać pamiątkowego towarzysza od Vorn Skyseera w Camp Narache."},
    [76156] = {description = "Boarton sprawdza, czy taureni mogliby używać skradania do zdobywania informacji i sprzętu. Pierwszy eksperyment polega na wejściu w przebraniu do kopalni Venture Co."},
    [76160] = {description = "Po próbie z przebraniem Boarton sprawdza inną metodę, przygotowanie proszku z owoców drzewa, przy którym gnieżdżą się harpie Windfury."},
    [76240] = {description = "Boarton szuka ostatniej wskazówki, czy uczeń nadaje się do subtelnego fachu. Każe wykorzystać precyzję noża na zwykłej rybie."},
    [95805] = {description = "Słońce An’she i księżyc Mu’sha czczeni są w taureńskiej tradycji jako źródła światła. Do ich sanktuarium zanieś kadzidło, zanim się wypali."},
    [96130] = {description = "Chakuyak wyłamuje się zachowaniem spośród wilków koło Stonebull Lake. Jej ataki stały się problemem dla ludzi wędrujących przez równiny."},
    [96241] = {description = "Mazu’kon słyszał o dziwnym jadzie pająków z Gloomrise. Chce sprawdzić próbki z ciał pozostawionych na terenie starego cmentarzyska."},
    [96259] = {description = "Pająki z Gloomrise wdarły się na dawny teren pochówku taurenów. Wyprawa ma ograniczyć plagę i odzyskać teren ważny dla miejscowego ludu."},
    [96260] = {description = "Wyjątkowo mocne nici z Gloomrise budzą zainteresowanie mimo niebezpieczeństwa związanego z obecnością pająków. Potrzeba kilku całych włókien do zbadania."},
    [96261] = {description = "Po ograniczeniu liczebności pająków pozostaje znaleźć ich matkę. Jeśli Valraxx odpowiada za nagły rozrost kolonii, jej pokonanie może zatrzymać infestację."},
    [96294] = {description = "List znaleziony przy Valraxx podważa pierwsze wyjaśnienie tego, co stało się na cmentarzysku. Muln Earthfury powinien zobaczyć dowód."},
    [96982] = {description = "Kodo są spokojne i wierne jeźdźcom, których zaakceptują. Harb pozwala obejrzeć swoje stado przed wyborem pierwszego wierzchowca."},
    [97204] = {description = "Kar Stormsinger uczy podstaw jazdy na kodo. Po szkoleniu Harb przejmuje sprawę przydziału zwierzęcia."},
    [98424] = {description = "Fizsprocket trzymał część notatek oddzielnie od reszty papierów. Komplet pozostawiony w kopalni wyjaśni Morinowi, do czego spółka zmierza."},
    [98427] = {description = "Z notatek nadzorcy wynika, że Venture Co. może użyć ciężkiej maszyny do wycinki. Morin potrzebuje klucza sterującego, by uniemożliwić jej dalszą pracę."},
    [98430] = {description = "Perith Stormhoof został wysłany przez Cairne’a do Palemane Rock. Potrzebuje osłony w drodze powrotnej, a wódz czeka na wiadomość o jego losie."},
    [98435] = {description = "Po oczyszczeniu studni Mull przekazuje raport dla starszyzny. Hamuul w Thunder Bluff ma dowiedzieć się, jak wspólnie przywróciliście wodę Bloodhoof."},
    [98476] = {description = "Gdy pierwsze próbki trafią do Nuary, możesz dostarczać następne porcje zaburzonej energii do dalszych badań."},
    [98477] = {description = "Szamani wyczuwają zakłócenia, kiedy nawiązują kontakt z żywiołami. Nuara próbuje je zbadać na podstawie zebranej niestabilnej magii."},
    [99079] = {description = "Longwalkers służą bezpośrednio najwyższemu wodzowi. Tym razem Baine korzysta z ich pomocy, żeby sprawdzić, co dzieje się na wschodniej granicy Mulgore."},
    [99080] = {description = "Baine uznaje obóz Galaków za zaplecze wypadu na Bloodhoof. Trzeba uderzyć w oddział Heraka, zanim centaury zdążą ponownie ruszyć do wioski."},
    [99081] = {description = "Ślady napaści na Malah wskazują nowy obóz centaurów. Raport dotrze do wioski szybciej, jeśli zaniesiesz go bezpośrednio strażnikowi."},
    [99082] = {description = "Obrona równin zwróciła uwagę zwierzchnika taurenów. Z meldunkiem o zwycięstwie udajesz się do Cairne’a w Thunder Bluff."},
    [99101] = {description = "Wartownik widzi w raporcie Malah zapowiedź kolejnych najazdów. Baine ma dostać dokument natychmiast, żeby wydać rozkazy obrony."},
    [99108] = {description = "Tang Stonehoof sprawdza w praktyce, jak rekrut radzi sobie ze szkoleniowym przeciwnikiem. Próbę można odbyć z innymi graczami lub z początkującymi wojownikami."},
    [99196] = {description = "Zbiórka dla miasta zaczyna się od zwykłej wełny. Tę wersję darowizny znajdziesz pośród zadań Mulgore."},
    [99197] = {description = "Po zebraniu wełny przychodzi kolej na jedwab. Kwatermistrz prowadzi osobne rozliczenie dla każdej tkaniny."},
    [99198] = {description = "Mageweave stanowi kolejną partię zaopatrzenia na równinach. Zbiórka następuje po darowiznach podstawowych materiałów."},
    [99199] = {description = "Pierwsza większa partia runecloth zamyka podstawową serię, za którą kwatermistrz dziękuje jako za osobne zadanie."},
    [99200] = {description = "Po pierwszej darowiźnie można wciąż wspierać kwatermistrza kolejnymi partiami runecloth. To powtarzalny wariant zbiórki."},
    [99202] = {description = "Kar wraca do ćwiczeń z doświadczonym jeźdźcem. Tym razem szkolenie przygotowuje do jazdy na opancerzonym kodo."},
    [99217] = {description = "Harb przedstawia najsilniejsze opancerzone kodo doświadczonemu jeźdźcowi. Wybór zwierzęcia kończy dalsze szkolenie."},
    [99411] = {description = "Ahab martwi się o Kyle’a, który oddalił się po wiosce. Ulubione mięso ma przyciągnąć psa i pomóc przywrócić spokój jego opiekunowi."},
    -- Thousand Needles and Shimmering Flats
    [1100] = {description = "Przy Henrigu Lonebrowie pozostał dziennik. Zapiski z jego ostatniej wyprawy wskazują, komu przekazać wiadomość o tym, co zaszło."},
    [1104] = {description = "Fizzle eksperymentuje z paliwem, które ma spalać się w wyjątkowo wysokiej temperaturze. Jad skorpionów z solniska jest składnikiem, którego brakuje mu do prób."},
    [1105] = {description = "Wizzle spodziewa się, że nowe paliwo brata przeżre zwykłe osłony. Chce wykorzystać do ochrony samochodu muszle wyjątkowo twardych żółwi."},
    [1106] = {description = "Żaden z tłoków Fizzle’a nie wytrzymuje obciążeń nowego silnika. Martek w Badlands może znać materiał, który rozwiąże problem."},
    [1107] = {description = "Wizzle obawia się, że tarcie rozedrze podzespoły przy pełnej prędkości. Z twardych fragmentów płetw zamierza opracować powłokę na ruchome części."},
    [1108] = {description = "Martek szuka indurium w Badlands z powodu właściwości, których nie mają łatwo dostępne metale. Okruchy pozwolą sprawdzić, czy warto podjąć trud wydobycia."},
    [1110] = {description = "Podczas wyścigów rozbiło się już tyle samochodów, że ich części leżą rozsiane na solnisku. Kravel może wykorzystać to, co jeszcze nadaje się do pracy."},
    [1111] = {description = "Kravel złożył zamówienie dla gnomiego zespołu. Części dotarły do portu Ratchet, gdzie po dokumenty i wysyłkę trzeba zgłosić się do Dizzywiga."},
    [1112] = {description = "Dizzywig wydaje przesyłkę, ale przypomina o nieopłaconych rachunkach Kravela. Pakunek trzeba zawieźć z powrotem na tor."},
    [1114] = {description = "Kravel zatrzymał dla siebie jeden element zamówienia. Fizzle ma dostać resztę części, na które drużyna czekała od dawna."},
    [1115] = {description = "Kravel interesuje się poprzednim nazwiskiem goblińskiego kierowcy Nazza Steamboila. Krazek w Booty Bay potrafi dotrzeć do plotek, których nie usłyszysz na torze."},
    [1117] = {description = "Krazek musiał wykorzystać znajomości, żeby poznać historię Nazza. Teraz przekazuje Kravelowi pisemną wersję swoich ustaleń."},
    [1118] = {description = "Kravel uznał, że możesz dyskretnie pomóc mu przy następnym zakładzie. Plan z solniska musi trafić do Cranka Fizzlebuba w Booty Bay."},
    [1119] = {description = "Crank wykorzystał miksturę Zanzila do stworzenia mocnego trunku. Kravel zamierza przetestować działanie napitku na ekipie wyścigowej."},
    [1120] = {description = "Kravel daje ci krótką okazję do podania trunku szefowi gnomiej ekipy. Od reakcji mechaników zależy, czy zakład na następny wyścig się opłaci."},
    [1121] = {description = "W goblińskim wariancie Kravel kieruje cię do ich szefa mechaników. Napój trzeba dostarczyć, zanim przestanie się nadawać do użycia."},
    [1122] = {description = "Trunek zadziałał dość dobrze, by Kravel postawił pieniądze na najbliższy wyścig. Crank dostaje końcowy raport z próby."},
    [1137] = {description = "Próby Martka potwierdzają odporność indurium na wysoką temperaturę. Fizzle dowie się zarazem, że na prawdziwe tłoki potrzebuje rudy z Uldamanu."},
    [1147] = {description = "Po meldunkach o silithidach Horda wysyła siły do zbadania i ograniczenia roju. Moktar Krin koordynuje uderzenie z Thousand Needles."},
    [1148] = {description = "Pancerz znalezionych silithidów zwraca uwagę nietypową budową. Korran w Crossroads chce porównać go z innymi częściami roju."},
    [1149] = {description = "Dorn sprawdza pierwszą z cech ucznia, zaufanie. Próba odbywa się przy deskach wysuniętych nad krawędź kanionu."},
    [1150] = {description = "Po Próbie Wiary Dorn wymaga dowodu wytrzymałości. Zleca odnalezienie Grenki i powrót z jej pazurem."},
    [1151] = {description = "Dorn objaśnia związek dawnych żywiołaków ze Starymi Bogami. Jako próbę siły wyznacza zdobycie odłamków z kamiennego Rok’Alima."},
    [1152] = {description = "Dorn zakończył swoją część szkolenia. Próbę wiedzy prowadzi Braug przy przejściu między Stonetalon a Ashenvale."},
    [1154] = {description = "Braug podnosi poprzeczkę po fizycznych próbach Dorna. Zanim zadane zostanie właściwe pytanie, trzeba odszukać księgę o Smoczych Aspektach."},
    [1159] = {description = "Po odpowiedzi udzielonej Braugowi zostaje rozmowa z historykiem Parqualem. Kolejny etap testu przenosi się do Undercity."},
    [1175] = {description = "Rozbicie się Red Thunder po zderzeniu z bazyliszkiem zmusiło ekipę do wynajęcia zarządcy toru. Zherin potrzebuje pomocy w oczyszczeniu trasy."},
    [1176] = {description = "Pozzik szuka oszczędności w masie ramy. Puste w środku kości sępów mają dać mu lżejszy materiał do prób."},
    [1178] = {description = "Za goblińską drużyną stoją dostawcy z całego Kalimdoru. Gazlowe z Ratchet pomaga sprowadzać części, których Pozzik potrzebuje do kolejnych wyścigów."},
    [1179] = {description = "Na torze Shimmering Flats stale dochodzi do wypadków. Bracia Brassbolts mają otrzymać skrzynię kasków przygotowanych właśnie na takie przypadki."},
    [1180] = {description = "Gazlowe wciąż czeka na regulator, który miał przysłać baron Revilgaz. Żeby prześledzić przesyłkę, musisz sprawdzić port w Booty Bay."},
    [1181] = {description = "Lozgil nie potrafi powiedzieć, gdzie utknął regulator dla Pozzika. O planach związanych z dostawą najwięcej może powiedzieć sam Revilgaz."},
    [1182] = {
        description = "Venture Co. montuje nowe regulatory w maszynach nad Lake Nazferiti. Revilgaz chce wykorzystać ich plany w konstrukcji Pozzika, więc wysyła cię do domu nadzorcy Cozzle’a.",
        tip = "Na platformie Venture Co. przy wschodnim brzegu Lake Nazferiti znajdź Foreman Cozzle’a i weź jego klucz. Zejdź na brzeg i otwórz skrzynię w małym domu obok tartaku. Plany zanieś Revilgazowi do Booty Bay.",
    },
    [1183] = {description = "Revilgaz odsyła zdobyte plany do Pozzika. Po dotarciu na solnisko mechanik będzie mógł zamontować rozwiązanie podpatrzone u konkurencji przemysłowej."},
    [1184] = {description = "Zebrane okazy trafiły do badania, a Moktar zabezpiecza kanion. O przebiegu tych działań trzeba zameldować Belgromowi w Orgrimmarze."},
    [1186] = {description = "Pozzik zajmuje się montażem nowego regulatora. Za to, co samochód wytrzyma podczas jazdy, odpowiada jego kolejny pilot, Razzeric."},
    [1187] = {description = "Razzeric uważa, że mechanicy zostawiają zbyt duży zapas bezpieczeństwa. Sam chce dołożyć seaforium, żeby wycisnąć z auta więcej mocy."},
    [1188] = {description = "Shreev założył w dopalaczu ogranicznik wydajności. Razzeric żąda przeróbki i odsyła część do warsztatu w Gadgetzan."},
    [1189] = {description = "Dopalacz wraca na tor bez wcześniejszego zabezpieczenia. Shreev ma świadomość, jak wiele zależy teraz od reakcji kierowcy."},
    [1190] = {description = "Gnomy zaczęły wygrywać dzięki materiałowi, którego gobliny dotąd nie znają. Pozzik chce zdobyć dokumentację Rizzle’a podczas odwrócenia uwagi przez Zameka."},
    [1191] = {description = "Zamek robi zamieszanie przy gnomim stanowisku na czas kradzieży planów. To przygotowanie do Keeping Pace, więc warto zgrać moment odejścia strażnika z wejściem na stanowisko."},
    [1192] = {description = "Badanie indurium dostarcza próbki metalu używanego na torze. Wątek wiąże pomysły gnomich konstruktorów z rudą wydobywaną w Uldamanie."},
    [1194] = {description = "Dokumentacja Rizzle’a zdradza sposób obróbki rudy przywożonej z Uldamanu. Pozzik potrzebuje próbki, by zastosować tę wiedzę we własnym warsztacie."},
    [1394] = {description = "Po rozmowach z Braugiem i Parqualem wracasz do Dorna. Nauczyciel zbiera owoce prób, które dotyczyły ciała, umysłu i ducha."},
    [2769] = {description = "Wieści o rywalizacji na solnisku rozchodzą się daleko poza Thousand Needles. To skierowanie odsyła bezpośrednio do jednego z braci Brassbolts."},
    [4542] = {description = "Centaury zwiększyły częstotliwość rajdów w kanionie. Freewind Post musi wiedzieć o zagrożeniu, zanim kolejny oddział spróbuje podejść pod placówkę."},
    [4767] = {description = "Rośnie liczba jeźdźców, lecz hodowla nie nadąża z wywernami. Elu szuka jaj z Highperch, żeby uzupełnić przyszłe wierzchowce."},
    [4770] = {description = "Pao’ka przybył obserwować wywerny i utknął w Highperch. Po wyprowadzeniu badacza z lęgowiska Motega powinien dostać wiadomość o jego powrocie."},
    [4821] = {description = "Węże pilnują osobliwego jaja, jakby należało do ich lęgu. Hagar chce zobaczyć znalezisko, bo dotychczasowi świadkowie nie zdołali podejść do gniazda."},
    [4841] = {description = "Po dotarciu alarmu Longhorn rozkazuje zaatakować obóz Galaków. Ze strzelcami i wranglerami zmniejsza się zdolność centaurów do dalszych rajdów."},
    [4865] = {description = "Hagar widzi w odkryciu jaja zapowiedź nadejścia groźnego stworzenia. Motega w Whitereach Post podejmie dalszy trop."},
    [4881] = {description = "Centaurski plan obiera za cel Kanatiego i jego obóz łowiecki. Trzeba dostarczyć ostrzeżenie, zanim oddział dotrze na miejsce."},
    [4904] = {description = "Lakota odmówiła Arnakowi małżeństwa, a on ją porwał. Potrzebuje osłony w zejściu z Darkcloud Pinnacle, zanim wróci pod opiekę Freewind Post."},
    [4966] = {description = "Kanati zna już zamiary centaurów, ale atak jest bliski. Udział w obronie obozu zamyka sprawę ostrzeżenia."},
    [5062] = {description = "Do przywołania Arikary potrzebny jest poświęcony ogień. Magatha wie, jak przygotować z incendia agave materiał do tego rytuału."},
    [5064] = {description = "Longhorn podejrzewa Grimtotemów o kontakty z obcymi wysłannikami. Chce zdobyć dokumenty z Darkcloud Pinnacle, zanim podejmie działania."},
    [5088] = {description = "Sproszkowana agawa pozwala obudzić Arikarę przy świętym ogniu. Po rozprawieniu się z wężem dowody wracają do Motegi."},
    [5147] = {description = "Za porwania i zabójstwo wystawiono list gończy za Arnakiem Grimtotemem. Longhorn rozlicza dowód śmierci wyjętego spod prawa."},
    [5151] = {description = "Po napadzie na karawanę zgubiony wynalazek Wizla znalazł się na szyi pantery. Wyprawa po gizmo prowadzi do zwierzęcia i klucza do jego klatki."},
    [5361] = {description = "Longhorn chce przekazać wieści bratu służącemu w Ghost Walker Post. To osobista przesyłka, choć wyrasta z obowiązków obu strażników Hordy."},
    [5762] = {description = "Paczka dla Hemeta przyszła po jego odjeździe z Kalimdoru. Kravel wysyła ją za krasnoludem do obozu myśliwych w Stranglethorn."},
    [6627] = {description = "Dostarczenie księgi było przygotowaniem do Próby Wiedzy. Teraz Braug sprawdzi, czy rozumiesz poznaną historię."},
    [6628] = {description = "W Undercity Parqual prowadzi kolejny sprawdzian wiedzy o początkach Plagi. W trakcie rozmowy musisz wskazać postać stojącą za przemianą w Króla Lisza."},
    [94930] = {description = "Na zagubionej skrzyni wciąż jest etykieta z rysunkiem wybrzeża i portu. Właściwy adresat to Friz Frazzlespark w Riverglades."},
    [98069] = {description = "Harpie rozbiły ostatnią karawanę zaopatrującą Freewind Post. Jandia chce odzyskać ładunek, zanim zapasy na placówce zaczną się kończyć."},
    [98070] = {description = "Powtarzające się napady na dostawy prowadzą do Screeching Canyon. Tym razem celem jest rozbicie grupy harpii stojącej za kradzieżami."},
    [98155] = {description = "Kristy chce wysłać siostrom niezwykle barwne skóry hien Pesterhide. Szuka całych, możliwie nienaruszonych egzemplarzy."},
    [98156] = {description = "Kristy przygotowała już skóry do wysyłki, ale sama zostaje na solnisku. Pakunek dla Kimberly trzeba dowieźć do Stormwind."},
    -- Teldrassil and Shadowglen
    [456] = {description = "Ulewne deszcze odmieniły warunki w Shadowglen. Ilthalaine ogranicza liczbę młodych zwierząt, żeby las zdołał wyżywić pozostałe."},
    [457] = {description = "Pierwsze polowanie zmniejszyło liczebność młodych, ale nadal brakuje równowagi. Ilthalaine rozszerza próbę na dorosłe dziki i schorowane koty."},
    [458] = {description = "Leśne duchy przyniosły wieści o powrocie driady Tarindrelli. Jej pojawienie się zbiega się z doniesieniami o zmianach w zachowaniu furbolgów."},
    [459] = {description = "Gnarlpine porzucili dawne siedziby i zbierają się do walki. Tarindrella szuka źródła tej przemiany w mchu skażonym przez fel."},
    [475] = {description = "Gaerolas odpowiada za śpiących druidów w Ban’ethil Barrow Den. Wieści ze Starbreeze Village dają powód, by sprawdzić, czy wciąż może ich chronić."},
    [476] = {description = "Gaerolas widział atak Gnarlpine i splądrowane domy. O tym, że dawni sojusznicy zwrócili się przeciw elfom, musi dowiedzieć się Athridas."},
    [483] = {description = "Drzemiący druidzi mogą pozostać uwięzieni w Szmaragdowym Śnie, jeśli furbolgi zniszczą ich relikwie. Athridas potrzebuje kompletu przedmiotów do przebudzenia."},
    [486] = {description = "Athridas przygotowuje odzyskane relikwie do rytuału. Uderzenie w Ursala ma uniemożliwić furbolgom przerwanie przebudzenia."},
    [487] = {description = "Podróżni między Dolanaar a Darnassus padają ofiarą zasadzek. Amara chce przywrócić przejazd na drodze do stolicy."},
    [488] = {description = "Satyr Zenn przedstawia swoją prośbę jak zwykłe zlecenie. Potrzebuje części miejscowych zwierząt, których przeznaczenia na początku nie wyjawia."},
    [489] = {description = "Rada Lasu uważa, że Zenn wykorzystał niewiedzę podróżnika. Szyszki skażone fel mają stać się sposobem na naprawienie pomocy udzielonej satyrowi."},
    [490] = {description = "Po serii ataków Sentinels oficjalnie wystawiają nagrodę za Gnarlpine. Kły są potwierdzeniem wykonania zlecenia."},
    [916] = {description = "Gilshalan podejrzewa, że pająki urosły pod wpływem drzewa świata. Najpierw chce porównać jad olbrzymich osobników z ich mniejszymi krewniakami."},
    [917] = {description = "Po zbadaniu jadu Gilshalan potrzebuje żywego okazu. Prosi o jajo, z którego pająk wykluje się bez łapania dorosłego stworzenia."},
    [918] = {description = "W zachowaniu timberlingów widać zaburzenia, które martwią Denalana. Nasiona pozwolą mu szukać śladów skażenia we wczesnym stadium."},
    [919] = {description = "Wokół jeziora wyrastają małe timberlingi, które już zdradzają oznaki skażenia. Denalan chce oczyścić brzeg przed ich rozrostem."},
    [920] = {description = "Tenaron czeka w najwyższej komnacie Aldrassil. Ta rozmowa otwiera drogę do księżycowych studni i historii Teldrassil."},
    [921] = {description = "Tenaron chce, byś poznał młode drzewo świata przed opuszczeniem lasu. Pierwszą lekcję łączy ze zdobyciem wody z miejscowej studni."},
    [922] = {description = "O doświadczeniach Denalana słyszał Rellian z Darnassus. Nasiono trafi do drugiego badacza, by obaj mogli szukać przyczyny zaburzeń timberlingów."},
    [923] = {description = "W timberlingach rosną pokryte mchem narośla. Rellian bada je, próbując powstrzymać skażenie, zanim dotknie kolejne części Teldrassil."},
    [927] = {description = "Mroczny mech jeszcze oplata bijące serce Blackmossa. Denalan może zbadać, czemu nie obumarło po pokonaniu timberlinga."},
    [928] = {description = "Tenaron przelewa pierwszą porcję wody do naczynia na kolejne próbki. W Dolanaar dalszą część lekcji przejmuje Corithras."},
    [929] = {description = "Studnia druidów w Darnassus wymaga regularnego uzupełniania. Wodę zbiera się z kilku księżycowych studni rozmieszczonych na Teldrassil."},
    [930] = {description = "Owoc odcina się blaskiem od roślinności wokół jeziora. Warto dostarczyć go Denalanowi jako dodatkową próbkę do jego badań."},
    [931] = {description = "Liść mieni się nienaturalnie nawet w rozproszonym świetle lasu. Denalan może porównać go z innymi okazami znalezionymi nad jeziorem."},
    [932] = {description = "Tallonkai chce dyskretnie powstrzymać satyra z sąsiedztwa Dolanaar. Bliskość kryjówki Lorda Melenasa budzi w nim szczególny niepokój."},
    [933] = {description = "Corithras wysyła cię po wodę z Pools of Arlithrien. Straż ma tam kłopot z furbolgami napadającymi na patrole."},
    [934] = {description = "W tej części wyprawy poznajesz okoliczności wzrostu nowego drzewa świata. Corithras kieruje cię z ametystową fiolką po kolejną porcję wody."},
    [7383] = {description = "W tej części wyprawy poznajesz okoliczności wzrostu nowego drzewa świata. Corithras kieruje cię z ametystową fiolką po kolejną porcję wody."},
    [935] = {description = "Zebrana woda trafia do Fandrala. Corithras wskazuje, że wzrost Teldrassil bez błogosławieństw Alexstraszy i Nozdormu miał konsekwencje widoczne w lesie."},
    [937] = {description = "Arynia broni okolic Oracle Tree, które zajęły harpie Bloodfeather. Potrzebuje pomocy w oczyszczeniu polany i przyjrzeniu się ich wyposażeniu."},
    [938] = {description = "Ranna kotka Mist ukrywa się wśród drzew. Trzeba bezpiecznie sprowadzić ją do strażniczki Arynii przy księżycowej studni."},
    [940] = {description = "Wiadomość Oracle Tree została zachowana na korze. Ustalenia z polany trafiają w ten sposób do archidruida w Darnassus."},
    [941] = {description = "Denalan usunął z serca Blackmossa część skażonego mchu. Sadzi je w odżywczej ziemi, by przekonać się, czy da się je oczyścić."},
    [978] = {description = "Erelas wykrył ślady magicznego wpływu w piórach wildkinów. Próbki z Winterspring mają pozwolić porównać je z wcześniejszymi znaleziskami."},
    [979] = {description = "Nowe pióra zdradzają tę samą właściwość, ale nie jej źródło. Erelas odsyła do badaczki Ranshalli, która prowadzi obserwacje w Winterspring."},
    [997] = {description = "Denalan eksperymentuje nad Lake Al’Ameth. Próbka rzadkiej ziemi z Shadowglen przyda mu się do porównań z miejscową glebą."},
    [2159] = {description = "Dostawca ziół ma jeszcze obowiązki w Shadowglen. Możesz przejąć przesyłkę do karczmy w Dolanaar podczas własnej podróży."},
    [2399] = {description = "Ten wpis dotyczy kolejnego etapu doświadczeń Denalana z roślinami nad Lake Al’Ameth. Nawiązuje do okazów dostarczanych do jego hodowli."},
    [2438] = {description = "Tallonkai dostał kiedyś łapacz snów od strażnika śpiących druidów. Amulet czerpie energię ze Szmaragdowego Snu, dlatego jego utrata jest niebezpieczna."},
    [2459] = {description = "Łapacz snów zachował się bez szmaragdu. Tallonkai szuka brakującego kamienia u mistyków Gnarlpine z okolic Starbreeze."},
    [2498] = {description = "Rellian otrzymał wiadomość o odkryciu, które może wyjaśnić przyczynę narośli na timberlingach. Odsyła do Denalana nad Lake Al’Ameth."},
    [2499] = {description = "Denalan podejrzewa, że Oakenscowl jest źródłem skażenia na południowym brzegu jeziora. Guz z olbrzymiego timberlinga ma rozstrzygnąć, co się rozprzestrzenia."},
    [2541] = {description = "Szamani Gnarlpine odłączyli ducha Obena od śpiącego ciała. Zdobądź ich amulet, żeby druid mógł ustalić, jak przełamać zaklęcie."},
    [2561] = {description = "Poznanie działania uroku pozwala Obenowi uwolnić się od skażonej powłoki. W głębi kurhanu trzeba odnaleźć jego poruszające się ciało i użyć amuletu."},
    [3519] = {description = "Pająk Githyiss ciężko zatruł Iverrona. Przyjaciel potrzebuje szybkiej wiadomości dla Diranii w Shadowglen."},
    [3521] = {description = "Dirania zna mieszankę, która może powstrzymać jad Githyissa. Do sporządzenia odtrutki potrzebuje roślin z lasu i próbki pająka."},
    [3522] = {description = "Odtrutka jest gotowa, ale szybko traci działanie. Dirania wysyła cię prosto do miejsca, gdzie leży zatruty Iverron."},
    [3661] = {description = "Erelasa interesuje pochodzenie łagodności i gwałtownych reakcji wildkinów. Próbki z Hinterlands są częścią badań nad ich związkiem z Elune."},
    [4495] = {description = "Iverron nie przyszedł na codzienne spotkanie. Dirania podejrzewa, że coś zatrzymało go przy jaskini, gdzie zwykle spędza czas."},
    [5250] = {description = "Droga do Starfall prowadzi między dawnymi ruinami nocnych elfów. Wynd Nightchaser może opowiedzieć o badaniach prowadzonych w surowym Winterspring."},
    [5842] = {description = "Kupon edycji kolekcjonerskiej zanosi się do Orenthila w Shadowglen, by odebrać pamiątkowego towarzysza podróży."},
    [8734] = {description = "Tyrande odsyła z wiadomością do Remulosa w Moonglade. Wątek łączy działania kapłanki Elune z opiekunem miejsca spotkań druidów."},
    [87288] = {description = "Aldria handluje drobnym wyposażeniem w Dolanaar. Miękkie futra z młodych kotów pomogą zasilić jej warsztat."},
    [97236] = {description = "Kieł Githyissa daje badaczom okaz do porównania z innymi pająkami z doliny. Najłatwiej znaleźć zainteresowanego w Aldrassil."},
    [97977] = {description = "Tarindrella uważa, że Gnarlpine nie zwróciliby się przeciw sprzymierzeńcom bez przyczyny. W porzuconych domach szuka totemów, które mogą zachować ślady tej przemiany."},
    [98046] = {description = "Fandral zamyka swoje badania nad wodą i oddaje opróżnione naczynie. W świątyni Lariia może spojrzeć na pozostałości z innej perspektywy."},
    [98065] = {description = "Lariia przenosi resztki ze studni do naczynia odpowiedniego dla obrzędów. O znalezisku trzeba zawiadomić najwyższą kapłankę Tyrande."},
    [98392] = {description = "Na pasach Bloodfeather Arynia dostrzega oznaki skażenia. Amulety trzech przywódczyń mają pomóc ustalić, co na nie oddziałuje."},
    [98398] = {description = "Arynia wysyła cię po odpowiedź Oracle Tree zapisaną na kawałku jego kory. Wynik obrony polany przynosi wiadomość przeznaczoną dla starszyzny."},
    [98403] = {description = "Melenas działał na polecenie potężniejszego satyra. Skażone pająki prowadzą do Xethorra, który pozostawił w lesie kolejne ślady fel."},
    [99046] = {description = "Eralya miała przekazać wiadomość Oracle Tree. Gdy przestała dawać znaki, trzeba sprawdzić drogę, którą wracała z polany."},
    [99047] = {description = "Rany Eralyi po starciu z harpiami nie pozwalają jej wrócić samodzielnie. Pomoc medyczną można przygotować u Byancie w Dolanaar."},
    [99050] = {description = "Byancie wykorzysta sok miejscowych lasherów do sporządzenia środka przeciw postępującemu skażeniu. Potrzebuje go, żeby ustabilizować ranną przed transportem."},
    [99053] = {description = "Wysłanniczka Oracle Tree nie mogła samodzielnie opuścić podziemi Ban’ethil. Po eskortowaniu jej na zewnątrz trzeba powiadomić Kyrę w Dolanaar."},
    [99073] = {description = "Maść jest gotowa, a skażenie w ranie Eralyi postępuje. Podanie leku przy drodze ma dać jej czas na dalsze leczenie."},
    -- Westfall
    [9] = {description = "Po ucieczce większości gospodarzy pola przejęły maszyny żniwne. Saldean został w Westfall i chce odzyskać ziemię, od której zależą jego plony."},
    [12] = {description = "Milicja z Sentinel Hill próbuje odzyskać kontrolę nad drogami bez znacznej pomocy stolicy. Najpierw uderza w przemytników i zastawiających pułapki członków Defias."},
    [13] = {description = "Zwiad wykrył napady na gospodarstwo Alexstonów, kamieniołom i Moonbrook. Gryan rozszerza działania milicji na regularne bandy rabunkowe."},
    [14] = {description = "Część Defias uniknęła poprzednich starć i wciąż rabuje na obrzeżach. Gryan kieruje cię przeciw szajkom, które pozostały między osadami."},
    [22] = {description = "Kuchnia Salmy działa pomimo spustoszenia farm. Do przygotowanej zapiekanki brakuje jej świeżych wątrób goretusków."},
    [36] = {description = "Furlbrowowie wyjeżdżają z gospodarstwa pod presją bandytów. Przepis Verny ma dotrzeć do Salmy nawet wtedy, gdy sama Verna nie zdąży jej odwiedzić."},
    [38] = {description = "Salma chce ugotować potrawę z przepisu Verny. Miejscowe zwierzęta i ocalałe uprawy dostarczą składników."},
    [48] = {description = "Grimbooze zaczyna swój trunek od wody ze świętego źródła. Wskazówka przekazana wierszem prowadzi na południe."},
    [49] = {description = "Następny etap przygotowania Sweet Amber to zebranie jęczmienia, żyta i kukurydzy. Grimbooze traktuje każdy składnik jak część własnej starej receptury."},
    [50] = {description = "Gdy składniki są już w drodze, potrzebny jest jeszcze aparat do destylacji. Grimbooze wybiera truesilver ze względu na wytrzymałość metalu."},
    [51] = {description = "Po destylacji przychodzi kolej na filtrację. Grimbooze chce przygotować węgiel drzewny z konkretnego rodzaju gałęzi."},
    [53] = {description = "Barwa Sweet Amber ma powstać podczas leżakowania. Ostatnim brakującym elementem jest beczka z odpowiednio opalonego dębu."},
    [64] = {description = "Furlbrowowie uciekli spod napadu tak szybko, że w domu został rodzinny zegarek. Właściciel pamięta, że schował go w szafie."},
    [65] = {description = "Gryan chce poznać kierownictwo Defias, by wyjść poza odpieranie pojedynczych rabunków. Pierwszy kontakt do infiltracji, Wiley, mieszka w Lakeshire."},
    [102] = {description = "Danuvin pozostał w swojej rodzinnej krainie, choć Stormwind odwołało stąd część wsparcia. Chce ograniczyć napady gnolli na ludzi, którzy wciąż tu mieszkają."},
    [103] = {description = "Po ataku murloków na rodzinę latarnika żegluga przy brzegu stała się bardziej niebezpieczna. Duch Graysona próbuje utrzymać latarnię w działaniu i potrzebuje oliwy."},
    [104] = {description = "W trakcie ataku Old Murk-Eye zgasło światło naprowadzające statki. Grayson wiąże z tamtą nocą własną śmierć i prosi, by rozprawić się z murlokiem odpowiedzialnym za napaść."},
    [117] = {description = "Grimbooze wytwarza przy wieży własny trunek. Chmiel jest osobnym składnikiem, który może przynieść mu podróżny z Westfall."},
    [132] = {description = "Wiley słyszał o kontaktach Defias z grupami spoza szajki. Przekazuje ryzykowną wiadomość dla Gryana, żeby milicja mogła prześledzić ich powiązania."},
    [135] = {description = "W notatce Wileya pojawia się wzmianka o cechu kamieniarzy. W Stormwind Mathias Shaw ma ustalić, czy to klucz do pochodzenia Defias."},
    [136] = {description = "Wiadomość po zaginionym kapitanie zaczyna poszukiwanie skarbu. Pierwsza wskazówka spoczywa w kufrze Sandera."},
    [138] = {description = "W kufrze znalazła się wskazówka prowadząca na wschód, do ruin komina. Kapitan ukrył następny fragment trasy w beczce."},
    [139] = {description = "Beczka wyjaśnia, dokąd ruszyć dalej. Kolejnego śladu trzeba szukać w glinianym dzbanie przy wiatraku."},
    [140] = {description = "W dzbanie przetrwał ostatni odcinek wskazówek, mimo plam i rozlanego trunku. Prowadzą do właściwej skrzyni z majątkiem Sandera."},
    [141] = {description = "Shaw łączy Defias z kamieniarzami, którzy pod kierunkiem VanCleefa odbudowali Stormwind. Gryan powinien poznać tło sporu, który poprzedził wybuch rebelii."},
    [142] = {description = "Milicja zna już pochodzenie organizacji, ale wciąż szuka jej kryjówki. Gryan chce przechwycić posłańca na drogach między Moonbrook a kamieniołomem."},
    [151] = {description = "Po awarii wozu także przemęczona klacz Furlbrowów utknęła przy drodze. Verna chce nakarmić Blanchy owsem, nim ruszą dalej."},
    [152] = {description = "Wzdłuż brzegu piętrzą się wraki, a murloki atakują zarówno rozbitków, jak i ludzi na lądzie. Grayson prosi o ograniczenie ich obecności przy latarni."},
    [153] = {description = "Galiaan obserwuje zmianę położenia szajek Defias. Czerwone bandany pomagają odróżnić ich ludzi od innych przeciwników żerujących na farmach."},
    [155] = {description = "Ktoś z wewnątrz Defias proponuje odsłonić drogę do kryjówki. Żeby Gryan dostał pewny adres, trzeba osłonić informatora na całym odcinku."},
    [184] = {description = "Akt własności farmy trafił do ludzi, którzy zmusili Furlbrowów do opuszczenia domu. Zapiski na odwrocie pozwalają zrozumieć, jak przejęto ziemię."},
    [6181] = {description = "Milicja wciąż ma kontakt z dostawcą uzbrojenia w Stormwind. Lewis wysyła zamówienie przez Thora, by wykorzystać połączenie gryfów."},
    [6261] = {description = "Dostawca Osric skompletował zamówienie dla Westfall. Na powrotny lot z ciężką skrzynią najlepiej skierować się do Dungara."},
    [6281] = {description = "Thor proponuje szybki lot z meldunkiem Lewisa do Stormwind. Zamówienie trafia do sklepu Osrica w Old Town."},
    [6285] = {description = "Dungar kieruje lot z zaopatrzeniem wprost do Sentinel Hill. Dostawa z miejskiego warsztatu wraca w ten sposób do kwatermistrza milicji."},
    [79008] = {description = "Resztki ogniska kryją przypalony list. Nawet częściowo zniszczona wiadomość może poprowadzić do tego, co ocalało z obozu."},
    [92109] = {description = "Dziecko z Moonbrook chce zacząć samodzielną naukę alchemii. Zioła i puste fiolki wystarczą do pierwszego doświadczenia w stodole."},
    [92110] = {description = "Po pierwszej próbie młody alchemik zamierza przygotować właściwą miksturę. Następnym składnikiem, który go interesuje, są oczy murloków."},
    [92742] = {description = "Alba Fairmoon szuka przyczyny pogarszającego się stanu roślin. Porównanie próbek z dwóch studni ma pokazać, czy problem zaczął się w wodach gruntowych."},
    [92744] = {description = "Jeśli to samo skażenie dotarło do morza, jego skutki mogą sięgnąć zaopatrzenia stolicy w żywność. Alba chce porównać skrzela miejscowych murloków."},
    [92745] = {description = "Próbki ze studni zawierają toksyczne metale. Śledztwo kieruje się do dwóch miejsc wydobycia, które mogły skazić wodę."},
    [92747] = {description = "Oględziny kopalń nie wyjaśniły pochodzenia skażenia. Nieużywane oficjalnie podziemia Moonbrook stają się następnym tropem."},
    [92748] = {description = "Dostawy pod Moonbrook wskazują na działające zakłady w Deadmines. Alba szuka inżyniera ze Stormwind, który pomoże zatrzymać prace u źródła."},
    [92749] = {description = "Sprite rozpoczyna przygotowania do zatrzymania instalacji skażającej Westfall. Potrzebuje zapasu materiału do zaplanowanej pracy w Deadmines."},
    [92750] = {description = "Sprite może przygotować ładunek, ale brakuje aparatury do użycia go na odległość. Następny kontakt prowadzi do wywiadu Stormwind."},
    [92751] = {description = "SI:7 interesowało się już działaniami w Moonbrook. Otrzymany zestaw należy zanieść inżynierce, żeby mogła ukończyć przygotowania."},
    [92752] = {description = "Po złożeniu urządzenia pora powrócić do Alby. Badaczka poprowadzi ostatni etap wyprawy do Deadmines."},
    [92819] = {description = "Po ustaleniu źródła toksyn i przygotowaniu sprzętu możesz przerwać pracę instalacji w podziemiach. Tutaj kończy się terenowa część śledztwa Alby."},
    [92909] = {description = "Ozwin przyjechał z Ironforge, gdy usłyszał o zbuntowanych maszynach rolniczych. Zebrane podzespoły pomogą mu zbadać zarówno mechanikę, jak i przyczynę awarii."},
    [92910] = {description = "Z maszyny udało się odzyskać prawie kompletny zespół odpowiadający za jej zachowanie. Ozwin może ocenić, co ten mechanizm robił przed awarią."},
    [92911] = {description = "Po obejrzeniu modułu Ozwin rozważa wymuszenie innego zachowania żniwiarek. Potrzebuje dodatkowych części, żeby przetestować pomysł."},
    [93928] = {description = "Drobny wątek z myszą urozmaica sprawy Westfall dotyczące żywności i zapasów. Tym razem do oddania wystarczy ciastko."},
    [98021] = {description = "Stormwind kieruje ochotników do Gryana w Sentinel Hill. Na miejscu widać, ile zadań obronnych przejęła od stolicy miejscowa milicja."},
    -- Stonetalon Mountains
    [1057] = {description = "Keeper Albagorm uważa, że harpie Bloodfury zagrażają odbudowie lasu w Charred Vale, i wysyła cię przeciw czterem grupom z polany."},
    [1058] = {description = "Jin’Zil chce przeprowadzić własne doświadczenia z magią Stonetalon. W tym celu zbiera próbki roślin i stworzeń występujących w górach."},
    [1059] = {description = "Bloodfury chwilowo stracili przewagę. Albagorm odsyła do Falfindel Waywardera, który może pomóc z dalszą ochroną doliny."},
    [1061] = {description = "Wycinka i pożary zakłóciły spokój duchów gór. Seereth odpowiada na wezwanie jako szamanka, która potrafi usłyszeć ich skargę."},
    [1062] = {description = "Venture Co. wycina las na skalę, której duchy nie mogą znieść. Seereth zaczyna od powstrzymania drwali pracujących na terenie gór."},
    [1063] = {description = "Obrona Stonetalon wymaga wiedzy starszych taurenów. Seereth zwraca się do Magathy w Thunder Bluff, żeby poznać jej ocenę szkód."},
    [1068] = {description = "Szamani i druidzi poznają krzywdę ziemi na różne sposoby. Seereth wskazuje jednak ten sam praktyczny cel, dwie maszyny przyspieszające wycinkę."},
    [1071] = {description = "Gaxim zamierza oprzeć działania przeciw wycince na pracy badawczej swojej organizacji. Najpierw prosi o ograniczenie liczby goblińskich robotników."},
    [1072] = {description = "Gaxim zna przepis na potrzebny środek, ale sprzęt i wykonanie wymagają pomocy dawnego kolegi Lomaca z Ironforge."},
    [1073] = {description = "Lomac prosi o dwa preparaty alchemiczne. Z nich chce uzyskać substancję przydatną w planie Gaxima."},
    [1074] = {description = "Gotowa mikstura trafia do Stonetalon. Lomac ostrzega, że substancja jest niestabilna, i przy okazji przekazuje pozdrowienia dawnemu znajomemu."},
    [1075] = {description = "Gaxim potrzebuje prostego efektu magicznego do swojego urządzenia. Posyła cię do Collina Maurena w Stormwind."},
    [1076] = {description = "Collin uważa, że potrzebne zaklęcie da się oprzeć na przekazaniu sygnału. Żeby zapisać je na zwoju, prosi o szczątki żywiołaka z Westfall."},
    [1077] = {description = "Gotowy zwój Maurena wraca do Gaxima, który może połączyć sygnał magiczny z przygotowanym urządzeniem."},
    [1078] = {description = "Mauren przyjmuje dodatkowe zlecenie związane z badaniem stworzeń Stonetalon. Do porównań z innymi okazami chce skrystalizowanych łusek."},
    [1079] = {description = "Gaxim kończy przygotowania do odwrócenia uwagi pracowników tartaku. W tym czasie masz zdobyć plany inżynieryjne spółki."},
    [1080] = {description = "Druga akcja kieruje się do Windshear Mine. Jej celem jest korespondencja, która może ujawnić decyzje kierownictwa Venture Co."},
    [1081] = {description = "Po powstrzymaniu szkód i zdobyciu dokumentów sprawa dociera do Darnassus. Tyrande chce usłyszeć relację osobiście."},
    [1082] = {description = "Po wykonaniu operacji Sentinels z Ashenvale wciąż czekają na wieści o wysłannikach. Thenysil powinna dowiedzieć się, że oboje przeżyli."},
    [1083] = {description = "Żywiołaki ognia przetrwały zamieszanie po wkroczeniu goblinów do Charred Vale. Kaela chce zbadać żar, który pozostawiają po walce."},
    [1084] = {description = "Kaela podejrzewa, że obrońcy doliny zdołali odepchnąć spółkę, lecz sami ucierpieli. Odłamek pozwoli sprawdzić, co ich uszkodziło."},
    [1087] = {description = "Braelyn uważa druidów i potomków Cenariusa za przeszkodę dla własnej wizji magii. Wysyła cię przeciw strażnikom górskich ostępów."},
    [1088] = {description = "Braelyn wskazuje Ordanusa jako kolejnego przeciwnika w konflikcie z druidami. Twierdzi, że jej magia pozwoliła odnaleźć jego kryjówkę."},
    [1089] = {description = "W Talon Den druidzi przechowują przedmioty mocy. Do skarbca prowadzą klucz strażnika i ukryte w siedzibie przedmioty."},
    [1090] = {description = "Piznik został zepchnięty na dalszy plan po przejęciu kopalni przez Gerenza. Zamierza wydobyć tajemniczą rudę, jeśli zapewnisz mu czas i osłonę."},
    [1091] = {description = "Listy spółki mają wyjść poza prywatne śledztwo Gaxima. Kaela przekaże ich treść Sentinels i sprawdzi, co wynika z dokumentów."},
    [1092] = {description = "Piznik chce odejść, zanim o odkryciu dowiedzą się przełożeni. Surową próbkę wysyła do swojego byłego zwierzchnika Ziza."},
    [1093] = {description = "Ziz zna kulisy prac Venture Co. po zwolnieniu z firmy. Chce zdobyć dokumentację nowszej maszyny używanej do wycinki."},
    [1094] = {description = "Ziz zdołał zabrać przy wyjściu wewnętrzne dokumenty i instrukcje. Sputtervalve w Ratchet ma je przekazać dalej właściwym osobom."},
    [1095] = {description = "Zatrudnienie gnoma i działania spółki budzą sprzeciw w Undermine. Sputtervalve przesyła Zizowi wytyczne wynikające z tej reakcji."},
    [1096] = {description = "Gerenzo wykorzystuje wszczepione mechaniczne części i kieruje spornymi pracami. Ziz chce dostać jego sztuczną rękę jako dowód zwycięstwa."},
    [5881] = {description = "Maggran organizuje zmianę oddziałów służących na szlaku przez Barrens. List dla Grisha dotyczy wsparcia straży przy Great Lift."},
    [6282] = {description = "Harpie rozrosły się wokół Charred Vale kosztem pozostałych istot. Maggran chce ograniczyć ich siły i odzyskać teren pod opiekę taurenów."},
    [6283] = {description = "Przetrzebienie oddziałów nie powstrzymało kręgu krzywd w dolinie. Maggran wskazuje Bloodfury Ripper jako cel potrzebny do rozbicia stada."},
    [6284] = {description = "Besseleth i jej potomstwo zadomowili się w Sishir Canyon. Tablica ostrzega podróżnych i prosi o dowód usunięcia największego zagrożenia."},
    [6301] = {description = "Tammra próbuje przywrócić życie na obszarze zniszczonym przez przemysł i walki. Zebrane nasiona będą zaczątkiem nowego wzrostu."},
    [6381] = {description = "Tammra przygotowała nasiona do uprawy na zniszczonej ziemi. Trzeba rozsadzić je w miejscach, w których mogą się przyjąć."},
    [6393] = {description = "Tsunaman powołuje się na polecenie wysłanników Neptulona. Jego walka z żywiołakami ognia jest częścią starszego konfliktu między żywiołami."},
    [6401] = {description = "Po napadzie na wioskę rodzinie wydawało się, że Kaya zginęła. Tammra powinna dowiedzieć się, że jej siostrzenica wróciła."},
    [6421] = {description = "Mor’rogal wyczuwa niepokój w Stonetalon. Chce zbadać kryształy z głębi wąwozu, by znaleźć źródło zaburzeń."},
    [6461] = {description = "Pająki Deepmoss rozrastają się na obszarze łowisk Malaka’jin. Xen’zilla prosi o ochronę zasobów potrzebnych osadzie."},
    [6481] = {description = "Kryształy wskazały twór uwięziony głęboko pod skałami. Przygotowany przez Mor’rogala rezonit pozwala otworzyć jego pojemnik i zmierzyć się z Goggerokiem."},
    [6523] = {description = "Kaya wydostała się z niewoli Grimtotemów, lecz sama nie dotrze do Camp Aparaje. Potrzebuje osłony, zanim napastnicy spostrzegą ucieczkę."},
    [6542] = {description = "Horda szuka ludzi do ochrony nowego posterunku na Zoram Strand. Kadrak na północnym skraju Barrens przyjmuje zgłoszenia i kieruje dalej."},
    [6548] = {description = "Makaba stracił bliskich w napadzie Grimtotemów. Po odparciu pierwszej fali chce ograniczyć siły, które mogą wrócić po dalsze ofiary."},
    [6629] = {description = "Po starciach z podwładnymi Makaba wskazuje Grundiga i jego osobistą straż. To oni dowodzą oddziałami uczestniczącymi w napaści."},
    [79974] = {description = "W zakopanej torbie czeka wiadomość kolejnego podróżnika. Jego skrytka jest tropem w historii prowadzącej do Cozy Sleeping Bag."},
    [79980] = {description = "Wskazówka spod obozowiska kieruje na półkę skalną. Trzeba dotrzeć do następnej skrytki osoby, która zostawiła zapiski na szlaku."},
    [80001] = {description = "Przy drodze wątku Cozy Sleeping Bag zostało wygasłe ognisko. Można je rozpalić ponownie prostym drewnem i krzesiwem."},
    [86574] = {description = "Pridewing rozszarpały podróżnika i rozproszyły przewożone zaopatrzenie. Faralia wciąż potrzebuje ładunku, który uda się odzyskać."},
    [86576] = {description = "Harpie znoszą do swoich siedlisk połyskliwe kamienie. Mor’rogal chce zebrać charakterystyczne żółte okazy z Charred Vale."},
    [97446] = {description = "Hodowca umożliwia obejrzenie i wybór kodo do jazdy. Ten wpis dotyczy osobnego wariantu spotkania z wierzchowcami."},
    [97538] = {description = "Tah szuka nowych źródeł czerwonego barwnika. Z mrocznych strąków znad jeziora Mirkfallon może uzyskać kolor potrzebny do obrazów."},
    -- Stranglethorn Vale
    [189] = {description = "Kebok traci ludzi na szlakach przez dżunglę. Nagrodą za uszy Bloodscalpów chce sfinansować odwet i odzyskać kontrolę nad transportem."},
    [198] = {description = "Goblini zaopatrują buntowników Dorena na północy doliny. Thorsen jest odbiorcą jednej z dostaw z Booty Bay."},
    [200] = {description = "Doren podejrzewa przeciek po zdemaskowaniu Thorsena. Księgi rachunkowe Heroda mogą wskazać, kto wiedział o jego zadaniu."},
    [201] = {description = "Krazek słyszał o obozie myśliwych w górze rzeki od kopalni Venture Co. Chce najpierw potwierdzić jego położenie."},
    [202] = {description = "Po osłabieniu żołnierzy i komandosów Doren kieruje natarcie przeciw samemu Kurzenowi i jego gwardii."},
    [203] = {description = "Kurzen zachował przewagę liczebną i talent dowódcy. Oddział buntowników zaczyna od uderzenia w żołnierzy patrolujących dżunglę."},
    [204] = {description = "Yohwa chce odciąć oddział Kurzena od leczenia. Najpierw zbada zdobyte medykamenty i składniki używane przez jego uzdrowicieli."},
    [205] = {description = "Nimetz porównuje zapisy legend z przedmiotami noszonymi przez Skullsplitterów. Ma nadzieję poznać mechanizm trollskiej magii."},
    [206] = {description = "Śmierć Kurzena nie zamyka śledztwa. Nimetz wiąże jego przemianę z ogrzym magiem Mai’Zothem i artefaktem, który znalazł się w jego rękach."},
    [207] = {description = "Nimetz pamięta Kurzena jako szlachetnego dowódcę. Cztery tablice mogą pokazać, jaka magia doprowadziła do jego przemiany."},
    [208] = {description = "Po zdobyciu doświadczenia w dżungli Hemet wskazuje wyjątkowego białego tygrysa. Bangalash ma być ostatecznym sprawdzianem myśliwego."},
    [209] = {description = "Eksport kłów tygrysów przestał się opłacać. Kebok szuka w kłach trolli towaru zastępczego dla odbiorców z południowych wysp."},
    [210] = {description = "Mechaniczny garnek ułatwiał gotowanie w obozie, dopóki nie zawiódł. Trzeba zwrócić go goblinowi, który go sprzedał."},
    [213] = {description = "Kebok uważa, że Gelriz zagarnia interesy pozostałych kupców. Chce zabrać konkurencji cenne kryształy z wydobycia w dolinie."},
    [215] = {description = "Thorsen wyjaśnia, że wstąpił w szeregi Kurzena na polecenie Dorena. Po ocaleniu trzeba zameldować dowódcy buntowników, że szpieg został rozpoznany."},
    [328] = {description = "Herod ukrył mosiężny klucz w oprawie księgi. Otwiera on skrytkę, której zawartość może być ważniejsza niż czynsze i rachunki."},
    [329] = {description = "Błotnista notatka zdradza, że ktoś śledził trasę Thorsena. Doren będzie mógł porównać zapiski z planem własnych patroli."},
    [330] = {description = "Podpis pod notatką jest tylko inicjałem. Doren chce zawęzić krąg podejrzanych przez rozmowę z osobą prowadzącą rozpiski patroli."},
    [331] = {description = "Sethman przekazał potrzebne informacje, a Doren czeka w obozie na ich podsumowanie."},
    [339] = {description = "Barnil kompletuje otwarcie książki Hemeta. Ten rozdział przedstawia okoliczności wyprawy i pierwsze miejsca odwiedzane przez drużynę."},
    [340] = {description = "Drugi rozdział skupia się na opowieściach o kotach z dżungli. Uzupełnienie kart domyka tę część relacji."},
    [341] = {description = "W trzecim rozdziale widać wkład Erlgadina i Rouack w wyprawę. Rozrzucone kartki trzeba zebrać w jeden komplet dla Barnila."},
    [342] = {description = "Barnilowi brakuje końcowych kart zapisu polowań. To ostatni z czterech kompletowanych osobno rozdziałów."},
    [348] = {description = "Fin zapadł na gorączkę, a potrzebne lekarstwo wymaga serca Mokka. Unbagwa zna rytuał, który sprowadzi wielkiego goryla."},
    [349] = {description = "To etap przygotowania rytuału u Unbagwy. Kły goryli są zapłatą, dzięki której szaman podejmie się sprowadzenia Mokka."},
    [568] = {description = "Pierwsze zagrożenie dla Grom’gol stanowią raptory z dżungli. Aggro’gosh chce zmniejszyć ryzyko wypadów poza mury."},
    [569] = {description = "Po raptorach komendant zajmuje się ogrami. Ich najazdy pokazują, że obrona Grom’gol wymaga też starcia z miejscowymi plemionami."},
    [570] = {description = "Mok’thardin chce zaprząc magię dżungli do użytecznego zaklęcia. Zaczyna od pazurów panter i doskonałego kła tygrysicy."},
    [571] = {description = "Pióra, pazury i kieł trzeba ze sobą połączyć. Wyjątkowo mocne ścięgno starego goryla ma stanowić spoiwo zaklęcia."},
    [572] = {description = "Pierwszy zestaw składników pochodził od dużych kotów. Pióra raptorów dodają kolejną właściwość do zestawu Mok’thardina."},
    [573] = {description = "Ostatnim składnikiem jest woda ze świętego źródła. Trzeba się po nią wyprawić na południe i rozprawić z nagami w okolicy."},
    [574] = {description = "Gdy zwykłe patrole Kurzena poniosły straty, Doren wskazuje jego komandosów i adeptów magii jako kolejną linię obrony."},
    [575] = {description = "Drizzlik potrzebuje skór z rzeki na pierwszy etap szycia butów. Dobór materiału jest dla niego równie ważny jak samo rzemiosło."},
    [576] = {description = "Dizzy stracił zaczarowane oko i przez to nie może sprawnie służyć. Poszlaka prowadzi do załóg Bloodsail."},
    [577] = {description = "Buty Drizzlika nabrały kształtu, lecz wcześniejsze skóry nie wystarczą na dalsze warstwy. Szuka teraz innego rodzaju skóry krokolisków."},
    [578] = {description = "Revilgaz podejrzewa, że pogłoski o nawiedzonej wyspie prowadzą do Kamienia Przypływów. Przed wyprawą po artefakt chce ustalić położenie wyspy."},
    [580] = {description = "Whiskey Slim stracił cenny zapas trunku podczas wyprawy wzdłuż wybrzeża Hinterlands. Prosi o odszukanie ocalałych butelek za daleko od Booty Bay."},
    [581] = {description = "Yenniku trafił do Gurubashi zgodnie z dawnym zwyczajem jego ludu. Nimboya próbuje ustalić, czy któryś z okolicznych klanów wie, gdzie go szukać."},
    [582] = {description = "Po pierwszych starciach Nimboya wciąż nie wie, czy Yenniku żyje. Wśród trofeów łowców głów szuka śladów zaginionego."},
    [584] = {description = "Wśród trofeów nie znaleziono Yenniku, ale ocalała nadzieja na przepytanie przywódców klanu. Ich głowy mają posłużyć w rytuale przy kotle."},
    [585] = {description = "Nezzliok może wyjawić, co stało się z Yenniku. Najpierw żąda trofeów z trzech osad, żeby rozliczyć własne sprawy z rywalami."},
    [586] = {description = "Gan’zulah żąda zemsty na Skullsplitterach i dowodu pokonania Ana’theka. Bez spełnienia warunku nie pomoże w poszukiwaniach."},
    [587] = {description = "Po powrocie do portu Deeg najbardziej chce odzyskać swój zapas tabaki. Zaopatrzenia szukać trzeba u piratów, którzy ją zabrali."},
    [588] = {description = "Duch Nezzlioka zgadza się przekazać wiadomość o zaginionym trollu. Kin’weelay powinien poznać wynik rytuału, żeby zaplanować pomoc."},
    [589] = {description = "Kin’weelay szuka Oka Umysłu, któremu przypisuje się potężne działanie. Śpiewające odłamki mają pomóc przygotować się do wyprawy po klejnot."},
    [591] = {description = "Artefakt, którego potrzebuje Kin’weelay, posiada mag ogrów Mai’Zoth. Podziemia Mosh’Ogg są kolejnym celem poszukiwań Yenniku."},
    [592] = {description = "Kin’weelay przekształca odzyskane Oko Umysłu w narzędzie do schwytania duszy Yenniku. Nimboya czeka na wynik tego ryzykownego ratunku."},
    [593] = {description = "To rytualny etap ratowania Yenniku. Kamienia trzeba użyć na nim, by móc zanieść pełny klejnot Nimboyi."},
    [594] = {description = "Adresu na liście zastępują wskazówki do wyspy i podpis uwięzionej osoby. Poszukiwania zaczynają się od znalezienia autorki prośby."},
    [595] = {description = "Crazz prosi o rozpoznanie zatoczki na północ od portu. Piraci mogą wykorzystywać ją na tyle blisko Booty Bay, by przygotować zaskoczenie."},
    [596] = {description = "Kin’weelay pomaga Nimboyi, ale ma też własny spór z Bloodscalpami. Naszyjniki są dowodem uderzenia w ludzi z tego klanu."},
    [597] = {description = "Mapa zdradza przygotowania do napaści na Booty Bay. Crazz powinien zobaczyć, co piraci zostawili w zatoce."},
    [598] = {description = "Po Bloodscalpach Kin’weelay zwraca się przeciw Skullsplitterom. Inny rodzaj kościanych naszyjników rozróżnia trofea z tych dwóch konfliktów."},
    [599] = {description = "Crazz przekazuje ostrzeżenie dalej w hierarchii floty. Seahorn ma zdecydować, jak odpowiedzieć na ślady przygotowań Bloodsail."},
    [600] = {description = "Crank chce wejść w handel kryształami, choć kopalnie zdominowała Venture Co. Potrzebuje próbki towaru, żeby rozkręcić własny interes."},
    [601] = {description = "Z wodnych żywiołaków pozostały bransolety, które mogą nosić ślady magii Gazbana. Revilgaz chce je zbadać w związku z Kamieniem Przypływów."},
    [602] = {description = "Revilgaz szuka opinii maga, który zna magię żywiołów. Próbki mają dotrzeć do Ansirema Runeweavera w Dalaranie."},
    [603] = {description = "Ansirem wskazuje, że moc kamienia wzmacnia ołtarz. Jego córka Catelyn może mieć przy sobie narzędzie do przerwania tego połączenia."},
    [604] = {description = "Seahorn przechodzi od rozpoznania do uderzenia w załogi Bloodsail. Mapy i rozkazy mają ujawnić, jak przygotowano atak."},
    [605] = {description = "Śpiewające kryształy z dżungli mają odbiorców poza doliną. Crank prosi o odłamki, które może sprzedać bez pośrednictwa spółki."},
    [606] = {description = "MacKinley chce odzyskać dług karciany od Shaky’ego. Podroby goryli mają go przekonać, że udawanie nieobecności przestało działać."},
    [607] = {description = "Shaky oddaje należność i prosi, by wierzyciel poznał jego wersję historii. Sakiewka kończy pierwszą windykację MacKinleya."},
    [608] = {description = "Po zdobyciu planów floty Seahorn wskazuje trzech pirackich dowódców. Ich pokonanie ma rozbić gotowe już siły napastników."},
    [609] = {description = "Kolejni dłużnicy MacKinleya ukrywają się wśród stronników Zanzila. Każdy z nich ma osobisty przedmiot, który stanowi dowód spłaty."},
    [610] = {description = "Catelyn jest gotowa pomóc mimo zatargu z ojcem. Ostrze, którego potrzebujecie, zostało u Duncana i trzeba je odzyskać."},
    [611] = {description = "Ostrze Catelyn może przerwać działanie ołtarza, który wzmacnia magiczny kamień. Po rozprawieniu się z Gazbanem artefakt wróci do Revilgaza."},
    [613] = {description = "Maury schował należność we własnej sztucznej stopie i zamknął ją na klucz. MacKinley odkrywa to dopiero podczas próby odzyskania długu."},
    [614] = {description = "Smotts stracił statek i kufry podczas napaści olbrzymów. Odzyskanie skrzyni pozwala zamknąć jedną z jego spraw związanych z dawnym rejsem."},
    [8551] = {description = "Smotts stracił statek i kufry podczas napaści olbrzymów. Odzyskanie skrzyni pozwala zamknąć jedną z jego spraw związanych z dawnym rejsem."},
    [615] = {description = "Smotts zamierzał odpłacić olbrzymom za utratę pierwszego statku. Sprogger może dopowiedzieć, co stało się z wyprawą na pokładzie Smotts’ Revenge."},
    [8553] = {description = "Smotts zamierzał odpłacić olbrzymom za utratę pierwszego statku. Sprogger może dopowiedzieć, co stało się z wyprawą na pokładzie Smotts’ Revenge."},
    [616] = {description = "Opowieści o straszącej wyspie zainteresowały barona, który celowo zbiera tego rodzaju pogłoski. W Booty Bay dowiesz się, dlaczego akurat ta historia ma znaczenie."},
    [617] = {description = "Bloads ma odbiorcę akirisu w Theramore. Najpierw prosi o zdobycie trzciny z terenów zajętych przez nagi przy krańcu doliny."},
    [618] = {description = "Smotts chce wywabić Negolasha zapachem jedzenia i alkoholu. Odzyskanie kordelasa stanie się dowodem zakończenia dawnego sporu z olbrzymem."},
    [8554] = {description = "Smotts chce wywabić Negolasha zapachem jedzenia i alkoholu. Odzyskanie kordelasa stanie się dowodem zakończenia dawnego sporu z olbrzymem."},
    [619] = {description = "Przynęta przygotowana dla Negolasha trafia do łodzi Smottsa. Ten etap poprzedza walkę o odzyskanie jego kordelasa."},
    [620] = {description = "Monogram na odzyskanej szarfie odpowiada inicjałom Hecklebury’ego Smottsa. Osobisty przedmiot prowadzi do dawnego kapitana w Booty Bay."},
    [8552] = {description = "Monogram na odzyskanej szarfie odpowiada inicjałom Hecklebury’ego Smottsa. Osobisty przedmiot prowadzi do dawnego kapitana w Booty Bay."},
    [621] = {description = "Po wygnaniu z plemienia Zanzil pracuje w ruinach na północny wschód od portu. Cranka interesuje mikstura, dzięki której utrzymuje przy sobie niezwykłych stronników."},
    [622] = {description = "Krazek naprawił garnek i dołożył nowe mechanizmy. Pakunek wraca do Kaleba, który może znów używać go w rebelianckiej kuchni."},
    [623] = {description = "Pierwsza partia trzciny spodobała się Groyowi. Bloads prosi o dowiezienie następnej przesyłki do Theramore."},
    [626] = {description = "Finał zagadek Cortella prowadzi na północ do ziem dawnego Lordaeronu. Ostatniej skrytki trzeba szukać przy wodzie."},
    [627] = {description = "Krazek interesuje się rzadką rudą, którą można wydobyć w Drywhisker Gorge. Zdobycie jej przenosi tę przysługę z Booty Bay do Arathi."},
    [628] = {description = "Skóry do wnętrza butów są już zebrane. Drizzlik chce bardzo wytrzymałej skóry starego krokoliska na zewnętrzną warstwę."},
    [629] = {description = "Kin’weelay bada stare miasto trolli zatopione w wyniku wstrząsu. Fragment tablicy z Vile Reef może zachować zapis z czasów sprzed katastrofy."},
    [630] = {description = "Księżniczka Poobah wskazuje Muklę jako swojego strażnika. Żeby przerwać niewolę na wyspie, trzeba zabrać gorylowi klucz."},
    [638] = {description = "Po śmierci Thorasa Vol’jin chce odzyskać legendarny oręż Trollbane z ruin Stromgarde. Kolejny meldunek składasz Zengu w Hammerfall."},
    [1036] = {description = "Firallon dowiedział się o wrogości nowego rekruta wobec Booty Bay. Przyjęcie do załogi Bloodsail omawia się już na pokładzie pirackiego statku."},
    [1127] = {description = "Mikstura Zanzila daje Crankowi składnik do Fool’s Stout. To ten sam trunek, którego działanie interesuje Kravela na torze wyścigowym."},
    [3625] = {description = "Galvan przygotowuje nasyconą fel broń z azsharite’u. Trzeba poczekać na ukończenie pracy kowala przed powrotem do zleceniodawcy."},
    [3626] = {description = "Gotowa broń ma posłużyć w sprawie poległego bohatera Hordy. Zanim zostanie użyta, trzeba wrócić z nią do Blasted Lands."},
    [3721] = {description = "Po odzyskaniu zaginionych mechanicznych kurczaków Oglethorpe nagradza pomoc w przetestowaniu swojej konstrukcji. To finał kilku osobnych eskort."},
    [4621] = {description = "W szeregach Bloodsail można zdobyć tytuł admiralski za pokonanie najważniejszych osób w porcie. Zlecenie daje Firallon, przeciwnik Seahorna i Revilgaza."},
    [7810] = {description = "Znalezisko ze skrzyni Gurubashi można pokazać organizatorowi walk. Short John Mithril podpowie, do czego służy znak Arena Master."},
    [7908] = {description = "Znalezisko ze skrzyni Gurubashi można pokazać organizatorowi walk. Short John Mithril podpowie, do czego służy znak Arena Master."},
    [7838] = {description = "Short John Mithril nagradza tych, którzy wielokrotnie zdobyli skarb na arenie. Pokaz pirata i skrzynia Gurubashi to początek całej próby."},
    [9259] = {description = "Można odkupić względy Booty Bay po przejściu na stronę Bloodsail. Materiały na odbudowę relacji przyjmuje sprzymierzeniec portu poza strażnicą."},
    [9272] = {description = "Piraci przekazują strój nowemu znajomemu, by mógł wyglądać jak członek załogi. Mundur należał wcześniej do człowieka utraconego podczas sztormu."},
    [83934] = {description = "Pix Xizzix chce przekonać się, czy masz dostęp do monety z obiegu Undermine. Spotkasz go jako pośrednika w Booty Bay."},
    [93443] = {description = "Na skrzyni widnieje etykieta z rysunkiem wybrzeża Riverglades. Kieruje zgubę do Friza w Powderfuse Port."},
    [95141] = {description = "Horda szuka pomocy dla odległego posterunku Rog’mar w Riverglades. Zgłoszenie trzeba przekazać bezpośrednio jego dowódcy."},
    [95384] = {description = "Ocalałe znaki na magicznych notatkach nie układają się jeszcze w czytelny zapis. Gobliński badacz Dudd może je rozpoznać."},
    [95385] = {description = "Podarty zwój nadal promieniuje słabą magią. Zamiast próbować samemu odczytać obce pismo, możesz zanieść fragment do Dudda."},
    [95748] = {description = "Tablice opisują I’lalai jak miejsce, którego autorzy dobrze znali. Kolejna odbitka pozwoli Kin’weelayowi odtworzyć większy fragment historii."},
    [95770] = {description = "Po zestawieniu odczytów Kin’weelay szuka fizycznego podejścia do miasta. Zamiast kolejnej tablicy potrzebuje potwierdzenia, gdzie zaczyna się jaskinia."},
    [95773] = {
        description = "Nagi Brinescale nasilają działania przy wybrzeżu. Trójzęby ze zwiadu pomogą ocenić skalę ich obecności przed uderzeniem na przywódcę.",
        tip = "Zbierz trójzęby Brinescale na wybrzeżu poza portalem. Oddaj je przed runem i odbierz od tego samego zleceniodawcy The Only Good Brinescale… na Var’Takę w The Drowned City.",
    },
    [95786] = {description = "Ślady trollskiej magii z wybrzeża interesują także badacza w Southshore. Dibbs dostaje zestaw raportów do porównania z własnymi źródłami."},
    [96075] = {description = "Klienci kolekcjonera potrzebują dokumentów dotyczących władzy pod Blackrock. Odpisy zginęły w rękach dowódców i właścicieli, których trzeba odnaleźć w instancjach."},
    [96076] = {description = "Odbiorca interesuje się przedmiotami związanymi z dawnym miastem elfów. Trzy zamówione rarytasy zachowały się w różnych skrzydłach Dire Maul."},
    [96078] = {description = "Zebrane odbitki można pokazać Gadrinowi przy ogniu w Sen’jin. Po latach opowieść o zatopionej osadzie wraca do trolli Darkspear."},
    [96087] = {description = "Badacze Plagi chcą porównać zapisy z rozdzielonych instytucji. Dokumenty trzeba sprowadzić z miejsc, w których kontrolowano badania albo dostawy skażonej żywności."},
    [96088] = {description = "Poszukiwacze reliktów wskazują trzy przedmioty związane z dziedzictwem starożytnych opiekunów. Każdy pochodzi z innej wyprawy do instancji."},
    [97047] = {
        description = "Kurzenowcy schwytali kucharza Wendela. Ucieczka z obozu wymaga zarówno otwarcia klatki, jak i przebrania, które ukryje go wśród ludzi Kurzena.",
        tip = "Weź zadanie u Wendela w klatce w Kurzen’s Compound. Klucz wypada m.in. z Kurzen Elite i Kurzen Subchief. Mundur zabierz z Kurzen Supply Crate w okolicy 49.5, 7.8. Zanieś oba przedmioty Wendelowi.",
    },
    [97048] = {description = "Wendel wraca do załogi z zamiarem odwdzięczenia się za ratunek. O jego ocaleniu trzeba porozmawiać z kapitanem jego statku w Booty Bay."},
    [97328] = {description = "Po katastrofie sterowca część towaru zabrali Bloodscalp. Ocalałe przesyłki należy odzyskać z ruin przed powrotem do portu."},
    [97329] = {description = "Zimmix wpadł w ręce trolli podczas wyprawy ratunkowej lub odzyskiwania towaru. Bez prymitywnego klucza nie wydostanie się z klatki."},
    [97331] = {description = "Samo otwarcie więzienia nie wystarczyło. Zimmix potrzebuje osłony w ucieczce z ruin, a Lozgil dowodu, że jego człowiek dotarł bezpiecznie."},
    [97332] = {description = "Los zaginionej dostawy zostaje wyjaśniony dopiero po przetrwaniu zasadzki. Przesyłka ma wreszcie dotrzeć do drugiego portu w Riverglades."},
    [97386] = {description = "Po kilku udanych obronach Aggro’gosh chce przenieść walkę na terytorium ogrów. Następnym celem jest ich siedziba Mosh’Ogg."},
    [97405] = {description = "Mechanicy z dżungli mają dość hałasu i najazdów w sąsiedztwie Mosh’Ogg. Knaz chce ograniczyć liczebność kilku rodzajów ogrzych oddziałów."},
    [97420] = {description = "Knaz potrafi znaleźć zastosowanie dla zapasów zajętych przy instalacjach Venture Co. Beczki ropy trzeba zabrać z rejonu Lake Nazferiti."},
    [97453] = {description = "Gemmil odkrył, że część roślin w dżungli poluje na to, co się do niej zbliży. Po oczyszczeniu miejsca trzeba zgłosić sprawę jego matce."},
    [98463] = {description = "Wieści o imprezie krążą między goblińskimi gospodami. Z polecenia barmana trzeba znaleźć Nixxraxa w Salty Sailor Tavern."},
    -- The Barrens and Ratchet
    [819] = {description = "Pusta beczka nosi znak Chena Stormstouta. Piwny ślad pandarena prowadzi do kogoś, kto zna jego recepturę w Ratchet."},
    [821] = {description = "Brewmaster Drohn próbuje odtworzyć znane z beczki piwo. Pierwszą próbę opiera na składnikach zdobytych ze zwierząt Barrens."},
    [822] = {description = "Drohn bada drugi zestaw składników do piwa Chena. Tym razem interesują go między innymi gruczoły jaszczurów i wątroba kodo."},
    [843] = {description = "Gann od lat źle znosi to, jak krasnoludowie traktują ziemie przy Bael Modan. Dziennik nadzorcy ma wyjawić, jak są prowadzone wykopaliska."},
    [844] = {description = "Sergra zaczyna szkolenie od polowania na ptaki, które podkradają żywność osadzie. Dzioby pozwalają ocenić wynik pierwszej próby."},
    [845] = {description = "Po plainstriderach Sergra zleca polowanie na wytrzymalsze zhevry. Ich kopyta są dowodem kolejnej udanej wyprawy."},
    [846] = {description = "Zapiski Khazgorma wyjaśniają zależność krasnoludów od sprzętu i materiałów wybuchowych. Gann chce zdobyć część ich zapasów do własnego planu."},
    [848] = {description = "Helbrim widzi wyjątkową żywotność roślin i zwierząt przy oazach. Do zbadania jej przyczyny wybiera zarodniki grzybów."},
    [849] = {description = "Po analizie dziennika Gann wybiera maszynę latającą krasnoludów jako cel odwetu. Zniszczenie jej ma uderzyć w zaplecze wykopalisk."},
    [850] = {description = "Po latach najazdów centaurów na taurenów Horda śledzi organizację Kolkarów. Pierwszym z dowódców wskazanych przez Regthara jest Barak."},
    [851] = {description = "Verog często zmienia pozycję, ale ma bazę przy namiocie dowodzenia. Regthar chce pozbyć się kolejnego dowódcy po pokonaniu Baraka."},
    [852] = {description = "Hezrul Bloodmark spina działania oddziałów Kolkar w Barrens. Regthar liczy, że jego śmierć osłabi kolejne wypady centaurów."},
    [853] = {description = "Płyn przygotowany z zarodników zacznie tracić właściwości. Helbrim chce, żeby Zamah w Thunder Bluff dostała go do dalszej analizy na czas."},
    [855] = {description = "Centaury wciąż naciskają na tereny Hordy, a Regthar zbiera ich karwasze jako dowód ograniczenia patroli Kolkarów."},
    [857] = {description = "Feegly uważa, że krasnoludowie zabrali mu klejnot znaleziony przy wykopaliskach. Chce odzyskać Łzę Księżyców, choć sam nie zdradza całej jej historii."},
    [858] = {description = "Wizzlecrank dostał się do maszyny, lecz nie może zwolnić kolumny sterowania. Zanim spróbuje odjechać, musi zdobyć klucz."},
    [860] = {description = "Sergra Darkthorn uczy polowania na zwierzęta otwartych równin. To do niej kierują ucznia gotowego wyjść poza pierwsze próby w Mulgore."},
    [863] = {description = "Wizzlecrank zamierza odjechać skradzioną maszyną i dopiero w drodze uczy się ją obsługiwać. Potrzebuje osłony przed ludźmi spółki."},
    [865] = {description = "Mebok interesuje się różnicami między raptorami z Barrens a krewniakami z innych krain. Rogi Sunscale są materiałem do jego własnych planów."},
    [867] = {description = "Harpie Witchwing rozbijają karawany zaopatrujące Crossroads. Darsok chce ograniczyć pierwszą linię napastników."},
    [868] = {description = "Korran dostał polecenie obserwowania zmian w Barrens. Niezwykłe jaja i pazur z Field of Giants dają pierwszy materiał do raportu o silithidach."},
    [869] = {description = "Gazrog wiąże zaginięcie wypłaty straży z miejscowymi raptorami. Przed wyprawą po srebro chce pozbyć się stworzeń atakujących w pobliżu."},
    [870] = {description = "Forgotten Pools zachowały wodę mimo spustoszenia dawnych równin. Tonga próbuje ustalić, jakie zjawisko podtrzymuje oazę."},
    [871] = {description = "Thork śledzi zasadzki szczeciniaków na szlakach handlowych. Ten etap ma przerwać działania mniejszych grup Razormane."},
    [872] = {description = "Zwiad odkrył, skąd napastnicy wychodzą na karawany. Kreenig dowodzi tą częścią Razormane i staje się kolejnym celem Thorka."},
    [873] = {description = "Isha Awak budzi lęk ludzi przy brzegu. Mahren kieruje ucznia na polowanie na jedno ze stworzeń władających przybrzeżną wodą."},
    [874] = {description = "Próby w Barrens prowadziły po lądzie, lecz Mahren rozszerza naukę o polowanie nad wodą. Jego lekcja zaczyna się od rozmowy nad wybrzeżem."},
    [875] = {description = "Po ataku na zwykłe harpie Darsok kieruje cię przeciw ich dowódczyniom. Pierścienie poświadczają straty wśród doświadczonych Witchwing."},
    [876] = {description = "Darsok chce zakończyć konflikt z Witchwing po pokonaniu ich poruczniczek. Tym razem wyznacza Serenę Bloodfeather."},
    [877] = {description = "Szczelina w pierwszej oazie podsuwa Tondze hipotezę o wspólnym źródle wody. Następna wyprawa sprawdza, czy istnieje podobny ślad w Stagnant Oasis."},
    [878] = {description = "Mangletooth w Camp Taurajo obiecuje pomóc dzięki wiedzy o szczeciniakach. Prośba zaczyna się od walki z jego własnymi wrogami."},
    [879] = {description = "Trzej wojownicy wyszli z Kraul, by dowodzić rajdami przeciw Hordzie. Mangletooth kieruje cię do nich, bo uważa ich za zdrajców."},
    [880] = {description = "Zmiany wokół oaz sięgają dalej niż same rośliny. Tonga potrzebuje pancerzy żółwi, żeby zbadać wpływ wody na zwierzęta."},
    [881] = {description = "Echeyakee nazywany jest przez taurenów Białą Mgłą. Sergra wybiera słynącego ze skrytego polowania kota na sprawdzian umiejętności."},
    [882] = {description = "Ishamuhale poluje nawet wtedy, gdy nie potrzebuje pożywienia. Jorn kieruje cię za szczególnie groźnym raptorem i prosi o jego kieł."},
    [883] = {description = "Kopyto Lakota’mani symbolizuje siłę wielkiego kodo. Jorn może opowiedzieć o znaczeniu zdobyczy."},
    [884] = {description = "Kolec Owatanki wciąż iskrzy po pokonaniu jaszczura. Jorn rozpoznaje w nim trofeum ze stworzenia nasyconego burzą."},
    [885] = {description = "Pióro Washte Pawne parzy nawet przechowywane poza gniazdem. Zanieś je Jornowi jako niezwykłą zdobycz z równin."},
    [886] = {description = "Druidzi wyczuli moc przenikającą w głąb Barrens. Ich wysłannik Tonga szuka jej źródła w okolicznych oazach."},
    [887] = {description = "Gazlowe obwinia słabą ochronę żeglugi o powtarzające się napady pirackie. Natarcie na Freebooters ma odzyskać bezpieczniejszy szlak dla Ratchet."},
    [888] = {description = "Gazlowe wie, że nie odzyska całej przesyłki. Najcenniejsza jest dla niego partia butów i utracona soczewka."},
    [889] = {description = "Mangletooth odprawia rytuał Agamaggana, który na krótko przyspiesza podróżnika. Do wymiany służą okruchy krwi z ziemi szczeciniaków."},
    [890] = {description = "Towar z Booty Bay wciąż nie przybył. Gazlowe prosi Dizzywiga o sprawdzenie ksiąg, by odróżnić błąd portowy od napaści piratów."},
    [891] = {description = "Brightsun traci statki ostrzeliwane z Northwatch. Chce powstrzymać artylerzystów i dowódcę odpowiedzialnego za kolejne zatopienia."},
    [892] = {description = "Księgi portowe zgadzają się z zamówieniem. Coraz więcej wskazuje na to, że ładunek został przejęty już w drodze."},
    [893] = {description = "Tatternack chce zbadać broń i tarcze Razormane. Miejscowi kowale mogą poznać przeciwnika także po tym, czego używa w walce."},
    [894] = {description = "Sputtervalve słyszał o dziwnej aparaturze w placówce Venture Co. Pierwszym krokiem do zbadania samophlange’a jest odnalezienie pulpitu sterowania."},
    [895] = {description = "Longshore kieruje okrętami piratów z południowego wybrzeża. Zarząd portu wyznacza nagrodę za dowódcę nękającego żeglugę."},
    [896] = {description = "Dizzywig słyszał o cennym szmaragdzie wśród wydobytych kamieni. Chce przejąć okaz, zanim nadzorcy Venture Co. wywiozą go z Barrens."},
    [897] = {description = "Harvester wygląda jak owad niepasujący do pozostałych stworzeń na równinach. Jorn powinien obejrzeć dowód spotkania z nim."},
    [898] = {description = "Gilthares jest przetrzymywany w Northwatch. Po otwarciu drogi trzeba bezpiecznie sprowadzić więźnia do jego kapitana w Ratchet."},
    [899] = {description = "Mankrik po rozdzieleniu z żoną nadal szuka sprawiedliwości u Bristlebacków. Zebrane kły są wymierzone w napastników, których wiąże ze swoją stratą."},
    [900] = {description = "Konsola wskazuje, że urządzenie nadal jest zasilane przez trzy zawory. Ich zamknięcie pozwoli wykonać kolejny krok przy pulpicie."},
    [901] = {description = "Urządzenie jest już wyłączone, ale panel pozostaje zamknięty. Klucz do dostępu nosi lokalny technik Sniggles."},
    [902] = {description = "Za otwartym panelem znajduje się skomplikowany zespół przewodów i rurek. Wyjęty samophlange trzeba oddać Sputtervalve’owi do oględzin."},
    [903] = {description = "Po prostszych zwierzętach Sergra wysyła cię za drapieżnikami sawanny. Próba wymaga podejścia do stworzeń, które walczą zacieklej niż poprzednia zwierzyna."},
    [905] = {description = "Sergra chce sprawdzić, czy uczeń poradzi sobie pośród gniazd Sunscale. Pióra z polowania służą w tej próbie jako znak przy gniazdach."},
    [906] = {description = "Mangletooth chce, żeby Horda usłyszała o zdradzie wśród szczeciniaków. Czaszka Loka zastąpi wyjaśnienia, które nie zadowoliłyby Thorka."},
    [907] = {description = "Wielkie jaszczury wzbudzają drżenie równiny pod własnym ciężarem. Jorn zleca następną próbę związaną z ich magiczną krwią."},
    [913] = {description = "Po innych zdobyczach Jorn kieruje łowcę za groźnym thunderhawkiem. Skrzydła są dowodem udanej następnej próby."},
    [1060] = {description = "Zadowolony z pomocy Darsok odsyła z listem do trollskiego znachora w Stonetalon. Jin’Zil ma własne plany w sprawie miejscowej magii."},
    [1069] = {description = "W Booty Bay powstał popyt na omlety z jaj pająków. Mebok widzi zysk w sprowadzaniu ich z okolic Stonetalon."},
    [1101] = {description = "Wieść o losie Heralatha i Lonebrowa prowadzi do fortecy szczeciniaków. Falfindel chce zamknąć ich sprawę przez walkę z Charlgą."},
    [1102] = {description = "Auld pamięta utracone ziemie taurenów i obarcza winą szczeciniaki. Żąda dowodu pokonania ich przywódczyni w Razorfen Kraul."},
    [1109] = {description = "Królewscy aptekarze potrzebują guana z Razorfen Kraul do doświadczeń. Faranell przyjmuje je w laboratorium Undercity."},
    [1142] = {description = "Umierający Heralath potrzebuje pomocy w zamknięciu osobistej sprawy. Odzyskany w Razorfen Kraul wisiorek ma trafić do Treshali w Darnassus."},
    [1144] = {description = "Willix długo siedział w niewoli szczeciniaków. Potrzebuje kogoś, kto osłoni jego wyjście z Razorfen Kraul."},
    [1145] = {description = "Rozmiar roju widoczny po wyprawach w Field of Giants przerasta miejscowe rozpoznanie. Korran wysyła sprawozdanie do Belgroma w Orgrimmarze."},
    [1153] = {description = "Wodzowie szukają nowych źródeł metalu. Tatternack chce próbki rudy wydobywanej przez koboldy Gravelsnout."},
    [1221] = {description = "Kuchnia Cranka potrzebuje bulw wydobywanych przez susła. Sprzęt z Ratchet pozwala poprowadzić zwierzę w Razorfen Kraul."},
    [1483] = {description = "Były pracownik Venture Co. może ujawnić informacje o używanym tam sprzęcie. Sputtervalve kieruje do Ziza w Windshear Crag."},
    [1492] = {description = "Aptekarskie składniki mają trafić na drugi kontynent. Dalszy przewóz skrzyni przejmuje Dizzywig w Ratchet."},
    [3261] = {description = "Sergra kończy własną część szkolenia łowieckiego. Jorn w Camp Taurajo prowadzi próby z trudniejszą zdobyczą."},
    [3281] = {description = "Raptory zostały przetrzebione, ale wypłata straży nadal jest w dżungli gniazd. Gazrog chce odzyskać skradzione srebro."},
    [3301] = {description = "Mura udała się z pomocą dla Forsaken do chorego lasu Silverpine. Przed dalszą wyprawą masz ją odszukać w Sepulcher."},
    [3369] = {description = "Hamuul rozpoznaje energię Szmaragdowego Snu, ale odłamek skrywa koszmar. Znalezisko z jaskiń kieruje do dalszych badań w Thunder Bluff."},
    [3370] = {description = "Mathrengyl chce zbadać odłamek nasączony koszmarem. Wariant dla Przymierza prowadzi z jaskiń do druidów w Darnassus."},
    [3513] = {description = "Pismo z runami wygląda jak urzędowa korespondencja. Straż przy północnej wieży może wiedzieć, czyje sprawy opisuje."},
    [3514] = {description = "Pismo zdradza powiązania Rynthariel z Talon Den. Horda chce przerwać działalność tej strażniczki i jej kontakty w górach."},
    [3921] = {description = "Próba zbadania samophlange’a zakończyła się uszkodzeniem mechanizmu. Wenikee ma go naprawić, zanim znajomi z Undermine zaczną dopytywać o wynalazek."},
    [3922] = {description = "Wenikee nie ma pod ręką drobnych części do naprawy. Zapas odpowiedniego typu trzeba zdobyć w miejscach pracy Venture Co."},
    [3923] = {description = "Dodatkowe wskaźniki nie pozwoliły naprawić mechanizmu. Wenikee odsyła z nim do kolejnego fachowca w Orgrimmarze."},
    [3924] = {description = "Rilli uważa, że poradzi sobie z usterką po obejrzeniu właściwej instrukcji. Dawny rywal ze spółki może znać budowę urządzenia."},
    [4021] = {description = "Kolkar odpowiadają na śmierć dowódców większym uderzeniem. Obrona posterunku kończy się zdobyciem fragmentu sztandaru Krom’zara."},
    [4921] = {description = "Mankrik stracił żonę z oczu podczas starcia w osadzie taurenów. Wysyła cię jej szukać, bo sam od dawna nie dostał żadnej wiadomości."},
    [5041] = {description = "Napad Razormane odciął dostawę dla Crossroads. Thork chce odzyskać pozostawione skrzynie po rozbiciu napastników."},
    [5042] = {description = "Mangletooth może wymienić krwawe odłamki na rytuał wzmacniający siłę. To jeden z darów przypisywanych Agamagganowi."},
    [5043] = {description = "W tym wariancie Mangletooth używa odłamków krwi do błogosławieństwa zwinności. Można je ponawiać w zamian za kolejne znaleziska."},
    [5044] = {description = "Rytuał Mądrości wykorzystuje energię kamieni, które szczeciniaki przypisują Agamagganowi. Błogosławieństwo wzmacnia umysł."},
    [5045] = {description = "Mangletooth zna obrzęd wzmacniający ducha. Także w tej wymianie korzysta z krwawych odłamków."},
    [5046] = {description = "Razorhide wykorzystuje moc odłamków do wzmocnienia pancerza. To ochronny wariant rytuału Mangletootha."},
    [5052] = {description = "Szczeciniaki noszą czerwone kamienie jako talizmany mocy i odwagi. Mangletooth może użyć ich do przywołania różnych błogosławieństw Agamaggana."},
    [6361] = {description = "Jahan chce przesłać skóry z równin do rzemieślnika w Thunder Bluff. Za szybki transport odpowiada Devrak w Crossroads."},
    [6362] = {description = "Devrak otwiera drogę lotniczą do Thunder Bluff. Na górze przesyłkę przyjmuje Ahanu, który wykorzysta skóry w warsztacie."},
    [6363] = {description = "Ahanu odsyła z gotowymi wyrobami przeznaczonymi do sprzedaży w Crossroads. Najpierw trzeba zdać ładunek na lot u Tala."},
    [6364] = {description = "Tal kieruje powrotną podróż do znanego wcześniej punktu lotów. Jahan czeka w Crossroads na dostawę od Ahanu."},
    [6365] = {description = "Zargh przygotował porcję mięsa dla znajomej karczmarki. Pierwszy odcinek dostawy kończy się rozmową z Devrakiem."},
    [6382] = {description = "Po udanych próbach w Barrens Sergra proponuje większą wyprawę. Wyczyny na leśnym szlaku oceni Senani w Splintertree Post."},
    [6384] = {description = "Devrak może posłać cię do Orgrimmaru szybciej niż drogą przez pustkowia. Gryshka odbierze od ciebie mięso dla swojej gospody."},
    [6385] = {description = "Gryshka dziękuje Zarghowi listem i odsyła go drogą powietrzną. Połączenie z Crossroads prowadzi przez Dorasa."},
    [6386] = {description = "Od Dorasa wracasz z odpowiedzią do Crossroads. Ostatni krok w nauce lotów w sieci Hordy polega na dostarczeniu listu Zarghowi."},
    [6541] = {description = "Nowa placówka Hordy na Zoram Strand potrzebuje ochotników. Kadrak przy wieży przyjmuje zainteresowanych dalszą służbą w Ashenvale."},
    [6543] = {description = "Kadrak łapie kontakt z rozproszonymi zwiadowcami Warsong przez pakiet raportów. Każdy patrol ma dopisać własne ustalenia do meldunku."},
    [9267] = {description = "Kto stracił zaufanie Ratchet, może odpracować winy dostawą materiałów. To lokalny sposób odbudowy relacji po konfliktach z goblinami."},
    [79007] = {description = "Zwęglona kartka leży wśród resztek obozu. Dla podróżnika z Hordy to początek tropu prowadzącego do wygodnego śpiwora."},
    [79192] = {description = "Notatka wspomina o kurierach zaangażowanych w pracę aptekarzy. Kolejny ślad rozpoczyna marsz ku innym obozowiskom na szlaku."},
    [91899] = {description = "Bandyci przechwytują towary przewożone między placówkami. Odzyskaną zapieczętowaną skrzynię można oddać lokalnej obsłudze dostaw."},
    [91900] = {description = "Bandyci przechwytują towary przewożone między placówkami. Odzyskaną zapieczętowaną skrzynię można oddać lokalnej obsłudze dostaw."},
    [91901] = {description = "Bandyci przechwytują towary przewożone między placówkami. Odzyskaną zapieczętowaną skrzynię można oddać lokalnej obsłudze dostaw."},
    [91902] = {description = "Bandyci przechwytują towary przewożone między placówkami. Odzyskaną zapieczętowaną skrzynię można oddać lokalnej obsłudze dostaw."},
    [91903] = {description = "Bandyci przechwytują towary przewożone między placówkami. Odzyskaną zapieczętowaną skrzynię można oddać lokalnej obsłudze dostaw."},
    [91904] = {description = "Bandyci przechwytują towary przewożone między placówkami. Odzyskaną zapieczętowaną skrzynię można oddać lokalnej obsłudze dostaw."},
    [91905] = {description = "Bandyci przechwytują towary przewożone między placówkami. Odzyskaną zapieczętowaną skrzynię można oddać lokalnej obsłudze dostaw."},
    [91906] = {description = "Bandyci przechwytują towary przewożone między placówkami. Odzyskaną zapieczętowaną skrzynię można oddać lokalnej obsłudze dostaw."},
    [91907] = {description = "Bandyci przechwytują towary przewożone między placówkami. Odzyskaną zapieczętowaną skrzynię można oddać lokalnej obsłudze dostaw."},
    [92706] = {description = "Wielki rekin Bruuz krąży pod pomostami Ratchet. Port wyznacza nagrodę, żeby odsunąć zagrożenie od małych łodzi."},
    [93862] = {description = "Odzyskany ładunek wraca do firmy obsługującej dostawy. Rozliczenie zwrotu skrzyni to oddzielny krok po znalezieniu towaru."},
    [95494] = {description = "Zaopatrzenie warsztatu na równinie wymaga porządnych skór dorosłych lwów. Wyprawa sprawdza miejsca, w których polują przywódcy stad."},
    [95495] = {description = "Kupiec wysyła zdobyte skóry do garbarza mieszkającego na uboczu. Jego warsztatu trzeba szukać na grzbiecie przy Dry Hills."},
    [95507] = {description = "Vrang zna okolice i rozłożył tu wiele pułapek. Trzeba zebrać zdobycz z tych, które zamknęły się od ostatniego przeglądu."},
    [95508] = {description = "Walton zna marynarkę Kul Tiras od środka, bo kiedyś w niej służył. Przeszłość wraca pod postacią Longdrinka i jego ludzi."},
    [95621] = {description = "Ludzie z Kul Tiras przeszukują okolicę rozbitej karawany. Zbadanie wraku ma wyjaśnić, dlaczego interesują się tym miejscem."},
    [95774] = {description = "Historia żony Mankrika zyskuje imię. Ozdoby Olgry, zabrane szczeciniakom, posłużą bliskim do jej upamiętnienia."},
    [95819] = {description = "W Barrens można zgłosić się do programu ogłoszeń rzemieślniczych. Formalny wniosek przyjmuje Jornah w centrum handlowym Hordy."},
    [96339] = {description = "To wpis nagrody Legacy odnotowujący wydanie repliki strzelby z Ironforge. Związany jest z postępem konta."},
    [96383] = {description = "To wpis nagrody Legacy za widmowego niedźwiadka. Kolekcja konta odnotowuje pamiątkowego towarzysza."},
    [97003] = {description = "Gur’ak słyszał o głodnym monstrum spod Thorn Hill. Głowa Chol’aruka ma dowieść, że groźba dla okolicy została usunięta."},
    [97005] = {description = "Bainham kieruje do jaskini zajętej przez wielką abominację. Poszukuje dowodu pokonania miejscowego Chol’aruka."},
    [97250] = {description = "Żołnierze Przymierza przekraczają granicę z Dustwallow i wkraczają w rejony patrolowane przez Hordę. Logmar chce zabezpieczyć to podejście."},
    [97253] = {description = "Wrenix poszukuje skomplikowanych podzespołów z obozu piratów. Dotychczas wysłani ludzie nie wrócili z tym, na czym mu zależy."},
    [98024] = {description = "Po pierwszych wydarzeniach na własnej wyspie zaciąg prowadzi do wspólnej placówki Hordy w Crossroads. Przydział nadaje Thork."},
    [98093] = {description = "Sulhasa schroniła się na drzewie przed bestiami z południowego Barrens. Prosi o oczyszczenie terenu, by mogła zejść w bezpieczne miejsce."},
    [98248] = {description = "Etykieta pokazuje, dokąd miała trafić załadowana skrzynia. Właściwego odbiorcy trzeba szukać w punkcie handlowym Durotar Supply and Logistics."},
    -- Duskwood
    [5] = {description = "Jitters ukrywał się przez tygodnie i żył z tego, co mógł znaleźć. Prosi o pomoc kucharza z Darkshire, choć sam boi się wrócić do miasta."},
    [55] = {description = "Sven zdobył środki potrzebne do pokonania nekromanty. Morbent’s Bane ma osłabić jego ochronę w domu nad cmentarzem Raven Hill."},
    [56] = {description = "Nocna Straż jest pierwszą linią obrony Darkshire przed ożywionymi szkieletami. Althea zaczyna od sprawdzenia, jak radzisz sobie z patrolem na cmentarzu."},
    [57] = {description = "Zgłoszenia o nieumarłych zebranych w zachodniej części krainy zaostrzają sytuację. Straż potrzebuje pomocy w odpieraniu większej grupy szkieletów."},
    [58] = {description = "Wschodnie mauzoleum Raven Hill nadal wypuszcza nieumarłych szerzących skażenie. Straż kieruje do źródła zagrożenia po wcześniejszym oczyszczeniu otoczenia."},
    [66] = {description = "Madame Eva obawia się o wnuczkę Alyssę po niepokojącej wizji. W archiwum miasta Daltry może znaleźć pierwszą wzmiankę o Stalvanie."},
    [67] = {description = "W rejestrach Darkshire Stalvan pojawia się w związku z pracą nauczyciela. Daltry szuka dalszych dokumentów w dawnej szkolnej izbie Moonbrook."},
    [68] = {description = "Kufer w opuszczonej szkole zachował niewysłany list. Urzędnik w Darkshire może porównać go z pierwszym wpisem o Stalvanie."},
    [69] = {description = "Daltry zauważa w rejestrze drugi ślad, związany z karczmą w Goldshire. Właściciel Lion’s Pride Inn może pamiętać dawnego gościa."},
    [70] = {description = "Karczmarz odnalazł następny list Stalvana wśród dawnych przesyłek. Adres kieruje do mieszkańców dzielnicy kanałów Stormwind."},
    [72] = {description = "Dozorca pamięta gwałtowne wydarzenia na terenie posiadłości. W spakowanych rzeczach mogą zostać pamiątki związane z nauczycielem."},
    [74] = {description = "Wśród zachowanych przedmiotów jest urwana strona dziennika. Jej treść pozwala śledzić kolejne miejsce pobytu Stalvana."},
    [75] = {description = "Haggard przejął dom razem z pismami po poprzednim mieszkańcu. Następnej strony dziennika trzeba szukać w skrzyni na piętrze."},
    [78] = {description = "Haggard pamięta, że Smitts interesował się historią Stalvana. Wyblakła kartka pasuje do dochodzenia, które karczmarz prowadził jeszcze jako strażnik."},
    [79] = {description = "Smitts gromadził dowody po dawnej masakrze gości w krainie. Brudna strona powinna trafić do dowódczyni Nocnej Straży."},
    [80] = {description = "Ebonlocke podejrzewa związek między pismem zbrodniarza a znalezioną stroną. Daltry może stwierdzić, czy to ta sama ręka."},
    [90] = {description = "Grual zna potrawę, która cieszy się powodzeniem w Darkshire. Wilcze mięso jest surowcem na jego domowe szaszłyki."},
    [93] = {description = "Nazwa potrawy Gruala skrywa miejscowy kuchenny żart. Zamiast krabów używa nóg pająków, które są pod ręką w Duskwood."},
    [95] = {description = "Gospodarstwo Svena padło ofiarą Dark Riders z Deadwind Pass. Ślad ważny dla wyjaśnienia napaści zostawiono koło starego pnia."},
    [97] = {description = "Porównanie pisma potwierdziło przypuszczenie Ebonlocke. Z pozytywną identyfikacją można wrócić do dowódczyni i zakończyć część śledczą."},
    [98] = {description = "Po zebraniu dowodów Madame Eva wysyła cię do Mistmantle’a. Rodzinny pierścień potwierdzi jego los i pozwoli zamknąć sprawę wizji."},
    [101] = {description = "Eva czuje narastające skażenie Duskwood. Totem ma wykorzystać części potworów związanych z tym samym niepokojem lasu."},
    [133] = {description = "Abercrombie mieszka z dala od osłony miasta i prosi o żebra ghuli. Na tym etapie przedstawia je jako środek do własnej ochrony."},
    [134] = {description = "Po napadzie ogrów w lesie została skrzynia pustelnika. Prosi cię o jej odzyskanie z miejsca, przed którym sam uciekał."},
    [148] = {description = "Pustelnik potrzebuje zapasów, lecz niechętnie opuszcza chatę przy cmentarzu. Pomoc w mieście można znaleźć u Madame Evy."},
    [149] = {description = "Eva odsyła z zaczarowanym grzebieniem do ducha znanego jako Blind Mary. Nawiedzony dom na południe od miasta kryje następną część przysługi."},
    [154] = {description = "Mary nie chce zatrzymać przedmiotu, który przypomina jej dawną urodę. Grzebień z jej widmowymi włosami wraca do Evy."},
    [156] = {description = "Tawerniany trunek Smittsa potrzebuje kwiatów rosnących przy nieumarłych. To surowiec wskazany do sporządzenia Zombie Juice."},
    [157] = {description = "Eva wyplata nić z włosów ducha. Jeden z wielu możliwych użytków tego niezwykłego materiału interesuje pustelnika."},
    [158] = {description = "Abercrombie prosi o trunek z karczmy Scarlet Raven. Smitts ma własną recepturę, o którą trzeba go zapytać."},
    [159] = {description = "Smitts przygotował mocny Zombie Juice i przekazuje go z ostrzeżeniem. Dostawa z powrotem do chaty kończy kolejną z przysług dla Abercrombiego."},
    [160] = {description = "Po szeregu dostaw pustelnik przesyła osobisty list do burmistrza. Niespodziewana wiadomość łączy jego prośby z władzami Darkshire."},
    [163] = {description = "Calor widział ślady obecności w opuszczonych domach Raven Hill. Zwiad może pokazać, czy przyczyną jest duch, czy ktoś nadal ukrywa się we wsi."},
    [164] = {description = "Sven i jego ludzie walczą poza miastem, przy zachodniej granicy. Dostawa łączy ich obóz z pomocą organizowaną w Darkshire."},
    [165] = {description = "Starzec przestał pojawiać się po zapasy w miasteczku. Trzeba sprawdzić, czy wciąż przebywa w chacie na północ od cmentarza."},
    [173] = {description = "Carevin uważa, że worgeny są kolejnym przejawem ciemności Duskwood. Calor prowadzi pierwsze uderzenie przeciw Nightbane."},
    [174] = {description = "Viktori wspólnie z gnomem Cogiem projektuje przyrząd do obserwacji nieba. Brązowa rurka ma stworzyć szkielet jego konstrukcji."},
    [175] = {description = "Według projektu brakuje zwierciadła. Viktori przypomina sobie o przedmiocie należącym do ducha Mary."},
    [177] = {description = "Mary już nie ma swojego lustra. Poszukiwanie potrzebnego elementu teleskopu prowadzi do ghula, który przejął je w leśnych ruinach."},
    [181] = {description = "Viktoriemu brakuje ostatniej soczewki. Ogr Zzarc’Vul ma monokl, który można przystosować do teleskopu."},
    [221] = {description = "Wśród Nightbane są większe wilkołaki, które pozostają w okolicy po pierwszym starciu. Calor chce ograniczyć ich patrole pośród drzew."},
    [222] = {description = "Po dwóch wyprawach Calor ufa, że poradzisz sobie z silniejszymi członkami Nightbane. To końcowe uderzenie w miejscową grupę worgenów."},
    [223] = {description = "Calor zamyka swoje zlecenia raportem. Carevin ma poznać wyniki walk przeciw Nightbane."},
    [225] = {description = "Nagrobek Morgana wygląda na naruszony. Sirra w Darkshire może opowiedzieć, kim był pochowany tu człowiek."},
    [226] = {description = "Wygłodniałe i chore wilki utrudniają utrzymanie obozu Svena. Lars potrzebuje pomocy w oczyszczeniu drogi do zachodniego skraju lasu."},
    [227] = {description = "Sirra znajduje księgę o Morganie Ladimore. Dowódczyni straży może połączyć zapiski o jego życiu z tym, co dzieje się na cmentarzu."},
    [228] = {description = "Zwiadowcy widzieli Mor’Ladima na trasie przez Duskwood. Althea chce zakończyć jego wędrówkę, rozpoczętą po tragedii Morgana."},
    [229] = {description = "Althea wie o członkini rodziny, która ocalała. Rozmowa z Sarah odsłania, czego Morgan nie wiedział po powrocie do Duskwood."},
    [230] = {description = "Pod ziemią przy gospodarstwie została mała księga bez tytułu. Sven może rozpoznać, czy zapis pochodzi z nocy napaści."},
    [231] = {description = "Sarah chce zostawić ojcu pierścień przy jego grobie. To osobiste pożegnanie po rozmowie o historii Ladimore’ów."},
    [240] = {description = "Grual skończył swoje specjalne ciastka. Jitters wciąż czeka na posiłek w kryjówce i nie chce wychodzić po niego sam."},
    [245] = {description = "Pająki opanowały część lasu, przez którą chodzą patrole. Dodds chce umożliwić bezpieczniejszy dostęp od strony Duskwood."},
    [251] = {description = "Burmistrz nie potrafi odczytać tego, co napisał Abercrombie. Sirra zna dawne języki i może przygotować tłumaczenie."},
    [252] = {description = "Sirra odczytał list i jest wstrząśnięty jego treścią. Burmistrz powinien jak najszybciej poznać wynik."},
    [253] = {description = "Śledztwo w sprawie Abercrombiego prowadzi do pochówku Elizy. Ello widzi w tym, co pozostało w grobie, szansę powstrzymania zagrożenia."},
    [254] = {description = "Na grobie Elizy ziemia ukrywa wejście do ostatniego etapu wątku Balsamisty. Naruszenie mogiły pozwala odkryć, co spoczywa pod nią."},
    [262] = {description = "Sven pamięta sylwetkę obserwatora z nocy napaści. Rozmowy w Darkshire mogą powiązać jej właściciela z odnalezioną książką."},
    [265] = {description = "Pierwsze pytania o tajemniczą postać przyniosły jedynie strzępy wiadomości. Warto pokazać książkę dalszym mieszkańcom."},
    [266] = {description = "Trop przesuwa się do gospody, gdzie podróżni miewają słyszeć więcej niż urzędnicy. Kolejną rozmowę trzeba zacząć od pokazania znaleziska."},
    [268] = {description = "Jitters potwierdza, że porzucił niepełne zapiski w gospodarstwie Svena. Teraz przekazuje dokończony dziennik, żeby wyjaśnić własny udział."},
    [269] = {description = "Sven zwraca się do biskupa Farthinga o wiedzę potrzebną do dalszej walki. Na dowód dostarczasz do Stormwind cały dziennik Jittersa."},
    [270] = {description = "Dawny sprzęt Trzeciej Floty Kul Tiras może zawierać metal przydatny przeciw nekromancji Morbenta. Farthing wysyła cię do człowieka znającego wraki."},
    [321] = {description = "Wraki na brzegu Wetlands pozostały po klęsce floty w walce z czerwonymi smokami. Flying Osprey może skrywać sztaby potrzebne do wyrobu broni."},
    [322] = {description = "Glorin kieruje z odzyskanymi sztabami do doświadczonego kowala. Grimand w Stormwind potrafi nadać temu metalowi właściwy kształt."},
    [323] = {description = "Sven chce wiedzieć, czy poradzisz sobie z podwładnymi Morbenta przed starciem z samym nekromantą. Pierwszą próbą jest oczyszczenie terenu cmentarza."},
    [324] = {description = "W skrzyni zachowała się tylko pojedyncza sztaba. Resztę mogły zabrać stworzenia żyjące w pobliżu zatopionych okrętów."},
    [325] = {description = "Grimand ukończył narzędzie przeciw Morbentowi. Następna rozmowa ze Svenem przenosi sprawę ze stołecznej kuźni na cmentarz Duskwood."},
    [337] = {description = "Uszkodzona księga o historii Stormwind przeleżała w błocie. Nadal można ją rozpoznać i zwrócić bibliotece, dla której jest częścią miejskiej pamięci."},
    [401] = {description = "Sirra potrzebuje jeszcze chwili na odczytanie listu. Po krótkiej przerwie jego tłumaczenie będzie gotowe do przekazania burmistrzowi."},
    [453] = {description = "Tajemniczy świadek jest obcy w mieście, nerwowy i ruszył na zachód. Z tych wskazówek trzeba wywnioskować, kogo szuka Sven."},
    [526] = {description = "Jedna odzyskana sztaba nie wystarczy do wykucia broni. Glorin sugeruje przeszukanie okolicy wraku i sprawdzenie miejscowych murloków."},
    [1372] = {description = "Horda wysłała Zraedusa na zwiad w południowej części kontynentu. Żeby wydobyć więcej z zebranych informacji, współpracuje on z aptekarzem Faustinem."},
    [1383] = {
        description = "Faustin chce sporządzić środek do przesłuchań. Wymaga składników ze zwierząt i grzybów związanych z różnymi środowiskami bagien i pustkowi.",
        tip = "Serca zbierz z ukrywających się Shadow Panthers w Swamp of Sorrows, a grzyb z Mire Lorda w północno-zachodniej części bagien. Po Deepstrider Tumor leć do Desolace, gdzie patrolują elitarni Deepstriderzy. Wszystko oddaj Faustinowi w Beggar’s Haunt w Duskwood.",
    },
    [1388] = {description = "Aptekarz ukończył preparat i przekazuje go zwiadowcy. Zraedus ma zdecydować, jak użyć go w dalszej operacji."},
    [1391] = {description = "Zraedus nie chce otwarcie ujawniać, po co zbierał składniki. Gotowy napój podróżuje do Marksena w Stonard jako część tajnej sprawy."},
    [1395] = {description = "Kamienie mocy tracą właściwości w trakcie podróży. Dostawę trzeba przekazać kwatermistrzowi w Nethergarde przed upływem czasu."},
    [79362] = {description = "Tarcza pozostała po duchu Granta Valora, dawnego obrońcy Raven Hill. Na cmentarzu wśród szkieletów może wciąż tkwić jego maczuga."},
    [79363] = {description = "Silvia Valor za życia broniła mieszkańców okolicznych gospodarstw. Jej pozostawiony miecz prowadzi do farm opanowanych przez Defias."},
    [81730] = {description = "Zapis misji Palandara opisuje walkę z worgenami Koszmaru po przejściu przez portal w Twilight Grove. Celem jest Rotting Orchard."},
    [81731] = {description = "Drugi meldunek Palandara kieruje do odpowiednika Vul’gol w Szmaragdowym Śnie. Tam ekspedycję blokują spaczone ogry."},
    [81732] = {description = "W tej misji siły Koszmaru przybierają postać smoków przy Yorgen Farmstead. Palandar chce ograniczyć ich obecność wokół gospodarstwa."},
    [81733] = {description = "Zwiadowca Thalinar schronił się głęboko w legowisku ogrów z Koszmaru. Jego informacje mogą wyjaśnić siłę miejscowych przeciwników."},
    [81734] = {description = "Palandar potrzebuje raportu Dorilara z opanowanego przez worgeny sadu. Zwiadowcy trzeba szukać przy stodole w jego odpowiedniku we Śnie."},
    [81735] = {description = "Amalia prowadzi obserwację smoków w okolicach Yorgen Farmstead. Raport ma wrócić do Palandara po wizycie w domu gospodarzy z Koszmaru."},
    [81736] = {description = "Shadowscythe to jeden z przedmiotów wyznaczonych do odzyskania ze skażonej wersji sadu. Palandar szuka jej w domu na piętrze."},
    [81737] = {description = "Palandar chce zobaczyć zachowane zapiski ogrzych magów. Tekst trzeba wynieść z legowiska po tamtej stronie portalu."},
    [81738] = {description = "Niewyklute jajo może być jeszcze uratowane z zajętej przez Koszmar farmy Yorgenów. Ekspedycja szuka go w pobliżu wielkiego pnia."},
    [81739] = {description = "Mech przyniesiony ze skażonej części Snu jest próbką dla ekspedycji Palandara. Misja polega na odzyskaniu materiału z miejsca inwazji."},
    [81740] = {description = "Złoża zimnego żelaza są jednym z celów zbiórki w Koszmarze. Wyniesione próbki trafią do dowódcy ekspedycji."},
    [81741] = {description = "Łuski pod wpływem Snu są dowodem zmian, które zaszły po drugiej stronie portalu. Palandar przyjmuje je do badań."},
    [81742] = {description = "Palandar wskazuje Ylanthriusa na polach farmy Yorgenów. Pokonanie smoka ma osłabić obronę tej części Koszmaru."},
    [81743] = {description = "Ogrzy wódz Vvarc’zul ukrywa się głęboko w skażonym legowisku Vul’gol. Jest celem cięższej wyprawy oddziału Palandara."},
    [81744] = {description = "Obóz przy stodole w skażonym sadzie służy Amokarokowi i jego grupie. Palandar zleca wyprawę przeciw temu dowódcy."},
    [81745] = {description = "Kroll Mountainshade utknął w domu gościnnym przy sadzie po drugiej stronie portalu. Jego ewakuacja ma zakończyć tę misję zwiadowczą."},
    [81746] = {description = "Alara Grovemender potrzebuje ratunku w stajni na skażonym gospodarstwie. Ekspedycja Palandara chce wyprowadzić ją z Koszmaru."},
    [81747] = {description = "Elenora Marshwalker pozostała w ruinach domu przy ogrzym legowisku. To ostatni z zapisanych celów ratunkowych dla oddziału Palandara."},
    [95161] = {description = "Zakrwawiona wiadomość wiąże Jeremy’ego Heartweavera z przybyłą niedawno Avette. Dostarczenie jej listu jest pierwszym krokiem do wyjaśnienia ich historii."},
    [96137] = {description = "Sztylet Iry Valor pozostał na szlaku łowczyni, która broniła ziem Raven Hill. Ślady niezałatwionej sprawy prowadzą do bestii z okolicznych lasów."},
    [96138] = {description = "Łuk Merricka wiąże jego ducha z walkami przeciw ogrom Splinter Fist. Sirra może wyjaśnić, co pozostało z tamtych wydarzeń."},
    [96139] = {description = "Sirra traktuje pamięć o Valorach jako część historii Raven Hill. Prosi o szukanie śladu ich rodziny na terenie dawnych działań straży."},
    [98372] = {description = "Na ciele strażnika Night Watch zostały ślady ataku i nieużyta pochodnia. Znalezisko daje ci źródło światła na dalszą drogę przez Duskwood."},
    [99267] = {description = "Na ciele strażnika Night Watch zostały ślady ataku i nieużyta pochodnia. Znalezisko daje ci źródło światła na dalszą drogę przez Duskwood."},
    [98447] = {description = "Duchy Valorów wciąż wracają, choć ich pojedyncze sprawy zostały domknięte. Sirra szuka czegoś, co wspólnie wiąże całą rodzinę z Raven Hill."},
    -- Eastern Plaguelands
    [5065] = {description = "Ironboot twierdzi, że wcześniejsze tablice nie mówiły całej prawdy o proroctwie. Następne dwie zabrały trolle z Eastern Plaguelands."},
    [5142] = {description = "Marlene ukryła Pamelę podczas bitwy i od lat nie wie, co stało się z dziewczynką. Szuka kogoś, kto odważy się wejść do zrujnowanego domu."},
    [5149] = {description = "Pamela trwa przy wspomnieniu ojca, który poszedł walczyć. Odnalezienie części lalki daje jej coś znajomego w pustym Darrowshire."},
    [5152] = {description = "Pamela wciąż czeka na ciocię, która kazała jej zostać w domu. Spotkanie z Marlene pozwoli zrozumieć, dlaczego nikt po nią nie wrócił."},
    [5153] = {description = "Skażony los Josepha nie pozwala po prostu odprowadzić go do córki. Obrączka rodziców Pameli ma poprowadzić do specjalistki od przeszłości."},
    [5168] = {description = "Kronika bitwy wymienia bohaterów, których Carlin pamięta ze swojego miasteczka. Ich relikwie mają posłużyć do odtworzenia tamtej chwili."},
    [5181] = {description = "Darrowshire zapamiętało także napastników, którzy przełamali obronę. Carlin prosi o ślady Horgusa i Marduka, by zebrać przedmioty związane z obiema stronami."},
    [5206] = {description = "Chromie potrzebuje ostatnich składników do pracy z relikwiami. Echa poległych najeźdźców mają uzupełnić rzeczy po ich dowódcach."},
    [5210] = {description = "Chromie dopisała do księgi utracony odcinek historii. Rozszerzony zapis powinien przeczytać Carlin, który nadal szuka prawdy o bitwie."},
    [5211] = {description = "Obrońcy Darrowshire zostali w większości podniesieni przez Plagę. Uwolnienie ich duchów pozwala im odzyskać spoczynek."},
    [5241] = {description = "Pamela czasem słyszy płacz wuja ze wschodu. Wyprawa do Carlina jest jej próbą odnowienia kontaktu z rodziną."},
    [5246] = {description = "Aurora potrzebuje zapisków Wysoko Urodzonych z Azshary, by zrozumieć pochodzenie skażonej magii. Pierwszy ślad prowadzi do świątyni Zin-Malor."},
    [5247] = {description = "Po lekturze dawnych pism Aurora może pracować nad odtworzeniem kryształu. Potrzebuje składników z kilku krain, zanim podejmie próbę."},
    [5248] = {description = "Kryształ Zin-Malor jest związany z tragedią elfów, które nadal nawiedzają jezioro Kel’Theril. Aurora chce, żeby przemówił jeden z tamtejszych duchów."},
    [5264] = {description = "Służba u Argent Dawn przyciąga uwagę lorda Maxwella. Osobistą nagrodę może wręczyć po spotkaniu w kaplicy."},
    [5265] = {description = "Argent Hold przechowuje skarb organizacji dostępny dla zasłużonych sprzymierzeńców. Otwierasz go dopiero po uzyskaniu zgody Maxwella."},
    [5281] = {description = "W Stratholme zostały duchy osób, które zginęły podczas upadku miasta. Egan zdołał dowiedzieć się, jak im pomóc."},
    [5464] = {description = "Dusza poległego przywarła do przedmiotu z jego dawnego życia. Leonid może rozpoznać, co zachowało się w pamiątce."},
    [5503] = {description = "Argent Dawn wydaje odznakę osobom zgłaszającym się do służby. To narzędzie do zbierania kamieni pochodzących od nieumarłych."},
    [5508] = {description = "Kamienie potężniejszych sług Plagi świadczą o uderzeniach w jej najgroźniejsze siły. Argent Dawn przyjmuje je jako osobną klasę trofeów."},
    [5509] = {description = "Kamienie zebrane z sił inwazyjnych trafiają do oficera rozliczającego służbę w Argent Dawn."},
    [5510] = {description = "Argent Dawn przyjmuje także mniejsze kamienie zdobyte na zwykłych sługach Plagi. Ich wymiana daje podstawowe uznanie dla ochotnika."},
    [5513] = {description = "Po zyskaniu zaufania organizacji można wymienić żetony służby na ochronę oferowaną przez kwatermistrza."},
    [5517] = {description = "Breechlock odkłada szerszą ochronę dla najbardziej zasłużonych. Chromatic Mantle jest późniejszym etapem wymiany żetonów Argent Dawn."},
    [5542] = {description = "Samotny gospodarz prosi przybysza o wsparcie w utrzymaniu spokoju wokół farmy. Pierwsza praca dotyczy ogarów skażonych zarazą."},
    [5543] = {description = "Plagowe nietoperze zagrażają ludziom próbującym przemieścić się przez okolicę. Tirion chce ograniczyć ich liczebność na swoim terenie."},
    [5544] = {description = "Zapasy Tiriona się kończą, a niewiele żywych stworzeń nadaje się tu na pożywienie. Sięga po mięso larw żerujących w ziemi."},
    [5601] = {description = "Ocalała z Lordaeronu prosi o sprawdzenie, czy jej rodzina przetrwała. Ślad siostry prowadzi do ruin Darrowshire."},
    [5721] = {description = "Relikwie pozwalają odtworzyć noc upadku miasta. W powtórzonej bitwie możesz zrobić dla jego obrońców coś, czego wtedy nikt nie zdołał."},
    [5742] = {description = "Po wykonaniu przyziemnych prac Tirion uznaje przybysza za godnego zaufania. Dopiero teraz zaczyna opowiadać, kim jest i dlaczego żyje na uboczu."},
    [5781] = {description = "Tirion chce przypomnieć Taelanowi, skąd pochodzi. Dziecięcy młot pogrzebany w Undercroft jest pierwszą pamiątką, której szuka."},
    [5845] = {description = "Z dawnej służby w Srebrnej Dłoni Tirion zachował symbol honoru. Odzyskany z Northdale ma pomóc synowi poznać historię ojca."},
    [5846] = {description = "Dawny pobyt rodziny Fordringów w Caer Darrow uwieczniono na obrazie. Tirion wysyła cię tropem wspomnienia, które może przemówić do Taelana."},
    [5941] = {description = "Relikwie zebrano, ale tylko Chromie może nadać im właściwe działanie. Komplet należy dostarczyć do Andorhal."},
    [5942] = {description = "Pamela przekazuje klucz ojca jako podziękowanie. Otwiera rodzinny kufer, który pozostał za domem."},
    [6021] = {description = "Alen znalazł przeciwnika, który wyłamuje się z typowych patroli Plagi. Całą sprawę rozliczy po otrzymaniu dowodu pokonania wygnańca."},
    [6022] = {description = "Próbki żywej zgnilizny szybko obumierają po odcięciu od nosiciela. Trzeba zebrać je w zrujnowanym Corin’s Crossing i od razu utrwalić zgodnie z instrukcją."},
    [6024] = {description = "Hameya jest świadomy, że po skażeniu wkrótce straci wolę. Prośba znaleziona przy Undercroft prowadzi do niego i skrytki z podziękowaniem."},
    [6026] = {description = "Smokey ma własne pomysły na osłabienie Plagi. Potrzebuje zamówionych materiałów od alchemików, kowali i inżynierów do przygotowania wyprawy."},
    [6041] = {description = "Smokey oznaczył budynki Plagi w Plaguewood. Z przygotowanym środkiem masz unieruchomić ich konstrukcje i ograniczyć wrogie zaplecze."},
    [6042] = {description = "Nathanos uważa plagowe nietoperze za codzienne utrapienie Marris Stead. To pierwsza sprawa terenowa dla jego nowego pomocnika."},
    [6133] = {description = "Jako dawny dowódca zwiadowców Nathanos zna siłę straży elfów. Obecnie potrzebuje rejestru z Quel’Lithien, który trzymają jego dawni pobratymcy."},
    [6135] = {description = "Duskwing krąży na tyle blisko posiadłości Nathanosa, że stał się dla niego osobistym utrapieniem. Dowodem wykonania zadania ma być fragment futra."},
    [6136] = {description = "Borelgore żeruje na północnym pustkowiu. Nathanos kieruje cię przeciw wielkiej larwie po wykonaniu wcześniejszych polowań."},
    [6144] = {description = "Varimathras chce rozmawiać z agentami, których Nathanos uznał za najbardziej doświadczonych. Wrażliwe zlecenie zaczyna się w Undercity."},
    [6145] = {description = "Rozkazy dostarczane z Tyr’s Hand mogą ujawnić plany Scarlet Crusade. Przechwycony list powinien poddać oględzinom Nathanos."},
    [6146] = {description = "Nathanos przerobił dokument i potrzebuje dostarczyć go w przebraniu. Dzięki temu odbiorca potraktuje wiadomość jak polecenie własnych przełożonych."},
    [6147] = {description = "Udana infiltracja przyniosła odpowiedź dowództwa krzyżowców. Nathanos czeka na wiadomość, by ustalić kolejny ruch."},
    [6148] = {description = "Scarlet Oracle Demetria przenosi się z eskortą między placówkami krucjaty. Wyprawa kończy się przechwyceniem właściwej osoby na szlaku."},
    [6164] = {description = "Augustus pozostał kupcem mimo spustoszenia Terrordale. Bez księgi rachunkowej nie chce otworzyć swojego sklepu."},
    [6185] = {description = "Wywiad Stormwind wysłał ludzi szlakiem prowadzącym do Blightcallera. Odnalezione insygnia pozwolą Flintowi ustalić, gdzie kończą się ich ślady."},
    [6187] = {description = "Przymierze odpowiada na działania Nathanosa wyprawą przeciw jego posiadłości. To otwarta walka z Forsaken w miejscu, które wywiad wcześniej próbował rozpoznać."},
    [7790] = {description = "Wzdłuż Thondroril River pozostały ślady walki Skyborne. Źródła starcia trzeba poszukać dalej wzdłuż rzeki."},
    [8152] = {description = "Pod wodą zostały zapiski związane z ucieczką. Z nimi można zapytać o dalszy trop ludzi skupionych przy Light’s Hope Chapel."},
    [8929] = {description = "Gobliński przyrząd został przygotowany do odnalezienia ducha, który ukrywa się przed żywymi. Poszukiwania Anthiona zaczynają się przy wejściu do Stratholme."},
    [8930] = {description = "Gobliński przyrząd został przygotowany do odnalezienia ducha, który ukrywa się przed żywymi. Poszukiwania Anthiona zaczynają się przy wejściu do Stratholme."},
    [8946] = {description = "Anthionowi powiedziano, że Ysida zginęła podczas ratowania go. Jej medalion może rozstrzygnąć, co naprawdę stało się z jego ukochaną."},
    [8947] = {description = "Anthion zna część historii medalionu Valthalaka i potrzebuje pomocy w dalszym działaniu. Najpierw zbiera od ciebie materiały o znacznej wartości."},
    [9121] = {description = "Dosantos oferuje sposób ochrony podczas podejścia do Naxxramas. Przy podstawowym zaufaniu Argent Dawn oczekuje największej wpłaty surowców."},
    [9122] = {description = "Na poziomie Revered Dosantos obniża koszt przygotowania ochrony przed mocą Naxxramas. To osobny wariant tego samego dostępu."},
    [9123] = {description = "Po osiągnięciu Exalted Argent Dawn bierze przygotowanie ochrony na siebie. Dosantos udziela jej bez pobierania wcześniejszych opłat."},
    [9124] = {description = "Leopold zbiera części pajęczych sług Plagi przy kaplicy. W ramach pierwszej dostawy prosi o większą partię do wykonania pancerza Cryptstalker."},
    [9125] = {description = "Po pierwszym zleceniu Leopold nadal przyjmuje części Crypt Fiends. Kolejne partie zaopatrują wykonawców pancerzy Argent Dawn."},
    [9126] = {description = "Rohan dostarcza materiał na pancerze Bonescythe. Do rozpoczęcia prac potrzebuje wielu kościanych odłamków z ziem Plagi."},
    [9127] = {description = "Po pierwszej zbiórce Rohan kontynuuje wymianę za kości. To powtarzalne zaplecze jego prac."},
    [9128] = {description = "Dosantos prosi o rdzenie żywiołów potrzebne do badań i prac Argent Dawn. Pierwszą partię rozlicza jako osobne zlecenie."},
    [9129] = {description = "Po otwarciu programu dostaw Dosantos może przyjąć kolejne porcje rdzeni. To kontynuacja jej eksperymentów z żywiołami."},
    [9131] = {description = "Korfax potrzebuje metalu Dark Iron do mocnych części pancerza Dreadnaught. Przyniesiony złom zasila kuźnie pracujące dla Argent Dawn."},
    [9132] = {description = "Po pierwszej dostawie Korfax wciąż przerabia złom Dark Iron na części pancerza. Następne partie można oddawać bez rozpoczynania serii od nowa."},
    [9136] = {description = "Rayne gromadzi surowce na pancerz Dreamwalker dla wypraw do Naxxramas. Pierwszą partię roślin przynoszą jej ochotnicy."},
    [9137] = {description = "Rayne nadal zbiera liście po rozliczeniu zamówienia na część materiałów. Kolejne dostawy wspierają prace nad pancerzem."},
    [9141] = {description = "Metz wydaje zlecenia zaopatrzeniowe osobom, które potrafią udokumentować służbę. Za pierwszy przydział chce żetonu Argent Dawn."},
    [9142] = {description = "Po dopuszczeniu do programu można brać kolejne pisemne zamówienia. Konkretna partia materiałów zależy od wylosowanego przydziału."},
    [9165] = {description = "Podpisane pismo potwierdza uzyskanie zgody na bezpieczne przejście. Trzeba okazać je Metzowi przy Light’s Hope."},
    [9178] = {description = "Argent Dawn zamawia dużą partię osełek Dense Weightstone do obsługi broni na wszystkich stanowiskach."},
    [9179] = {description = "Kwatermistrz prosi o napierśniki Imperial Plate. To jedno z zamówień dla kowali wspierających wojska przy kaplicy."},
    [9181] = {description = "W tym zamówieniu młoty Volcanic Hammer mają trafić z kuźni do zapasów Argent Dawn."},
    [9182] = {description = "Kwatermistrz Stonebruiser poszukuje ciężkich toporów z torium. To oddzielny przydział uzbrojenia."},
    [9183] = {description = "Radiant Circlets są częścią puli ochronnych zamówień, które Argent Dawn rozlicza za okazaniem glejtu."},
    [9184] = {description = "Zapasy kaplicy wymagają skórzanych opasek. Rymarze mogą oddać partię Wicked Leather Headbands z odpowiednim zamówieniem."},
    [9185] = {description = "Zestawy płatów do wzmocnienia pancerza trafiają do wspólnego magazynu. Stonebruiser rozlicza właśnie wariant Rugged Armor Kit."},
    [9186] = {description = "Kolejny przydział dla pracowni skórzanych obejmuje pasy Wicked Leather. Odbiorcą jest kwatermistrz Argent Dawn."},
    [9187] = {description = "Runiczne skórzane spodnie są dostawą dla żołnierzy, którzy potrzebują lżejszego wyposażenia. Rozliczenie odbywa się przy kaplicy."},
    [9188] = {description = "Krawcy mogą wesprzeć Argent Dawn partią Brightcloth Pants. Glejt identyfikuje konkretny rodzaj zamówienia."},
    [9190] = {description = "Stonebruiser składa zamówienie na buty z runecloth. To zapas odzieży na potrzeby wypraw z kaplicy."},
    [9191] = {description = "Torby z runecloth potrzebne są do przewozu wyposażenia. To logistyczny wariant zlecenia dla krawców."},
    [9194] = {description = "Runecloth Robes uzupełniają zapasy szat Argent Dawn. To inne zamówienie niż buty i torby z tej samej tkaniny."},
    [9195] = {description = "Argent Dawn zamawia partię urządzeń goblińskich dla swoich oddziałów. Odbiorcą sprzętu i glejtu jest Stonebruiser."},
    [9196] = {description = "Granaty z torium stanowią osobną dostawę dla walczących wokół kaplicy. Rozlicza ją kwatermistrz."},
    [9197] = {description = "W jednym z zamówień zgromadzenie korzysta z osobliwych gnomich kur bojowych. Trzeba dostarczyć całe urządzenia."},
    [9198] = {description = "Rurki z torium przydadzą się przy naprawach i budowie mechanizmów. To przydział na podzespoły, przyjmowany przy kaplicy."},
    [9200] = {description = "Alchemicy mogą zaopatrzyć wyprawy w mocne mikstury many. Stonebruiser rozlicza partię Major Mana Potion po okazaniu glejtu."},
    [9201] = {description = "Ta część zamówień dotyczy ochrony przed magią arkaniczną. Zapas mikstur powinien trafić do magazynu przy Light’s Hope."},
    [9202] = {description = "Kaplica potrzebuje silnych mikstur leczniczych dla wysyłanych patroli. To osobny przydział alchemiczny."},
    [9203] = {description = "Flask of Petrification to szczególny, pojedynczy element zamówienia. Oddajesz go z pismem wskazującym ten wariant dostawy."},
    [9204] = {description = "Wędkarze mogą dostarczyć zapas Stonescale Eel. Argent Dawn zamawia w ten sposób surowiec poza terenami samej kaplicy."},
    [9205] = {description = "Plated Armorfish trafia do osobnego przydziału żywnościowego; kwatermistrz przyjmuje określoną partię tych ryb."},
    [9206] = {description = "Ostatni z powiązanych przydziałów rybackich obejmuje Lightning Eel. Stonebruiser ewidencjonuje go oddzielnie od innych gatunków."},
    [9211] = {description = "Mataus oferuje środek ochronny przeciw zimnu. Wypłata w insygniach rozlicza zasługi dla walki z Plagą."},
    [9213] = {description = "Shadow Guard jest wariantem ochrony wymierzonym w magię cienia. Koszt rozlicza Mataus w kaplicy."},
    [9221] = {description = "Sprzymierzeńcy Argent Dawn mogą wykupić lepsze uzbrojenie za komplet insygniów. To wariant dla progu Friendly."},
    [9222] = {description = "Na poziomie Friendly droższa wymiana zapewnia dostęp do epickiego zasobu Argent Dawn. Potrzebna jest duża partia obu rodzajów insygniów."},
    [9223] = {description = "Po osiągnięciu Honored ta sama grupa lepszego uzbrojenia ma niższą cenę. Wymiana korzysta z dwóch serii insygniów."},
    [9224] = {description = "Próg Honored obniża także koszt wyboru ze skarbca epickiego uzbrojenia Argent Dawn."},
    [9225] = {description = "Przy Revered koszt epickiej wymiany spada ponownie. Nadal trzeba zebrać insygnia z dwóch rodzajów działań."},
    [9226] = {description = "Próg Revered otwiera tańszą wersję dostępu do zwykłego zestawu nagród bojowych Argent Dawn."},
    [9227] = {description = "Exalted daje najlepsze warunki odbioru wyposażenia w wariancie Superior. Kwatermistrz pobiera tylko niewielki zestaw insygniów."},
    [9228] = {description = "Posiadacz reputacji Exalted może wybrać epicki przedmiot po niższej wpłacie niż na wcześniejszych progach."},
    [9378] = {description = "Techniczny zapis w bazie powiązany z ochroną Dosantos przy Exalted. Nawiązuje do dostępu do Naxxramas."},
    [9664] = {description = "Przymierze chce zająć cztery dawne wieże i umocnić pozycję we wschodnich Plaguelands. Wynik walk należy przekazać Whitebeardowi."},
    [9665] = {description = "Horda traktuje stare wieże jak możliwe przyczółki zagrażające ziemiom Forsaken. Gormok czeka na meldunek o ich przejęciu."},
    [97986] = {description = "Dwie placówki Argent Dawn koordynują pomoc wokół Blackwood Lake. Ślad prowadzi do medyka w drugim obozie."},
    [97987] = {description = "Odgłosy balist i osuwisko na drodze do Quel’Thalas wymagają konsultacji poza krainą. Wariant Przymierza prowadzi do Saery w Stormwind."},
    [97988] = {description = "Świadek ostrzału usłyszał elfią mowę tuż przed osunięciem zbocza. Horda szuka wyjaśnienia u Corswyna w Orgrimmarze."},
    [98109] = {description = "Ostatni raport Hailen dotyczył posterunku Quel’Lithien. Adon, który przebywa przy trakcie do Quel’Thalas, może pomóc zinterpretować ten trop."},
    -- Elwynn Forest and Northshire Valley
    [6] = {description = "Garrick Padfoot od tygodni nęka rolników i kupców Northshire. Willem chce dosięgnąć dowódcy szajki w jej własnym obozie."},
    [7] = {description = "Pierwsze zadanie McBride’a polega na odsunięciu koboldów od opactwa. Ich obozowiska zaczynają zagrażać ludziom wychodzącym w las."},
    [11] = {description = "Grupy Riverpaw przekraczają granice Elwynn. Rainer chce ograniczyć ich wypady, zanim skierują się na większe gospodarstwa."},
    [15] = {description = "Zwiad odkrył kolonię koboldów większą od pierwszego obozowiska. McBride kieruje rozpoznanie do samej kopalni Echo Ridge."},
    [16] = {description = "Gerardowi przy pracy na roli brakuje świeżej wody. Za porcję do picia proponuje jedno z własnych jabłek."},
    [18] = {description = "Szajka nazywająca się bractwem Defias pojawiła się przy Northshire. Czerwone opaski pozwalają Willemowi potwierdzić, którzy rabusie do niej należą."},
    [21] = {description = "Rozpoznanie przy kopalni potwierdziło napływ koboldów. McBride chce teraz ograniczyć liczbę robotników działających w głębi Echo Ridge."},
    [33] = {description = "Eagan dobrze zna wilki spod opactwa i nie lubi ich bliskości. Mięso z upolowanych sztuk nada się na jego własną kolację."},
    [35] = {description = "Dughan traktuje pogłoski o murlokach poważnie. Wschodni most strzeże Thomas, który zna ostatnie meldunki z rzeki."},
    [37] = {description = "Dwaj ludzie wysłani na rozpoznanie nie wrócili zgodnie z planem. Thomas prosi o sprawdzenie brzegu, którym mieli iść."},
    [39] = {description = "Thomas musi zdać meldunek po potwierdzeniu śmierci swoich zwiadowców. Rozmiar zagrożenia nad wodą przerasta miejscowy patrol."},
    [40] = {description = "Remy słyszał o murlokach wypierających ludzi ze wschodniej części lasu. Kieruje sprawę do właściwego dowódcy w Goldshire."},
    [45] = {description = "Ślady prowadzą wzdłuż brzegu Stone Cairn Lake do osady murloków. Tam można ustalić los drugiego ze strażników."},
    [46] = {description = "Armia Stormwind wystawia nagrodę za murloki pojawiające się przy drogach. Thomas rozlicza zadanie po przyniesieniu płetw."},
    [47] = {description = "Remy chce skupić złoty pył, który czasem zostaje przy koboldach. Dla niego to źródło towaru bez angażowania się w wydobycie."},
    [52] = {description = "Z dala od osad wilki i niedźwiedzie stały się agresywniejsze. Thomas oczekuje pomocy w oczyszczeniu obrzeży szlaku."},
    [54] = {description = "McBride uważa obowiązki wokół Northshire za zakończone. Dokumenty potwierdzają gotowość rekruta do pracy z Dughanem w Goldshire."},
    [59] = {description = "Za wcześniejszą służbę można odebrać wyposażenie z magazynu w obozie drwali. Sara rozlicza jego wydanie na podstawie znaku otrzymanego od straży."},
    [60] = {description = "William potrzebuje dużych świec należących do koboldów. Zaopatruje w ten sposób aptekę prowadzoną wspólnie z bratem w Stormwind."},
    [61] = {description = "William uzbierał partię świec, lecz nie może zostawić swojej pracy w Goldshire. Przewóz przesyłki do warsztatu przejmuje podróżnik."},
    [62] = {description = "Koboldy mogą siedzieć także w kopalni położonej między gospodarstwami. Dughan chce najpierw potwierdzić doniesienia o Fargodeep."},
    [71] = {description = "Medaliony Rolfa i Malakaia zostały odnalezione na trasie zwiadu. Przekazanie ich Thomasowi kończy poszukiwania patrolu."},
    [76] = {description = "Przewaga koboldów w Fargodeep każe sprawdzić, co dzieje się w drugiej kopalni. Dughan wysyła tym razem do Jasperlode."},
    [83] = {description = "Czerwone maski Defias z Elwynn wykonano z płótna innego niż opaski noszone przy klasztorze. Sara widzi w nich materiał, który można odzyskać i zużyć."},
    [84] = {description = "Bernice zgadza się oddać ciasto mimo niechęci do Billy’ego. Z gotowym wypiekiem możesz wrócić po obiecaną wskazówkę."},
    [85] = {description = "Zaginiony naszyjnik wywołuje kolejny spór między sąsiadami. Bernice jako pierwszego podejrzewa chłopaka z winnicy Maclure’ów."},
    [86] = {description = "Billy uzależnia swoją wskazówkę od kawałka ciasta. Żeby je przygotować, Bernice musi dostać mięso dzików z okolicy."},
    [87] = {description = "Billy zdradza, że naszyjnik widziano przy kopalni. Został zabrany przez Goldtootha i tylko odzyskanie przedmiotu zakończy sprawę."},
    [88] = {description = "Nagrodzona świnia Brackwellów przedostała się na pole sąsiadów i niszczy plony. Ma Stonefield chce zatrzymać kolejne szkody."},
    [106] = {description = "Spór dwóch rodzin nie pozwala Maybell spotykać się z Tommym. Z listem przechodzisz granicę między ich gospodarstwami."},
    [107] = {description = "Babcia Stonefield próbuje znaleźć sposób na spotkanie zakochanych. Aptekarz z Goldshire może pomóc z pomocą prostego zaklęcia w miksturze."},
    [109] = {description = "Po sprawach Elwynn straż posyła cię do Gryana w Westfall. Na Sentinel Hill można dołączyć do miejscowej milicji."},
    [111] = {description = "Tommy nie zamierza zrezygnować z Maybell. Prosi o radę babcię, jedyną osobę z rodziny, której ufa w tej sprawie."},
    [112] = {description = "William może ukryć Maybell przed spojrzeniami obu rodzin. Do przygotowania płynu potrzebuje glonów zebranych przy wodzie."},
    [114] = {description = "Płyn jest gotowy i zadziała tylko przez krótki czas. Wypicie ma pozwolić Maybell wymknąć się z winnicy."},
    [123] = {description = "Na znalezionym spisie ktoś zaznaczył wizyty osoby zwanej Kolekcjonerem. Dughan może sprawdzić, czy harmonogram ma związek z kradzieżami złota."},
    [147] = {description = "Za wydobycie podatkowego złota odpowiada według Dughana Kolekcjoner. Pierścień zleceniodawcy ma potwierdzić, że proceder został przerwany."},
    [176] = {description = "Hogger pokonał wcześniejsze patrole na południowo-zachodniej granicy. Na tablicy wisi list gończy za największym z miejscowych gnolli."},
    [239] = {description = "Na zachodniej granicy coraz częściej pojawiają się gnolle i złodzieje. Rainer w Westbrook Garrison zbiera pomoc do obrony dróg."},
    [783] = {description = "Służba w Northshire zaczyna się od meldunku u marszałka. McBride ma dla nowego ochotnika zadania związane z zagrożeniami pod samym opactwem."},
    [2158] = {description = "Farley prowadzi gospodę Lion’s Pride, gdzie można odetchnąć po pierwszych zadaniach. Skierowanie zapoznaje rekruta z miejscem odpoczynku."},
    [3903] = {description = "McBride kieruje zaufaną osobę do Milly. Kłopoty w jej winnicy zbiegają się z pojawieniem Defias pod klasztorem."},
    [3904] = {description = "Rabusie weszli do winnicy w porze zbiorów. Milly chce odzyskać skrzynie, które zostawiła podczas ucieczki."},
    [3905] = {description = "Po odzyskaniu winogron Milly przywraca dostawę do opactwa. Neals prowadzi spis jedzenia i trunków przechowywanych przez braci."},
    [5261] = {description = "W okolicy opactwa kręci się coraz więcej wilków. Eagan szuka chętnych do polowania i czeka na pierwszą rozmowę obok Northshire."},
    [5545] = {description = "Raelen ma zamówienie na drewno z krótkim terminem. Obóz jest w stanie je zrealizować, jeśli odzyska pozostawione wiązki."},
    [5805] = {description = "Kupon związany z edycją kolekcjonerską można wymienić przy Northshire na pamiątkowego towarzysza. Nagrodę wydaje Merissa."},
    [7677] = {description = "Historyczny wpis dotyczący wymiany starego białego ogiera na konia z nowej hodowli Przymierza."},
    [7678] = {description = "Wariant dawnej wymiany dla właściciela Palomino. Katalog zachowuje go jako osobne zadanie ze względu na wymagane wodze."},
    [7961] = {description = "Archiwalny wpis z Designer Island opisuje przetrzebienie królików przy kuźni Jona LeCrafta."},
    [7962] = {description = "Na Designer Island Jon LeCraft wystawia osobne zlecenie na skóry z królików. To wpis przypisany w danych poza zwykłymi zleceniami Elwynn."},
    [91723] = {description = "Przyrządy w wieży Azora reagują na miejscowe zakłócenia. Hamish wskazuje geomantów z Jasperlode jako pierwsze możliwe źródło problemu."},
    [91724] = {description = "Odczyty poprawiły się, ale magia nadal psuje pomiary. Hamish kieruje się teraz ku magom Defias nad Stone Cairn Lake."},
    [91725] = {description = "Przesyłka ze składnikami zaklinaczy nie dotarła do wieży. Blixie chce odzyskać zapasy, które gnolle zabrały do swoich obozów."},
    [91732] = {description = "Po wojnie ciężko o dobry metal do naprawy zużytych narzędzi. Hagar zamierza wykorzystać sprzęt pozostały w Jasperlode."},
    [91733] = {description = "Zestaw narzędzi Ormina wpadł do rzeki. Poszczególnych rzeczy trzeba szukać niżej z biegiem wody."},
    [91736] = {description = "Znaleziony aparat pachnie mocno jabłkami. Wytwarzany w nim Thunder Applejack przydaje się także przy pobliskim posterunku."},
    [91738] = {description = "Sierżant rozpoznaje butelkę Thunder Applejack, gdy ją przynosisz. Niewielka przysługa łączy miejscową wytwórnię z ludźmi straży."},
    [91740] = {description = "Croaky przez pewien czas grasował przy okolicznych drogach. Merell w Ridgepoint Tower może rozliczyć dowód jego śmierci."},
    [91741] = {description = "Książka nosi ślady koboldzich zębów. W opactwie biblioteką zajmuje się Paxton, który potrafi rozpoznać swoją własność."},
    [91743] = {description = "Koboldy wynoszą kolejne tomy i niektóre próbują zjadać. Paxton chce odzyskać, co pozostało z bibliotecznego zapasu."},
    [91745] = {description = "Po pierwszych ustaleniach o koboldach trzeba poprosić o pomoc kogoś, kto zna wejście do kopalni. Kelsey pracuje przy Echo Ridge."},
    [91746] = {
        description = "Elmpaw to elitarny niedźwiedź. Pinezki wskazują dwa rejony poszukiwań. Niedźwiedź może pojawić się w dowolnym z nich.",
        tip = "Sprawdź północny brzeg Stone Cairn Lake i las na południe od Ridgepoint Tower. Gdy pokonasz Elmpawa, użyj jego głowy, aby rozpocząć zadanie. Zanieś ją Helene Peltskinner koło Goldshire.",
        source = "https://www.wowhead.com/forever/npc=248299/elmpaw#comments",
        searchAreas = true,
        pickupGuide = {
            {map = 1429, x = 75, y = 38, label = "map.elmpaw_lake"},
            {map = 1429, x = 82, y = 85, label = "map.elmpaw_tower"},
        },
    },
    [91751] = {description = "Helene dzieli się wiedzą o zdobywaniu skór. Futra wilków z lasu stanowią prostą próbkę do oceny pierwszych łowów."},
    [91752] = {description = "Kobold Narf zainteresował się obrazkami w wyniesionych księgach. McBride potrzebuje całego worka, który podejrzany zabrał z biblioteki."},
    [91753] = {description = "Kitta pokazuje, jak odzyskać magię z prowizorycznych figurek koboldów. To ćwiczenie z rozkładania przedmiotów dla zaklinacza."},
    [91758] = {description = "Kelsey zauważyła, że jeden z koboldów opuścił kopalnię z łupem. Tordrin przy stajni może pomóc wejść na trop."},
    [91772] = {description = "Położenie kolejnej kryjówki ujawnią ślady zostawione przez kobolda. Z narzędziami zwiadu trzeba zgłosić wynik Dughanowi."},
    [91775] = {description = "Dughan wykorzystuje sprawdzanie kopalni do odzyskania zbiorów Paxtona. Wśród poszukiwanych ksiąg wyróżnia się konkretny tom o żywiołach."},
    [91777] = {description = "Po odzyskaniu większości zbiorów Paxtonowi wciąż brakuje dwóch szczególnych książek o magii. Potrzebuje właśnie ich, żeby domknąć spis strat."},
    [92124] = {description = "Paxton nie wie jeszcze, ile pozycji zniknęło z biblioteki. Daniel powinien policzyć ubytki, żeby nadać poszukiwaniom kierunek."},
    [95771] = {
        description = "Ukryte zadanie dla paladyna od 6. poziomu. Pierwszą wskazówkę ma Brother Romulus w katedrze w Stormwind. Wykrzyknik pojawi się dopiero po pojedynku z Adą.",
        tip = "Zapytaj Romulusa o zaginioną paladynkę. Zejdź na najniższy poziom katakumb i przeczytaj Charred Note w niszy przy świecy. Na wysepce na granicy Elwynn, Westfall i Duskwood porozmawiaj z Adą Gelhardt. Wybierz hasło „As one candle is snuffed out, another is lit”, powołaj się na Romulusa i zgódź się na walkę. Gdy Ada się podda, porozmawiaj z nią ponownie, aby przyjąć i oddać zadanie.",
        source = "https://www.wowhead.com/forever/quest=95771/a-taste-of-darkness#comments",
        endpoints = {area = 10, x = 4.4, y = 28.4, name = "Ada Gelhardt"},
        pickupGuide = {
            {map = 1453, x = 49.6, y = 45.8, label = "map.darkness_romulus"},
            {map = 1453, x = 45.2, y = 43.6, label = "map.darkness_note"},
            {map = 1431, x = 4.4, y = 28.4, label = "map.darkness_ada"},
        },
    },
    [97045] = {description = "Po nauce jazdy hodowca pokazuje konie dostępne dla nowego jeźdźca. Wybór rumaka kończy jego pierwszą wizytę w stadninie."},
    [97170] = {description = "Randal Hunter uczy podstaw jazdy konnej. W okolicach Eastvale po lekcji można wybrać własnego wierzchowca."},
    [99127] = {description = "Jason nie widzi żadnych ryb przy swoich zestawach. Kontrola pułapek ma pokazać, czy za ciszę nad jeziorem odpowiada coś więcej niż pogoda."},
    [99128] = {description = "Mathers uważa, że murloki zakłóciły połowy na Crystal Lake. Potrzebuje pomocy na brzegu, po przeciwnej stronie łowiska."},
    [99129] = {description = "Jason wymienia Remy’ego jako osobę, która też miała dość murloków. W Goldshire można zapytać go o dalszy plan dla rybaków."},
    [99130] = {description = "Remy zamierza użyć przygotowanej przez siebie przynęty. Do pracy potrzebuje składników zbieranych z roślin i zwierząt Elwynn."},
    [99131] = {description = "Przynęta jest już przygotowana. Jason może odebrać ją później od Remy’ego, który uprzednio wyjaśni sposób użycia."},
    [99143] = {description = "Mathers próbuje wykorzystać to, czym interesują się murloki przy jeziorze. Drobiazgi z ich obozu mogą posłużyć jako przynęty."},
    [99206] = {description = "Randal przygotowuje jeźdźca z doświadczeniem do prowadzenia szybszego konia. Po szkoleniu będzie można obejrzeć opancerzone rumaki."},
    [99213] = {description = "Po zaawansowanej nauce otwiera się wybór opancerzonego konia. To ostatni krok wątku stadniny."},
    -- Darkshore
    [729] = {description = "Hollee miała pomagać Remtravelowi przy wykopaliskach, ale straciła z nim kontakt. Prosi o sprawdzenie, czy archeolog nadal pracuje na południu."},
    [731] = {description = "Remtravel chce obejrzeć kilka znalezisk na miejscu. Bez ochrony wędrówka przez stanowisko wykopaliskowe nie jest bezpieczna."},
    [741] = {description = "Tajemnicza skamielina wymaga drugiej opinii. Hollee kieruje ją do kierownika prac archeologicznych w Darnassus."},
    [942] = {description = "Greywhisker pamięta podobny okaz widziany w zbiorach krasnoludów. Flagongut w Menethil może porównać obie skamieliny."},
    [944] = {description = "Onu podejrzewa związek obcych kultystów z potężnym ostrzem tkwiącym w przybrzeżnych skałach. Zaklęta misa pozwala zrelacjonować mu odkrycie bez powrotu do gaju."},
    [945] = {description = "Kultyści otoczyli Therylune przy Master’s Glaive. Po wyprowadzeniu jej na bezpieczną drogę trzeba powiadomić siostrę przy świątyni Aessiny."},
    [947] = {description = "Barithras potrzebuje rzadkich grzybów do planowanej mikstury. Oba gatunki rosną razem tylko w jednej z jaskiń."},
    [948] = {description = "Prastary Onu dowiedział się o wyprawie do wodospadu. Zaprasza do Grove of the Ancients, by porozmawiać o miejscowym zagrożeniu."},
    [949] = {description = "Niejasne rytuały przy ostrzu przyciągają uwagę Onu. Odpowiedzi trzeba szukać między rzeczami pozostawionymi w obozie Twilight’s Hammer."},
    [950] = {description = "Tekst kultystów zaburza postrzeganie czytelnika. Z wydobytym fragmentem zapisków bezpieczniej wrócić do Onu po interpretację."},
    [951] = {description = "Skażony pergamin wygląda na dzieło dawnych elfów. Onu chce porównać go z innymi przedmiotami zachowanymi w ruinach Mathystra."},
    [952] = {description = "Fandral przekazuje wiadomość strażnikowi wiedzy w starym gaju Darkshore. To następny etap po misjach powiązanych z Oracle Tree."},
    [953] = {description = "Tysha chce odczytać wspomnienie miasta uwiecznione na dawnych tablicach. Z ruin można zabrać historię Ameth’Aran przed katastrofą i w jej trakcie."},
    [954] = {description = "Pośród demonów w ruinach Bashal’Aran widać niezwykły błękitny blask. Jego źródło może powiedzieć, co przetrwało z dawnej osady."},
    [955] = {description = "Asterion ukrył się w ruinach jako duch związany z dawnym zaklęciem. Kolczyki grelli mogą ujawnić, które z nich miały kontakt z pieczęcią."},
    [956] = {description = "Ślady prowadzą do strażnika przedmiotu utrzymującego Asteriona w więzieniu. Odzyskana pieczęć powinna najpierw trafić w ręce ducha."},
    [957] = {description = "Pieczęć wykuto magią jednego z Wysoko Urodzonych. Zniszczenie jej w pradawnym ogniu pozwoli zakończyć uwięzienie Asteriona."},
    [958] = {description = "Thundris prosi o narzędzia należące do dawnych mieszkańców Ameth’Aran. Ich ślady pomogą zbadać życie elfów sprzed zniszczenia miasta."},
    [960] = {description = "Wpis dialogowy opisuje Onu pogrążonego w medytacji. Dotyczy rozmowy z prastarym strażnikiem w jego gaju."},
    [961] = {description = "Wpis dialogowy opisuje Onu pogrążonego w medytacji. Dotyczy rozmowy z prastarym strażnikiem w jego gaju."},
    [963] = {description = "Cerellean nadal pamięta Anayę z czasów sprzed katastrofy Studni Wieczności. Uwolnienie jej ducha i oddanie medalionu kończy długie oczekiwanie."},
    [965] = {description = "Elissa prowadzi obronę Auberdine i utrzymuje obserwację wieży. Szczegóły ostatnich wydarzeń zna Balthule w pobliżu Althalaxx."},
    [966] = {description = "Balthule wykrył czarnoksiężników wokół wieży. Ich pergaminy mogą ujawnić pochodzenie kultu i plany związane z Althalaxx."},
    [967] = {description = "Rozpoznanie kultu wykracza poza możliwości małego posterunku. Balthule wysyła meldunek do paladyna Delgrena przy Maestra’s Post."},
    [968] = {description = "Po znalezieniu księgi nadal można odczytać jej tytuł. Gerrig w podziemiach Ironforge interesuje się opisaną w niej mocą."},
    [970] = {description = "List Balthule’a potwierdza, że działa Cult of the Dark Strand. Delgren chce dostać klejnot, który pomoże rozpoznać stosowane przez niego praktyki."},
    [973] = {description = "Po tropie klejnotu Delgren wskazuje czarnoksiężnika Ilkruda. Księga maga pozwoli poznać jego rolę w całym wątku."},
    [981] = {description = "Althalaxx nie stanowi już wcześniejszego zagrożenia po pokonaniu Athrikusa. Wynik wyprawy trzeba przekazać Delgrenowi w Ashenvale."},
    [982] = {description = "Gorbold szuka pojemników uratowanych z dwóch statków zatopionych na północnym wybrzeżu. Każda załoga przewoziła własną skrzynkę."},
    [983] = {description = "Wizbang testuje skrzynki pozwalające przesyłać głos na odległość. Pierwsze zlecenie dostarczasz do nadajnika przy plaży."},
    [984] = {description = "Ocaleni z wcześniejszego ataku nie pozwalają Terenthisowi zignorować wieści o kolejnych skażonych furbolgach. Prosi o ustalenie położenia ich obozu."},
    [985] = {description = "Rozpoznanie ujawniło zagrożenie ze strony Blackwoodów. Terenthis kieruje następną wyprawę na ich zwiadowców i szamanów."},
    [986] = {description = "Grimclaw zagubił swojego opiekuna, Volcora. Terenthis chce przygotować ochronne okrycie umożliwiające dotarcie do uwięzionego."},
    [993] = {description = "Po przygotowaniu płaszcza można poszukać Volcora w jaskini. Jego decyzja o drodze powrotnej zależy od tego, jaką pomoc zaproponujesz."},
    [994] = {description = "Volcor wybiera wymarsz wprost przeciw strażom. Trzeba osłaniać go aż do osiągnięcia drogi z dala od jaskini."},
    [995] = {description = "W alternatywnym wariancie Volcor spróbuje przejść niezauważony. O udanej ucieczce trzeba zawiadomić przyjaciół w Auberdine."},
    [1001] = {description = "Wizbang kieruje z pierwszej skrzynki do nadajnika położonego dalej na północy. Do kolejnej próby potrzebuje oczu morskich stworzeń."},
    [1002] = {description = "Po dostawie z morza Wizbang prosi o próbkę od nocnych drapieżników. Kły należy włożyć do kolejnej skrzynki w jego sieci."},
    [1003] = {description = "Ostatnia skrzynka stoi na południe od portu. Wizbang chce domknąć doświadczenie, wykorzystując próbki od starych niedźwiedzi."},
    [1138] = {description = "Gubber zachwala kraby pod każdą postacią. Szuka kogoś, kto przyniesie mu dobre kawałki z najbliższego wybrzeża."},
    [1140] = {description = "Dokumenty wiążą kult z uwięzionymi duszami Wysoko Urodzonych. Delgren wysyła cię, by uwolnić je w dwóch obozach satyrów."},
    [1141] = {description = "Łowienie ryb jest tradycją rodziny Blumpów. Gubber sprawdza, czy gość potrafi znaleźć gatunek występujący na wybrzeżu Darkshore."},
    [1143] = {description = "Dalsze ślady pozwalają zaatakować Athrikusa we własnej wieży. Balthule potrzebuje jego głowy na dowód, że kult stracił przywódcę."},
    [1167] = {description = "Delgren kieruje przed końcowym natarciem do człowieka, który stale obserwował Althalaxx. Od Balthule’a dowiesz się, kiedy można wejść do wieży."},
    [2078] = {description = "Gelkak potrzebuje odzyskać swojego mechanicznego pierwszego oficera. Złożony klucz uruchamia maszynę, ale zachowanie mechanizmu może zaskoczyć."},
    [2098] = {description = "Katastrofa rozdzieliła Gelkaka z jego załogą i kluczem. Części są rozproszone wśród istot, które zamieszkują wybrzeże."},
    [2118] = {description = "Tharnariun próbuje powstrzymać chorobę niedźwiedzi bez uśmiercania każdego z nich. Do testu leczenia potrzebuje żywego okazu."},
    [2138] = {description = "Próby uratowania chorych niedźwiedzi nie przyniosły skutku. Tharnariun chce ograniczyć dalsze rozprzestrzenianie choroby."},
    [2139] = {description = "Docierasz do samicy, która może przenosić zarazę na kolejne młode. Dla Tharnariuna jest to kosztowny finał ochrony lasu."},
    [3524] = {description = "Szczątki wielkiego stworzenia na plaży zainteresowały badaczkę Gwennyth. Kości mogą powiedzieć, co wypchnęło morskie zwierzę na brzeg."},
    [4681] = {description = "Znalezisko na brzegu było początkiem śledztwa. Na zachód od Auberdine Gwennyth chce sprawdzić również szkielet żółwia zachowany pod wodą."},
    [4722] = {description = "Szczątki żółwia przy brzegu dają Gwennyth pierwszy kolejny okaz do porównania z innymi znalezionymi na wybrzeżu."},
    [4723] = {description = "Rozmiar wyrzuconego na brzeg threshera wykracza poza zwykłe obserwacje z Darkshore. Kości powinny trafić do pracowni w Auberdine."},
    [4725] = {description = "Przy szczątkach żółwia przetrwał dawno porzucony wóz. Oznakowana skrzynia z jego ładunku dostarcza innego śladu niż kości."},
    [4727] = {description = "Murloki Greymist kręcą się obok żółwiego szkieletu na północnych plażach. Zdobycie próbki wymaga przejścia przez ich teren."},
    [4728] = {description = "Na piasku został porzucony wielki morski ssak. Stan jego szczątków sugeruje, że coś żerowało na nim także po wyrzuceniu na ląd."},
    [4730] = {description = "Inne szczątki są już częściowo zjedzone przez mieszkańców wybrzeża. Gwennyth może porównać resztę kości z wcześniejszymi okazami."},
    [4731] = {description = "Drugi ładunek widoczny przy żółwiu także ocalał w znakowanej skrzyni. Trafia do badań osobno od próbek zwierząt."},
    [4732] = {description = "Ten szkielet żółwia pochodzi z innego odcinka wybrzeża. Gwennyth dokumentuje odrębne miejsca wyrzucenia zwierząt na ląd."},
    [4733] = {description = "Kolejny okaz spoczywa przy skalistej zatoce, w pobliżu działalności kultystów. Stan kości pomaga związać znalezisko z resztą raportów."},
    [4740] = {description = "Murkdeep broni murloczych chat na południowym brzegu. Straż Auberdine wyznacza nagrodę za przywódcę grupy."},
    [4761] = {description = "Po oględzinach obozu Blackwoodów Thundris może ocenić, czy zachowanie furbolgów wynika ze skażenia. Sprawa przechodzi od straży do badacza."},
    [4762] = {description = "Thundris chce sprawdzić wodę, zanim wyciągnie wnioski o chorobie. Materialna próbka pochodzi z pierwszego wodospadu na Cliffspring River."},
    [4763] = {description = "Próbki potwierdzają potrzebę oczyszczenia obozu. Miska z księżycowej studni oraz miejscowe pożywienie pomogą przeprowadzić obrzęd."},
    [4811] = {description = "W górach za portem pojawił się czerwony kryształ, a zwierzęta w pobliżu zachowują się niespokojnie. Glynda prosi o pierwsze oględziny."},
    [4812] = {description = "Glynda podejrzewa, że woda z księżycowej studni ujawni więcej niż obserwacja z daleka. Z przygotowaną fiolką trzeba wrócić do kryształu."},
    [4813] = {description = "Woda pozwoliła dostrzec w środku ślady kości. Glynda musi poznać wynik, zanim straż podejmie dalsze badania."},
    [5321] = {description = "Kerlonian powinien dotrzeć do Liladris, ale w drodze ogarnia go sen. Potrzebuje towarzysza pilnującego go podczas marszu na południe."},
    [5713] = {description = "Aynasha została zaatakowana w czasie przewożenia meldunku. Osłona pozwoli jej przetrwać, a wieści o zdarzeniu trafiają do Maestra’s Post."},
    [6341] = {description = "Nessa chce porównać ryby z Rut’theran z połowami na innym brzegu. Pierwszą przesyłkę trzeba przekazać na lot u Vesprystusa."},
    [6342] = {description = "Próbki z Teldrassil przylatują hipogryfem do Auberdine. Laird ma ocenić różnice między gatunkami z obu wybrzeży."},
    [6343] = {description = "Laird odpowiada na pytania Nessy w liście. Raport wraca do wioski za morzem tym samym szlakiem, którym przyleciały próbki."},
    [87760] = {description = "Darnassus potwierdza, że nagi wpływają na zachowanie części zwierząt morskich. Różdżka ich poskramiaczki może wyjaśnić metodę."},
    [97894] = {description = "Borgus chce nawiązać kontakt z kupcem w Darkshore. Wskazuje drogę morską ze Stormwind do portu w Auberdine."},
    [97926] = {description = "Odpowiedź Alexstona wskazuje ograniczone zasoby ludzi Przymierza. Thundris powinien poznać ją, by wiedzieć, na jaką pomoc może liczyć."},
    [98013] = {description = "Nagi gromadzą siły w ruinach blisko gaju. Arbal wysyła cię przeciw ich oddziałom, zanim zdążą przejąć większą część okolicy."},
    [98025] = {description = "Wieści o czarnej sowie przy ruinach budzą niepokój straży. Za dowód spotkania z Jai’vhanel posłuży charakterystyczne pióro."},
    [98028] = {description = "Po pokonaniu Marinousa pozostała kula zmąconej wody. Onu ma ocenić, co zachowało się w niej z mocy żywiołaka."},
    [98042] = {description = "Wśród przedmiotów noszonych przez Twilight’s Hammer znajduje się osobliwe oko. Ktoś w Auberdine może rozpoznać to dziwne trofeum."},
    -- Zephras Isle
    [92454] = {description = "Dalia Windbreeze przyjmuje bon powitalny w Thendal Grove. Ten wpis dotyczy nagrody kolekcjonerskiej dla nowej postaci."},
    [92460] = {description = "Wieść o młodym przybyszu dociera do obrońców Thendal. Rorian the Dayseeker ma dla niego pierwsze zadania przy osadzie."},
    [92461] = {description = "Rorian musi pogodzić ochronę osady z równowagą gaju. Interwencję ogranicza do młodych vuldrenów, których przybyło zbyt wiele."},
    [92462] = {description = "Patrol natknął się na gniazda cirrusflies. Straż próbuje ograniczyć rój, zanim owady rozlezą się po gaju."},
    [92463] = {description = "Wybicie robotnic przyniosło tylko chwilową ulgę. Dopóki żyje królowa, gniazdo może odbudować liczebność."},
    [92464] = {description = "Po odejściu duchów, które opiekowały się Skyborne, w gaju budzą się niespokojne manifestacje. Yala bada, komu służy ten zamęt."},
    [92465] = {description = "Yala wiąże rozwścieczone duchy wiatru z działalnością Al’Aketh. Uderzenie ma objąć zarówno wrogie manifestacje, jak i ludzi kultu."},
    [92466] = {description = "Skyborne zawdzięczają wiele wiatrowi. Boro wprowadza młodego szamana na ścieżkę pozostałych żywiołów, zaczynając od ziemi i pieczęci Akira."},
    [92467] = {description = "Napój przygotowany przez Boro pozwala dostrzec ducha ziemi. Wyprawa na Rise of Spirits ma doprowadzić do prawdziwego spotkania z żywiołem."},
    [92468] = {description = "Kwarc otrzymany od ducha jest świadectwem zawartej więzi. Boro wykorzystuje go do przygotowania pierwszego totemu ziemi."},
    [92469] = {description = "Yala zostaje przy ognisku niepokojów, by rozprawić się z niedobitkami. Rorian powinien wiedzieć, że w sprawę wmieszał się Al’Aketh."},
    [92470] = {description = "Urs’anah przewodzi zwierzętom z pobliskiej jamy. Walka z matką i jej stadem jest próbą odwagi, o której miejscowi rozmawiali z Rorianem."},
    [92471] = {description = "Dotychczasowe zlecenia przygotowywały do wyjścia poza gaj. Aetheen of the Gales ocenia, czy można już powierzyć przybyszowi sprawy całej wyspy."},
    [92472] = {description = "Gaj był pierwszym miejscem, gdzie dało się zobaczyć skutki działalności Al’Aketh. Konstabl Aonda w Shen’dar zajmuje się zagrożeniem na większą skalę."},
    [92473] = {description = "Młode ursera zbliżają się do zabudowań coraz regularniej. Pazury są dowodem, że udało się ograniczyć zagrożenie przy południowo-zachodniej jamie."},
    [92474] = {description = "Skok z wieży strażniczej to miejscowy sposób na przećwiczenie Walk on Air. Technikę można tu sprawdzić, zanim trzeba będzie zaufać jej podczas wyprawy."},
    [92514] = {description = "Shen’dar jest pierwszym większym ośrodkiem za gajem. Windshaper poznaje tu Illayę oraz Coriellę, które wprowadzają go w sprawy osady."},
    [92515] = {description = "Prideclawy opanowały część dróg w górach. Straż potrzebuje dowodu, że populacja przy szlakach została ograniczona."},
    [92516] = {description = "Stado hipogryfów założyło teren lęgowy niedaleko domów. Problem obejmuje młode, agresywne osobniki broniące gniazd i matriarchę."},
    [92517] = {description = "Bennic ukrywa swoich ludzi w jaskini za wodospadem. Osłona, która kryje wejście przed patrolem, pozwala bandytom plądrować drogi Shen’dar."},
    [92528] = {description = "Przyjęty do grona wiernych bohater może rozejrzeć się po Falaath. Scena pokazuje, jak ludzie Akira mówią o swoich zamiarach przy rekrutach."},
    [92529] = {description = "Znak Akira ma wzbudzić zaufanie misjonarza Jasaan. Osłona jest częścią infiltracji, którą można odtworzyć u Sanii w razie utraty znaku."},
    [92544] = {description = "Malduko Cloudcrush wykorzystuje ruiny świątyni jako punkt wypadowy. Jego ochronę tworzą doświadczeni zbiry i ludzie dopiero przyjmowani do kultu."},
    [92550] = {description = "Aonda przechodzi do bezpośredniego ataku na Falaath. Celem są przywoływacze burz, żywa błyskawica i dowodzący nimi Cyclas."},
    [92551] = {description = "Między ruinami kultu leżą paczki wykradzione mieszkańcom Shen’dar. Ich odzyskanie pomaga osadzie przetrwać po odparciu Al’Aketh."},
    [92553] = {description = "Kłopoty na wzgórzach odbijają się na zapasach żywności. Kuchnia prosi o to, co wciąż można zdobyć w okolicy, czyli jaja i mięso striderów."},
    [92579] = {description = "Straż na razie zabezpieczyła osadę i pylon. Aonda wysyła meldunek o sytuacji do Valennii Stormfist w Valanaar."},
    [92701] = {description = "Straż na razie zabezpieczyła osadę i pylon. Aonda wysyła meldunek o sytuacji do Valennii Stormfist w Valanaar."},
    [92595] = {description = "Illaya przedstawia nowemu adeptowi Windshapers i ich więź z tradycją żywiołów. To wprowadzenie do jednej z dwóch odpowiedzi Skyborne na kryzys wyspy."},
    [92596] = {description = "Rathiril przyjmuje adepta High Order we własnym gronie. Rozmowa pokazuje środowisko magów, do którego bohater należy na początku wyprawy."},
    [92597] = {description = "Linie magiczne pod gajem dostarczają Skyborne energii. Zadanie ćwiczy odczytywanie ich w miejscu, gdzie przepływ można zaobserwować bezpośrednio."},
    [92598] = {description = "Skysight to dar dawnych sprzymierzeńców żywiołów. Adept korzysta z niego przy miejscu, gdzie ich moc gromadzi się w gaju."},
    [92640] = {description = "Valennia nie chce przyjąć walnej bitwy na warunkach kultu. Woli wykorzystać okazję do uderzenia w Shrine of Akir i przejąć inicjatywę."},
    [92642] = {description = "Uzdrawiacze podtrzymują natarcie Al’Aketh, gdy jego bojownicy nacierają na obrońców. Wyłączenie obu grup daje straży szansę ustabilizować front."},
    [92643] = {description = "Osoba wewnątrz kultu twierdzi, że zna właściwy cel jego przywódców. Spotkanie wyznaczono w domu poza Valanaar."},
    [92644] = {description = "Zdrajca kultu nie zdążył przekazać swoich informacji osobiście. Przy ciele został uszkodzony, świecący kryształ, który musi zobaczyć Talaanis."},
    [92645] = {description = "Belguilos zapewniła sobie przydomek Breaker jako dowódczyni szturmu. Jej śmierć ma załamać ofensywę w Gustberry."},
    [92646] = {description = "Lorthuna wycofała się do Rohashi Spires. Przeprawa przez portal łączy bohatera z Ayessą i Elaadrinem podczas konfrontacji z arcykapłanką."},
    [93835] = {description = "Lorthuna wycofała się do Rohashi Spires. Przeprawa przez portal łączy bohatera z Ayessą i Elaadrinem podczas konfrontacji z arcykapłanką."},
    [92679] = {description = "Alvarion jest ranny, a jego rodzina zmaga się z bandą wymuszającą daninę. Opowieść prowadzi do Aamelii i sadu Windfieldów."},
    [92682] = {description = "Aamelia ma jeszcze chwilę przed kolejną wizytą Ferauu. Bohater pomaga uratować zbiór stormapples i przegonić ludzi jego bandy."},
    [92683] = {description = "Pył motyli z pól to zasób, którego miejscowi szukają obok sadu. Zlecenie pokazuje, jak mieszkańcy żyją wśród niezwykłych stworzeń wyspy."},
    [92684] = {description = "Po słabych zbiorach stado galestriderów stanowi dodatkowe zagrożenie dla upraw. Mięso z agresywnych osobników uzupełni braki w spiżarni."},
    [92685] = {description = "Ludzie Ferauu założyli obozy wokół pól. Zakrwawione maski mają pokazać, że padła część bandy obserwującej gospodarstwo."},
    [92693] = {description = "Aamelia zamierza stawić Ferauu opór, kiedy wróci po daninę. Rozmowa z nią rozpoczyna obronę sadu."},
    [92698] = {description = "Zepsuty konstrukt usiłuje wyjaśnić własną funkcję. Aamelia może pomóc zrozumieć maszynę odkrytą w pobliżu sadu."},
    [92699] = {description = "Elaadrin stoi na czele magów High Order. Spotkanie w Valanaar łączy przybysza z ludźmi badającymi energetyczne podstawy życia na wyspie."},
    [92700] = {description = "Ayessa przewodzi Windshapers. Jej obowiązki obejmują odpowiedź na odejście duchów i ochronę tego, co duchy pozostawiły Skyborne."},
    [92703] = {description = "Po wydarzeniach w sadzie Aamelia prosi o wiadomość dla Alvariona. Ojciec dowie się bezpośrednio, jak poradziła sobie ich rodzina."},
    [92708] = {description = "Windshapers poczynili odkrycia podczas prób zrozumienia kryzysu. Ayessa wciąga nowego adepta w dalsze badania."},
    [92709] = {description = "Elaadrin wiąże nadzieje High Order z nowym pokoleniem swoich magów. Spotkanie otwiera ich część historii Valanaar."},
    [92727] = {description = "Fillion Flamebreeze zniknął podczas pracy w terenie. Poszukiwania łączą sprawę bezpieczeństwa uczonego z badaniem przepływu mocy."},
    [92741] = {description = "Talony shrieklingów mają trafić do Iaadarii. Zlecenie wiedzie w okolice Shadowgale, zwykle zamknięte dla niedoświadczonych wędrowców."},
    [92834] = {description = "Próba pokojowego kontaktu z Al’Aketh skończyła się fiaskiem. Magowie żądają teraz odpowiedzi, a amulety kultystów mają być świadectwem odwetu."},
    [92840] = {description = "Fillion miał zebrać pomiary na Overlook Standing Stones. Index Esoteria pozwala uzupełnić dane zapisane w formacjach windstone."},
    [92849] = {description = "Ślad pozostawiony przez uczonego wygląda na pozostałość po napaści. Przeszukanie pobliskiej groty może ujawnić, czy Fillion przeżył."},
    [92850] = {description = "Znaleziony uczony może wrócić o własnych siłach. Za ważniejszą uważa likwidację matriarchini, której stado założyło gniazdo blisko Valanaar."},
    [92860] = {description = "High Order próbował uniknąć otwartej wojny. Skala mobilizacji kultystów skłania magów do oficjalnego poparcia Valennii."},
    [92871] = {description = "Windshapers przekazują Valennii, że staną ramię w ramię ze strażą. Nadciągająca ofensywa wykracza poza możliwości pojedynczego zakonu."},
    [92880] = {description = "Obrona wieży przetrwała pierwszy szturm. Raport ma zapewnić Valanaar, że pozycję można utrzymać."},
    [92881] = {description = "Szturmy na obie wieże sugerują, że Al’Aketh interesuje się pylonami, które utrzymują wyspę. Talaanis chce połączyć relacje z obu miejsc."},
    [92947] = {description = "Niewielki oddział odwraca uwagę strażników świątyni. Valennia prowadzi główne siły pod osłoną ataku z flanki, a bohater robi przejście wśród obrońców."},
    [93036] = {description = "Sania występuje jako misjonarka, choć należy do Al’Aketh. Straż wykorzystuje jej działalność rekrutacyjną, żeby wprowadzić do kultu własnego człowieka."},
    [93065] = {description = "Peacekeepers zbierają się na drodze pod Valanaar. Valennia dowodzi wymarszem, a to spotkanie zamyka przygotowania do uderzenia."},
    [93089] = {description = "Po obronie wyspy Valennia dziękuje High Order i jego sojusznikom z Kirin Tor. Elaadrin poprowadzi kolejny etap kontaktów z Azeroth."},
    [93090] = {description = "Valennia uznaje pomoc Windshapers i Earthen Ring. Ayessa organizuje wyprawę z wyspy po rzeczach, które zatrzymały ją w Valanaar."},
    [93159] = {description = "Samotnik z Shadowgale od dawna nie odwiedzał osad. Zanim poprosi o pomoc, próbuje przypomnieć sobie, jak rozmawiać z gościem."},
    [93160] = {description = "Żołędzie Shadowgale są częścią zapasów samotnika. Ta wyprawa to jego prośba o drobną pomoc po latach samotnego życia."},
    [93161] = {description = "W ruinach Ban’aethal przetrwała rękojeść dawnego oręża. Ślad prowadzi do kogoś, kto potrafi odczytać pochodzenie artefaktu Skyborne."},
    [93165] = {description = "Kult zadał enklawie straty, za które miejscowi żądają zapłaty. Uszy Al’Aketh są makabrycznym dowodem wykonania zlecenia."},
    [93172] = {description = "W ruinach Shadowgale krążą duchy zwane Wind Hollows. Samotnik kieruje na miejsce, które dało początek opowieściom o nawiedzonym lesie."},
    [93317] = {description = "Windsong Crawlers żyją tylko w lokalnym jeziorze. Na ich ograniczony sezon połowu liczą mieszkańcy potrzebujący świeżego mięsa."},
    [93318] = {description = "Aonda wyznacza nagrodę za Vulgarę, wyjątkowo niebezpiecznego mieszkańca wzgórz. Głowę przyjmuje Danarii w imieniu Peacekeepers."},
    [93319] = {description = "Windstones zasilają codzienne urządzenia osady. Bandyci przejęli potrzebne mieszkańcom zapasy i kryją łup wśród własnych oddziałów."},
    [93320] = {description = "Kultyści zaatakowali wieżę w pobliżu pylonu. Posłany na miejsce bohater ma dołączyć do szczupłych sił dowodzonych przez Yoranę."},
    [93459] = {description = "Powtórne rozliczenie trofeów z Al’Aketh należy do zleceń odwetu w Shadowgale. W danych zachował się osobny wpis dla kolejnej dostawy."},
    [93461] = {description = "Nowy adept High Order melduje się w Shen’dar u Rathirila i Corielli. Dzięki nim poznaje osadę i swój zakon."},
    [93552] = {description = "Windstones przechowują skupioną moc wiatru. Mieszkańcy zbierają je w Thendal Grove, ponieważ od tego surowca zależy ich codzienność."},
    [93735] = {description = "Windshapers opiekowali się urządzeniami otrzymanymi od duchów. Riaani próbuje zrozumieć, dlaczego jeden z konstruktów przestał działać."},
    [93736] = {description = "Esencje Wind Hollows mogą wyjaśnić, co pozostało po dawnych patronach. Ayessa zbiera dowody w lesie, w którym wiatr przybrał wrogą formę."},
    [93737] = {description = "Riaani dopuszcza adepta do sprawy uszkodzonej maszyny. Jej części mogą pomóc ustalić, czy awaria była skutkiem ingerencji."},
    [93738] = {description = "Ślad prowadzi do Brightwisha z High Order. Ayessa musi rozstrzygnąć, co znaczy usunięcie podzespołów z urządzenia Windshapers."},
    [93740] = {description = "Ciała adeptów Windshapers znaleziono na wzgórzach. Amulety poległych Al’Aketh mają stanowić dowód odwetu za ich śmierć."},
    [93746] = {description = "Riaani oskarża Belathaana o ingerencję w pracę zakonu. Konfrontacja na drodze do Shrine of Akir pokazuje, jak daleko zaszedł spór między oboma stronnictwami."},
    [93836] = {description = "Muln przekazał wiedzę o władcach żywiołów. Gdy osłony Zephras upadają, Talaanis bierze pod uwagę bezpośrednie zagrożenie ze strony Al’Akira."},
    [93926] = {description = "Valennia chce dowiedzieć się, dlaczego kult obrał sobie wieżę za cel. Od Vaaniela ma otrzymać obraz wydarzeń na zachodnim posterunku."},
    [93927] = {description = "W rękach poległego Peacekeepera zostało zakrwawione pismo. Zawarta w nim prośba jest ostatnim świadectwem obrony posterunku."},
    [93948] = {description = "Odzyskany przy wieży sygnet nosi znak Shadowsongów. Powrót do Valanaar daje okazję, by osobiście przekazać go Talaanis."},
    [93949] = {description = "Sezon na skyhoppery zbiegł się ze skutkami działalności magów. Wśród zwykłych szkodników pojawiły się osobniki, które nabrały magicznych właściwości."},
    [93951] = {description = "Hipogryfy są kłopotem dla straży, ale ich puch cenią mieszkańcy. Zleceniodawca chce wykorzystać to, co można zebrać z pobliskich lęgowisk."},
    [93958] = {description = "Oddział Valennii przebił się do najgłębszej części Shrine of Akir. Niepokojąca cisza po walkach każe sprawdzić, co zastali wewnątrz."},
    [94369] = {description = "Ansirem ostrzegł przed potęgą władców żywiołów. Bez osłon, które skrywały Zephras, starszyzna musi przygotować się na odpowiedź Al’Akira."},
    [94411] = {description = "Windshapers traktują adeptów High Order przy kamieniach jako intruzów. Zlecenie pokazuje, jak rywalizacja o miejsca mocy przerodziła się w otwartą przemoc."},
    [94413] = {description = "High Order uważa świeżo odsłonięte linie za przedmiot własnych badań. Rywalizujący z nimi nowicjusze Windshapers znaleźli się na celowniku magów."},
    [94414] = {description = "Halaan pozwala spojrzeć swoim wzrokiem na odległy pylon. Kotwice są darem, którego rolę najłatwiej zrozumieć, oglądając ich skalę."},
    [94484] = {description = "Odosobniona grupa druidów zamilkła po wydarzeniach w Shadowgale. Elegael jest śladem prowadzącym do ludzi z leśnej groty."},
    [94485] = {description = "Lady’s Tear Moss jest składnikiem okładu dla rannych druidów. Elegael potrzebuje go, zanim będzie można wejść do ich kryjówki z pomocą."},
    [94486] = {description = "Pióra shrieklingów mają związać przygotowywany okład. W połączeniu z mchem pozwolą ratować druidów rannych podczas ataku."},
    [94487] = {description = "Kultyści zabrali pamiątki napadniętych druidów. Elegael prosi o ich odzyskanie, podczas gdy motyw napastników wciąż pozostaje niewyjaśniony."},
    [94488] = {description = "Elegael wyczuwa ślad prowadzący do dowódcy Haaliena. Konfrontacja może ujawnić, skąd Al’Aketh wiedział, jak zaskoczyć druidów."},
    [94489] = {description = "Okłady są gotowe do przeniesienia do Nightfang Den. Oprócz udzielenia pomocy rannym trzeba dowiedzieć się, co stało się z Jorelem."},
    [94490] = {description = "Zapis znaleziony przy naramienniku Haaliena przeżył walkę. Chociaż jest rozdarty, może wyjaśnić, z kim dowódca prowadził korespondencję."},
    [94491] = {description = "Pismo wskazuje na możliwego informatora w Valanaar. Lotheluum musi dostać ostrzeżenie o ataku na druidów i o zdradzie."},
    [94493] = {description = "Elegael spodziewał się posiłków po wysłaniu wieści do miasta. Spotkanie odsłania, jaki los spotkał ludzi z groty, kiedy pomoc się opóźniała."},
    [94568] = {description = "Śmierć dezertera nie zakończyła sprawy. Talaanis stara się odtworzyć zamiary kultu z informacji, które chciał przekazać przed śmiercią."},
    [94896] = {description = "Mieszkańcy uciekali z Ban’aethal, zostawiając domy i dobytek. Odzyskane rzeczy pomagają uchodźcom urządzić się po ucieczce."},
    [94897] = {description = "Resaan wrócił w stronę zrujnowanego Ban’aethal. Bliska mu osoba szuka pewności co do jego losu w miejscu, którego już sama nie odwiedzi."},
    [94898] = {description = "Dawny wariant zlecenia wiąże pojawienie się Wind Hollows z upadkiem osady. W danych oznaczono go jako tymczasowo wyłączony."},
    [94901] = {description = "Roboczy wpis w danych przewiduje zbieranie żab. Zachowany tekst nie zawiera rozwiniętej historii ani instrukcji rozpoczęcia."},
    [94902] = {description = "Roboczy wpis w danych dotyczy zbioru winogron z winnicy Valanaar. Brakuje w nim gotowego dialogu zleceniodawcy."},
    [94946] = {description = "Elaadrin pozostaje przy sprawach wyspy, a jego ludzie wyruszają pierwsi. Skycutter zabiera ich do Dalaranu, gdzie czeka Danaaris."},
    [95349] = {description = "Ayessa oddelegowuje kilku Windshapers do Azeroth. W Mulgore wysłannikami ma zaopiekować się Alaana Stormwalker z Earthen Ring."},
    [96996] = {description = "Jazda na galestriderach łączy współczesnych Skyborne z ich przodkami. Po szkoleniu adept wybiera pierwszego towarzysza podróży."},
    [97029] = {description = "Stare ostrze Skyborne trafia do Ealaane Nimbuswalker. Zna ona pochodzenie broni określanej mianem Eluvi’ana."},
    [97205] = {description = "Genn Fairweather uznaje, że przybysz jest gotów na naukę jazdy. Pierwsze szkolenie otwiera wybór własnego galestridera."},
    [98512] = {description = "Patrol dostrzegł ludzi kultu ukrywających się blisko domu na granicy wzgórz. Ich obecność odpowiada działaniom skrytej grupy zabójców."},
    [99203] = {description = "Drugi kurs u Genna przygotowuje jeźdźca do prowadzenia opancerzonego galestridera. Z dalszym szkoleniem wiąże się wybór takiego wierzchowca."},
    [99216] = {description = "Mistrz jazdy dopuszcza wyszkoloną postać do najszybszych opancerzonych striderów. Czeka wybór zwierzęcia na dłuższe wyprawy."},
    [99260] = {description = "Fillion wyjaśnia, że pomiary miały zapewnić bezpieczny przelot między Skywall a Azeroth. Elaadrin potrzebuje ich do wyliczenia kursu skycutterów."},
    -- Ashenvale
    [2] = {description = "Sharptalon należy do zwierząt, które Senani wyznaczyła na próbę łowiecką. Szpon hipogryfa jest trofeum z tej części łowów."},
    [23] = {description = "Łapa Ursangousa nosi charakterystyczny znak. Senani może po nim rozpoznać, że udane polowanie dotyczyło właśnie tego niedźwiedzia."},
    [24] = {description = "Shadumbra to wyjątkowo szybki nightsaber, którego tropi się w ramach łowów Senani. Po starciu do Splintertree wraca głowa zwierzęcia."},
    [25] = {description = "Zanieczyszczone żywiołaki i stanowisko przy jeziorze Mystral należą do jednego problemu. Horda chce zabezpieczyć okolicę przejścia w stronę Stonetalon."},
    [216] = {description = "Thistlefur zagrażają drodze do Zoram’gar. Karang uderza w ich wojowników i szamanów, żeby osłabić zdolność klanu do kolejnych napadów."},
    [247] = {description = "Senani zamyka próbę po rozliczeniu trofeów Sharptalona, Ursangousa i Shadumbry. Razem składają się na Ashenvale Hunt."},
    [824] = {description = "Earthen Ring bada skażenie żywiołów. Je’neu otrzymuje kulę, która może wyjaśnić niepokojące zachowanie wody w Ashenvale."},
    [908] = {description = "Zajęcie Moonshrine Ruins przez Twilight’s Hammer zaniepokoiło Je’neu. Rdzeń z zatopionych ruin może pomóc zrozumieć stosunek kultu do żywiołaków."},
    [909] = {description = "Po pokonaniu Aquanisa pozostaje kula wody. Je’neu ma ocenić, czy przedmiot był źródłem mocy barona."},
    [976] = {description = "Feero niesie Delgrenowi i straży wiadomości dotyczące Auberdine. Przejście przez las wymaga eskorty, bo kurier jedzie szlakiem narażonym na zasadzki."},
    [990] = {description = "Raene próbuje zatrzymać skażenie lasu wokół Astranaar. Wiadomość z Darkshore kieruje do jej ludzi kolejną osobę zdolną pomóc."},
    [991] = {description = "Teronis poszedł śladem przedmiotu, który mógłby zahamować skażenie. Raene traci z nim kontakt i prosi o odnalezienie przyjaciela."},
    [1007] = {description = "Nagi zaatakowały Talena, gdy przepływał nad zatopionym Zoramem. Przy ucieczce stracił figurkę, którą wcześniej wydobył z ruin."},
    [1008] = {description = "Zoram spoczywa pod wodą, ale na ruinach wyrosło nowe obozowisko Wrathtail. Astranaar wysyła pomoc przeciw nagom wychodzącym na północno-zachodni brzeg."},
    [1009] = {description = "W figurce kryje się dawny mechanizm. Talen podejrzewa, że kluczem będzie pierścień Zoram, który znalazł się u Ruuzel."},
    [1010] = {description = "Orendil sięga po leczniczy porost z Bathran’s Haunt. Odzyskanie go z ruin ma dać szansę choremu dziecku w Astranaar."},
    [1011] = {description = "Kayneth podejrzewa, że Forsaken używają okolicznych ruin i kurhanów do pracy nad zarazą. Próbka substancji pozwoli zbadać, co przynieśli."},
    [1012] = {description = "Zetknięcie z trucizną dało Kaynethowi wizję dotyczącą trzech druidów. Prosi o interwencję, zanim ich obłęd spowoduje dalsze szkody."},
    [1016] = {description = "Velene stosuje zaklęcie wróżebne na karwaszach żywiołaków. Odczyt może wskazać, kto odpowiada za ich skażenie."},
    [1017] = {description = "Velene wiąże skalę skażenia z nekromantą Sarilusem. Wyprawa w jego stronę ma przerwać działanie u źródła."},
    [1020] = {description = "Orendil przygotował lekarstwo ze zdobytych składników. Teraz trzeba dostarczyć je Pelturasowi, który opiekuje się chorą Relarą."},
    [1021] = {description = "Siostry Illiyany ruszyły po Gałąź Cenariusa odebraną przez satyrów. Długie milczenie skłania ją do wysłania pomocy za Anilią."},
    [1022] = {description = "W Howling Vale zachowała się księga Mel’Thandris. Melyria spodziewa się, że jej zapisy powiedzą coś o pojawieniu się worgenów."},
    [1023] = {description = "W rzeczach Teronisa zostaje dziennik. Odnalezienie powiązanego z nim klejnotu pozwoli Raene odtworzyć część jego badań."},
    [1024] = {description = "Notatki wskazują na dalszy trop i wiedzę potrzebną do jego podjęcia. Shael’dryn czeka przy północno-wschodnim moonwellu."},
    [1025] = {description = "Raene prosi o rozbicie oddziału Foulweald jeszcze przed wyprawą do moonwellu. Liczebność i struktura klanu wskazują na zagrożenie dla okolicy Astranaar."},
    [1026] = {description = "Shael’dryn rozpoznaje w notatkach dzieło Dartola. Pierwszą część laski skrywa miejsce, do którego potrzebny jest drewniany klucz."},
    [1027] = {description = "Druidzi z Dor’danil przechowali ostatni fragment laski. Odszukanie ich skrytki pozwoli ponownie połączyć rozdzielone części."},
    [1028] = {description = "Złożona laska wciąż utraciła dawną moc. Odpowiednia kaplica może odnowić czar, który Dartol kiedyś związał z narzędziem."},
    [1029] = {description = "Shael’dryn uważa przygotowania laski za zakończone. Raene może zdecydować, jak użyć jej w dalszym dochodzeniu."},
    [1030] = {description = "Laska pozwala przyjąć postać furbolga i porozmawiać z kimś spoza Astranaar. Raene chce poznać sprawę skażenia od jednego z nieskażonych członków plemienia."},
    [1031] = {description = "Ranna Anilia wskazuje dalszy szlak do satyra Geltharisa. Odebranie mu Gałęzi Cenariusa kończy wyprawę, z której jej siostry nie wróciły."},
    [1032] = {description = "Po stracie Anilii Illiyana żąda ukarania satyrów. Rogi staną się dowodem starć podjętych w odwecie."},
    [1033] = {description = "Pierwsze lekarstwo jedynie spowolniło chorobę Relary. Pelturas poszukuje silniejszego środka związanego z błogosławieństwem Elune."},
    [1034] = {description = "Po podaniu Łzy Elune dziewczynkę rzadziej męczą koszmary. Pelturas szuka gwiezdnego pyłu, aby wspomóc dalsze leczenie."},
    [1035] = {description = "Gorączka ustąpiła, ale Relara pozostaje osłabiona. Pelturas widzi kolejną szansę w kamieniu księżycowym, który trafił do Shadethicket Oracle."},
    [1037] = {description = "Velinde wcześniej walczyła ze skażeniem, z którym zmaga się teraz Melyria. Nocne elfy z Darnassus mogą wyjaśnić, co skłoniło kapłankę do wyjazdu."},
    [1038] = {description = "Thyn’tel oddaje klucz do rzeczy Velinde. Jej dziennik może ujawnić, co przydarzyło się kapłance po odejściu z Ashenvale."},
    [1039] = {description = "Ratchet oferowało kapłance przeprawę na drugi kontynent. Wpisy kapitanatu portu mogą wskazać statek i miejsce jej lądowania."},
    [1040] = {description = "Dizzywig odnalazł zapis podróży Velinde. Kolejny świadek jest w Booty Bay, gdzie kończył się rejs z Ratchet."},
    [1041] = {description = "Ruzzgot pamięta podróżną, która wysiadła w Booty Bay. Jej dalszą trasę można sprawdzić w zapisach Darkshire."},
    [1042] = {description = "Daltry nie znajduje zwykłego wpisu o pobycie kapłanki. Jonathan Carevin ma miejscową wiedzę, która może wyjaśnić związek jej zniknięcia z worgenami."},
    [1043] = {description = "Jonathan uznaje sprawę za część problemów Duskwood. Poszukiwania kosy prowadzą do miejsca, gdzie los Velinde splótł się z wilczymi stworzeniami."},
    [1044] = {description = "Darkshire przejmuje miejscową część sprawy worgenów. Śledczy wraca do Darnassus z wieściami o kapłance i jej wyprawie."},
    [1045] = {description = "Krolg oskarża nocne elfy o rozpętanie tragedii własnego ludu. Jednocześnie prosi ich wysłannika o pozbycie się Rana i jego straży."},
    [1046] = {description = "Po walce z Ranem można przedstawić Raene zarówno dowód zwycięstwa, jak i laskę, dzięki której doszło do rozmowy z Krolgiem."},
    [1054] = {description = "Thistlefur utworzyli skupisko oddziałów na północ od Astranaar. Raene wyznacza ich przywódcę Dala na cel ograniczonego uderzenia."},
    [1055] = {description = "Laska jest gotowa do pokazania Shael’dryn. Ten etap domyka pracę przy moonwellu po odzyskaniu mocy przedmiotu."},
    [1056] = {description = "Albagorm przebywa za przejściem Talondeep w Stonetalon. Posłaniec ma przekroczyć granicę lasu i dotrzeć do strażnika na szczycie."},
    [1070] = {description = "Kaela obserwuje dolinę prowadzącą do Windshear Crag. Z Ashenvale przychodzi wsparcie dla ludzi starających się powstrzymać zniszczenia w Stonetalon."},
    [1085] = {description = "Spustoszenia Venture Co. zbliżyły do siebie zwykle osobno działających obrońców. Kaela odsyła do Gaxima, który zna działania firmy z bliska."},
    [1134] = {description = "Napięcie z Hordą nie wyczerpuje problemów pogranicza. Straż Astranaar zleca wyprawę po jad pridewingów ze Stonetalon."},
    [1918] = {description = "Pokonany żywiołak pozostawił podejrzaną kulę wody. Mastok może po niej rozpoznać, czy zanieczyszczenie jeziora wymaga pomocy szamanów."},
    [4581] = {description = "Kayneth bada, co dzieje się w lasach i kurhanach. Shindrell wysyła do Forest Song własny raport o wybrzeżu i okolicach Astranaar."},
    [6383] = {description = "W Splintertree rozpoczyna się próba łowiecka Senani. W lesie czekają trzy wyjątkowe zwierzęta, z których każde daje osobny dowód zwycięstwa."},
    [6441] = {description = "Pixel podczas postoju w Ashenvale wypatruje towaru do dalszej podróży. Rogi miejscowych satyrów dają mu okazję do interesu."},
    [6442] = {description = "Marukai wysyła z Zoram’gar przeciw Wrathtailom. Nagi opanowały wybrzeże obok szczątków miasta zniszczonego przez Rozbicie."},
    [6462] = {description = "Podróżni z ludu Mitsuwy zginęli napadnięci przez Thistlefur. Ich święte amulety zostały u napastników i mają wrócić do trolli."},
    [6482] = {description = "Ruul trafił do klatki furbolgów, które wzięły jego niedźwiedzią postać za prawdziwe zwierzę. Po ucieczce Yama ma usłyszeć, że więzień ocalał."},
    [6503] = {description = "Zwiadowcy Silverwing wyszli z własnego posterunku w stronę terytorium Hordy. Kuray’bin chce przerwać ich rozpoznanie."},
    [6504] = {description = "Gurda ma porozrzucane strony instrukcji obsługi shreddera. Złożenie rozdziałów może przywrócić działający podręcznik obsługi maszyn drwali."},
    [6544] = {description = "Torek zbiera ludzi do szturmu na siedzibę Silverwing. Natarcie prowadzi do starcia z Duriel Moonfire, a Ertog czeka na wynik wyprawy."},
    [6545] = {description = "Wpis tej części Warsong Supplies dotyczy wiadomości od gońca. Meldunki pozwalają odtworzyć, gdzie trafiły zasoby posterunku."},
    [6546] = {description = "Ten meldunek przechodzi przez jednego z jeźdźców Warsong. Obieg informacji należy do wysiłku zebrania zaopatrzenia na pograniczu."},
    [6547] = {description = "Zwiadowca Warsong przekazuje część informacji potrzebnych przy zaopatrzeniu. W danych zachował się oddzielny wpis dla jego aktualizacji."},
    [6571] = {description = "Skład Warsong potrzebuje części do wyrębu, oleju, lin i dostawy toporów. Locke zbiera rozproszone materiały niezbędne drwalom i obrońcom posterunku."},
    [6581] = {description = "Brzeszczoty do wyrębu są jednym z brakujących zapasów Warsong. Ten wpis dotyczy pozyskania samej części w ramach większego zamówienia."},
    [6621] = {description = "Ustawienie sztandaru na kopcu wyzywa Foulweald do walki. Murgut ma odpowiedzieć osobiście, jeżeli obrońcy utrzymają znak Karanga."},
    [6641] = {description = "Muglash chce sprowokować nagi przy rytualnym palenisku. Zgaszenie ognia rozpoczyna obronę, której celem jest wywabienie Vorshy."},
    [79090] = {description = "Znak zdobyty na jeźdźcu Warsong dokumentuje udział w bitwie o Ashenvale. Wpis z wydarzenia PvP kieruje trofeum do Felore."},
    [79098] = {description = "Amulet Silverwing z pola bitwy ma trafić do Kazragore’a przy obozie Hordy. Rekord dotyczy rozliczenia udziału w wydarzeniu PvP."},
    [81768] = {description = "W zapisie misji Emerald Wardens satyry zajmują Satyrnaar po stronie Koszmaru. Pierwsze zlecenie ma rozproszyć ich zaklęcia i bojowników."},
    [81769] = {description = "W sennym odpowiedniku obozu Warsong strażnicy natrafili na mściwe drzewa. Ta misja osłabia ich pozycję w opanowanym przez Koszmar obozie."},
    [81770] = {description = "Forest Song w obrębie Koszmaru zajmuje pomiot smoków. Emerald Wardens proszą o ograniczenie zarówno młodych, jak i dojrzalszych napastników."},
    [81771] = {description = "Ellodar obserwuje smocze oddziały z mostu przy starej wieży. W zapisie tej misji jego meldunek ma wrócić do Hannalah."},
    [81772] = {description = "Mandoran prowadzi rozpoznanie satyrów przy rytualnym kręgu. Misja polega na wydostaniu jego wiadomości z koszmarnego Satyrnaar."},
    [81773] = {description = "Lanaria zbiera wiadomości o drzewach z koszmarnej wersji obozu Warsong. Zapis wysyła posłańca do wnętrza Kargathia Keep."},
    [81774] = {description = "Strażników interesuje maszyna odkryta przy kuźni warsztatów Warsong. Dreamengine ma wrócić z wyprawy do Koszmaru jako przedmiot badań."},
    [81775] = {description = "Namiot w sennym Satyrnaar kryje dokument dotyczący przepowiedni z Azshary. Zapis misji każe odebrać go satyrom."},
    [81776] = {description = "Jajo z ruin Forest Song przeszło oddziaływanie Snu. Strażnicy chcą zbadać, co stało się ze smoczym potomstwem w skażonym miejscu."},
    [81777] = {description = "Dreamroot jest rośliną zbieraną podczas wypraw do Koszmaru. Próbki mają dostarczyć Wardens informacji o wpływie skażenia na miejscową florę."},
    [81778] = {description = "Złotawy pył jest jednym z materiałów rozpoznanych podczas wypraw do snu. Misja dokumentuje jego pozyskiwanie dla strażników."},
    [81779] = {description = "Łuski zebrane w obrębie Koszmaru noszą ślady mocy snu. To inny ślad skażenia niż znalezione w ruinach jajo."},
    [81780] = {description = "Larsera zajmuje okolice centralnych ruin Forest Song po stronie Koszmaru. Strażnicy kierują wyprawę przeciw temu konkretnemu przeciwnikowi."},
    [81781] = {description = "Zalius broni miejsca u podstawy zigguratu w sennym Satyrnaar. Ten wpis dotyczy uderzenia w jednego z miejscowych dowódców."},
    [81782] = {description = "W koszmarnym obozie Warsong działa zniekształcona maszyna drwali. Misja stawia za cel zniszczenie Shreddera 9000 przy dźwigach."},
    [81783] = {description = "Alyssian został odcięty przy wieży w koszmarnej wersji obozu Warsong. Strażnicy chcą go ewakuować spod drewnianych zabudowań."},
    [81784] = {description = "W sennym Forest Song Doran utknął przy pawilonie oświetlonym przez księżyc. Zapis misji przewiduje wyprowadzenie go poza zagrożoną okolicę."},
    [81785] = {description = "Maseara znajduje się przy namiotach koszmarnego Satyrnaar. To osobne zadanie ratunkowe w zapisie operacji Emerald Wardens."},
    [86757] = {description = "Shandrina sądzi, że patrole orków utrudniają poruszanie się po wschodnim lesie. Prosi o broń zabraną oddziałom rozsianym między drzewami."},
    [98027] = {description = "Klejnot w kształcie półksiężyca jest śladem prowadzącym do Maliynn w Astranaar. To ona może wyjaśnić, do kogo należał."},
    [98252] = {description = "Va’xug wysyła Oko Kilrogga, żeby znaleźć bezpieczny szlak z wąwozu. Trzeba naprowadzić magicznego obserwatora na główną drogę, zanim jego właściciel podąży śladem."},
    [98417] = {description = "Maseara szuka wieści o Kurothelu i jego ostatnim tropie. Poszukiwania prowadzą od Forest Song w głąb obozów satyrów."},
    [98418] = {description = "Wieści Kurothela zazębiają się z doniesieniami o wilkopodobnych stworzeniach. Maseara chce najpierw uderzyć w satyrów kilku grup odpowiedzialnych za zagrożenie."},
    -- Orgrimmar
    [81] = {description = "Dran zamówił Ripple, a kupiec dołożył dodatkowe butelki do beczki. Dostawa kończy się w warsztacie Droffersów w Orgrimmarze."},
    [235] = {description = "Horda zachęca młodych poszukiwaczy przygód do odwiedzenia jej przyczółka w Ashenvale. W Splintertree Senani prowadzi miejscową próbę łowiecką."},
    [649] = {description = "Droffersowie chcą odzyskać dostawę cenionego Ripple. Najpierw trzeba omówić szczegóły odzysku z Maltonem w Orgrimmarze."},
    [650] = {description = "Malton wysyła po pomoc znawcę win i ich roczników. Gilveradin może rozpoznać Ripple wśród towarów, które trafiły w odludne Hinterlands."},
    [936] = {description = "Krąg Cenariona potrzebuje ludzi zdolnych pomóc przy jego sprawach w Kalimdorze. W Thunder Bluff przekazuje je Hamuul Runetotem."},
    [1018] = {description = "Hamuul kieruje apele Kręgu Cenariona do osób gotowych badać odległe części Kalimdoru. Rozmowa zaczyna się na Elder Rise w Thunder Bluff."},
    [1146] = {description = "Korran i Belgrom oceniają silithidy jako zagrożenie większe, niż początkowo zakładali. Meldunek do Moktara ma skoordynować odpowiedź Hordy w Thousand Needles."},
    [1431] = {description = "Sprawa jest dla przywódców Hordy delikatna. Wysłannik trafia do Keldrana, który ma omówić jej polityczne znaczenie."},
    [1432] = {description = "Keldran obawia się, że Przymierze błędnie odczyta działania Hordy w Kalimdorze. Takata w Desolace pokaże, co oddziały robią na miejscu."},
    [1436] = {description = "Takata przekazuje meldunek po walkach w Desolace. Keldran ma dowiedzieć się, jak idzie kampania prowadzona przez ludzi Wodza Wojennego."},
    [2950] = {description = "Nogg proponuje przerobienie pierścienia, który już trafił do bohatera. Za dodatkowy kruszec, agat i zapłatę podejmuje się poprawki."},
    [2981] = {description = "Belgrom wysyła do obozu Mojache, gdzie Rok Orhan mierzy się z ogrami Feralas. Rozmowa w Orgrimmarze otwiera tę część kampanii."},
    [3504] = {description = "Zapieczętowany list Belgroma kieruje do Ag’tora w Azsharze. Sprawa dotyczy zagrożenia, o którym dowódca woli mówić przez zaufanych posłańców."},
    [3506] = {description = "Magus Rimtori korzysta ze skupiającego moc kryształu. Ag’tor żąda odzyskania kontroli nad sytuacją przez zniszczenie urządzenia i pokonanie jego użytkowniczki."},
    [3507] = {description = "Po wydarzeniach w Azsharze Belgrom oczekuje meldunku w Orgrimmarze. Odprawa zamyka delegację rozpoczętą zapieczętowanym listem."},
    [4300] = {description = "Jes’rimon interesuje się szponami białych ravasaurów jako materiałem na ostrza. Hand of the Horde wykorzystuje w ten sposób trofea z Un’Goro."},
    [4494] = {description = "Silithidy pochłaniają zasoby, które znajdują na swojej drodze. Pestlezugg ma przebadać sprawę w Gadgetzan, z dala od rady w Orgrimmarze."},
    [4511] = {description = "Wyniki wyprawy pomogły przygotować Hordę na kolejny etap konfliktu. Bon do bankiera Karusa rozlicza pracę wykonaną przed nadejściem burzy."},
    [4941] = {description = "Wieści o Rendzie skłaniają Eitrigga do powrotu do historii dawnych klanów. Dopiero po wysłuchaniu jego rady bohater omawia sprawę z Thrallem."},
    [5726] = {description = "Thrall podejrzewa zdradę wewnątrz Hordy. Insygnia porucznika Burning Blade mogą dać mu drogę do ludzi, którzy przyznają się do kultu."},
    [5727] = {description = "Thrall każe sprawdzić, czy Neeru zaufa posiadaczowi insygniów. Podszycie się pod członka Burning Blade pozwoli zbadać jego reakcję."},
    [5729] = {description = "Podejrzenia wobec Neeru wystarczają, by zbliżyć do niego zaufanego bohatera. Thrall chce wykorzystać jego niepokój przed konfrontacją."},
    [5730] = {description = "Neeru traktuje posłańca jak własnego porucznika. Informacje zdobyte pod przykrywką trzeba dostarczyć Thrallowi, zanim kult zorientuje się w sprawie."},
    [6566] = {description = "Thrall dzieli się wiadomościami zza morza po wydarzeniach związanych z Rendem. Rozmowa stanowi wstęp do wysłania bohatera po pomoc Rexxara."},
    [6567] = {description = "Horda szuka pomocy swojego wędrownego czempiona. Trop Rexxara wiedzie trasą pomiędzy Stonetalon, Desolace i Feralas."},
    [7341] = {description = "W danych zachował się wpis transakcji nazwanej A Fair Trade. Brakuje rozwiniętej rozmowy opisującej jej warunki."},
    [7490] = {description = "Głowa Onyxii potwierdza śmierć matki Czarnego Stada. Thrall chce przyjąć trofeum w stolicy Hordy."},
    [7491] = {description = "Po oddaniu głowy Thrall kieruje do Runthaka w Valley of Strength. Uroczystość zamienia prywatne trofeum w wieść o zwycięstwie Hordy."},
    [7493] = {description = "Runthak przekazuje doświadczonemu leatherworkerowi sposób wykorzystania łusek Onyxii. Wykonany z nich płaszcz daje ochronę w walce z Nefarianem."},
    [7660] = {description = "Ten starszy wpis dotyczy wymiany wierzchowca w odmianie Arctic Wolf. Stanowi ślad programu wymiany dawnych wilków orków."},
    [7661] = {description = "Wariant wymiany dotyczy Red Wolfa. Rekord zachował odrębne rozliczenie dla tej odmiany wierzchowca."},
    [7783] = {description = "Po wyprawie do leża Nefariana jego głowa trafia do Thralla. Wódz może ogłosić zwycięstwo nad władcą Blackrock."},
    [7784] = {description = "Po rozmowie z Thrallem Saurfang przejmuje sprawę publicznego uczczenia zwycięstwa. Czeka na bohatera w Valley of Strength."},
    [7824] = {description = "Runecloth to najwyższa z podstawowych darowizn płótna w Orgrimmarze. Kwatermistrz uznaje dostawę jako wsparcie dla reprezentowanego ludu Hordy."},
    [7836] = {description = "Runecloth to najwyższa z podstawowych darowizn płótna w Orgrimmarze. Kwatermistrz uznaje dostawę jako wsparcie dla reprezentowanego ludu Hordy."},
    [7826] = {description = "Pierwsze darowizny wełny trafiają do miejskiego zbieracza płótna. Oddanie partii buduje relację z ludem, który wystawił kwatermistrza."},
    [7833] = {description = "Pierwsze darowizny wełny trafiają do miejskiego zbieracza płótna. Oddanie partii buduje relację z ludem, który wystawił kwatermistrza."},
    [7827] = {description = "Po podstawowych dostawach zbieracze w stolicy przyjmują jedwab. Miasto rozlicza wsparcie jako darowiznę dla konkretnej frakcji Hordy."},
    [7834] = {description = "Po podstawowych dostawach zbieracze w stolicy przyjmują jedwab. Miasto rozlicza wsparcie jako darowiznę dla konkretnej frakcji Hordy."},
    [7831] = {description = "Mageweave stanowi kolejną z wyznaczonych partii surowca dla stolicy. Osobni kwatermistrze rozliczają wkład dla własnych społeczności."},
    [7835] = {description = "Mageweave stanowi kolejną z wyznaczonych partii surowca dla stolicy. Osobni kwatermistrze rozliczają wkład dla własnych społeczności."},
    [7832] = {description = "Po dostawie początkowej można oddawać następne partie Runecloth. Kolejne wpłaty służą dalszemu budowaniu reputacji u miejskiego odbiorcy."},
    [7837] = {description = "Po dostawie początkowej można oddawać następne partie Runecloth. Kolejne wpłaty służą dalszemu budowaniu reputacji u miejskiego odbiorcy."},
    [7926] = {description = "Sprzedawcy i heroldowie rozsyłają bezpłatne bony z okazji przyjazdu Darkmoon Faire. Dopiero Gelvas na terenie jarmarku wymienia bon na bilet."},
    [8276] = {description = "Drżenia w Silithus wskazują, że zaniedbane zagrożenie zaczęło rosnąć. Wezwanie z Orgrimmaru prowadzi do Windcallera Proudhorn w Cenarion Hold."},
    [8367] = {description = "Warbringer rozlicza znaki z różnych pól bitew jako jedno odznaczenie za służbę Hordzie. Wariant Forever obejmuje także znaki Darkspear Islands."},
    [8388] = {description = "W danych zachował się dodatkowy wariant rozliczenia znaków honoru u przedstawicieli Hordy. Należy do tej samej rodziny zleceń za udział w walkach."},
    [8978] = {description = "Przyrząd pozwalający widzieć duchy jest gotowy. Dostarczenie go Mokvarowi pozwala przenieść poszukiwania jego dawnych towarzyszy na kolejny etap."},
    [8998] = {description = "Po sprawie Valthalaka rozmówca odsyła bohatera do Mokvara w Grommash Hold. W Orgrimmarze można zamknąć historię, która zaczęła się od oferty ulepszenia pancerza."},
    [8913] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Wildheart, rozpoczynając łańcuch wymiany pancerza."},
    [84155] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Wildheart, rozpoczynając łańcuch wymiany pancerza."},
    [8927] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Wildheart."},
    [84171] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Wildheart."},
    [9016] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Wildheart."},
    [84187] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Wildheart."},
    [9007] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Wildheart obejmuje nakrycie głowy i pancerz tułowia."},
    [84203] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Wildheart obejmuje nakrycie głowy i pancerz tułowia."},
    [8914] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Beaststalker, rozpoczynając łańcuch wymiany pancerza."},
    [84156] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Beaststalker, rozpoczynając łańcuch wymiany pancerza."},
    [8938] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Beaststalker."},
    [84172] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Beaststalker."},
    [9017] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Beaststalker."},
    [84188] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Beaststalker."},
    [9008] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Beaststalker obejmuje nakrycie głowy i pancerz tułowia."},
    [84204] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Beaststalker obejmuje nakrycie głowy i pancerz tułowia."},
    [8915] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Magister, rozpoczynając łańcuch wymiany pancerza."},
    [84157] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Magister, rozpoczynając łańcuch wymiany pancerza."},
    [8939] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Magister."},
    [84173] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Magister."},
    [9018] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Magister."},
    [84189] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Magister."},
    [9014] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Magister obejmuje nakrycie głowy i pancerz tułowia."},
    [84205] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Magister obejmuje nakrycie głowy i pancerz tułowia."},
    [8916] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Devout, rozpoczynając łańcuch wymiany pancerza."},
    [84158] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Devout, rozpoczynając łańcuch wymiany pancerza."},
    [8940] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Devout."},
    [84174] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Devout."},
    [9019] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Devout."},
    [84190] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Devout."},
    [9009] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Devout obejmuje nakrycie głowy i pancerz tułowia."},
    [84206] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Devout obejmuje nakrycie głowy i pancerz tułowia."},
    [8917] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Shadowcraft, rozpoczynając łańcuch wymiany pancerza."},
    [84159] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Shadowcraft, rozpoczynając łańcuch wymiany pancerza."},
    [8941] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Shadowcraft."},
    [84175] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Shadowcraft."},
    [9020] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Shadowcraft."},
    [84191] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Shadowcraft."},
    [9010] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Shadowcraft obejmuje nakrycie głowy i pancerz tułowia."},
    [84207] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Shadowcraft obejmuje nakrycie głowy i pancerz tułowia."},
    [8918] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Elements, rozpoczynając łańcuch wymiany pancerza."},
    [84160] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Elements, rozpoczynając łańcuch wymiany pancerza."},
    [8942] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Elements."},
    [84176] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Elements."},
    [8957] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Elements."},
    [84192] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Elements."},
    [9011] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Elements obejmuje nakrycie głowy i pancerz tułowia."},
    [84208] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Elements obejmuje nakrycie głowy i pancerz tułowia."},
    [8919] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Dreadmist, rozpoczynając łańcuch wymiany pancerza."},
    [84161] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Dreadmist, rozpoczynając łańcuch wymiany pancerza."},
    [8943] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Dreadmist."},
    [84177] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Dreadmist."},
    [9021] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Dreadmist."},
    [84193] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Dreadmist."},
    [9012] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Dreadmist obejmuje nakrycie głowy i pancerz tułowia."},
    [84209] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Dreadmist obejmuje nakrycie głowy i pancerz tułowia."},
    [8920] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Valor, rozpoczynając łańcuch wymiany pancerza."},
    [84162] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Valor, rozpoczynając łańcuch wymiany pancerza."},
    [8944] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Valor."},
    [84178] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Valor."},
    [9022] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Valor."},
    [84194] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Valor."},
    [9013] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Valor obejmuje nakrycie głowy i pancerz tułowia."},
    [84210] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Valor obejmuje nakrycie głowy i pancerz tułowia."},
    [97411] = {description = "Mokvar chce próbek jadu z Silithus i pomocy w swojej sprawie. W zamian ulepsza karwasze zestawu Lightforge, rozpoczynając łańcuch wymiany pancerza."},
    [97412] = {description = "Po pierwszym zleceniu Mokvar ma do bohatera zaufanie. Do wynagrodzenia za dalszą pomoc dochodzi wymiana pasa i rękawic zestawu Lightforge."},
    [97413] = {description = "Anthion zdradza, że jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Po rozmowie Mokvar ulepsza buty, nogawice i naramienniki zestawu Lightforge."},
    [97414] = {description = "Sprawa Mokvara i jego towarzyszy dobiega końca. Ostatnie ulepszenie zestawu Lightforge obejmuje nakrycie głowy i pancerz tułowia."},
    [91531] = {description = "Ag’tor chce, żeby Belgrom sam zobaczył dowód pokonania Rimtori. Głowa magini wędruje z Azshary do zleceniodawcy w Orgrimmarze."},
    [93739] = {description = "Nazgrel kieruje podróżą po przywódcach Hordy. Spotkania z Vol’jinem, Cairnem i Sylvanas pokazują, z jak różnych ludów Thrall zbudował sojusz."},
    [95350] = {description = "Earthen Ring pomógł Skyborne dotrzeć do Azeroth. Przedstawienie się Thralowi otwiera kontakty z Hordą, od której może zależeć ich dalsze bezpieczeństwo."},
    [95820] = {description = "Karolek z Kodohide utrzymuje kontakty z organizatorami zamówień rzemieślniczych. Wizyta w jego warsztacie włącza leatherworkera do miejscowej sieci dostaw."},
    [95821] = {description = "Karolek chce przygotować szyld dla warsztatu. Prosi o składniki, które doświadczony rzemieślnik może zdobyć z własnych zapasów."},
    [96994] = {description = "Po kursie jazdy można obejrzeć wilki trzymane przez orków. Ten etap kończy się wyborem pierwszego wierzchowca."},
    [97194] = {description = "Kildar rozpoczyna szkolenie jazdy na wilku. Po nim Ogunaro zajmuje się przekazaniem pierwszego zwierzęcia."},
    [97200] = {description = "Xar’ti szkoli przyszłych jeźdźców raptorów. Po pierwszym kursie Zjolnir pokazuje zwierzęta dostępne dla nowego jeźdźca."},
    [97242] = {description = "Yelmak uczy, że alchemik powinien rozpoznawać surowce wokół siebie. Kor’geld odbiera próbki roślin rosnących przy wodzie w Valley of Honor."},
    [97246] = {description = "Thatog martwi się, że Migi podczas zabawy zapomina o obiedzie. Borstan może przygotować posiłek do samodzielnego doręczenia chłopcu."},
    [97249] = {description = "Borstan znajduje sposób, by pogodzić gust Migiego z prośbą jego rodziców. Jedzenie trzeba odnieść za Grommash Hold, gdzie dzieci spędzają dzień."},
    [97275] = {description = "Whuut szybko uczy się alchemii, ale spieszy się z wnioskami. Próbka od Yelmaka ma dać mu lekcję cierpliwości przy warzeniu mikstur."},
    [97326] = {description = "Dzieci za Grommash Hold urządziły sobie własne miejsce zabaw. Thra chce wykorzystać gładkie kamienie, żeby zrobić też miejsce do odpoczynku."},
    [99201] = {description = "Xar’ti prowadzi dalsze szkolenie dla jeźdźców raptorów. Ukończenie kursu pozwala zgłosić się po opancerzone zwierzę do Zjolnira."},
    [99204] = {description = "Kildar dopuszcza do dalszej nauki jazdy na wilkach. Po zdaniu kursu wybór opancerzonego wierzchowca odbywa się u Ogunara."},
    [99215] = {description = "Wyszkolony jeździec ogląda opancerzone wilki. To etap wyboru szybszego wierzchowca po ostatniej lekcji Kildara."},
    -- Ironforge
    [637] = {description = "Sully nie wrócił z wojny, ale ocalał jego list. Odnaleziony przy szczątkach dokument powinien trafić do Sary."},
    [683] = {description = "Sara zwraca się do Magniego po otrzymaniu wiadomości od męża. Sprawa pojedynczej rodziny staje się prośbą o upamiętnienie ofiary wojny."},
    [686] = {description = "Magni chce zamówić pomnik, który uczci poległego krasnoluda. Z królewskim poleceniem wysyła bohatera do kamieniarza Marblestena."},
    [689] = {description = "Marblesten szuka kamienia z dawnych ziem Lordaeronu. Granit z Alterac ma posłużyć do wykonania pomnika zamówionego przez króla."},
    [700] = {description = "Kamieniarz otrzymał granit i może przystąpić do budowy. O wykonaniu królewskiego polecenia należy powiadomić Magniego."},
    [707] = {description = "Badacz z Loch Modan zgłasza znaleziska warte osobistej wizyty. Ironband prowadzi wykopaliska poza murami Ironforge."},
    [1019] = {description = "Krąg Cenariona odzywa się do śmiałków z Przymierza. Najważniejsze informacje o wyprawach w Kalimdorze przekazuje Fandral w Darnassus."},
    [1453] = {description = "Liga Odkrywców prowadzi interesy także na wyniszczonym zachodzie Kalimdoru. Kreldig w Desolace szuka pomocy do pracy poza utartymi szlakami."},
    [2041] = {description = "Gnomy zbierają pomoc przeciw siłom, które przejęły Gnomeregan. W Stormwind koordynuje część wysiłków Shoni."},
    [2439] = {description = "Liga Odkrywców uznaje dyski Norgannona za wyjątkowe znalezisko. Dinita w skarbcu rozlicza bon przyznany za przekazanie ich miniatury."},
    [2946] = {description = "Badacze sprawdzają, czy odczyt z Uldamanu łączy się z zapieczętowanym Uldum. Miniatura dysków może wejść w reakcję z urządzeniem przy bramie."},
    [2948] = {description = "Talvash może poprawić wykonanie wcześniej przyznanego pierścienia. Dostawa srebra, agatu i zapłaty pozwala mu rozpocząć pracę."},
    [2963] = {description = "Karnik widzi w dyskach powód, by zmienić dotychczasowe wyobrażenia o tytanach. W Hall of Explorers omawia, jak można wypróbować kolejny trop."},
    [2964] = {description = "Brama Uldum nadal pozostaje zamknięta. Historycy zapisują obiecujący kierunek dalszych badań i przekazują sprawę Magellasowi."},
    [2977] = {description = "Urządzenie przy bramie pozwala ponownie odzyskać dyski. Karnik powinien usłyszeć odpowiedź mechanizmu i wynik próby jego uruchomienia."},
    [3201] = {description = "Wiarygodność rogu została podważona przez Pebblebitty. Formalne potwierdzenie wyczynu ma rozstrzygnąć spór związany z dostępem przez przełęcz."},
    [3371] = {description = "Sprawa Doriusa dotyczy oddziału badaczy wysłanego do Searing Gorge. Wyprawa ma sprawdzić, co stało się z nimi po zniknięciu."},
    [3448] = {description = "Do Ironforge trafia sprawa magicznych ruin w Azsharze. Tymor bierze odpowiedzialność za badania wymagające wyprawy do Kalimdoru."},
    [3449] = {description = "Na ruinach pozostały cztery zestawy run. Tymor chce ich przerysów, by studiować treść napisów z dala od niebezpiecznego terenu."},
    [3450] = {description = "Tymor organizuje transport wyników z Azshary. Pomoc Xiggsa ma oszczędzić badaczowi drogę powrotną z dokumentami."},
    [3451] = {description = "Xiggs ustala sposób przejęcia przesyłki. Pistolet sygnałowy ma pozwolić wezwać transport we właściwym miejscu."},
    [3461] = {description = "Po wykonaniu kopii zestaw rysunkowy nadal należy do Tymora. Jego zwrot zamyka tę część badań ruin w Azsharze."},
    [3483] = {description = "Zachowany wariant zlecenia dotyczy użycia umówionego sygnału do odbioru wyników. Jest częścią transportu materiałów zebranych dla Tymora."},
    [3701] = {description = "Archesonus wysyła do ruin dawnego miasta Dark Iron. Pozostałości i relikty mają potwierdzić zapis królewskiego historyka."},
    [3702] = {description = "Królewski historyk opowiada o Thaurissanie i konflikcie krasnoludzkich klanów. Ta rozmowa tłumaczy, dlaczego jego miasto leży dziś w spustoszonych Burning Steppes."},
    [3790] = {description = "Fandralowi potrzeba wsparcia przy sprawach Kręgu Cenariona. Posłaniec z Ironforge powinien szukać arcydruida w Darnassus."},
    [4512] = {description = "Laris porównuje osobniki skażone na różne sposoby. Osobne słoje zapobiegają pomieszaniu dwóch charakterystycznych próbek śluzu."},
    [4513] = {description = "Kolejny pomiar Larisa wymaga możliwie czystych próbek. Mają dać punkt odniesienia dla wcześniejszych badań zanieczyszczonego śluzu."},
    [5090] = {description = "Przymierze zbiera ludzi do walki w krainie skażonej zarazą. Valorfist dowodzi siłami skupionymi w Chillwind Camp."},
    [6721] = {description = "Dazalar uczy, jak zdobyć zaufanie zwierzęcia i przyjąć je na towarzysza. Młody łowca rozpoczyna tę naukę w Dolanaar."},
    [7342] = {description = "Wpis z Ironforge zachował dawną ofertę skierowaną do użytkowników broni dystansowej. Jej tytuł jest żartobliwą odpowiedzią na ofertę A Fair Trade."},
    [7802] = {description = "Miejski zbieracz płótna zaczyna od dostawy wełny. Przyjęta partia buduje reputację u reprezentowanego przez niego ludu Przymierza."},
    [7807] = {description = "Miejski zbieracz płótna zaczyna od dostawy wełny. Przyjęta partia buduje reputację u reprezentowanego przez niego ludu Przymierza."},
    [7803] = {description = "Ironforge przyjmuje darowizny jedwabiu obok pospolitej wełny. Dostawa zasila rzemieślników społeczności wystawiającej kwatermistrza."},
    [7808] = {description = "Ironforge przyjmuje darowizny jedwabiu obok pospolitej wełny. Dostawa zasila rzemieślników społeczności wystawiającej kwatermistrza."},
    [7804] = {description = "Mageweave należy do kolejnych partii płótna zbieranych w mieście. Kwatermistrz uznaje je jako odrębny wkład dla własnego ludu."},
    [7809] = {description = "Mageweave należy do kolejnych partii płótna zbieranych w mieście. Kwatermistrz uznaje je jako odrębny wkład dla własnego ludu."},
    [7805] = {description = "Dostawa Runecloth kończy podstawowe prośby danego kwatermistrza. To ostatni z pojedynczych transportów przed dodatkowymi darowiznami."},
    [7811] = {description = "Dostawa Runecloth kończy podstawowe prośby danego kwatermistrza. To ostatni z pojedynczych transportów przed dodatkowymi darowiznami."},
    [7806] = {description = "Miejscowy zbieracz pozwala przekazywać kolejne partie Runecloth, by dalej budować reputację. Zadanie dotyczy dostaw po pierwszym oddaniu surowca."},
    [7812] = {description = "Miejscowy zbieracz pozwala przekazywać kolejne partie Runecloth, by dalej budować reputację. Zadanie dotyczy dostaw po pierwszym oddaniu surowca."},
    [7905] = {description = "Heroldowie zachęcają ludzi z Ironforge do wyprawy na Darkmoon Faire. Darmowy voucher ma wartość dopiero u Gelvasa w obozie jarmarku."},
    [8275] = {description = "Silithidy rozrastają się w południowo-zachodnim Kalimdorze. Wysłannicy Przymierza mają przyłączyć się do prac w cenarionickiej twierdzy."},
    [8371] = {description = "Przedstawiciel Przymierza uznaje udział na kilku polach bitew w ramach jednego zgłoszenia. Zlecenie obejmuje osobne znaki z każdego z nich."},
    [8385] = {description = "Starszy wariant rozliczenia udziału w walkach zachował się jako osobny wpis. Należy do tej samej rodziny dostaw znaków honoru."},
    [8977] = {description = "Urządzenie do wypatrywania duchów można już oddać Delianie. Przyrząd pozwala szukać wiadomości od jej dawnych towarzyszy."},
    [8997] = {description = "Po zakończeniu sprawy Valthalaka Deliana oczekuje wieści w Ironforge. Powrót do High Seat domyka wyprawę z jej punktu widzenia."},
    [8905] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Wildheart."},
    [84147] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Wildheart."},
    [8926] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Wildheart."},
    [84163] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Wildheart."},
    [8951] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Wildheart przeznaczone do wymiany."},
    [84179] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Wildheart przeznaczone do wymiany."},
    [8999] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Wildheart."},
    [84195] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Wildheart."},
    [8906] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Beaststalker."},
    [84148] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Beaststalker."},
    [8931] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Beaststalker."},
    [84164] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Beaststalker."},
    [8952] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Beaststalker przeznaczone do wymiany."},
    [84180] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Beaststalker przeznaczone do wymiany."},
    [9000] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Beaststalker."},
    [84196] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Beaststalker."},
    [8907] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Magister."},
    [84149] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Magister."},
    [8932] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Magister."},
    [84165] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Magister."},
    [8953] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Magister przeznaczone do wymiany."},
    [84181] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Magister przeznaczone do wymiany."},
    [9001] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Magister."},
    [84197] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Magister."},
    [8908] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Lightforge."},
    [84150] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Lightforge."},
    [8933] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Lightforge."},
    [84166] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Lightforge."},
    [8954] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Lightforge przeznaczone do wymiany."},
    [84182] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Lightforge przeznaczone do wymiany."},
    [9002] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Lightforge."},
    [84198] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Lightforge."},
    [8909] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Devout."},
    [84151] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Devout."},
    [8934] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Devout."},
    [84167] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Devout."},
    [8955] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Devout przeznaczone do wymiany."},
    [84183] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Devout przeznaczone do wymiany."},
    [9003] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Devout."},
    [84199] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Devout."},
    [8910] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Shadowcraft."},
    [84152] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Shadowcraft."},
    [8935] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Shadowcraft."},
    [84168] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Shadowcraft."},
    [8956] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Shadowcraft przeznaczone do wymiany."},
    [84184] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Shadowcraft przeznaczone do wymiany."},
    [9004] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Shadowcraft."},
    [84200] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Shadowcraft."},
    [8911] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Dreadmist."},
    [84153] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Dreadmist."},
    [8936] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Dreadmist."},
    [84169] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Dreadmist."},
    [8958] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Dreadmist przeznaczone do wymiany."},
    [84185] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Dreadmist przeznaczone do wymiany."},
    [9005] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Dreadmist."},
    [84201] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Dreadmist."},
    [8912] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Valor."},
    [84154] = {description = "Deliana potrzebuje próbek krwi z Winterspring i osoby gotowej włączyć się w jej sprawę. Pierwszą nagrodą jest ulepszenie karwaszy zestawu Valor."},
    [8937] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Valor."},
    [84170] = {description = "Deliana otrzymuje urządzenie potrzebne do poszukiwań. Rozliczenie tego etapu obejmuje wymianę pasa i rękawic zestawu Valor."},
    [8959] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Valor przeznaczone do wymiany."},
    [84186] = {description = "Anthion wyjawia, jak jego towarzysze rozdzielili amulet zawierający duszę Valthalaka. Do Deliany wraca także obuwie, nakrycie nóg i naramienniki zestawu Valor przeznaczone do wymiany."},
    [9006] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Valor."},
    [84202] = {description = "Deliana zachowała ostatnią część wynagrodzenia do czasu zakończenia sprawy Valthalaka. Wymienia nakrycie głowy i pancerz tułowia zestawu Valor."},
    [95799] = {description = "Dibbs sporządził przekład tekstów I’lalai. Karnik otrzymuje kopię, żeby Liga Odkrywców mogła zbadać własne wnioski o przeszłości trolli."},
    [95817] = {description = "Rotgath pracuje przy Great Forge i zna potrzeby miejscowych warsztatów. Od spotkania z nim zaczyna się ta część współpracy rzemieślników."},
    [95818] = {description = "Po wizycie u Rotgatha trzeba dostarczyć mu składniki zamówienia. Warsztat przy kuźni może załatwić pozostałą część przygotowań na miejscu."},
    [97263] = {description = "Przy skrzynce zostały paczki, które przegapiły właściwą dostawę. Jedną z przesyłek trzeba odnieść do Eldruna."},
    [97447] = {description = "Dla szamana Przymierza Deliana przygotowała wariant wymiany Bindings of the Elements. W zamian prosi o próbki krwi z Winterspring i pomoc w swojej sprawie."},
    [97448] = {description = "Urządzenie trafiło do Deliany, więc może wynagrodzić dalszą pomoc. Tym razem do wymiany idą pas i rękawice Elements."},
    [97449] = {description = "Anthion wyjawia, w jaki sposób podzielono amulet Valthalaka. Deliana łączy ten etap sprawy z ulepszeniem butów, nogawic i naramienników Elements."},
    [97450] = {description = "Po zakończeniu historii Valthalaka pozostają dwa ostatnie elementy ulepszanego zestawu szamana. Deliana przyjmuje nakrycie głowy i pancerz Elements."},
    [98300] = {description = "Pismo Howina ma trafić bezpośrednio do króla Magniego. Ten odcinek podróży przenosi sprawę spod opieki miejscowej straży na królewski dwór."},
    [98313] = {description = "Znalezisko z wykopalisk Whelgara budzi zainteresowanie ze względu na pochodzenie. Pakunek trafia do Karnika, który może przeprowadzić dokładniejsze badanie."},
    -- Stormwind City
    [212] = {description = "Angus Stern chce naśladować pomysł podpatrzony u innego kucharza. Udziec bazyliszka musi zostać schłodzony w szczególnych okolicznościach podczas wyprawy."},
    [332] = {description = "Gallinowie reklamują swoje miejskie wino przez darmowe próbki. Bon jest zaproszeniem do odwiedzenia Suzetty w ich winiarni."},
    [333] = {description = "Sprzedaż u Harlana wzrosła na tyle, że potrzebuje więcej materiału. Rema Schneider dostaje zamówienie dla rozwijającego się sklepu."},
    [334] = {description = "Thurman praktykuje w warsztacie Larsonów. Rema wysyła mu zestaw do szycia, którego potrzebuje podczas nauki w dzielnicy magów."},
    [335] = {description = "Lord Wishock wznieca sprzeciw wobec czarnoksiężników. Zardeth przygotowuje podstęp i zleca zdobycie nietypowych składników z Duskwood i Wetlands."},
    [336] = {description = "Zardeth wykorzystuje upodobanie Wishocka do trunków. Przekazanie przygotowanego piwa ma uciszyć człowieka, który występuje przeciw jego środowisku."},
    [343] = {description = "Brat Kristoff przygotowuje przemowę i szuka pracy krasnoludzkiego badacza o żelazie. Milton może pomóc odszukać odpowiedni tom."},
    [344] = {description = "Milton zna książkę Blaggona o naprężeniach żelaza. Egzemplarza należy szukać u kopisty Paxtona w Northshire."},
    [345] = {description = "Paxton robi własny atrament do kopiowania ksiąg. Do dokończenia pracy potrzebuje rudy, którą wydobywa się koło Lakeshire."},
    [346] = {description = "Kopia została ukończona i Paxton może oddać oryginał. Metaloznawczy tom wraca do Kristoffa na Cathedral Square."},
    [347] = {description = "Rethban Iron interesuje Paxtona z uwagi na właściwości pigmentu. Ruda nazwana od nazwiska odkrywcy przyda mu się w pracowni rękopisów."},
    [350] = {description = "Powiązanie Marzona z Defias prowadzi śledztwo w stronę Lescovara. Elling Trias ma własne kontakty, które mogą pomóc po śmierci ludzi VanCleefa."},
    [353] = {description = "Stare kontakty ze Stormpike’ami pozwalają dostarczyć zamówienie do Loch Modan. Odbiorcą jest górski strażnik z tego krasnoludzkiego rodu."},
    [373] = {description = "Przy VanCleefie został list, którego nigdy nie wysłano. Jego adresat jest dawnym współpracownikiem budowniczych odbudowujących Stormwind."},
    [389] = {description = "Baros znał VanCleefa jako członka gildii kamieniarzy. Po rozmowie kieruje do strażnika więzienia, który może opowiedzieć o losie Bazila Thredda."},
    [392] = {description = "Thredd przez długi czas pozostawał bez kontaktu z miastem. Nieoczekiwana wizyta jest na tyle podejrzana, że naczelnik sporządza opis gościa."},
    [393] = {description = "Baros nie potrafi sam rozpoznać człowieka z opisu. Shaw i jego wywiad potrafią powiązać takie szczegóły z ludźmi działającymi w Stormwind."},
    [394] = {description = "Sprawę Lescovara można zamknąć po zasadzce w ogrodzie. Shaw powinien usłyszeć, jak udaremniono działania lorda i jego kontaktu."},
    [395] = {description = "Baros chce sporządzić oficjalne podsumowanie ustaleń o Defias. W rozmowie można połączyć wyniki śledztwa z losem dawnej gildii."},
    [396] = {description = "Raport trafia na dwór, bo sprawa Defias dotyczy bezpieczeństwa stolicy. Bohater ma osobiście przedstawić to, co ustalił Baros."},
    [397] = {description = "Zardeth otrzymał wieści, że przynęta wypaliła. Zggi rozlicza pomoc udzieloną stormwindzkim czarnoksiężnikom."},
    [399] = {description = "Kompas przypomina Barosowi życie sprzed pracy przy odbudowie stolicy. Przedmiotu szuka się w rodzinnym domu w Westfall."},
    [434] = {description = "Trias chce dowodu na zmowę Lescovara z Marzonem. Gdy obaj spotkają się w ogrodzie i zdradzą swój plan, można wkroczyć."},
    [538] = {description = "Milton chce poszerzyć zbiór o księgi z upadłego Alterac. Dibbs w Southshore ma wiedzę potrzebną do rozpoczęcia poszukiwań."},
    [542] = {description = "Dibbs zatrzymuje się nad osobną sprawą księgi o Gri’leku. Tomy z Alterac należy zanieść Miltonowi, który czeka na nie w stolicy."},
    [543] = {description = "Tiara jest dawną własnością Perenolde’ów, którzy władali Alterac. Ridgewell chce odzyskać rodową pamiątkę pozostałą po obaleniu ich rządów."},
    [579] = {description = "W danych zachował się osobny wpis związany z biblioteką Stormwind. Brakuje w nim rozwiniętej rozmowy o zleceniu."},
    [690] = {description = "Malin prowadzi swoje sprawy przez współpracowników w terenie. Skuerto przyjmuje wysłannika w Refuge Pointe, skąd Przymierze działa w Arathi."},
    [1015] = {description = "Ogłoszenie kieruje pomoc do Fandrala w Cenarion Enclave. Krąg szuka ludzi do kolejnych wypraw badawczych w Kalimdorze."},
    [1097] = {description = "Grimand Elmore potrzebuje posłańca do zlecenia powiązanego ze Stormpike’ami. Rzemieślnik omawia szczegóły w warsztacie w Stormwind."},
    [1241] = {description = "Wysłannik na spotkanie z Jainą nigdy nie przybył do Theramore. Podejrzewany tok wydarzeń skłania śledczych do skontaktowania się z Jorgenem."},
    [1242] = {description = "Jorgen nie chce wyjawiać sprawy głośno. Zapieczętowana wiadomość do Triasa jest próbą wykorzystania dawnej sieci kontaktów."},
    [1243] = {description = "Trias rozpoczyna dochodzenie od śladu w Duskwood. Backus ma sprawdzić, czy miejscowa aktywność Defias wiąże się z zaginięciem."},
    [1244] = {description = "Backus wie, gdzie szukać dokumentacji pobytu Defias. Docket może zawierać dowody na przygotowanie porwania lub informacje o uczestnikach."},
    [1245] = {description = "Zapisy Defias wyglądają na zbyt szczegółowe, by uznać je za fałszywy trop. Backus odsyła je do Triasa, który zna szerszy kontekst śledztwa."},
    [1246] = {description = "Trias kojarzy spotkanie w Duskwood z człowiekiem o przydomku Fist. Rozmowa z Dashelem może rozjaśnić nieczytelne fragmenty dokumentu."},
    [1247] = {description = "Dashel przyznaje, że zna okoliczności spotkania w Addle’s Stead. Szczegóły trzeba przekazać Triasowi do połączenia z wcześniejszymi dowodami."},
    [1248] = {description = "Trias kieruje dalej do dawnego współpracownika, który osiadł w Menethil. Wzmianka o jego nazwisku ma wystarczyć, by Mikhail podjął rozmowę."},
    [1249] = {description = "Mikhail wskazuje Tapoke Jahna jako człowieka znającego sprawę. Trzeba go schwytać, zanim będzie mógł uciec współpracownikom śledczego."},
    [1250] = {description = "Tapoke przyznaje, że zniknięcie dotyczy samego króla. Mikhail dostaje wiadomość, która zmienia wagę całego dochodzenia."},
    [1264] = {description = "Ludzie Theramore rozchodzą się po odebraniu żołdu. Samaul ma pomóc znaleźć wojskowego związanego z tropem z Menethil."},
    [1265] = {description = "Samaul rozpoznaje nazwisko Hendela i wskazuje jego placówkę. Poszukiwania prowadzą do Sentry Point."},
    [1266] = {description = "Posterunek zawęża poszukiwania do straży działającej na zachód od niego. Hendel przebywa przy zwiadowcach Theramore."},
    [1267] = {description = "Dochodzenie wciąga bezpośrednio Jainę. Po konfrontacji z Hendelem można jej przekazać, dokąd doprowadziły ustalenia ludzi Stormwind."},
    [1274] = {description = "Biskup DeLavey nie może zwrócić się publicznie w sprawie zaginionego wysłannika. Spotkanie z nim rozpoczyna prowadzone po cichu śledztwo."},
    [1301] = {description = "Angus wspomina dawnego mistrza kuchni i oberżystę Jamesa Hyala. Vincent może przekazać wiadomości o rodzinie i o tym, gdzie kończy się jego trop."},
    [1324] = {description = "Hendel reaguje na zarzut współpracy z Defias przemocą. Trzeba go obezwładnić, żeby potwierdzić trop i doprowadzić do przesłuchania."},
    [1363] = {description = "Mazen zajmuje się zbiorami Akademii Sztuk i Nauk Tajemnych. Dellis zna dalsze instrukcje w sprawie dokumentów z jej biblioteki."},
    [1364] = {description = "Praca Khadgara dotyczy zbieżności wymiarów. Dellis chce, by egzemplarz dotarł do badaczy w Nethergarde."},
    [1447] = {description = "Dashel próbuje zastraszyć człowieka przysłanego przez Triasa. Obniżenie jego gotowości do walki pozwala wrócić do pytań o spotkanie Defias."},
    [1448] = {description = "Brohann od dawna interesuje się Zatopioną Świątynią. Wysyła kogoś terenowo sprawniejszego na poszukiwania budowli w Swamp of Sorrows."},
    [1449] = {description = "Próba obejrzenia świątyni z powietrza nie wystarczyła Brohannowi. Zwraca się do Wildhammerów i ich przywódcy na Aerie Peak."},
    [1477] = {description = "Nethergarde prowadzi badania istotne dla poznania Mrocznego Portalu. Sorigal przyjmuje pomoc w dostawie potrzebnej uczonym."},
    [2745] = {description = "Śledztwo przeciw Lescovarowi wymaga działania wewnątrz zamku. Tyrion ma sposób, by dostać się blisko lorda w wybranym momencie."},
    [2746] = {description = "Tyrion nie zdążył zgromadzić rzeczy potrzebnych do szybszego wykonania planu. Jedwab i jabłka Clary są częścią przygotowań w zamku."},
    [3765] = {description = "Wieści o skażeniu wybrzeża Kalimdoru docierają aż do Stormwind. Gershala przyjmuje pomoc w Auberdine, skąd można zbadać sprawę na miejscu."},
    [3787] = {description = "Badania przyciągają uwagę Quintisa Jonespyre’a z Feathermoon. Uczony chce omówić je z osobą, która wcześniej zbierała dla nich dane."},
    [3789] = {description = "Darnassus potrzebuje wsparcia dla badań Kręgu Cenariona. Stormwind kieruje zainteresowanych do Fandrala."},
    [5048] = {description = "Janice przygotowała paczkę dla Emmy jeszcze w Felstone Field. W Stormwind trzeba ustalić, czy znana mieszkańcom starsza kobieta jest jej krewną."},
    [5066] = {description = "Heroldowie Stormwind wzywają do zajęcia się zarazą. Valorfist organizuje działania z twierdzy Chillwind."},
    [6182] = {description = "Nathanos Marris był pierwszym człowiekiem przyjętym w szeregi ranger lordów. Shaw może opowiedzieć, dlaczego jego obecny los zainteresował Stormwind."},
    [6183] = {description = "Niemal cały zespół wysłany w sprawie Marrisa zginął. Shaw chce uczcić poległych przed podjęciem dalszego ryzyka."},
    [6186] = {description = "Wieści o Blightcallerze budzą przerażenie u ludzi, którzy wiedzą, kim był Marris. Bolvar musi dostać potwierdzenie wyniku dochodzenia."},
    [6402] = {description = "Windsor umówił się przed bramą miasta. Squire Rowe ma sprowadzić marszałka, gdy zjawi się osoba, która pomoże mu przy wejściu."},
    [6403] = {description = "Windsor wraca, by publicznie zmierzyć się ze sprawą, którą badał. Eskorta prowadzi przez miasto prosto na dwór."},
    [6501] = {description = "Fragment Oka Smoka utracił moc. Trzeba znaleźć kogoś, kto zna magię tego artefaktu i umie mu ją przywrócić."},
    [7495] = {description = "Głowa Onyxii po wyprawie trafia do Bolvara. Rozpoczyna się publiczne uczczenie pokonania matki Czarnego Stada."},
    [7496] = {description = "Major Mattingly zajmuje się ogłoszeniem zwycięstwa. Czeka na zdobywcę głowy Onyxii w Valley of Heroes."},
    [7497] = {description = "Po uczczeniu zwycięstwa doświadczony leatherworker może poznać sposób użycia łusek Onyxii. Wykonany z nich płaszcz daje ochronę w walce z Czarnym Stadem."},
    [7781] = {description = "Nefarian poległ na szczycie Blackrock. Głowa ma trafić do Bolvara, żeby wieść o zwycięstwie dotarła do stolicy Przymierza."},
    [7782] = {description = "Bolvar kieruje zwycięzcę do Afrasiabiego przy wjeździe do Stormwind. Tam dokonuje się publiczne rozliczenie trofeum po Nefarianie."},
    [7791] = {description = "Stormwind przyjmuje wełnę dla swoich warsztatów. To początek dostaw płótna wymienianych na uznanie w mieście."},
    [7793] = {description = "Miejski kwatermistrz zbiera jedwab na potrzeby rzemieślników. Jest to osobna darowizna po prostszych materiałach."},
    [7794] = {description = "Mageweave stanowi kolejny stopień dostaw dla miasta. Przyjęta partia zwiększa uznanie mieszkańców Stormwind."},
    [7795] = {description = "Podstawowy etap zbiórki płótna kończy dostawa Runecloth. Kwatermistrz może później przyjmować dodatkowe partie."},
    [7796] = {description = "Po początkowej darowiźnie Runecloth wciąż jest potrzebne miastu. Kolejne partie pozwalają dalej podnosić reputację."},
    [84377] = {description = "Głowa Dal’renda jest dowodem uderzenia w Mroczną Hordę. Shaw przyjmuje trofeum w Stormwind na potrzeby rozliczenia wyprawy."},
    [93963] = {description = "Emerson wskazuje Skyborne kolejne miejsca spotkań z przywódcami Przymierza. Podróż pokazuje, jakie ludy tworzą ich nowy sojusz."},
    [94947] = {description = "Przybysze z Zephras przechodzą przez portal do Stormwind. Bolvar reprezentuje Przymierze podczas pierwszego spotkania w stolicy."},
    [95065] = {description = "Gilbert Gray znalazł dobre miejsce do wędkowania w porcie. Zabrakło mu podstawowej przynęty w chwili, gdy zaczęły brać ryby."},
    [95264] = {description = "Sprawę trzeba ujawnić bezpośrednio Shawowi, nim wieści zaczną krążyć po mieście. Rozmówca prosi o dyskrecję podczas powrotu do Stormwind."},
    [97220] = {description = "Niedobór tragarzy utrudnia rozładunek przesyłek. Philmor potrzebuje pomocy z jedną z nich, kierowaną do zaplecza sklepu Triasa."},
    [97222] = {description = "Ładunek już dotarł do sklepu. Ostatni krok polega na zostawieniu go na piętrze przy właściwych drzwiach."},
    [97234] = {description = "Pakunek z lekturą ma trafić do biblioteki Stormwind. Zlecenie łączy rozmowę o miejskich podaniach z miejscem, gdzie przechowuje się księgi."},
    [97237] = {description = "Roy ma wykaz czytadeł, które według inwentarza są na miejscu. Trzeba je wyszukać na półkach przed powrotem do Parku."},
    [97883] = {description = "Po potwierdzeniu pokonania Renda jego głowa trafia do Mattingly’ego przy bramie. Wojsko ma obwieścić zwycięstwo mieszkańcom."},
    [97914] = {description = "Thundris wysyła list z Auberdine do dawnego budowniczego Stormwind. Rejs pozwala przenieść miejscową sprawę do ludzi, którzy mogą zająć się nią w stolicy."},
    [98190] = {description = "Statuetka Menethilów ma trafić do kogoś uprawnionego do zajęcia się królewską pamiątką. Bolvar przyjmuje ją w Stormwind Keep."},
    [98191] = {description = "Bolvar pamięta religijność Terenasa. Z pamiątką odsyła do lorda Graysona w katedrze, gdzie może ona zostać właściwie uhonorowana."},
    [98219] = {description = "Po dostarczeniu statuetki pojawia się osobista prośba o spotkanie z Farrenem. Porucznik czeka w Southshore."},
    [99435] = {description = "W tym wariancie Windsor wyruszył już w stronę zamku. Należy dołączyć do marszałka podczas tej samej eskorty przez Stormwind."},
    -- Dun Morogh
    [170] = {description = "Niedawny atak troggów osłabił obronę Coldridge. Balir chce zatrzymać kolejne oddziały Rockjaw, zanim będą mogły ruszyć w stronę mieszkańców doliny."},
    [179] = {description = "Sten organizuje pierwsze wyposażenie dla ludzi przybywających do Anvilmar. W zamian prosi o mięso z wilków grasujących na mrozie."},
    [182] = {description = "Grelin i Senir badają w różnych częściach Dun Morogh zagrożenie ze strony Frostmane. Młode trolle z pobliskiej jaskini to pierwsza część wyprawy Grelina."},
    [183] = {description = "Talin uważa, że w Coldridge wyrosło zbyt wiele dzików. Proste polowanie pomaga dolinie i daje przybyszowi pierwszą okazję do starcia."},
    [218] = {description = "Frostmane zabrali dziennik Grelina do swojej jaskini. Trop prowadzi do Grik’nira, który ma opracowanie krasnoludzkiego zwiadowcy."},
    [233] = {description = "Pakiet listów przeszedł przez Anvilmar, ale jego odbiorca czeka w terenie. Talin jest pierwszym przystankiem na trasie poczty z Coldridge."},
    [234] = {description = "Po dotarciu do Talina pozostaje list dla Grelina. Krasnolud czeka na wiadomości w obozie przy południowo-wschodniej drodze."},
    [282] = {description = "Grelin chce przekazać bratu wyniki rozpoznania. Thalos spotyka podróżnych zmierzających przez przejście prowadzące do Kharanos."},
    [287] = {description = "Senir potrzebuje świeżych danych z kryjówki Frostmane. Rozpoznanie jaskini i starcie z łowcami głów mają uzupełnić opóźniony raport."},
    [291] = {description = "Wyprawy braci dały dość informacji dla władz. Raport Senira trafia do senatora Redstone’a w Ironforge."},
    [308] = {description = "Jarven pilnuje piwnicy Thunderbrew. Podstęp związany z rywalizacją browarów wymaga najpierw odciągnięcia go od beczek."},
    [310] = {description = "Marleth chce podmienić wyrób konkurencyjnego browaru na własne Scalder. Akcja to mała wojna między rodzinami piwowarów."},
    [311] = {description = "Po podmianie pozostaje prawdziwa beczka Thunder Ale. Marleth czeka na nią w Brewnall, by samemu ocenić wynik swojej sztuczki."},
    [312] = {description = "Old Icebeard zabrał skrzynię z mięsem stanowiącą miesięczny zapas MacGranna. Skrzynia stoi w jaskini, gdzie zwierzę wlokło zdobycze."},
    [313] = {description = "Stonegear spędza dni przy maszynach oblężniczych. Do własnych potrzeb zamawia grzywy wendigo, których szuka się w Grizzled Den."},
    [314] = {description = "Nocne ataki zdziesiątkowały stado Amberstillów. Ząb Vagasha ma dowieść, że sprawca wypadów na zagrody został pokonany."},
    [315] = {description = "Rejold uważa, że znalazł składnik przyszłego idealnego stouta. Shimmerweed z mroźnej okolicy ma nadać mu właściwe cechy."},
    [317] = {description = "Bellowfiz przygotowuje się do wyjazdu z brygadą oblężniczą. Mięso i grube skóry mają uzupełnić zapasy przed misją."},
    [318] = {description = "Wśród eksperymentów Rejolda jeden napar cieszy się szczególnym powodzeniem. Bellowfiz potrzebuje beczki właśnie tego Evershine."},
    [319] = {description = "Rejold ma beczkę, ale prosi najpierw o pomoc przy stadach wokół Brewnall. W zamian za polowanie odda część gotowego naparu."},
    [320] = {description = "Przysługa dla Rejolda została wykonana. Beczka Evershine wędruje do pilota, który czeka w Steelgrill’s Depot."},
    [400] = {description = "Beldin potrafi naprawić sprzęt brygady oblężniczej i zależy mu na własnych narzędziach. Dostawa z pobliskiej osady zwraca je do warsztatu."},
    [403] = {description = "Ten wpis dotyczy beczki przechowywanej pod strażą w piwnicy Thunderbrew. Jest powiązany z podmianą zapasów podczas rywalizacji browarów."},
    [412] = {description = "Sprawę Gnomereganu Razzle próbuje rozwiązać poprzez badania urządzeń. Ze zniszczonych mechanizmów chce wydobyć części do ponownego złożenia."},
    [413] = {description = "Rejold chce, żeby jego brat spróbował świeżego Shimmer Stouta. Piwo trzeba dostarczyć na posterunek przy przejściu."},
    [415] = {description = "Wiadomość z Brewnall dotyczy nowego pomysłu piwowara. Rejold chce sam przedstawić warunki udziału w pracach nad naparem."},
    [417] = {description = "Dziennik Hildelve’a wskazuje na dużego niedźwiedzia Mangeclawa. Hammerfoot chce dowodu pokonania zwierzęcia i pamiątki po towarzyszu."},
    [419] = {description = "Hildelve i Hammerfoot szukali rudy do materiałów wybuchowych. Gdy jeden nie wraca ze wzgórz, drugi organizuje jego poszukiwania."},
    [420] = {description = "Thalos wie o napadach troggów przy tunelu. Meldunek Grelina trzeba wnieść do Kharanos, żeby Senir mógł zestawić oba obrazy zagrożenia."},
    [432] = {description = "Troggi zamieniły działający kamieniołom w pole walki. Stonebrow chce oczyścić miejsce z oddziału, który utrudnia robotnikom powrót."},
    [433] = {description = "Senator Stonehallow interweniuje w obronie kamieniołomu. Atak na Bonesnapperów pozwoli wykonać część obowiązków wobec górników i Ligi Odkrywców."},
    [466] = {description = "Rzadką rudę do nowych ładunków odkryto w Wetlands. Stonegear potrzebuje jej do dalszych eksperymentów z pojazdem oblężniczym."},
    [467] = {description = "Stonegear stale kombinuje, jak wzmocnić działo swojej maszyny. Spotkanie z nim prowadzi do właściwego zlecenia na rzadki surowiec."},
    [2160] = {description = "Zapas dla oberży trzeba przeprowadzić przez przełęcz. Tannok w Kharanos odbiera skrzynię potrzebną przy obsłudze podróżnych."},
    [2841] = {description = "Nogg słyszy o możliwościach gnomiej maszyny i chce jej projekt dla Hordy. Pozyskanie dokumentów wymaga dostępu do sejfu Thermaplugga."},
    [2842] = {description = "Goblini inżynierowie przygotowują własne przejście do Gnomereganu. Nogg odsyła do Scooty’ego w Booty Bay po dostęp do urządzenia."},
    [2843] = {description = "Scooty musi zestroić transponder z platformą. Gotowe urządzenie pozwala załodze Hordy korzystać z goblińskiej drogi do Gnomereganu."},
    [2904] = {description = "Uwięziony Kernobee potrzebuje pomocy w wydostaniu się z mechanicznego miasta. Po eskorcie Scooty powinien dowiedzieć się w Booty Bay, że więzień przeżył."},
    [2922] = {description = "Overspark pamięta Techbota sprzed katastrofy. Rdzeń pamięci ocalałego urządzenia jest jego szansą na odzyskanie dawnego dzieła."},
    [2923] = {description = "Zaufani mieszkańcy proszą o wsparcie dla Oversparka. Opowie on o zaginionym konstrukcie, którego los wiąże się z upadkiem miasta."},
    [2924] = {description = "Gnomy używały uniwersalnych części do wielu urządzeń przed ewakuacją. Klockmort próbuje odzyskać ich zapas z opuszczonych warsztatów."},
    [2925] = {description = "Klockmort prosi o pomoc w wyprawie do miejsca, do którego gnomy nie mogą wrócić swobodnie. Szczegóły omawia osobiście w Ironforge."},
    [2926] = {description = "Ozzie zbiera promieniotwórczy osad za pomocą ołowianej fiolki. Próbki mają mu pozwolić badać skutki wycieku w Gnomereganie."},
    [2927] = {description = "Katastrofa zmieniła nie tylko miasto, ale też jego ocalałych mieszkańców. Ozzie w Kharanos łączy własne doświadczenia z badaniem promieniowania."},
    [2928] = {description = "Shoni brakuje wnętrzności z robotów do floty koparek. Rozbiórka maszyn w Gnomereganie służy przyszłej operacji gnomów."},
    [2929] = {description = "Mekkatorque obwinia dawnego zaufanego współpracownika o zdradę Gnomereganu. Zleca uderzenie bezpośrednio w Thermaplugga."},
    [2930] = {description = "Ewakuacja pozostawiła w mieście ważne zapisy. Castpipe oczekuje gotowej karty perforowanej z danymi odzyskanymi na miejscu."},
    [2931] = {description = "Castpipe organizuje wyprawy po informacje, które gnomy zostawiły przy ucieczce. Szczegóły zlecenia przekazuje w Ironforge."},
    [2945] = {description = "Zabrudzony pierścień pozostał przy jednym z krasnoludów Dark Iron. Warstwę osadu może usunąć urządzenie działające w Gnomereganie."},
    [2947] = {description = "Sparklematic odsłania znak twórcy pierścienia. Można zachować oczyszczoną biżuterię lub poszukać rzemieślnika, który ją oznaczył."},
    [2949] = {description = "Sparklematic odsłania znak twórcy pierścienia. Można zachować oczyszczoną biżuterię lub poszukać rzemieślnika, który ją oznaczył."},
    [2951] = {description = "Monety uruchamiają maszynę do czyszczenia przedmiotów. Osobne wpisy opisują ten sam mechanizm odzyskiwania znalezisk spod brudu."},
    [4601] = {description = "Monety uruchamiają maszynę do czyszczenia przedmiotów. Osobne wpisy opisują ten sam mechanizm odzyskiwania znalezisk spod brudu."},
    [4602] = {description = "Monety uruchamiają maszynę do czyszczenia przedmiotów. Osobne wpisy opisują ten sam mechanizm odzyskiwania znalezisk spod brudu."},
    [2952] = {description = "Po zakończeniu cyklu Sparklematic wydaje przedmiot w pojemniku. W danych osobno zapisano rozliczenie działania maszyny."},
    [4605] = {description = "Po zakończeniu cyklu Sparklematic wydaje przedmiot w pojemniku. W danych osobno zapisano rozliczenie działania maszyny."},
    [4606] = {description = "Po zakończeniu cyklu Sparklematic wydaje przedmiot w pojemniku. W danych osobno zapisano rozliczenie działania maszyny."},
    [2953] = {description = "Sparklematic pozwala wrócić z kolejnymi zabrudzonymi zdobyczami. Ten wpis dotyczy ponownego czyszczenia w urządzeniu."},
    [4603] = {description = "Sparklematic pozwala wrócić z kolejnymi zabrudzonymi zdobyczami. Ten wpis dotyczy ponownego czyszczenia w urządzeniu."},
    [4604] = {description = "Sparklematic pozwala wrócić z kolejnymi zabrudzonymi zdobyczami. Ten wpis dotyczy ponownego czyszczenia w urządzeniu."},
    [2962] = {description = "Ozzie chce materiału o większej mocy niż w pierwszej próbce. Silnie radioaktywny osad trzeba przynieść, zanim jego właściwości zanikną."},
    [3361] = {description = "Felix opuścił Gnomeregan w pośpiechu i zostawił dobytek. Odzyskane pakunki pomagają mu na nowo urządzić się po ucieczce."},
    [3364] = {description = "Durnan ceni napar podany natychmiast po przyrządzeniu. W trasie przez Coldridge liczy się dostarczenie kubka, póki jeszcze parzy."},
    [3365] = {description = "Napój ogrzał już Durnana. Pusty kubek należy zwrócić Noriemu, który pożyczył go do dostawy."},
    [5541] = {description = "Rumbleshot zaopatruje strzelców i załogi moździerzy ćwiczące przy Anvilmar. Skrzynka amunicji ma trafić na polowy punkt sprzedaży."},
    [5841] = {description = "Yori odbiera bon powitalny w Coldridge Valley. Rekord zachował formę drobnej nagrody dla nowej postaci z edycji kolekcjonerskiej."},
    [6722] = {description = "Młody łowca może już podjąć szkolenie z oswajania zwierząt. Dazalar przyjmuje go w Dolanaar."},
    [7673] = {description = "Wpis rozlicza dawny Frost Ram w ramach programu wymiany krasnoludzkich wierzchowców."},
    [7674] = {description = "Wariant przeznaczony dla posiadaczy Black Rama stanowi osobną pozycję w dawnym programie wymiany."},
    [7675] = {description = "Po zmianie dostępnej oferty mechanostriderów przewidziano wymianę dla posiadacza egzemplarza Icy Blue."},
    [7676] = {description = "Program dla starszego mechanostridera ma oddzielne rozliczenie dla białego wariantu."},
    [95041] = {description = "Jemma wykonała kopie danych, zanim utracono miasto. Odbiera karty z powrotem, żeby ocalić wiedzę zgromadzoną w gnomich archiwach."},
    [95212] = {description = "Na wyprawę do Alterac trzeba wysłać odpowiednio wyekwipowane barany. Amberstillowie szukają skór dobrej jakości do przygotowania rzędu."},
    [95213] = {description = "Pusta beczka nosi znak kamieniołomu i ostrzeżenie o prochu. Thesten powinien sprawdzić, dlaczego jego niebezpieczny ładunek zniknął."},
    [95214] = {description = "Troggi zdobyły zapas, który może zniszczyć znacznie więcej niż wyrobisko. Thesten chce odzyskać proszek, zanim napastnicy nauczą się go użyć."},
    [95217] = {description = "Frast łączy pierwsze kroki kowala z potrzebami kamieniołomu. Miedź i przygotowane skóry są materiałami umożliwiającymi zdobycie u niego praktyki."},
    [96390] = {description = "Zwiadowcy Dark Iron pojawili się bez zapowiedzi w Dun Morogh. Straż próbuje uciąć rozpoznanie, zanim stanie się wstępem do ataku."},
    [96391] = {description = "Zdobyta mapa Dark Iron pokazuje, że ich ludzie badają podziemia. Farsen może zinterpretować zaznaczenia i znaleźć ważny punkt."},
    [96392] = {description = "Farsen proponuje skorzystać ze swojego wzroku dalekiego zasięgu. Obserwacja daje okazję zobaczyć działania Dark Iron spoza obozu przeciwnika."},
    [96408] = {description = "Górski patrol dostrzegł ogień na wzniesieniu przy Gol’Bolar. Wyprawa ma ustalić, kto rozbił obóz nad kamieniołomem."},
    [97017] = {description = "Po pierwszych ćwiczeniach jeździec może obejrzeć barany. Wybór wierzchowca wiąże go z tradycją górskich patroli."},
    [97018] = {description = "Ultham rozpoczyna naukę jazdy na baranie. Kurs otwiera drogę do uzyskania pierwszego wierzchowca."},
    [97046] = {description = "Po nauce sterowania można wybrać mechanostridera z oferty gnomów. Każdy model jest inną wersją ich podstawowej maszyny jezdnej."},
    [97188] = {description = "Binjy szkoli nowych pilotów mechanostriderów. Pierwszy kurs poprzedza wybór pojazdu do podróży po Azeroth."},
    [97277] = {description = "Obóz dwóch mechaników pozostał w górach, gdzie grasuje pantera. Dziennik Gozwina może wyjaśnić, co przydarzyło się uczestnikom wyprawy."},
    [98319] = {description = "Gretchen obserwuje zagrożenia na zachód od Kharanos. Wysyła do Corneliusa, który bada sprawę wewnątrz Grizzled Den."},
    [98321] = {description = "Transport Flintfire’a rozproszył się w jaskini. Odzyskanie pakunków daje Kharanos szansę dokończyć opóźnioną dostawę."},
    [98322] = {description = "Cornelius kończy własny etap rozpoznania. Po wiadomości o tym, co znaleziono, należy zgłosić się do Gretchen na zachód od Kharanos."},
    [98323] = {description = "Wynik zwiadu i walki z wendigo zostaje zapisany w raporcie. Senir otrzymuje go przed wysłaniem dalszych wieści do stolicy."},
    [98326] = {description = "Frosthowl zagarnął plon ciężkiej pracy rybaka na zamarzniętym jeziorze. Gretta chce odzyskać worek, który jej mąż wypełnił na lodzie."},
    [98423] = {description = "W skarbcu przetrwała tablica opisująca warunki pokoju. Tego rodzaju dokument może przemówić do Magniego jako dowód dawnego porozumienia."},
    [99158] = {description = "Father Gavin, kapłan Argent Dawn, prowadzi ustronie wśród gór. Świece dostarczone z osady przydadzą mu się przy pomaganiu wędrowcom."},
    [99159] = {description = "Gavin chce utrzymać ogień dla ludzi szukających schronienia na mrozie. Zebrane drewno zasila wspólne palenisko w ustroniu."},
    [99160] = {description = "Po obsunięciu skał i lodu zjawiły się niespokojne żywiołaki. Gavin próbuje odeprzeć mniejsze manifestacje w pobliżu miejsca noclegu."},
    [99161] = {description = "Avala wyróżnia się wśród istot, które wyszły po lawinie. Rdzeń większego żywiołaka może rzucić światło na nagłe pojawienie się całej grupy."},
    [99162] = {description = "Patrolom z Ironforge zdarza się zginąć mimo znajomości gór. Odzyskanie ich karabinów pozwala zadbać o to, co pozostało po poległych."},
    [99207] = {description = "Binjy prowadzi kurs szybszych mechanostriderów. Po jego zakończeniu można otrzymać dostęp do pojazdów o wyższych osiągach."},
    [99209] = {description = "Ultham szkoli jeźdźca do prowadzenia potężniejszego barana. Veron pomoże z wyborem właściwego wierzchowca po ukończeniu kursu."},
    [99210] = {description = "Wybór opancerzonego barana zamyka dalszy cykl nauki jazdy w Dun Morogh. Zwierzęta są przeznaczone dla doświadczonych jeźdźców górskich."},
    [99212] = {description = "W tym etapie gnomi mechanik udostępnia szybsze warianty mechanostridera. Pilot po dodatkowym szkoleniu może obejrzeć ulepszone modele."},
    -- Silithus
    [1125] = {description = "Southwind Village zachowało duchy ludzi, których osadę opanowały silithidy. Layo próbuje uwolnić zarówno druidów, jak i wartowniczki."},
    [1126] = {description = "W wieży pośrodku Southwind rozrosło się gniazdo. Poruszenie siedliska pozwala wydobyć przedmiot potrzebny do rozpoznania losu osady."},
    [6844] = {description = "W Nighthaven znajduje się archiwum Kręgu Cenariona. Umber może porównać oblepione znalezisko z zapisami dotyczącymi silithidów."},
    [8277] = {description = "Beetix bada jad zwierząt żyjących wokół twierdzy. Pierwsze próbki ze skorpionów i pająków mają pozwolić ocenić działanie miejscowych trucizn."},
    [8278] = {description = "Zatruty Noggle potrzebuje antidotum dopasowanego do tutejszych jadów. Beetix prosi o świeże próbki z kilku rodzajów zwierząt."},
    [8279] = {description = "Ortell naraził się Twilight’s Hammer, opuszczając kult. Jego leksykon umożliwi odczytanie tekstów, które dawni współwyznawcy próbują ukryć."},
    [8280] = {description = "Cenarion Hold zależy od dostaw przez teren opanowany przez pustynne stworzenia. Windcaller Proudhorn chce zabezpieczyć szlak przed Dredge Strikers."},
    [8281] = {description = "Po zabezpieczeniu pierwszego odcinka szlaku Proudhorn kieruje działanie przeciw Dredge Crushers. To dalsza część ochrony dostaw do twierdzy."},
    [8282] = {description = "Noggle przeżył wyprawę, ale zostawił torbę w górach. Po powrocie do zdrowia chce odzyskać pozostałe na południu rzeczy."},
    [8283] = {description = "Deathclasp wyróżnia się wśród skorpionów napadających na podróżnych. Vish Kozus ogłasza nagrodę za szczypce będące dowodem jego śmierci."},
    [8284] = {description = "Odłamy tablicy z obozu kultystów niosą fragmenty jednego przekazu. Larksbane chce z nich odtworzyć przedmiot badań."},
    [8285] = {description = "Złożona tablica nadal wymaga kogoś znającego język kultu. Pustelnik Ortell może użyć wiedzy zdobytej przed dezercją."},
    [8286] = {description = "Sprawa qiraji wymaga wiadomości, którymi dysponuje brązowe stado. Posłaniec ma znaleźć Anachronosa przy Caverns of Time."},
    [8287] = {description = "Ortell odczytał złożoną tablicę. Treść przekazana na pergaminie jest na tyle groźna, że powinna trafić prosto do dowódcy twierdzy."},
    [8301] = {description = "Baristolth kieruje pierwszym zbieraniem pancerzy silithidów dla sprawy brązowego stada. Dostawa to część długiego łańcucha przed otwarciem bram."},
    [8302] = {description = "Następne partie pancerzy pozwalają dalej wspierać sprawę Baristoltha. W danych widnieje osobny wpis dla późniejszych dostaw."},
    [8303] = {description = "Po próbie u Baristoltha dalszy etap przenosi się do Tanaris. Anachronos może osobiście wprowadzić bohatera w historię dawnej wojny."},
    [8304] = {description = "Mar’alith szuka Natalii i prosi o wypytanie badaczy w obozie Bronzebeardów. Zbieranie relacji prowadzi w okolice gniazd."},
    [8305] = {description = "Kryształowa Łza przechowuje ślad dawnych wydarzeń pod murem. Obejrzenie go łączy wyprawę bohatera z historią Ahn’Qiraj."},
    [8306] = {description = "Pytania o Natalię kierują głębiej w Hive’Regal. Mar’alith chce, by ktoś odnalazł ją w miejscu, do którego prowadzą relacje odkrywców."},
    [8308] = {description = "W podróży Brann zostawił list, który może wyjaśnić jego działania. Dokument powinien wrócić do obozu zbierającego ślady jego wyprawy."},
    [8309] = {description = "Rutgar porównuje inskrypcje z trzech siedlisk. Odciski glifów pozwalają zestawić ich fragmenty bez rozbierania ścian gniazd."},
    [8310] = {description = "Frankal uważa, że porównanie mózgów z różnych kolonii pomoże rozszyfrować zachowanie silithidów. Do badań potrzebuje po jednej próbce z każdego z trzech gniazd."},
    [8314] = {description = "Prace Rutgara doprowadziły do przygotowania naznaczonego glifami pryzmatu. Larksbane oceni, do czego może się przydać w dalszych badaniach."},
    [8315] = {description = "Próba z pryzmatem prowadzi do konfrontacji z wysłannikiem qiraji. Jego mechanizm otwierający może dać Kręgowi odpowiedź, której nie udało się zdobyć z samych ruin."},
    [8316] = {description = "Cenarion Hold rozlicza dostawy wojenne w ramach Armaments of War. Osobne wpisy zachowują warianty wynagrodzenia za wsparcie przygotowań twierdzy."},
    [8376] = {description = "Cenarion Hold rozlicza dostawy wojenne w ramach Armaments of War. Osobne wpisy zachowują warianty wynagrodzenia za wsparcie przygotowań twierdzy."},
    [8377] = {description = "Cenarion Hold rozlicza dostawy wojenne w ramach Armaments of War. Osobne wpisy zachowują warianty wynagrodzenia za wsparcie przygotowań twierdzy."},
    [8378] = {description = "Cenarion Hold rozlicza dostawy wojenne w ramach Armaments of War. Osobne wpisy zachowują warianty wynagrodzenia za wsparcie przygotowań twierdzy."},
    [8379] = {description = "Cenarion Hold rozlicza dostawy wojenne w ramach Armaments of War. Osobne wpisy zachowują warianty wynagrodzenia za wsparcie przygotowań twierdzy."},
    [8380] = {description = "Cenarion Hold rozlicza dostawy wojenne w ramach Armaments of War. Osobne wpisy zachowują warianty wynagrodzenia za wsparcie przygotowań twierdzy."},
    [8381] = {description = "Cenarion Hold rozlicza dostawy wojenne w ramach Armaments of War. Osobne wpisy zachowują warianty wynagrodzenia za wsparcie przygotowań twierdzy."},
    [8382] = {description = "Cenarion Hold rozlicza dostawy wojenne w ramach Armaments of War. Osobne wpisy zachowują warianty wynagrodzenia za wsparcie przygotowań twierdzy."},
    [8318] = {description = "Bor przechwytuje zaszyfrowane papiery ludzi Twilight’s Hammer. Pierwszy komplet ma pomóc ocenić, o czym kultyści rozmawiają między obozami."},
    [8319] = {description = "Po przekazaniu pierwszego kompletu tekstów Bor może przyjmować dalsze dokumenty. To ciągłe rozpoznanie działalności kultu."},
    [8320] = {description = "Geolordowie należą do grupy, która rozlokowała się przy obozach Twilight’s Hammer. Huum uderza w ich własny oddział, by osłabić operacje kultu."},
    [8321] = {description = "Vyral dowodzi ludźmi wykrytymi w kolejnym obozie. Huum prosi o sygnet potwierdzający uderzenie w jego kierownictwo."},
    [8323] = {description = "Dzięki leksykonowi Ortell może sam pracować nad pismami dawnych współwyznawców. Chce mieć oddzielny komplet do rozszyfrowania."},
    [8324] = {description = "Pustelnik jest gotów analizować następne zaszyfrowane teksty. Wpis dotyczy dalszej współpracy z byłym członkiem Twilight’s Hammer."},
    [8331] = {description = "Działania kultu wokół wind stones mają większy rozmach, niż sądził Krąg. Aurel specjalizuje się w sposobach wykorzystania tych kamieni przez kultystów."},
    [8332] = {description = "Aurel zbiera insygnia po templariuszach i odłamek mocy. Chce dzięki nim przygotować przynętę na wyższych rangą członków rady."},
    [8333] = {description = "Medalion poświadcza rangę, której potrzebuje przebranie kultysty. Otwiera kontakt z wyższym kręgiem istot przy wietrznym kamieniu."},
    [8341] = {description = "Po pokonaniu książąt Aurel bada sposób przywołania samych lordów rady. Wykorzystuje ich sygnety i większy zapas magicznych odłamków."},
    [8342] = {description = "Pierścień pozwala odegrać wyższą rangę wśród kultystów. Jest częścią przygotowania do kontaktu z lordami ich sprzymierzonej rady."},
    [8343] = {description = "Aurel odkrywa kolejny etap w działaniu wietrznych kamieni. W rozmowie można poznać praktyczne znaczenie wyższej rangi."},
    [8348] = {description = "Po starciu z jednym z książąt jego sygnet trafia do Bora. Jest dowodem skutecznego dotarcia do kolejnej warstwy rady."},
    [8349] = {description = "Sprawa wietrznych kamieni łączy badania Aurel z zadaniami Bora. W Cenarion Hold otrzymuje on posłańca do dalszego rozpoznania."},
    [8351] = {description = "Bor ma kolejne zlecenie związane z istotami przywoływanymi przez Twilight’s Hammer. Rozmowa odbywa się w twierdzy."},
    [8352] = {description = "Berło stanowi dowód zwycięstwa nad jednym z najwyższych przywódców rady. Bor uznaje je za rozliczenie wyprawy przeciw jej lordom."},
    [8361] = {description = "Pierwsza próba z wietrznym kamieniem dotyczy templariusza. Po walce Bor chce otrzymać pozostawione przez niego insygnium."},
    [8362] = {description = "Bor przyjmuje kolejne insygnia templariuszy. W ten sposób Krąg rozlicza działania przeciw najniższym rangą istotom z rady."},
    [8363] = {description = "Kolejne sygnety świadczą o zwycięstwach nad książętami rady. Stanowią osobne rozliczenie w Cenarion Hold."},
    [8364] = {description = "Dodatkowe berła rozliczają kolejne wyprawy przeciw lordom rady. To najwyższy poziom trofeów przyjmowanych przez Bora."},
    [8496] = {description = "Duże partie bandaży pozwalają utrzymać opiekę nad rannymi przy gniazdach. Proudhorn chce zapasu z kilku rodzajów płótna."},
    [8810] = {description = "Duże partie bandaży pozwalają utrzymać opiekę nad rannymi przy gniazdach. Proudhorn chce zapasu z kilku rodzajów płótna."},
    [8497] = {description = "Calandrath kompletuje zestawy ułatwiające przeżycie na pustyni. Woda, silne antidotum i miejscowe pierożki odpowiadają najczęstszym problemom uczestników wypraw."},
    [8804] = {description = "Calandrath kompletuje zestawy ułatwiające przeżycie na pustyni. Woda, silne antidotum i miejscowe pierożki odpowiadają najczęstszym problemom uczestników wypraw."},
    [8498] = {description = "Dowódcy kultu zapisują rozkazy, których przejęcie pomogłoby uprzedzić ich działania. Mar’alith oczekuje dokumentu wraz z kartą zlecenia."},
    [8501] = {description = "Mar’alith wyznacza żądlące oddziały z Hive’Ashi jako priorytet. Zaliczenie wypadu wymaga powrotu z właściwą kartą bojową."},
    [8502] = {description = "Robotnice rozbudowują najazdowy potencjał Hive’Ashi. Mar’alith chce przerwać ich pracę w ramach osobnego rozkazu."},
    [8507] = {description = "Przymierze prowadzi polową odprawę przy Hive’Zora. Oficer brygady podpisuje dokumenty potrzebne do dalszych działań dla Kręgu."},
    [8508] = {description = "Podpisana karta dokumentuje odbytą służbę w obozie. Wpis w bazie dotyczy przejścia od odprawy do rozliczenia przydziału."},
    [8732] = {description = "Podpisana karta dokumentuje odbytą służbę w obozie. Wpis w bazie dotyczy przejścia od odprawy do rozliczenia przydziału."},
    [8519] = {description = "Świadectwo zapisane przy murze pokazuje, jak zakończyła się dawna wojna. Anachronos może podjąć wątek po obejrzeniu wspomnienia."},
    [8534] = {description = "Azenel prowadzi rozpoznanie wewnątrz Hive’Zora. Połączenie z jego posterunkiem dostarczy Proudhornowi aktualnego raportu."},
    [8535] = {description = "Rozkaz taktyczny nakazuje wywołać i pokonać Hoary Templar. Bor traktuje walkę z mroźnym templariuszem jako odrębną próbę."},
    [8536] = {description = "Earthen Templar jest wyznaczonym celem jednego z rozkazów. Jego porażka potwierdza możliwość skierowania wietrznych kamieni przeciw ich użytkownikom."},
    [8537] = {description = "Crimson Templar odpowiada na wezwanie z kamienia kultu. Podpisany przydział potwierdza, że ten konkretny templariusz był celem Kręgu."},
    [8538] = {description = "Mar’alith żąda uderzenia we wszystkich czterech książąt rady. Wspólny rozkaz wymaga przejścia przez osobne starcia z uczestnikami ich zgromadzenia."},
    [8539] = {description = "Hive Sisters są osobnym celem kampanii przeciw Hive’Zora. Mar’alith chce osłabić tę część kolonii i rozliczyć zadanie według karty bojowej."},
    [8540] = {description = "Straż Kozusa potrzebuje butów zdolnych wytrzymać służbę w pustynnym terenie. Dostawa Ornate Mithril Boots stanowi jedno ze zleceń logistycznych."},
    [8805] = {description = "Straż Kozusa potrzebuje butów zdolnych wytrzymać służbę w pustynnym terenie. Dostawa Ornate Mithril Boots stanowi jedno ze zleceń logistycznych."},
    [8541] = {description = "Obrońcy do utrzymania ostrzy zużywają kamienie szlifierskie. Kozus prosi o trzy gatunki, żeby ich warsztaty mogły obrabiać różny sprzęt."},
    [8806] = {description = "Obrońcy do utrzymania ostrzy zużywają kamienie szlifierskie. Kozus prosi o trzy gatunki, żeby ich warsztaty mogły obrabiać różny sprzęt."},
    [8548] = {description = "Odznaki potwierdzają wsparcie twierdzy na kilku rodzajach służby. Vargus rozlicza podstawowy komplet wyposażenia ochotnika."},
    [8572] = {description = "Vargus uznaje dłuższą służbę oddzielnym zestawem weterana. Wymaga większego doświadczenia w operacjach Kręgu."},
    [8573] = {description = "Najbardziej zaangażowani uczestnicy otrzymują dostęp do wyposażenia czempiona. Vargus rozlicza zasługi za pomocą odznak i Mark of Cenarius."},
    [8574] = {description = "Wyposażenie dla niezłomnych potwierdza osobny rodzaj zasług. Wymianę u Vargusa zamyka Mark of Remulos z odznakami."},
    [8687] = {description = "Tunnelers rozszerzają podziemną sieć Hive’Zora. Rozkaz Mar’alitha kieruje walkę przeciw tej części kolonii."},
    [8731] = {description = "Horda prowadzi odprawę przy Hive’Regal. Krug Skullsplit podpisuje dokumenty przed przejęciem dalszego przydziału."},
    [8737] = {description = "Azure Templar jest osobnym celem przywołania w ramach planu Bora. Należy wrócić z wynikiem walki i dokumentem zadania."},
    [8738] = {description = "Landion zapuścił się do Hive’Regal i ma informacje niedostępne z powierzchni. Jego meldunek czeka na dostarczenie do twierdzy."},
    [8739] = {description = "Jalia bada korytarze Hive’Ashi. Odebranie raportu pozwala uwzględnić jej obserwacje w planach Kręgu."},
    [8740] = {description = "Morna prowadzi ruchliwą grupę maruderów Twilight’s Hammer. Proudhorn wyznacza do neutralizacji ją i jej oddział."},
    [8743] = {description = "Skompletowane berło umożliwia uderzenie w gong przed bramami. To kulminacja łańcucha wojennego związana z pierwotnym otwarciem Ahn’Qiraj."},
    [8745] = {description = "Po wydarzeniach przy gongu brązowe stado rozlicza drogę, jaką przeszli jego pomocnicy. Wpis dotyczy skarbu przyznawanego przez Timeless One."},
    [8770] = {description = "Defenders stoją bezpośrednio na drodze oddziałów wchodzących do Hive’Ashi. Rozkaz Mar’alitha ma zmniejszyć liczebność oporu."},
    [8771] = {description = "Sandstalkers z Hive’Ashi są kolejnym celem operacji. Po wykonaniu osobnego przydziału dowódca oczekuje raportu z wypadu."},
    [8772] = {description = "Waywatchers pilnują ruchu w obrębie Hive’Zora. Wyprawa ma odebrać gniazdu część zdolności rozpoznania tras."},
    [8773] = {description = "Reavers są uderzeniową częścią kolonii Hive’Zora. Ich oddziały wyznaczono jako osobny cel, niezależny od robotnic i strażników."},
    [8774] = {description = "Ambushers z Hive’Regal czyhają na zwiadowców w przejściach. Mar’alith chce ograniczyć ich zdolność do organizowania zasadzek."},
    [8775] = {description = "Spitfires z Hive’Regal tworzą odrębne zagrożenie dla wypraw. Rozkaz przewiduje osłabienie tej grupy i złożenie raportu w twierdzy."},
    [8776] = {description = "Slavemakers podtrzymują ekspansję Hive’Regal. Osobne zlecenie ma rozbić te oddziały i odciążyć ludzi walczących wokół gniazda."},
    [8777] = {description = "Burrowers należą do sił przemieszczających się pod piaskiem przy Hive’Regal. Mar’alith włącza ich do listy celów kampanii."},
    [8778] = {description = "Brygada Ironforge przygotowuje się do walki w obrębie gniazd. Nozzlespring potrzebuje materiałów zapalających, paliwa rakietowego i prochu."},
    [8779] = {description = "Larksbane potrzebuje materiałów do obserwacji za pomocą magii. Kryształ i odłamki mają pomóc Kręgowi w rozpoznaniu trudnego terenu."},
    [8807] = {description = "Larksbane potrzebuje materiałów do obserwacji za pomocą magii. Kryształ i odłamki mają pomóc Kręgowi w rozpoznaniu trudnego terenu."},
    [8780] = {description = "Brygada Przymierza chce przygotować pancerze przed wejściem do gniazda. Janela odbiera zapas dwóch rodzajów wzmocnień."},
    [8781] = {description = "Janela przygotowuje uzbrojenie piechoty Ironforge. Jako dostawę frontową przyjmuje dwa miecze Moonsteel."},
    [8782] = {description = "Proudhorn zbiera materiały do wykonania jednolitego wyposażenia. Każdy materiał ma osobne zastosowanie przy szyciu mocnej odzieży."},
    [8808] = {description = "Proudhorn zbiera materiały do wykonania jednolitego wyposażenia. Każdy materiał ma osobne zastosowanie przy szyciu mocnej odzieży."},
    [8783] = {description = "Vargus potrzebuje surowców już nasyconych magią. Zaklęte sztaby i skóry pozwalają jego warsztatowi wykonać bardziej wymagające zamówienie."},
    [8809] = {description = "Vargus potrzebuje surowców już nasyconych magią. Zaklęte sztaby i skóry pozwalają jego warsztatowi wykonać bardziej wymagające zamówienie."},
    [8785] = {description = "Kapłanka Shai przygotowuje zasoby dla Legionu Orgrimmaru. Do zapasów przy Hive’Regal należą różne rodzaje mojo oraz olej zapalający."},
    [8786] = {description = "Merok uzbraja żołnierzy Hordy przed wypadami do Hive’Regal. Jako wsparcie warsztatów przyjmuje ciężkie żelazne topory."},
    [8787] = {description = "Legion Orgrimmaru potrzebuje wzmocnień pancerza do walki w gnieździe. Merok przyjmuje je na posterunku przy Hive’Regal."},
    [8800] = {description = "Działania Kręgu mają własny system uznawania zasług. Vargus wyjaśnia, jak odznaki z kampanii zamieniają się w wyposażenie."},
    [8829] = {description = "Aurel wyrabia wiarygodniejsze przebranie, by oszukać siły przyzywane przez kult. Szata Twilight’s Hammer zostaje wzmocniona materiałami dostarczonymi z innych niebezpiecznych miejsc."},
    [8856] = {description = "W zachowanym wariancie zestawów Calandrath wykorzystuje pieczonego łososia. Także tu żywność łączy się z zapasem wody i środkiem przeciw jadowi."},
    [8857] = {description = "Po bitwie pancerz kolosa Ashi ma trafić do goblińskiego wynalazcy. Oglethorpe w Booty Bay interesuje się tym, co można zrobić z niezwykłą chityną."},
    [8858] = {description = "Pancerz kolosa Regal zostaje przekazany Oilfistowi w Searing Gorge. Znalezisko z wojny wzbudza zainteresowanie miejscowych warsztatów."},
    [8859] = {description = "Chityna kolosa Zora trafia do Argent Dawn. Maxwell Tyrosus odbiera dowód wyprawy na drugim kontynencie."},
    [9023] = {description = "Dirk chce zestawić jad dwóch niebezpiecznych stworzeń. Venoxis i Kurinnaxx dostarczają próbek z odmiennych środowisk i dwóch wypraw."},
    [9248] = {description = "Aurel przyjmuje berło rady jako szczególnie cenną ofiarę. Składa je osoba, której Krąg już ufa po wcześniejszych działaniach."},
    [9338] = {description = "Wpis dotyczy uznania przez Krąg Cenariona i deklaracji dalszej służby. Zachował się bez rozwiniętego opisu rozmowy."},
    [9415] = {description = "Przymierze skupia działania związane z silithystem przy Hive’Zora. Rekrut ma najpierw zameldować się u marszałka Bluewalla."},
    [9416] = {description = "General Kirika koordynuje odzyskiwanie pustynnego surowca dla Hordy. Nowi ludzie zgłaszają się do niej w obozie przy Hive’Regal."},
    [9419] = {description = "Przymierze odbiera niesione próbki silithystu w swoim ekstraktorze. Bluewall rozlicza udział w walce o zasób pustyni."},
    [9422] = {description = "Horda rywalizuje o ten sam surowiec i używa własnego ekstraktora. Kirika przyjmuje meldunek po dostarczeniu silithystu."},
    -- Mount Hyjal
    [90487] = {description = "Pustelnik odsyła bohatera do posterunku na niższym stoku. Prastare drzewa i driady nadal bronią tam życia, które przetrwało w cieniu zniszczeń."},
    [90647] = {description = "Druid połączył składniki tak, by odzyskana laska mogła przeciwdziałać magii wrogów. Tiala przyjmuje ją na szczycie i przygotowuje dalsze działania."},
    [90702] = {description = "Ktoś rozgrzebał grób i zostawił ślady wśród kości. Kształt odcisku pozwala szukać brakującego przedmiotu w okolicy."},
    [90750] = {description = "Po bitwie najpilniejsza robota zostaje tym, którzy muszą uporządkować teren. Chłop czeka na wiadomość, że powierzona część pracy jest skończona."},
    [90854] = {description = "Lata życia w lesie zużyły zapasy ocalałych w Elderwild. Zet’gan chce umocnić ich ubrania i wyposażenie przed dalszymi trudami pogody."},
    [90865] = {description = "Po dawnym starciu nad ruinami pozostał nadzór nieumarłych. Eluneth chce odebrać narzędzia obserwacji strażnikom krążącym po okolicy."},
    [91564] = {description = "Hnaz od lat łata sprzęty budowane ze znalezionych części. Gotowe obudowy i zestaw naprawczy ułatwią mu utrzymać warsztat ocalałych."},
    [91688] = {description = "Walki z Plagą pozwoliły Elderwild odzyskać nieco swobody. Posłaniec ma przekazać druidom na szczycie wieść o osadzie, która przetrwała w odosobnieniu."},
    [95248] = {description = "Walki z Plagą pozwoliły Elderwild odzyskać nieco swobody. Posłaniec ma przekazać druidom na szczycie wieść o osadzie, która przetrwała w odosobnieniu."},
    [91696] = {description = "Matka Barkskin chce przeprowadzić młode do domu po napadzie Deadwood. Eskorta daje jej szansę zakończyć ucieczkę, której nie przeżył ojciec."},
    [91697] = {description = "Zebranie jagód pomogło zdobyć pierwszą przychylność Barkskin. Teraz Mistpaw i Pinespeaker mogą wprowadzić przybysza w sprawy nory."},
    [91698] = {description = "Deadwood zamknęli matkę i młode w jednej klatce. Klucz przy strażniku jest pierwszą przeszkodą w wydostaniu ich żywych."},
    [91754] = {description = "Czysta ziemia z podnóża Hyjal jest tu zasobem rzadkim. Próbki posłużą do przygotowania pomocy dla drzew dotkniętych skażeniem."},
    [91755] = {description = "Skażone krzewy są agresywne, ale zachowały część zdrowych liści. Zbieranie ich umożliwia sporządzenie okładu dla rannego ancienta."},
    [91770] = {description = "Fraxinus nosi rany odniesione podczas wojny. Świeży okład pomaga staremu drzewcu mimo skażenia, które nadal powstrzymuje go przed powrotem do sił."},
    [91794] = {description = "Ocalała Horda chce odzyskać znaki oddziałów, z którymi walczyła na górze. Kal’tinzan przechowuje ich sztandary jako pamiątkę po latach oporu."},
    [91881] = {description = "Po powstrzymaniu czarnoksiężników w jednym miejscu kruk kieruje do kolejnego posterunku. Sefira zna potrzeby zachodniej grupy ocalałych."},
    [91883] = {description = "Zarrat odebrała Omnuronowi włócznię podczas zasadzki. Jej odzyskanie pomaga strażnikom sanktuarium Aviany odzyskać inicjatywę."},
    [91923] = {description = "Energia fel pobudza roślinność góry do nienaturalnego wzrostu. Thylaen chce wykorzystać szczątki Celastrusa, by rozpoznać działanie jej skażenia."},
    [92008] = {description = "Kaylaena zamówiła części poza górą, ponieważ zapasy z warsztatu się wyczerpują. Nami w Everlook może wydać przygotowane zamówienie."},
    [92009] = {description = "W skrzyni z częściami znajdują się delikatne ogniwa many. Trzeba dowieźć je na górę w stanie odpowiednim do pracy w warsztacie Kaylaeny."},
    [92011] = {description = "Ruiny dawnej bazy Hordy kryją wiele użytecznych resztek. Kaylaena chce z nich odzyskać przewody i metal do nowych konstrukcji."},
    [92014] = {description = "Lisy regularnie kradną zawartość zapasów, kiedy Johun odwróci wzrok. Prosi o ograniczenie ich wypadów wokół stanowiska robót."},
    [92015] = {description = "Johun ma dość zapachu skunksów wokół sprzętu. Zadanie polega na ich przepłoszeniu bez zabijania zwierząt."},
    [92016] = {description = "Pod powierzchnią Studni Wieczności ciągną się korzenie Nordrassilu. Oględziny przy wodzie pozwalają ocenić, co żywi wielkie drzewo i co zagraża jego odporności."},
    [92017] = {description = "Latające stworzenia ze szczytu korzystają z prądów, do których skażenie jeszcze nie sięga w pełni. Marn wykorzysta ich pióra i sierść w próbie oczyszczenia."},
    [92064] = {description = "Spadochron Fenwicka zawisł wśród konarów. Złamanie obciążonej gałęzi ma go wydostać z prowizorycznej pułapki."},
    [92094] = {description = "Po udanej próbie rakiety Wennzut stracił z oczu brata. Kierunek dryfu spadochronu prowadzi w zalesioną część Hyjal."},
    [92100] = {description = "Duch weterana nie rozpoznaje przybysza jako członka własnego oddziału. Utracona pochwa jest osobistym śladem wojny, którego nadal szuka."},
    [92101] = {description = "Weteran wiąże wspomnienia wojenne z oznaczeniami na Great Lift. Ich odszukanie pozwoli mu odzyskać jeszcze jeden fragment własnej historii."},
    [92102] = {description = "Ozdobiona pochwa daje sposób na przywołanie weterana przy zniszczonym dziale. Spotkanie oddaje głos komuś, kto pozostał na górze po wojnie."},
    [93551] = {description = "Ozdobiona pochwa daje sposób na przywołanie weterana przy zniszczonym dziale. Spotkanie oddaje głos komuś, kto pozostał na górze po wojnie."},
    [92111] = {description = "Barkskin powoli nabierają zaufania do obcych. Osi może przyjąć bohatera w norze po pierwszym dowodzie, że jest gotów im pomóc."},
    [92147] = {description = "Phoebe uważa Highfeathers za wiernych potomków tradycji Aviany. Pióra poległych Wormwing dokumentują opór wobec harpii okupujących jej okolice."},
    [92169] = {description = "Członkowie Blackthorne Pact chronią się za magiczną osłoną. Laska góry odbiera im tę ochronę i pozwala lojalistom toczyć walkę na szczycie."},
    [92171] = {description = "Druidzi potrzebują cząstki mocy związanej z niebem, by przeciwstawić się Ve’hanowi. Omnuron jest ich kontaktem przy sanktuarium Aviany."},
    [92189] = {description = "Trigg utrzymuje kuźnię osady stworzonej ze szczątków po bitwie. Kamienie szlifierskie i ostrzące przydadzą mu się przy odnowie narzędzi."},
    [92317] = {description = "Ketharas potrzebuje składnika, który zrównoważy zwykłą żywotność w jego czarze. Trop prowadzi do energii odebranej przez Plagę."},
    [92328] = {description = "Kaylaena skończyła składać miotacz glew z odzyskanych części. Urządzenie trzeba zestroić mechanicznie i podłączyć jego zasilanie."},
    [92329] = {description = "Ghansurok trzyma się wysoko poza zasięgiem obrońców. Głośny wabik ma ściągnąć skażoną chimerę w stronę warsztatu."},
    [92335] = {description = "Popiół po Azgalorze zachował moc po bitwie o Hyjal. Ketharas wykorzysta właściwości spalonej pozostałości jako składnik rytuału."},
    [92433] = {description = "Hnaz podtrzymuje kuchnię ocalałych z tego, co sam znajduje. Danie z jelonka zapewni im odmianę po długim okresie gotowania z resztek."},
    [92446] = {description = "Zet’gan zna zwierzę czyhające w południowym lesie. Królicze truchło jest przynętą pozwalającą wyprowadzić Head Scratchera z ukrycia."},
    [92449] = {description = "Poległe oddziały i potwory Plagi nadal trzymają ocalałych pod presją. Usunięcie żołnierzy i raveners pozwoli Elderwild odsunąć zagrożenie od swoich obozów."},
    [95026] = {description = "Poległe oddziały i potwory Plagi nadal trzymają ocalałych pod presją. Usunięcie żołnierzy i raveners pozwoli Elderwild odsunąć zagrożenie od swoich obozów."},
    [92500] = {description = "Wormwing zrabowali część przedmiotów z zaniedbanego sanktuarium Aviany. Klejnot Horyzontu jest potrzebnym Ketharasowi śladem mocy nieba."},
    [92521] = {description = "Hnaz odkrył, że jego imp znika w stronę wieży. Śledzenie go ma wyjaśnić jego zainteresowanie miejscem, w którym trzymany jest satyr."},
    [92533] = {description = "Trigg rozpoznaje przedmioty skręcone przez niewłaściwą magię. Broń rytualistów Blackthorne posłuży mu za dowód tego, jak pakt zmienił jej przeznaczenie."},
    [92591] = {description = "Licz wykorzystuje kości poległych, aby ponownie podnosić oddziały Plagi. Ogień od ocalałych pozwala uderzyć w miejsce, z którego bierze swoich sług."},
    [92592] = {description = "Licz wykorzystuje kości poległych, aby ponownie podnosić oddziały Plagi. Ogień od ocalałych pozwala uderzyć w miejsce, z którego bierze swoich sług."},
    [92593] = {description = "Johun powierza rozpoznanie Dae’gun osobie, która sprawdziła się przy poprzednich zleceniach. Z wysokiego punktu można zobaczyć, jak daleko zaszło skażenie obozu."},
    [92594] = {description = "Skażone zarośla wchodzą na drogi wokół warsztatu. Kaylaena wykorzystuje wyprawę bohatera do ograniczenia ich naporu."},
    [92609] = {description = "Straż i myśliwi ocalałej osady zużywają strzały szybciej, niż mogą je odtwarzać. Pióra hyjalskich sów służą do przygotowania kolejnych."},
    [95027] = {description = "Straż i myśliwi ocalałej osady zużywają strzały szybciej, niż mogą je odtwarzać. Pióra hyjalskich sów służą do przygotowania kolejnych."},
    [92702] = {description = "Fenwick jest za wysoko, by zejść bez pomocy. Najpierw próbuje wykorzystać długą gałąź do rozkołysania się i uwolnienia z lin."},
    [92833] = {description = "Ve’han zajął lodge pod Nordrassilem. Laska pozwala najpierw odebrać mu ukradzioną moc, zanim rozpocznie się walka z przywódcą tej części paktu."},
    [92959] = {description = "Sunderbark uległ skażeniu, którego doświadczają też inni ancients. Zasadzenie nasiona w szczątkach zamienia konieczne zniszczenie w początek odnowy."},
    [92960] = {description = "Ocalałe demony wysysały moc z natury i istot chroniących zbocze. Elaena chce odzyskać esencję zabraną jej sprzymierzeńcom."},
    [93127] = {description = "Lojaliści mają za mało ludzi, by trzymać całą linię. Przywrócenie do działania kamiennych strażników pomaga im obserwować obóz paktu."},
    [93197] = {description = "Zamieszanie po utracie Nordrassil Lodge przerwało pocztę ze szczytu. Sebelia wysyła zaległe przesyłki do Vizzie w Everlook."},
    [93269] = {description = "Po odzyskaniu rozsypanej poczty Everlook może odesłać odpowiedź. Przesyłka ma wrócić do Sebelii na wysokim obozowisku."},
    [93383] = {description = "Wśród krzewów leży awaryjny plecak pełen urządzeń gnomiego pilota. Migająca kontrolka ostrzega, że trzeba poczekać przed otwarciem."},
    [93406] = {description = "Odpowiedzi ze szczytu przepadły w zaśnieżonych wzgórzach. Vizzie potrzebuje wszystkich pakunków, żeby wysłać pocztę z powrotem na Hyjal."},
    [93407] = {description = "Tiala potrzebuje obrony, którą da się urządzić przy niedoborze materiałów. Nasiona cierni mają wyrosnąć przy newralgicznych miejscach obozu."},
    [93422] = {description = "Wild King korzysta z sieci posłańców i zwiadowców w cieniu drzew. Przechwycony meldunek pokaże, jak Blackthorne koordynuje kolejne działania."},
    [93444] = {description = "Ghansurok poluje na zwierzęta szczytu i zjawia się po świeżą zdobycz. Udziec nightsabera pozwala zwabić chimerę w przygotowany punkt."},
    [93510] = {description = "Wspomnienia weterana sięgają spokojnego dzieciństwa nad Lake Everstill. Poszukiwanie dawnej kotwicy pomaga odsunąć powracające obrazy wojny."},
    [93521] = {description = "Notatki Ve’hana opisują próbę zagarnięcia mocy Wild Gods. Tiala musi dowiedzieć się, jak daleko badania zaszły pod kierunkiem Wild Kinga."},
    [93547] = {description = "Tiala rozmieszcza żywą osłonę wokół obozu lojalistów. Posadzenie cierni przy zabudowaniach i drzewach utrudni podejście napastnikom."},
    [93567] = {description = "Duch wraca pamięcią do ostatnich chwil nad zboczem. Rozmowa przy uszkodzonym dziale dopowiada los oddziału, po którym zostały ruiny."},
    [93584] = {description = "Część osób walczących wokół Studni nosiła dawniej te same oznaki co lojaliści. Śledzenie rozłamu prowadzi do adeptów Blackthorne i ludzi naznaczonych przez Wild Kinga."},
    [93615] = {description = "Shalla’kal przedstawia się jako potężna opiekunka dzikich kotów. Jej prośba dotyczy kociąt rozproszonych po zagrożonych stokach."},
    [93617] = {description = "Zachwiana hierarchia Wild Gods odwraca zachowania zwierząt. Jelenie zaczęły polować i trzeba je oduczyć drapieżnych zapędów."},
    [93747] = {description = "Nieużywane machiny wojenne rozpadają się w miejscach dawnych walk. Czarowane nasiona przyspieszają przejęcie tych miejsc przez roślinność."},
    [93759] = {description = "Pustelnik odpłaca za pomoc posiłkiem przygotowanym z produktów góry. Nieskażone mięso i bulwy pokazują, co wciąż można bezpiecznie zabrać z lasu."},
    [93773] = {description = "Ve’han zdołał odebrać część mocy jednemu z Wild Gods. Ketharas musi usłyszeć, jaki związek ma ten wynik z działaniami Blackthorne Pact."},
    [93825] = {description = "Suma pokazuje, jak Barkskin korzystają z mchu powiązanego ze zdrowymi drzewami. Zbiór jest pierwszym przyjęciem jednej z praktyk ich nory."},
    [93826] = {description = "Pinespeaker uważa, że Deadwood porzucili dawne obyczaje i zatruwają las. Walkę kieruje przeciw opiekunom ich magii i totemów."},
    [93827] = {description = "Amulety harpii skrywają moc przydatną Barkskin do własnych osłon. Thobon potrzebuje pomocy w miejscu poza zasięgiem łap swojego ludu."},
    [93828] = {description = "Przy źródle w norze wilgoć utrudnia suszenie roślin. Fennar rozłożył zapasy w innych miejscach i potrzebuje pomocy w ich zebraniu."},
    [93830] = {description = "Staw przy Deadwood Den zbiera topniejący śnieg Hyjal. Fennar chce sprawdzić próbkę, zanim zdecyduje o leczeniu wody."},
    [93831] = {description = "Jagody stanowią zapas i przysmak Barkskin. Zbieranie ich dla Osi jest również prostym sposobem okazania dobrych intencji."},
    [93832] = {description = "W ruinach bazy Przymierza czyhają kamienne bestie na skrzydłach. Mistpaw uważa gargulce za zagrożenie dla podejść do nory."},
    [93833] = {description = "Pinespeaker wykorzystuje szczątki sów w praktykach związanych z górami. Ich pióra, szpony i kości mają dla Barkskin własne znaczenie."},
    [93834] = {description = "Chrząszcze wgryzają się w chodniki, które Barkskin próbują utrzymać. Dala zbiera dowody, że udało się powstrzymać je pod ziemią."},
    [93848] = {description = "Ochrona na szczycie udała się dzięki magii pustelnika. Wieść o wyniku należy zanieść Ketharasowi, który przygotował kluczowy składnik zwycięstwa."},
    [93952] = {description = "Barkskin obawiają się, że brak odpowiedzi ośmiela Deadwood do napadów. Brerufa wyznacza strażników jaskini jako cel odwetu."},
    [94479] = {description = "Rdzawy złom kryje element wykonany z większą precyzją. Może zainteresować kogoś, kto prowadzi warsztat w skażonym podnóżu."},
    [94504] = {description = "Barkskin wymagają cierpliwości od kogoś spoza nory. Neutralność oznacza, że mieszkańcy zaczynają dopuszczać bohatera do własnych spraw."},
    [94782] = {description = "Kruk odsyła bohatera od rozbitych czarnoksiężników na zachód. W tym wariancie potrzebę pomocy ocalałej Hordzie przedstawia Zet’gan."},
    [95107] = {description = "Deeproar znalazł własne miejsce wśród Deadwood i stał się ich wodzem. Jego laska jest dla Pinespeakera dowodem, że gniazdo przywódcy zostało rozbite."},
    [95108] = {description = "Deadwood przygotowują rytualne mieszanki w kotłach, a następnie dają je swoim ludziom. Pinespeaker chce przerwać wytwarzanie mikstury i usunąć prowadzących obrzęd."},
    [95218] = {description = "Rozmówca utracił dawną pewność w wierze i obawia się następstw wojny. Sprawa ocalałych prowadzi do Sefiry, która zna sytuację ich osady."},
    [95273] = {description = "Badanie próbki wykazało, że zanieczyszczenie da się potraktować osobno od konfliktu z Deadwood. Fennar wysyła tonik do źródła w ich norze."},
    [95316] = {description = "Felflick zauważył, jak szyszki oddziałują na spaczoną maź. Zamiast zostawić tę reakcję czarnoksiężnikom, proponuje użyć jej przeciw stanowiskom Ashen Reign."},
    [95317] = {description = "Ashen Reign opisują wyniki prób z popiołem i energią fel. Zebrane notatki pozwalają odtworzyć eksperymenty poza ich obozem."},
    [95318] = {description = "Akolici obsługują eksperymenty Ashen Reign. Ich usunięcie ograniczy liczbę osób mogących podtrzymywać prace w skażonym obozie."},
    [95319] = {description = "W sadzawkach spaczonej krwi narastają kryształy. Oprócz zwykłych próbek potrzebny jest okaz, który nadaje się do zbadania bez domieszek."},
    [95320] = {description = "W pobliżu wejścia do obozu zamknięto rozgadanego demona. Jego słowa mogą ujawnić, co przywoływacze robią z istotami związanymi z ich czarami."},
    [95378] = {description = "Trzej przywódcy odpowiadają za część działań Ashen Reign. Felflick żąda kości każdego z nich po uderzeniu w górę hierarchii kultu."},
    [95379] = {description = "Felflick pamięta, że Brashann go zniewolił. Chce odebrać mu kamień duszy, żeby uniemożliwić czarnoksiężnikowi proste uniknięcie konsekwencji walki."},
    [95380] = {description = "Felowa maź występuje w obozie w ilościach świadczących o rozległych próbach. Felflick potrzebuje próbek do zrozumienia, co czarnoksiężnicy nagromadzili w kotlinie."},
    [95568] = {description = "Ketharas widzi na Hyjal zarówno zniszczenia wojenne, jak i szansę na odrodzenie. Nieskażone nasiona pozwolą przywracać roślinność bez przenoszenia zanieczyszczenia."},
    [95569] = {description = "Sowy pozostają w gniazdach narażonych na skażenie i ataki pobudzonych stworzeń. Ketharas chce uratować jaja, żeby wykluły się w bezpieczniejszym miejscu."},
    [95611] = {description = "Ketharas odprawia rytuał szacunku dla zwierząt zabranych ze zboczy. Złożenie szczątków przy kaplicy oddaje naturze część tego, co od niej wzięto."},
    [95766] = {description = "Po pierwszych pracach nad odnową na południowo-zachodnim zboczu pojawia się nietypowy ptak. Spotkanie prowadzi do miejscowych sił zainteresowanych losem góry."},
    [95769] = {description = "Mez’dan łata ubrania i wyposażenie po latach bytowania w górach. Bele Runecloth uzupełniają materiał potrzebny całej osadzie."},
    [95793] = {description = "Demony Legionu pozostawiły straże w Dae’gun. Zlecenie ma rozbić oddział felguardów w miejscu, które nadal nosi ślady natarcia."},
    [96003] = {description = "Połączenie naczyń stworzyło oko zdolne odbierać moc. Trzeba użyć go na Bethra’zelu i Mazzogorze przed zadaniem ostatniego ciosu."},
    [96025] = {description = "Elaena prosi, by po zakończeniu spraw na niższych stokach podążyć drogą w górę. Jej przyjaciółka czeka przed kolejnym etapem przedsięwzięcia."},
    [96077] = {description = "Daythor rozpoznaje pamiątkę po Thomasie Belle’u. Pierścień ma trafić do Michelle w oberży w Elwynn jako materialny ślad jego losu."},
    [96131] = {description = "Lekko świecąca gałąź wymaga kogoś, kto zna magię drzew i działanie skażenia. Bohater ma zanieść ją do pustelnika Ketharasa."},
    [96145] = {description = "Wormwing zajęli dawną okolicę sanktuarium Aviany. Phoebe reprezentuje Highfeathers i zna przebieg napaści na jej własny lud."},
    [96252] = {description = "W gniazdach Wormwing leżą bransolety zabrane siostrom Phoebe. Ich odzyskanie daje jej pamiątki, których nie zdążyła ocalić podczas zasadzki."},
    [96255] = {description = "Kości i skażona maź połączyły się w istotę reagującą na ruch. Po ożywieniu zlepku trzeba powstrzymać go u źródła."},
    [96262] = {description = "Zdrowe drzewa dają szyszki o właściwościach odmiennych od felowych zarośli. Kruk ma dla nich plan w sprawie czarnoksiężników Ashen Reign."},
    [96296] = {description = "Pod wypukłościami drzew płynie zielona skażona żywica. Usunięcie guzów pokazuje, jak głęboko fel wszedł w okoliczny las."},
    [96301] = {description = "Jad w sercu Ghansuroka został po jego śmierci. Woda Studni pozwala sprawdzić, jak starożytna magia reaguje z trucizną chimery."},
    [96302] = {description = "Nad pozostałościami Archimonde’a nadal unosi się skażenie. Przygotowane kadzidło Marna ma ochronić okoliczne powietrze przed jego działaniem."},
    [96303] = {description = "Po bitwie nie wszystkie dusze przodków zniknęły spod Nordrassilu. Zaklęta gałąź daje okazję pomóc uwięzionym ognikom."},
    [96321] = {description = "Konający Wild God przekazuje gałąź pochodzącą z Drzewa Świata. Jej skażenie i pozostała w niej moc wymagają wyjaśnienia u mieszkańców góry."},
    [96322] = {description = "Zemsta wymierzona w Ashen Reign wymknęła się spod kontroli, gdy z kości powstał zlepek. Felflick musi usłyszeć, czym skończył się jego plan."},
    [96435] = {description = "Felflick chce wrzucić kości czarnoksiężników w pobliżu ich spaczonej mazi. Ten etap domyka przygotowania do odwetu i wywołuje jego niezamierzony skutek."},
    [96494] = {description = "SI:7 bada, którędy Blackthorne podejmują posiłki. Wejście na szczyt jest ostatnim punktem obserwacji przed przekazaniem meldunku."},
    [96529] = {description = "Informacje o Blackthorne mają trafić do dowódcy wywiadu w Stormwind. Shaw otrzymuje ustalenia z góry przez zaufanego posłańca."},
    [96550] = {description = "Zdobienia pochwy pasują do opisu weterana. Przy punkcie widokowym można użyć jej, aby usłyszeć jego wspomnienie wojny."},
    [96558] = {description = "Oddział zakopał niewielki zapas przed utratą wieży. Weteran chce wiedzieć, co przetrwało pod kamieniami z czasu pożaru."},
    [96559] = {description = "W razie katastrofy Fenwick miał polegać na polowym zestawie ratunkowym. Szuka go po rozrzuceniu sprzętu podczas nieudanego lądowania."},
    [96561] = {description = "Zapis weterana przypomina staw, nad którym jego oddział odkładał wojenne obowiązki. Poszukiwanie miejsca prowadzi do ruin tartaku Przymierza."},
    [96601] = {description = "Ten wpis dotyczy zdobycia zaufania kury i przyniesienia jej czegoś odpowiedniego. Interakcja z oswojonym ptakiem jest częścią zlecenia."},
    [96616] = {description = "Hyjal Silphium jest miejscowym składnikiem okładu. Roślinę zbiera się dla ludzi wyczerpanych życiem w odciętym obozie."},
    [96622] = {description = "Z zebranych ziół zrobiono środek łagodzący ból. Okład ma trafić do Enho i Maruke, dwóch osób potrzebujących odpoczynku."},
    [96666] = {description = "Barkskin uznali bohatera za pomocnego przybysza. Kolejne czyny przeciw ich wrogom i uszanowanie zwyczajów mogą podnieść zaufanie do poziomu przyjaźni."},
    [96674] = {description = "Mirt zagubił owce, które uciekły z zagrody. Prosi bohatera znanego z walk z Plagą o znacznie bardziej przyziemną pomoc."},
    [96676] = {description = "Po przekazaniu meldunku wywiad przygotowuje rozkazy i wyposażenie dla swoich ludzi. Johun odbiera je w obozie na górze."},
    [96796] = {description = "Część wyróżniająca się wśród odpadków nadaje się do dalszej obróbki. Może ją wykorzystać Kaylaena, która wycofała się do warsztatu na niższych stokach."},
    [96830] = {description = "Wspomnienie o człowieku porwanym przez chimerę łączy się ze śladami Hordy. Poszukiwania prowadzą do północno-zachodniej części góry."},
    [96833] = {description = "Świadek zdołał nazwać chimerę, która go zaatakowała. Ostrzeżenie o Ghansuroku ma dotrzeć do kolejnych grup na Hyjal."},
    [96930] = {description = "Ketharas ocenia, że gałąź odzyskana przez Veliciana może przeciwstawić się mocy Ve’hana. Kruk może pomóc uzupełnić to, czego brakuje druidowi."},
    [96931] = {description = "Jereman pozostawiła podobiznę kruka na moście nad Cradle of Tranquility. Uruchomienie jej pozwala wezwać Wild God przed dalszą wspinaczką."},
    [96939] = {description = "Jereman zna bóstwo, które rozumie zależność między życiem a jego rozkładem. Marrosis może wskazać składnik niezbędny w planie Ketharasa."},
    [96957] = {description = "Podopieczni Marrosisa pomagają zwracać składniki martwych istot do gleby. Zbieranie wybielonych kości pokazuje znaczenie tego etapu życia góry."},
    [96959] = {description = "Yashiro dotarł do miejsca bitwy za późno, by w niej uczestniczyć. Ogień w Dae’gun daje mu sposób wyzwania dowódców, którzy zostali po wojnie."},
    [96964] = {description = "Do planu Ketharasa potrzeba mocy zdolnej przetrwać własny przepływ. Marrosis odsyła do Renalarda, który może wiedzieć, gdzie ją znaleźć."},
    [96971] = {description = "Po wojnie wojska porzuciły zapasy w lasach Renalarda. Wild God prosi o odzyskanie ich, nim dalej posłużą mieszkańcom wypaczonych obozów."},
    [96978] = {description = "Zmiana układu sił zaniepokoiła dzikie istoty przywykłe do własnych ról na górze. Kala’th jest kolejnym rozmówcą w sprawie odwróconych instynktów."},
    [96979] = {description = "Galvinquam podjął wspinaczkę, by oddać cześć Drzewu Świata, ale brakuje mu sił. Woda z mijanego wodospadu pomoże mu dojść na szczyt."},
    [96983] = {description = "Ogniska mają wywabić demony w obozie. Bohater towarzyszy Yashiro w marszu przez Dae’gun, gdzie na ich widok zjawiają się również dowódcy."},
    [96991] = {description = "Nawet lżejszy pakunek wyczerpuje druida na stromym szlaku. Dostarczenie jego rzeczy Marnowi pozwala pielgrzymowi skupić się na dotarciu do celu."},
    [96992] = {description = "Johun potrzebuje okuć i gwoździ, których nie ma w bieżącym zapasie. Można je odzyskać ze spalonych budynków w Cradle of Tranquility."},
    [96998] = {description = "Przy szkielecie trolla walczącego włócznią przetrwał pakiet do barw wojennych. Znak z pola bitwy może pomóc w rozpoznaniu poległego."},
    [96999] = {description = "Znaleziony pakiet nosi barwy kogoś z Sen’jin. Po latach warto odnieść go ludziom, którzy pamiętają własnych poległych."},
    [97000] = {description = "Abigail pamięta naukę obróbki drewna u ojca Lawrence’a. Szuka wieści o nim w obozach, gdzie miał osiąść wojenny transport."},
    [97001] = {description = "W zachowanej księdze zapisano interesy i prywatne sprawy rodziny Sawyerów. Znalezisko z góry należy przekazać Abigail w Undercity."},
    [97006] = {description = "Abigail dopisała własne dane do księgi rodziny. Bauhaus może formalnie potwierdzić jej prawa na podstawie tych zapisów."},
    [97007] = {description = "Bauhaus opatrzył strony wymaganymi pieczęciami. Po powrocie potwierdzona dokumentacja trafi do Abigail, która może prowadzić dalej sprawę spuścizny."},
    [97009] = {description = "Maerion pamięta, że pozostawiono go rannego, gdy inni uciekali z pola walki. Ze szpikulców felhoundów przygotowuje narzędzie do własnego ataku."},
    [97010] = {description = "Maerion czeka na sygnał, by uderzyć w demony. Runiczny ładunek z wieży Hordy wyznacza moment rozpoczęcia jego wyprawy."},
    [97119] = {description = "Ortak odpowiada zarówno za duchowe potrzeby mieszkańców, jak i za posiłki. Po latach improwizowania przyda mu się gotowe danie z mięsa góry."},
    [97490] = {description = "Wśród złomu brakuje użytecznego elementu do maszyny. Zleceniodawca chce zbadać mrozowy mech rosnący na olbrzymie Hailspite w Winterspring."},
    [99670] = {description = "Jereman opuściła lodge i może już wysłuchać relacji o tym, co się stało. Powrót do Cradle of Tranquility zamyka tę część sprawy."},
    -- Uzupełnienia poprzednich pakietów
    [17] = {description = "Niezwykłe fioletowe grzyby znalezione na wykopaliskach mogą pomóc w warzeniu odtrutek. Próbki trafiają do alchemika własnej frakcji do dalszych prób."},
    [2202] = {description = "Niezwykłe fioletowe grzyby znalezione na wykopaliskach mogą pomóc w warzeniu odtrutek. Próbki trafiają do alchemika własnej frakcji do dalszych prób."},
    [636] = {description = "Opowieść o księżniczce ziemi odsyła do kryształu w Arathi. Znaleziony w górach odłamek pozwala przemówić komuś uwięzionemu pod powierzchnią."},
    [704] = {description = "Ostatni meldunek Agmonda dotyczył kamiennych urn. Wydobyte naczynia pozwolą Ironbandowi podjąć pracę, której badacz nie przeżył."},
    [709] = {description = "Theldurin uciekł od ludzi, których teraz boi się nawet nazwać. Tablica Ryun’eha z Uldamanu ma pomóc mu zrozumieć zagrożenie i znaleźć sposób obrony."},
    [721] = {description = "Hammertoe przepadł podczas wykopalisk. League niepokoi się, że Shadowforge próbują wydobyć z niego wiedzę o tytanicznych znaleziskach."},
    [722] = {description = "Odnaleziony Hammertoe prosi o odzyskanie własnego amuletu. Wśród krasnoludów Shadowforge pozostał przedmiot związany z jego pracą w podziemiach."},
    [1139] = {description = "Sama interwencja przeciw Shadowforge nie kończy wyprawy Hammertoe’a. Tablica dotycząca woli tytanicznych stworzeń ma trafić do doradcy Ironforge."},
    [1360] = {description = "Krom zostawił osobistą własność w wykopaliskach, z których musiał uciec. Skrzynia w północnej sali ma zwrócić dawnemu kopaczowi cenną pamiątkę."},
    [2198] = {description = "Spod nalotu na zniszczonej biżuterii widać ślady misternych zaklęć. Wariant Przymierza prowadzi najpierw do rozpoznania rzemieślnika, który wykonał ozdobę."},
    [2199] = {description = "Talvash rozpoznaje własną robotę, lecz potrzebuje zapłaty za dalsze informacje. Srebrne sztaby dają jubilerowi szansę zarobić po utracie renomy."},
    [2200] = {description = "Talvash pamięta człowieka, który ostatni nosił naszyjnik. Poszukiwania paladyna prowadzą z powrotem do Uldamanu."},
    [2201] = {description = "Zapis paladyna pozwala ustalić położenie trzech klejnotów. Po odzyskaniu kamieni można skontaktować się z Talvashem przy użyciu jego fiolki."},
    [2204] = {description = "Odzyskane kamienie trzeba zasilić, aby przywrócić magię naszyjnika. Talvash kieruje po źródło mocy do najpotężniejszego konstruktu Uldamanu."},
    [2240] = {description = "Dziennik Baeloga prowadzi do ukrytej komnaty Khaz’mul. Liga Odkrywców chce potwierdzenia, że wejście da się rzeczywiście otworzyć."},
    [2278] = {
        description = "Po pokonaniu Archaedasa można wysłuchać strażnika stojącego przy Dyskach Norgannona. Zapisy obejmują historię dawnych prac tytanów i ich kamiennych sług.",
        tip = "Po Archaedasie wejdź do skarbca. Kliknij Dyski Norgannona, wysłuchaj Stone Watchera i wróć do dysków po miniaturę. Dziennik pokaże wtedy oddanie poza instancją.",
    },
    [2279] = {description = "Przy ponownym dotknięciu dyski dają bohaterowi ich miniaturę. Liga Odkrywców w Ironforge może zbadać wersję wyniesioną ze skarbca."},
    [2280] = {
        description = "Miniatura pozwala wynieść zapis Norgannona poza skarbiec. Horda zanosi ją do mędrców w Thunder Bluff, żeby poznali historię zachowaną w Uldamanie.",
        tip = "Z miniaturą dysków z Uldamanu leć do Sage Truthseekera w Thunder Bluff, w okolicy 35, 47.",
    },
    [2283] = {
        description = "Droffersowie szukają naszyjnika po paladynie zaginionym w podziemiach. Dla handlarzy wartość mają przede wszystkim kamienie, które według opowieści osadzono w ozdobie.",
        tip = "Shattered Necklace wypada już z przeciwników na wykopaliskach przed portalem Uldamanu. Oddaj go Dranowi Droffersowi w Orgrimmarze i weź Necklace Recovery, Take 2, zanim zaczniesz pełny run.",
    },
    [2284] = {
        description = "Droffersowie przyjęli oprawę pozbawioną klejnotów. Powrót do miejsca śmierci paladyna ma wskazać, gdzie trafiły brakujące kamienie.",
        tip = "Za portalem szukaj Remains of a Paladin. Oddaj im ten etap i od razu weź Translating the Journal do Kargath. To rozmowa z Jarkalem odblokowuje zbieranie klejnotów i źródła mocy.",
    },
    [2318] = {
        description = "Zapis paladyna jest na razie nieczytelny dla znalazcy. Najbliższą szansą na przekład jest Jarkal w Kargath.",
        tip = "W Uldamanie, za portalem, porozmawiaj z Remains of a Paladin i weź jego pamiętnik. Zanieś go Jarkalowi Mossmeldowi w Kargath, by przygotować etap zbierania klejnotów.",
    },
    [2338] = {description = "Jarkal w zamian za przekład chce przez chwilę zatrzymać naszyjnik. Troll wierzy, że potrafi przywrócić magię, której Droffersowie szukają tylko dla zysku."},
    [2339] = {
        description = "Oprawa wymaga trzech klejnotów i własnego zasilania. Przekład dziennika pozwala zebrać części, a brakujące źródło można odzyskać od Archaedasa.",
        tip = "W instancji zbierz cztery rzeczy. Topaz jest w Conspicuous Urn w Dig Two przy trzech krasnoludach, rubin w Shadowforge Cache w sali Galgann Firehammera, szafir przy Grimloku, a źródło mocy przy Archaedasie. Komplet oddaj Jarkalowi w Kargath.",
    },
    [2340] = {description = "Jarkal prosi o dotrzymanie umowy z handlarzami. Złom naszyjnika i zawiniątko klejnotów jadą do Drana, a troll zajmuje się dalszą pracą osobno."},
    [2341] = {description = "Dran dostał odzyskane materiały i rozliczył własną część układu. Powrót do Kargath pokaże, czy Jarkal zdołał ustabilizować magię naszyjnika."},
    [2342] = {description = "Patrick pamięta położenie własnej skrzyni w podziemiach. Odzyskany rodzinny skarb może zmienić jego sytuację po latach pracy przy nietoperzach."},
    [2361] = {description = "Ten etap zapisuje rozliczenie odtworzenia klejnotu u Talvasha. Stanowi część historii odzyskania biżuterii po zaginionym paladynie."},
    [2398] = {description = "Po najazdach troggów badacze stracili kontrolę nad wykopaliskami i kontakt z własnymi ludźmi. Stormpike chce odnaleźć Baeloga na miejscu."},
    [2418] = {description = "Rigglefuzz widział, jak Shadowforge badają dwie odmiany kamieni mocy. Chce zgromadzić obie, żeby samemu porównać właściwości ich energii."},
    [2768] = {description = "Inżynier Bilgewhizzle zarzuca sierżantowi Bly’owi przywłaszczenie przyrządu. Zwrot różdżki ma pozwolić mu znów znajdować wodę w Tanaris."},
    [2770] = {
        description = "Wizzle słyszał o bestii, którą Sandfury przyzywają z sadzawki. Jej naładowana łuska ma wartość dla ludzi zajmujących się urządzeniami na Shimmering Flats.",
        tip = "Przed wejściem ustal, kto w drużynie ma Mallet of Zul’Farrak. Do zrobienia młota weź Sacred Mallet od Qiagi the Keeper przy Altar of Zul i użyj go przy ołtarzu na szczycie Jintha’Alor. W instancji uderz młotem w gong przy basenie, zabierz łuskę Gahz’rilli i zanieś ją Wizzle’owi na tor wyścigowy w Thousand Needles.",
    },
    [2846] = {description = "Tabetha pamięta tiarę jako skupisko znacznej mocy. Szuka kogoś, kto odzyska ją od trolli z Zul’Farrak."},
    [2861] = {description = "Mage zna Tabethę jako koleżankę mającą sprawę do trolla Sandfury. Wyprawa do Dustwallow daje okazję usłyszeć jej warunki bez pośrednika."},
    [2864] = {description = "Dostawa skorup od kuzyna Tran’reka opóźnia się. Goblin z Booty Bay woli najpierw wysłać do niego kogoś z wiadomością."},
    [2865] = {description = "Skorupy pustynnych skarabeuszy nadają się na trwały materiał budowlany. Tran’rek potrzebuje okazów, które pozostają całe mimo walki."},
    [2936] = {description = "Gadrin szuka imienia pajęczego bóstwa czczonego przez Witherbark. Tablica Theki w Zul’Farrak rozwiązuje część zagadki dotyczącej źródła trollowego jadu."},
    [2991] = {description = "Grimshade gotów jest pomóc w poszukiwaniach gryfa, jeśli odzyska medalion. Nosi go Nekrum, związany z obroną schodów Zul’Farrak."},
    [3042] = {description = "Trenton chce wykorzystać piaskowy środek do hartowania wyrobów Sandfury. Potrzebuje zapasu w fiolkach wyniesionych z miasta trolli."},
    [3375] = {description = "Gdy zaginie fiolka służąca do porozumienia z Talvashem, jubiler może przygotować następną. Potrzebuje mikstury, węgla i nektaru jako składników."},
    [3527] = {description = "Proroctwo opisuje sposób okiełznania esencji Hakkara. Yeh’kinya musi złożyć tablicę z części posiadanych przez Thekę i hydromantkę Velrathę."},
    [3788] = {description = "Quintis interesuje się badaniami nad Morrowgrain. Posłaniec ma spotkać się z nim w Feathermoon, żeby poznać pytania zadawane przez uczonych."},
    [3791] = {description = "Quintis chce wyjaśnić, dlaczego Fandral zużywa tak wiele Morrowgrain. Próbki przekazane w Feathermoon pozwalają mu prowadzić własne badanie."},
    [3792] = {description = "Po pierwszych ustaleniach badacz z Feathermoon może przyjmować następne dostawy Morrowgrain. Wpis rozlicza dostawy w jego placówce."},
    [6031] = {description = "Timbermaw długo unikali handlu z przybyszami. Meilosh prosi zaufanego bohatera o Runecloth, które jego lud poznał dzięki rzadkim kontaktom z elfami."},
    [6032] = {description = "Mooncloth ma dla Timbermaw znaczenie obrzędowe. Zaopatrzenie Meilosha w ten materiał różni się od dostarczenia zwykłego płótna."},
    [8461] = {description = "Deadwood z północnego Felwood zagrażają drodze do Timbermaw Hold. Nafien chce uderzyć w wartowników, mścicieli i szamanów związanych z ich obozem."},
    [8464] = {description = "Salfa obserwuje podporządkowanych własnym wodzom Winterfall. Rozkaz obejmuje kilka grup furbolgów, które utrudniają Timbermaw przejście na stronę Winterspring."},
    [8481] = {description = "Przywódcy Timbermaw chcą dotrzeć do demona związanego z Winterfall. Ogień przy jaskini wodza ma przywołać Xandiviousa i umożliwić odzyskanie jego esencji."},
    [8484] = {description = "Posłaniec zdobył dość zaufania Timbermaw, by mówić w ich imieniu. Ofiara pokoju ma trafić do króla Magniego."},
    [8485] = {description = "Timbermaw chcą wykorzystać zdobyte zaufanie do nawiązania stosunków z Hordą. Wysłannik wiezie ich ofertę pokoju do Thralla."},
    [8970] = {description = "Bodley potrzebuje krwawej rośliny zbieranej od nag Strashaz. Wyprawa na Alcaz należy do przygotowań w sprawie dawnych towarzyszy Mokvara i Deliany."},
    [79975] = {description = "List schowany w skrzynce narzędziowej wskazuje miejsce dobrego startu ze spadochronem. Autor pozostawił ślad tam, gdzie rozbryzgi wody otaczają wysoki punkt widokowy."},
    [79976] = {description = "Autor listu postanowił ukryć swoje badania pod ziemią. Kartka zastępuje spotkanie z osobą, która była w tym miejscu chwilę wcześniej."},
    [84135] = {description = "Na brzegu leży rozbity mechanizm obcej konstrukcji. Jego części mogą wskazać, co spadło do wody i kto prowadził próbę."},
    [84137] = {description = "Odzyskany przyspieszacz wyporności daje sposób na dalsze badanie wybrzeża. Trop prowadzi ku wyspom i platformie widocznym z miejsca katastrofy."},
    [84138] = {description = "Wątek z książką wymaga rozmowy ze współpracowniczką doktora Jurgensa. Nami w Winterspring wnosi do sprawy wiedzę zespołu pracującego nad badaniem głębin."},
    [84213] = {description = "Jurgens organizuje pokaz urządzenia ingerującego w przestrzeń. Sygnał z komunikatora pozwala dołączyć do właściwego etapu eksperymentu."},
    [86615] = {description = "Redstone zapodział torbę z oficjalnymi wiadomościami podczas służby u Wildhammerów. Odzyskanie jej wewnątrz twierdzy chroni korespondencję dyplomatyczną."},
    [86620] = {description = "Wildhammerowie dobrze radzą sobie z hodowlą gryfów, ale część jaj pozostaje bez opieki. Talonaxe prosi o przeniesienie porzuconych lęgów do bezpiecznego miejsca."},
    [86798] = {description = "Po osłabieniu satyrów jest okazja uderzyć w ich dowódcę. Gorn One Eye ma zdecydować, czy Timbermaw wesprą tę część walki."},
    [93162] = {description = "W Searing Gorge można znaleźć głowę wielkiego golema wojennego. Odszukaj obie ręce i obie stopy Obliteratora i zanieś je do głowy, by złożyć konstrukt."},
    [95006] = {description = "Orokai próbuje odczytać z gałęzi ślad mocy odebranej jej źródłu. Bohater ma być przy nim, gdy pokaże wynik swojego kontaktu z przedmiotem."},
    [96209] = {description = "Zdolności Orokai mogą pomóc rozpoznać pochodzenie gałęzi. Strażnik czeka w Moonglade, dokąd należy zabrać znalezisko."},
    [96602] = {description = "Wpis dotyczy dalszych dostaw niestabilnych cząstek do badania zakłóceń magii. W danych zachował się jako osobna pozycja po podstawowej próbce."},
    [96603] = {description = "Rhonin bada zaburzenia w przepływie mocy poza miastem. Celindra zbiera próbki w Dalaranie podczas jego nieobecności."},
    [96609] = {description = "Smak wina z Silvermoon przypomina Arille’owi o produkcie cenionym w jego domu. Dostawa z rodzimych winnic ma trafić do Dalaranu."},
    [96812] = {description = "Danneth postanowił przyjąć Randala do siebie. Aria ma dowiedzieć się w sierocińcu, że chłopiec odzyska więź z rodziną."},
    [96912] = {description = "Organizator pola pojedynków stawia przed uczestnikami cotygodniowe próby. Pierwsze wezwanie sprawdza ich wytrwałość w serii pojedynków."},
    [97270] = maulTrophy("The Razza", "Razza's Heart"),
    [99233] = maulTrophy("Skarr the Unbreakable", "Skarr's Broken Gauntlet"),
    [99234] = maulTrophy("Mushgog", "Mushgog's Crown of Thorns"),
    [97271] = {endpoints = spectator, reward = {items = {277559, 1}},
        description = "Griniblix obserwuje otwartą arenę PvP na dziedzińcu między wejściami do Dire Maul w Feralas.",
        tip = "Zanieś Griniblixowi trzy trofea z areny, żeby zdobyć Shen'dralar Relic.\nThe Razza — Razza's Heart\nSkarr the Unbreakable — Skarr's Broken Gauntlet\nMushgog — Mushgog's Crown of Thorns"},
    [98426] = {description = "Wpis techniczny z oznaczeniem REUSEME. Brakuje mu treści zadania oraz potwierdzonego zleceniodawcy."},
    [98529] = {description = "Wpis dotyczy zapotrzebowania na skrzynki Junkboxes. W bazie nie ma rozwiniętej rozmowy wyjaśniającej warunki i odbiorcę dostawy."},
    [99194] = {description = "Ta pozycja zachowuje rozliczenie darowizny Runecloth. Sam wpis nie wskazuje, w jakich okolicznościach można oddać partię płótna."},

    -- Additional quest cards for dungeon and class routes.
    [1049] = { -- Compendium of the Fallen
        description = "Sage Truthseeker chce odzyskać kronikę przechowywaną przez Szkarłatną Krucjatę w klasztornej bibliotece.",
        tip = "W Scarlet Monastery: Library przejrzyj półki przed salą Doana. Kliknij wystające z półki Compendium of the Fallen. Oddaj książkę Sage Truthseekerowi w Thunder Bluff. Jeśli masz też Test of Lore, zabierz drugą książkę przed wyjściem.",
    },
    [1051] = { -- Vorrel’s Revenge
        description = "Vorrela torturowano w klasztorze, a Nancy Vishas zabrała jego obrączkę. Vorrel chce, żeby wróciła do jego żony.",
        tip = "Weź zadanie u Vorrela w Graveyard. Po wyjściu szukaj Nancy Vishas przy domu z pomostem nad jeziorem Lordamere w Alterac. Możesz zaczekać, aż wyjdzie na pomost, żeby walczyć z nią osobno. Pierścień oddaj Monice w Tarren Mill.",
    },
    [1160] = { -- Test of Lore
        description = "Parqual chce sprawdzić, czego Szkarłatna Krucjata uczyła o początkach zagrożenia ze strony nieumarłych.",
        tip = "W Scarlet Monastery: Library kliknij Beginnings of the Undead Threat na półce. Compendium of the Fallen to druga książka w tym skrzydle. Z Beginnings wróć do Parquala w Undercity.",
    },
    [3523] = { -- Scourge of the Downs
        description = "Belnistrasz prosi o pomoc w odcięciu dzikoludów od źródła mocy Plagi. Najpierw daje ci znak zaufania.",
        tip = "W Razorfen Downs porozmawiaj z Belnistraszem przy klatkach. Przyjmij zadanie i oddaj mu Oathstone otrzymany przy rozmowie. Niech każdy chętny w grupie zrobi to przed uruchomieniem eskorty.",
    },
    [3525] = { -- Extinguishing the Idol
        description = "Belnistrasz potrzebuje osłony, żeby przerwać działanie idola, przy którym zbierają się dzikoludy.",
        tip = "Gdy wszyscy oddadzą Scourge of the Downs, jedna osoba uruchamia eskortę, a pozostali do niej dołączają. Broń Belnistrasza przy idolu do końca rytuału. Na miejscu kliknij palenisko, które po sobie zostawił.",
    },
    [7044] = { -- Legends of Maraudon
        description = "Cavindra szuka pozostałości berła Celebrasa, które rozdzielono między strażników Maraudonu.",
        tip = "Weź zadanie u Cavindry przed pomarańczowym portalem Maraudonu. Noxxion i Lord Vyletongue mają dwie części berła. Po zebraniu obu pokonaj Celebras the Cursed i porozmawiaj z Celebras the Redeemed w tej samej komnacie.",
    },
    [7067] = { -- The Pariah’s Instructions
        description = "Wygnany centaur prosi o odzyskanie klejnotów należących do dawnych chanów Maraudonu.",
        tip = "Zacznij u Centaur Pariah w południowym Desolace. Przed portalami Maraudonu pokonaj The Nameless Prophet, żeby zdobyć Amulet of Spirits. Używaj amuletu na bezcielesnych chanach, żeby móc z nimi walczyć i zebrać pięć klejnotów. Szukaj chanów przed portalami oraz w obu skrzydłach.",
    },
    [8410] = { -- Elemental Mastery
        description = "Bath’rah sprawdza, czy szaman potrafi pozyskać esencję każdego z czterech żywiołów.",
        tip = "Zbierz lub kup po jednej sztuce Elemental Air, Fire, Earth i Water. Oddaj je Bath’rahowi przy rzece na północ od Tarren Mill. Kolejny etap, Spirit Totem, prowadzi do Western Plaguelands, a Da Voodoo do Sunken Temple.",
    },
    [93404] = { -- Rot and Regret
        description = "Woodwyrd czuje płomienie starożytnego drzewa nawet po śmierci. Woda z podziemi Maraudonu może je ugasić.",
        tip = "W Maraudonie zejdź do basenu Rotgripa pod salą księżniczki. Kliknij mały gejzer przy kamiennym moście, żeby zebrać Vial of Earth Song Water. Po powrocie użyj fiolki na płonącym drzewie obok Woodwyrda w Forlorn Gardens.",
    },
    [93604] = { -- Agamaggan’s Blood
        description = "Kog’thug chce krwi Agamaggana z Razorfen Downs, zanim odda naszyjnik, którego szuka Woodwyrd.",
        tip = "Przy portalu do Razorfen Downs odwróć się od wejścia i idź prawą rampą w górę przez mostek. Kliknij czerwony kocioł przed instancją, zabij przywołanego elitarnego przeciwnika i zabierz Virulent Blood of Agamaggan dla Kog’thuga.",
    },
    [95775] = { -- The Drowned City
        description = "Kin’weelay szuka zapisu dziejów I’lalai, dawnego miasta trolli. Odbitki z ruin pozwolą mu odczytać tekst zachowany w dawnym zandali.",
        tip = "Kliknij cztery tablice I’lalai. Pierwsza jest po lewej u dołu schodów przy basenie, druga obok Var’Taki, trzecia w paszczy czaszki przy Captain Dreadrise, a czwarta za finałowym bossem Min’loth the Serpent. Sprawdź w dzienniku komplet przed wyjściem.",
    },
    [96335] = { -- The Man in the Iron Chains
        description = "Mason przeżył przesłuchania, lecz wciąż jest przykuty. Klucz trzyma ten, który go przesłuchiwał.",
        tip = "Zostawcie The Questionera przy życiu, aż pokonacie finałowego bossa. Wtedy każdy chętny bierze questa od Masona Connery’ego. Wróćcie po Ornate Shackle Key z The Questionera i użyjcie go, by uwolnić Masona.",
    },
    [96775] = { -- Zum’rah’s Head
        description = "Mazu’kon ma osobisty spór z znachorem Sandfury, po którego wysyła cię do Zul’Farrak.",
        tip = "Przed Zul’Farrak weź zadanie od Mazu’kona w Gev’rek w północno-zachodnim Mulgore (32.5, 20.6). W instancji zabierz głowę Witch Doctor Zum’raha i wróć z nią do Mazu’kona.",
    },
    [96776] = { -- An’she’s Radiance
        description = "Olana miała wizję jasnego kryształu, który uważa za znak An’she. Chce wynieść go z podziemi pod otwarte niebo Mulgore.",
        tip = "Przed wyprawą odwiedź Olanę Brighthoof w północno-zachodnim Mulgore (32.6, 24.0). W głębi Maraudonu kliknij kryształ obok Landslide’a i zanieś go Olanie.",
    },
    [97196] = { -- The Coldbringer’s Eye
        description = "Kula Amnennara pozwala mu śledzić działania sług Plagi. Odzyskana posłuży do wytropienia jego agentów.",
        tip = "Przy Amnennarze w Razorfen Downs znajdź i kliknij niebieską kulę. To przedmiot do The Coldbringer’s Eye. Głowę Amnennara do Bring the End zabierz osobno z łupu bossa.",
    },
    [3861] = {
        description = "Kurczak na farmie zainteresuje się tobą, gdy odpowiesz mu gdakaniem. Przynieś mu paszę od farmera Saldeana, a dostaniesz jajko, z którego wykluje się twój towarzysz.",
        tip = "Użyj /chicken przy kurczaku. Zdobądź Special Chicken Feed i użyj /cheer przed oddaniem.",
    },
    [97583] = {
        description = "Excitable Slime reaguje na twój taniec, ale łatwo się rozprasza. Nakarm go odżywczą mazią, a zyskasz niezwykłego towarzysza.",
        tip = "Kup Nutritious Slime Sludge. Jeśli śluz nie reaguje, ponownie użyj /dance obok niego.",
    },

    -- Blackrock Depths
    [3801] = {description = "Franclorn Forgewright zaprojektował Shadowforge City dla Dark Ironów. Jego duch może wskazać, jak zdobyć klucz do miasta, które kiedyś zbudował.", tip = "Porozmawiaj z duchem Franclorna w Blackrock Mountain. Podejdź do niego jako duch własnej postaci."},
    [3802] = {description = "Klucz zaprojektowany przez Franclorna wiąże się z jego dawnym młotem, Ironfelem. Fineous Darkvire nosi teraz młot, którego miejsce spoczynku wyznacza posąg budowniczego.", tip = "Zabierz Ironfel Fineousowi Darkvire’owi, a potem użyj młota przy posągu w Shrine of Thaurissan."},
    [3907] = {description = "Thunderheart bada, jak Dark Ironowie wykorzystują potęgę żywiołu ognia. Pokonanie Incendiusa ma pozwolić odzyskać wskazówki ze źródła, które krasnoludy trzymają pod ziemią."},
    [3981] = {description = "Kargath straciło kontakt z dowódcą Gor’shakiem. Rysunek przedstawia orka za kratami i wskazuje na więzienie Dark Ironów w Blackrock Depths."},
    [3982] = {description = "Uwolnienie Gor’shaka przyciąga uwagę straży więziennej. Jego zeznania będą znacznie użyteczniejsze dla Hordy, jeśli uda się odeprzeć nadchodzący atak.", tip = "Oczyść korytarz przy celi przed rozpoczęciem obrony Gor’shaka."},
    [4001] = {description = "Gor’shak wskazuje innego więźnia, Kharana Mighthammera. Krasnolud wie, co stało się z Moirą Bronzebeard. Thrall chce usłyszeć tę wersję wydarzeń."},
    [4002] = {description = "Wieści z więzienia trafiają do Thralla. Ustalenie losu córki Magni’ego wciąga Hordę w spór pomiędzy dwoma krasnoludzkimi dworami."},
    [4003] = {description = "Thrall postanawia uderzyć w cesarza Dark Ironów i wyprowadzić Moirę z pałacu. Powodzenie misji zależy od tego, czy córka króla przeżyje walkę.", tip = "W sali tronowej skup drużynę na Dagranie Thaurissanie. Moira musi przeżyć."},
    [4004] = {description = "Spotkanie z Moirą przynosi odpowiedź na pytanie o jej los. Thrall w Orgrimmarze czeka na relację z sali tronowej."},
    [4024] = {description = "Dochodzenie w sprawie czarnych smoków prowadzi pod Blackrock Mountain. Bael’Gar strzeże przejść w głębi twierdzy, a jego szczątki są potrzebne do eksperymentu z przygotowaną smoczą łuską.", tip = "Po zabiciu Bael’Gara użyj na jego ciele Altered Black Dragonflight Molt."},
    [4063] = {description = "Lotwil bada, jak Dark Ironowie napędzają swoje konstrukty. Potrzebuje głowy mistrza golemów i całych rdzeni z maszyn, które go chronią."},
    [4081] = {description = "Goretooth odpowiada na napaści Dark Ironów wypadem przeciw oddziałom Anvilrage. Pierwsze uderzenie ma osłabić straż i piechotę na początku kompleksu."},
    [4082] = {description = "Po uderzeniu w wartowników Goretooth każe wyeliminować zaplecze Anvilrage. Medycy, żołnierze i oficerowie utrzymują zdolność garnizonu do dłuższej walki."},
    [4083] = {description = "Przy grobowcach Dark Ironów Gloom’rel strzeże tajemnicy przetapiania Dark Iron. Złożenie metali i rubinów w kielichu to warunek nauki tej techniki."},
    [4121] = {description = "Pojmany Grark jest nadal potrzebny Lexlortowi, a okolica sprzyja próbom odbicia go. Prowadź więźnia przez Burning Steppes i Blackrock Mountain w stronę umówionego oddziału."},
    [4122] = {description = "Lexlort chce przesłuchać Grarka Lorkruba, którego widziano w warowni Blackrock w Burning Steppes. Otrzymane więzy służą do pojmania osłabionego orka."},
    [4123] = {description = "Maxwort Uberglint szuka klejnotu, który Dark Ironowie przechowują w swoim skarbcu. Serce Góry kryje się za zamkami Black Vault pod Shadowforge City."},
    [4126] = {description = "Thunderbrewowie próbują odzyskać rodzinny przepis zawłaszczony przez Hurleya Blackbreatha. Trop prowadzi do beczek w Grim Guzzler, z których korzysta jego załoga.", tip = "Rozbij beczki w sali Hurleya, pokonaj go i zanieś przepis Ragnarowi do Kharanos."},
    [4128] = {description = "Opowieść o utraconej recepturze piwa prowadzi do Ragnara Thunderbrewa. Krasnolud w Kharanos wie, gdzie szukać śladu po przepisie swojej rodziny."},
    [4132] = {description = "Goretooth chce pozbawić garnizon Dark Ironów dowództwa. Następnym celem po szeregowych żołnierzach jest generał Angerforge."},
    [4133] = {description = "Wieści o podejrzanej recepturze dotarły do Vivian Lagrave. Magini w Kargath może powiedzieć, dlaczego Horda wysyła po nią ludzi do krasnoludzkiej karczmy."},
    [4134] = {description = "Vivian szuka przepisu, który przechowuje Hurley Blackbreath. Aby go zdobyć, trzeba sprowokować karczemną załogę Dark Ironów przy jej zapasach.", tip = "Rozbij beczki w sali Hurleya w Grim Guzzler, zabierz przepis i wróć do Kargath."},
    [4136] = {description = "Sprawy rodziny Screwspigot prowadzą głęboko pod górę. Yuka czeka na dowód, że Ribbly i jego ludzie w Grim Guzzler zostali pokonani."},
    [4201] = {description = "Nagmara chce zdobyć przychylność Rocknota przy pomocy napoju, na który sama zbiera składniki. Fiolka wymaga wody ze źródła, zanim zioła i srebrne żyły staną się użyteczne."},
    [4241] = {description = "Zaginięcie marszałka Windsora grozi pogrzebaniem dochodzenia w sprawie spisku. Ragged John widział, dokąd go zabrano. Trop kończy się przy celach Dark Ironów."},
    [4242] = {description = "Windsor widzi sprawę inaczej niż jego przełożeni. Maxwell powinien poznać wieści z więzienia, by zdecydować, co zrobić z dochodzeniem prowadzonym w Burning Steppes."},
    [4263] = {description = "Jalinda Sprig chce osłabić Dark Ironów tam, gdzie najbardziej polegają na ogniu. Incendius strzeże przejścia w głębi Shadowforge City."},
    [4264] = {description = "Zmięta notatka w rękach Dark Ironów pozwala wrócić do przerwanego dochodzenia. Zanieś ją więzionemu Windsorowi, który potrafi rozpoznać znaczenie zapisków."},
    [4282] = {description = "Windsor potrzebuje dowodów, by wznowić dochodzenie. Mistrz konstruktorów Argelmach i generał Angerforge przechowują po części informacji zebranych przez marszałka."},
    [4286] = {description = "Oralius ma własne porachunki z garnizonem Dark Ironów. Ich torby zbierasz razem ze zwykłymi łupami podczas przejścia przez kompleks."},
    [4295] = {description = "Rocknot przyjmuje kolejne kufle piwa w Grim Guzzler. Rozkręcona w ten sposób awantura w karczmie może otworzyć dalsze przejście."},
    [4322] = {description = "Windsor może dokończyć śledztwo, gdy wyjdzie z więzienia. Najpierw chce odzyskać ekwipunek i wypuścić po drodze innych więźniów.", tip = "Przed rozpoczęciem eskorty umów się z drużyną i przygotujcie korytarze więzienne."},
    [4324] = {description = "Stosunki w rodzinie Screwspigot wymagają wyjaśnienia. Porozmawiaj z Yuką w Burning Steppes, żeby poznać jej sprawę i powód wyprawy do Grim Guzzler."},
    [4341] = {description = "Magni szuka świadka, który wie, jak Moira trafiła do Dark Ironów. Kharan Mighthammer pozostał w więzieniu w Shadowforge City."},
    [4342] = {description = "Kharan widział wydarzenia, na temat których do Ironforge dotarły jedynie pogłoski. Jego opowieść rzuca światło na przebieg pojmania i to, czego chce Moira."},
    [4361] = {description = "Po wysłuchaniu Kharana wracasz z raportem do Ironforge. Magni musi zdecydować, jak odpowiedzieć cesarzowi Dark Ironów i jak odzyskać córkę."},
    [4362] = {description = "Magni wysyła cię do sali tronowej po Moirę. Nakazuje pokonać Thaurissana i bezpiecznie sprowadzić księżniczkę.", tip = "Zabij Dagrana Thaurissana, oszczędź Moirę i porozmawiaj z nią po walce."},
    [4363] = {description = "Po rozmowie z Moirą masz już własną relację z pałacu. W Ironforge król Magni czeka na wieści o córce."},
    [7201] = {description = "Vivian potrzebuje materiału, w którym da się badać żywioły wykorzystywane przez Dark Ironów. Ich golemy i konstruktorzy są pierwszym tropem w poszukiwaniach esencji."},
    [7604] = {description = "Bractwo Thorium strzeże przepisu na Sulfuron Hammer. Lokhtos w Grim Guzzler może wymienić przygotowaną umowę na plany dla rzemieślnika."},
    [7848] = {description = "Kamień wydobyty przy wejściu do Molten Core służy Lothosowi Riftwakerowi do powiązania cię z wnętrzem góry. Ten etap pochodzi z łańcucha dostępu do klasycznego rajdu."},
    [9015] = {description = "Sztandar Falrina pozwala rzucić wyzwanie Theldrenowi w Ring of the Law. Drużyna musi wyjść zwycięsko z walki z jego gladiatorami, by ruszyć dalej w łańcuchu sprzętu."},
    [82062] = {description = "Rugged Traveler dopuszcza cię do tajemnicy swojej sieci informatorów. Spotkanie z nim zamyka ukrytą ścieżkę, której nagrodą są między innymi Traveler’s Symbols."},
    [97197] = {description = "Alaana Stormwalker szuka w Blackrock Depths fragmentu związanego z Firelands. Odzyskany materiał trafia do niej w Mulgore."},

    -- Blackrock Spire
    [4701] = {description = "Helendis Riverhorn dopatruje się źródła zagrożenia w hodowli worgów wewnątrz Blackrock Spire. Halycon przewodzi sforze Bloodaxe i jest celem wcześniejszym niż jej kolejne mioty."},
    [4724] = {description = "Sfora Bloodaxe dostarcza orkom worgów. Wyeliminowanie Halycon w Lower Blackrock Spire ma przerwać hodowlę u źródła."},
    [4729] = {description = "Kibler chce sprowadzić młodego worga, zanim dorośnie i zostanie przyuczony do walki. Na wyprawę daje klatkę wystarczająco mocną, by przenieść szczenię Bloodaxe.", tip = "Użyj klatki na Bloodaxe Worg Pup w komorze worgów."},
    [4734] = {description = "Tinkee przygotowała urządzenie do zabezpieczania smoczych jaj przed wykluciem. Test prototypu w wylęgarni powie jej, czy zdołasz przywieźć nietknięte próbki."},
    [4735] = {description = "Po sprawdzeniu prototypu Tinkee prosi o serię próbek z tej samej wylęgarni. Smocze jaja i moduł urządzenia trzeba dostarczyć razem do Flame Crest."},
    [4742] = {description = "Vaelan szuka trzech klejnotów używanych przez dowódców klanów Smolderthorn, Spirestone i Bloodaxe. Osadzone w pustej pieczęci pozwolą odtworzyć przedmiot łączący dolną i górną część twierdzy."},
    [4743] = {description = "Odtworzona pieczęć wymaga smoczego ognia. Vaelan wysyła cię do Emberstrife’a na bagnach Dustwallow, gdzie trzeba zmusić smoka do wypalenia znaku."},
    [4764] = {description = "Mayara Brightwing wysyła cię po klamrę Doomriggera. Odzyskany przedmiot stanie się częścią przesyłki, którą chce wysłać do Stormwind."},
    [4765] = {description = "Mayara zapakowała odzyskane znalezisko. Remington Ridgewell czeka na skrzynię w Stormwind, z dala od patrolowanej przez orków twierdzy."},
    [4766] = {description = "Sprawa przesyłki Ridgewella wymaga kontaktu z Mayarą Brightwing. Na miejscu w Burning Steppes poznasz jej plan odzyskania klamry Doomriggera."},
    [4768] = {description = "Vivian Lagrave bada tablicę przechowywaną w Blackrock Spire. Zabezpiecz kamienny dokument i zanieś go do Kargath na dalsze oględziny."},
    [4769] = {description = "Kargath szuka kogoś, kto zdobędzie Darkstone Tablet. Kontakt z Vivian Lagrave otwiera tę część śledztwa prowadzonego przez magów Hordy."},
    [4788] = {description = "Brakujące dwie tablice Mosh’aru znajdują się w Blackrock Spire. Ironboot chce zestawić ich inskrypcje z wcześniejszymi fragmentami badań nad Hakkarem."},
    [4862] = {description = "Kibler próbuje poszerzyć kolekcję niezwykłych stworzeń o pająki z Blackrock Spire. Jaja trzeba wydobyć z terenów, na których gniazdują ich rodzice."},
    [4866] = {description = "Ragged John chce obejrzeć skutki jadu Mother Smolderweb na żywym przykładzie. Z walki musisz wynieść nałożoną przez nią truciznę i dotrzeć z nią do Johna.", tip = "Zachowaj efekt trucizny Mother Smolderweb do rozmowy z Ragged Johnem."},
    [4867] = {description = "Urok Doomhowl odebrał Waroshowi jego mojo. Zwój Warosha opisuje sposób przywołania przywódcy ogrów oraz odzyskania utraconego przedmiotu.", tip = "Przeczytaj Warosh’s Scroll. Upewnij się, że drużyna jest gotowa na walkę po wezwaniu Uroka."},
    [4903] = {description = "Goretooth planuje uderzenie w trzy szczeble dowództwa Blackrock. Eliminuje ich przywódców i chce mieć w ręku dokumenty, zanim Horda podejmie następną decyzję.", tip = "W Lower Blackrock Spire zabij Omokka, Voone’a i Wyrmthalaka. Rozejrzyj się za Important Blackrock Documents podczas runu."},
    [4907] = {description = "W Flame Crest działa inżynierka zainteresowana czarnymi smokami. Spotkanie z Tinkee otwiera serię prób i wyprawę po jaja z wylęgarni."},
    [4974] = {description = "Rend Blackhand nadal używa tytułu wodza i buduje przy nim własną Hordę. Thrall chce, by jego ludzie przynieśli dowód pokonania rywala w górnej twierdzy."},
    [4981] = {description = "Raport agentki Bijou jest spóźniony. Lexlort wysyła cię do dolnego Blackrock Spire, gdzie zwiadowczyni wykonywała zadanie wśród wrogów."},
    [4982] = {description = "Podczas rekonesansu Bijou musiała ukryć swoje rzeczy na dolnym poziomie twierdzy. Po ich odzyskaniu będzie mogła dokończyć przekazanie raportu."},
    [4983] = {description = "Bijou przekazuje ci raport z wnętrza twierdzy. Lexlort w Kargath potrzebuje tych obserwacji, żeby ustalić pozycje i ruchy sił Blackrock."},
    [5001] = {description = "Sytuacja zmusiła Bijou do pozostawienia wyposażenia na dole Blackrock Spire. Odszukaj jej rzeczy, aby agentka mogła przekazać ci zebrane informacje."},
    [5002] = {description = "Zbadanie kryjówki Bijou pozwala wynieść informacje z twierdzy. Marszałek Maxwell w Burning Steppes jest odbiorcą meldunku dla Przymierza."},
    [5047] = {description = "Pip Quickwit wskazuje rzemieślnika w Everlook. Malyfous Darkhammer potrzebuje rzadkich materiałów do trzech projektów pancerza, które wyjaśni na miejscu."},
    [5081] = {description = "Maxwell chce osłabić Lower Blackrock Spire, uderzając kolejno w przywódców ogrów, trolli i orków. Zadanie zamyka raport z pokonania Omokka, Voone’a i Wyrmthalaka."},
    [5089] = {description = "Rozkazy Drakkisatha pozwalają przejść od walki z dowódcami niższej rangi do samego generała. Maxwell chce przeczytać pismo wyniesione z twierdzy."},
    [5102] = {description = "Maxwell decyduje się na atak na Drakkisatha, który dowodzi czarnymi smokami i ich sprzymierzeńcami w górnym Blackrock Spire. Po walce marszałek czeka na meldunek."},
    [5127] = {description = "Goraluk Anvilcrack dostarcza Blackrockowi uzbrojenie. Niezwykła pika pozwala przechwycić duszę kowala potrzebną do dokończenia dalszych prac związanych z demoniczną kuźnią.", tip = "Weź Blood Stained Pike na wyprawę i użyj jej na ciele Goraluka."},
    [5160] = {description = "Awbee daje ci swoją łuskę jako znak dla Haleh. Matrona w Winterspring rozpozna ją i dowie się o tym, co dzieje się ze smokami wewnątrz Blackrock Spire."},
    [6502] = {description = "Do ukończenia amuletu Przymierza potrzebna jest krew smoczego czempiona. Drakkisath strzeże jej w sali tronowej za Halls of Ascension.", tip = "Przed wyprawą na Onyxia’s Lair dokończ etap z krwią Drakkisatha i odbierz Drakefire Amulet."},
    [6569] = {description = "Myranda potrzebuje oczu czarnych dragonspawnów jako materiału do iluzji. Przebranie ma umożliwić bezpośrednią rozmowę z Emberstrife’em."},
    [6602] = {description = "Po próbach Emberstrife’a Rexxar potrzebuje krwi Drakkisatha. Ten ostatni dowód zdobyty w górnym Blackrock Spire pozwoli dokończyć Drakefire Amulet."},
    [7761] = {description = "Rozkaz Blackhanda opisuje, kto otrzymuje dostęp do Orb of Command. Znamię związane z generałem Drakkisathem jest przepustką, której szukają wysłannicy w Blackrock."},
    [8966] = {description = "Bodley wskazuje ducha Mor Grayhoofa jako strażnika części amuletu Valthalaka. Kadzielnica pozwala wywołać go w Blackrock Spire i odebrać mu odłamek."},
    [8989] = {description = "Jeśli twoja ostatnia część amuletu jest u Mor Grayhoofa, Bodley kieruje cię do dawnego miejsca jego śmierci. Po zwycięstwie połącz fragmenty i zabierz kadzielnicę z powrotem."},
    [8995] = {description = "Odnowiony amulet pozwala zwrócić się do samego Valthalaka. Bodley każe wezwać ducha w górnym Blackrock Spire, pokonać go i użyć amuletu po walce."},
    [98325] = {description = "Goretooth przyjmuje ochotników do sił ekspedycyjnych Kargath. Zgłoszenie otwiera drogę do rozkazów przeciw dowództwu Blackrock Spire.", tip = "Porozmawiaj z Goretoothem w Kargath przed szukaniem Warlord’s Command."},

    -- Dire Maul
    [1193] = {description = "Połamana pułapka w Gordok Commons wymaga przywrócenia mechanizmu. Naprawiona może zatrzymać jednego z przechodzących strażników podczas wyprawy po trybut."},
    [1318] = {description = "Kromcrush chce odzyskać rękawicę będącą symbolem siły Gordoków. Ogry pamiętają, że uprowadził ją władający zachodnią częścią elfiego miasta Tortheldrin."},
    [5518] = {description = "Knot Thimblejack zna sposób, by przejść wśród Gordoków w przebraniu ogra. Potrzebuje płótna, skóry, nici i miejscowego garbnika, by przygotować strój w niewoli."},
    [5519] = {description = "Po pierwszym uszyciu przebrania Knot może przygotować następne. Materiały są te same i przydają się przy kolejnej wyprawie po trybut Gordoków."},
    [5525] = {description = "Knot siedzi przykuty wśród Gordoków. Klucz od jego łańcuchów pozwoli wypuścić szewca, który przechowuje zapasy w skrzyni.", tip = "Zachowaj Gordok Shackle Key i otwórz kajdany Knota, kiedy drużyna będzie gotowa."},
    [5528] = {description = "Po zmianie władcy Gordoków Stomper Kreeg chce powitać cię zgodnie z obyczajem ogrów. Przyjmij poczęstunek u ocalałego piwowara."},
    [7429] = {description = "W następnej wyprawie znowu można odkuć Knota, jeśli drużyna znajdzie klucz do jego łańcuchów. Rzemieślnik zostawia zapasy po uwolnieniu."},
    [7441] = {description = "Azj’Tordin poszukuje księgi, którą zabrał chochlik Pusillin. Rozmowa z chochlikiem rozpoczyna pościg przez wschodnie skrzydło ruin.", tip = "Na początku Dire Maul East porozmawiaj z Pusillinem. Doganiaj go przy następnych przystankach aż do starcia."},
    [7461] = {description = "Shen’dralar zasilają więzienie Immol’thara pięcioma pylonami, z których każdy ma wartowników. Ich wyłączenie pozwala dotrzeć do demona, a potem zmierzyć się z księciem Tortheldrinem."},
    [7462] = {description = "Po upadku Tortheldrina Shen’dralar pozwalają ci sięgnąć po nagrodę w bibliotece. Skrzynia należy do dawnego skarbca ich miasta."},
    [7463] = {description = "Lorekeeper Lydros pomaga magom udoskonalić przywoływaną wodę. Potrzebuje esencji Hydrospawna, żywiołaka ukrywającego się we wschodnim skrzydle Dire Maul.", tip = "Weź zadanie w Athenaeum i przynieś Hydrospawn Essence z Dire Maul East."},
    [7481] = {description = "Sage Korolusk chce poznać los Telmiusa Dreamseekera. Szukaj śladów uczonego wśród Shen’dralar i zanieś wieści do Camp Mojache."},
    [7482] = {description = "Runethorn z Feathermoon wysyła cię po ślady Telmiusa Dreamseekera. Poszukiwania prowadzą do elfiej biblioteki zachowanej pod ruinami Dire Maul."},
    [7483] = {description = "Lorekeeper Lydros odtwarza arkanum przyspieszenia na podstawie elfiego traktatu. Do rytuału potrzebuje też kryształu, odłamków i Blood of Heroes z Plaguelands."},
    [7484] = {description = "Traktat o skupieniu zawiera przepis na zaklęcie wzmacniające magię. Lydros potrzebuje materiałów do zaklęć i Skin of Shadow z Scholomance."},
    [7485] = {description = "Lydros potrafi zamienić wiedzę z libramu na arkanum ochronne. Fragment szwu abominacji jest jednym ze składników potrzebnych do ukończenia rytuału."},
    [7488] = {description = "Lethtendris przywołuje demony w Dire Maul East. Latronicus w Feathermoon chce odebrać jej sieć, którą wykorzystuje w swoich praktykach."},
    [7489] = {description = "Talo Thornhoof dowiaduje się o działalności Lethtendris w elfich ruinach. Zdobyta po walce sieć ma trafić do niego w Camp Mojache."},
    [7492] = {description = "Talo Thornhoof w Camp Mojache zbiera informacje o zagrożeniu w Dire Maul. Rozmowa z nim przygotowuje wyprawę po sieć Lethtendris."},
    [7494] = {description = "Latronicus w Feathermoon prowadzi sprawę Lethtendris. Zamelduj się u niego, by poznać zadanie związane ze wschodnim skrzydłem ruin."},
    [7498] = {description = "Studium Garony opisuje skradanie i zdradę z perspektywy zabójczyni. Księgę odzyskaną w Dire Maul oddaje się bibliotekarzom Shen’dralar."},
    [7499] = {description = "Elficki księgozbiór zawiera kodeks poświęcony sztuce obrony. Przynieś go z powrotem do biblioteki i odbierz klasową nagrodę dla wojownika."},
    [7500] = {description = "Ten podręcznik zbiera wiedzę o praktycznym użyciu magii tajemnej. Shen’dralar chcą zachować jego egzemplarz w swojej bibliotece."},
    [7501] = {description = "Traktat łączy nauki Światłości z praktyką walki paladyna. Zanieś tom do jego właścicieli w Athenaeum."},
    [7502] = {description = "Księga dotyczy ujarzmiania mocy cienia. Shen’dralar przyjmą odzyskany egzemplarz w bibliotece pod Dire Maul."},
    [7503] = {description = "W księgozbiorze Shen’dralar uchował się tekst o łowcach. Odzyskany tom wraca do bibliotekarzy, którzy nagradzają właścicieli ksiąg klasowych."},
    [7504] = {description = "Stary traktat kwestionuje wybrane pouczenia kapłanów o Światłości. Mimo przekornego tytułu ma swoje miejsce w księgozbiorze Shen’dralar."},
    [7505] = {description = "Podręcznik Frost Shock należy do tomów klasowych rozproszonych po Dire Maul. Szaman może zwrócić egzemplarz do elfiej biblioteki."},
    [7506] = {description = "Ten tom poświęcono Szmaragdowemu Snu, z którym obcują druidzi. Shen’dralar przyjmują go w ukrytym księgozbiorze pod ruinami."},
    [7507] = {description = "Kompendium Nostro opisuje sposoby walki ze smokami. Jego odzyskanie kieruje posiadacza do Athenaeum i do opowieści o mieczu Quel’Serrar."},
    [7508] = {description = "Lydros potrafi rozpoznać dawne elfie ostrze nawet w postaci tępej klingi. Zanieś ją do biblioteki, by dowiedzieć się, jak przywrócić mieczowi moc."},
    [7631] = {description = "Przywołanie Dreadsteeda wymaga ukończonego rytuału czarnoksiężnika. Krąg w więzieniu Immol’thara ściągnie demony z Xoroth, a po ich odparciu pozwoli wezwać wierzchowca."},
    [7643] = {description = "Paladyn szuka dawnego ducha konia, by związać go z przygotowanym rytuałem. Z pomocą ducha w sanktuarium Dire Maul może uczynić z uprzęży część dalszego wezwania wierzchowca."},
    [7703] = {description = "Kromcrush wysyła po rękawicę, której los Gordokowie wiążą z Tortheldrinem. Sprowadzenie jej z zachodniego skrzydła pozwoli zwrócić ogrom symbol pozycji w klanie."},
    [7877] = {description = "Biblioteka Shen’dralar przechowuje nagrodę udostępnianą po pokonaniu Tortheldrina. Wróć do Athenaeum i odszukaj skrzynię ze skarbem."},
    [8948] = {description = "Anthion zna Falrina, który umie odczytać znaczenie nieukończonego sztandaru. Zanieś sztandar do biblioteki w Dire Maul, zanim spróbujesz go użyć w arenie."},
    [8949] = {description = "Falrin potrzebuje wojennych paciorków ogrów przy pracy nad sztandarem. Materiał możesz zebrać u Gordoków w Dire Maul lub wśród ogrów w Blackrock Spire."},
    [8950] = {description = "Do zaczarowania sztandaru Falrin potrzebuje esencji szyderczego ducha oraz materiałów do zaklęć. Gotowy sztandar posłuży do rzucenia wyzwania w Ring of the Law."},
    [8967] = {description = "Isalien strzeże fragmentu amuletu Valthalaka. Bodley każe użyć kadzielnicy do przywołania jej ducha w Dire Maul i odzyskać odłamek."},
    [8990] = {description = "Gdy Isalien pilnuje ostatniej części amuletu, musisz ponownie użyć kadzielnicy w Dire Maul. Bodley potrzebuje już złożonego amuletu i zwrotu przedmiotu do przywołania."},
    [84555] = {description = "Odzyskaną kopię kompendium o smokach należy zwrócić Shen’dralar. W Athenaeum można ustalić, jaki związek ma księga z wykuciem Quel’Serrar."},
    [98685] = {description = "Nowy libram opisuje sposób wiązania istot w rytuale. Lydros potrafi odtworzyć z niego Arcanum of Binding, jeśli przywieziesz mu potrzebne klejnoty i odłamki."},

    -- Stratholme and Scholomance
    [4771] = { -- Dawn's Gambit
        description = "Betina wykorzystuje pojemnik po smoczych jajach, by podłożyć preparat w sali wykładowej Scholomance. Celem jest Vectus, uczony Plagi prowadzący tam zajęcia. Masz dosięgnąć go w miejscu, w którym prowadzi badania dla nekromantów.",
        tip = "Użyj Dawn’s Gambit w Viewing Room, pokonaj Vectusa i wróć do Betiny.",
    },
    [5122] = { -- The Medallion of Faith
        description = "Aurius potrzebuje medalionu przechowywanego w bastionie Szkarłatnej Krucjaty. Przyniesienie mu go do kaplicy pozwoli mu przyłączyć się do walki przeciwko Baronowi Rivendare’owi.",
        tip = "Otwórz Malor’s Strongbox w bastionie i oddaj medalion Auriusowi przed walką z Baronem.",
    },
    [5125] = { -- Aurius' Reckoning
        description = "Odzyskanie medalionu daje Auriusowi okazję, by osobiście zmierzyć się z Baronem Rivendare’em. Sprawdź, co stało się z nim po walce, bo to wtedy domyka się jego wątek.",
        tip = "Po pokonaniu Barona porozmawiaj z Auriusem w sali finałowej.",
    },
    [5212] = { -- The Flesh Does Not Lie
        description = "Betina od lat bada zarazę. Argent Dawn zakładało, że z czasem straci na sile, ale sytuacja w Stratholme każe jej sprawdzić tę teorię na próbkach z samego miasta.",
        tip = "Zbierz 20 Plagued Flesh Samples z przeciwników w Stratholme.",
    },
    [5213] = { -- The Active Agent
        description = "Próbki z miasta dały Betinie materiał do badań. Teraz chce ustalić, co dzieje się w zigguratach Plagi i skąd te budowle czerpią swą moc. W środku mogą zachować się zapiski samych nekromantów.",
        tip = "Przeszukaj zigguraty na trasie Undead w poszukiwaniu Scourge Data.",
    },
    [5214] = { -- The Great Fras Siabi
        description = "Podczas zagłady miasta kupiec Ezra Grimm nie chciał porzucić zapasów tytoniu. Smokey pamięta jego upór i prosi cię o odzyskanie wyrobów Frasa Siabiego z dawnego sklepu.",
        tip = "Szukaj skrzynki z tytoniem przy dawnym sklepie Frasa Siabiego.",
    },
    [5243] = { -- Houses of the Holy
        description = "Leonid służy Argent Dawn mimo własnego nieumarłego ciała. Zależy mu na wodzie święconej pozostawionej w mieście, bo może posłużyć zakonowi w dalszej walce z Plagą.",
        tip = "Otwieraj skrzynie z zaopatrzeniem w Stratholme, aż zbierzesz pięć butelek.",
    },
    [5251] = { -- The Archivist
        description = "Duke Zverenhoff widzi w bezwzględności Szkarłatnej Krucjaty zagrożenie dla ludzi, których chce ratować Argent Dawn. Poleca uderzyć w archiwum zakonu i pozbawić jego strażnika kontroli nad dokumentami.",
        tip = "W skrzydle Living pokonaj Galforda i osobno podpal archiwum w jego sali.",
    },
    [5262] = { -- The Truth Comes Crashing Down
        description = "Upadek Dathrohana ujawnia Balnazzara. Znalezisko z ostatniej sali daje Zverenhoffowi dowód, że jeden z najwyższych dowódców Szkarłatnej Krucjaty był demonem podszywającym się pod człowieka.",
        tip = "Po wcześniejszym The Archivist zabierz głowę Balnazzara i użyj jej, żeby rozpocząć quest.",
    },
    [5263] = { -- Above and Beyond
        description = "Po ujawnieniu intrygi w bastionie Zverenhoff wysyła cię do części miasta opanowanej przez Plagę. Śmierć Rivendare’a ma odciąć nieumarłych od dowódcy, który trzyma dzielnicę w garści.",
        tip = "Weź zadanie po oddaniu głowy Balnazzara. Na trasie Undead zabierz głowę Barona.",
    },
    [5282] = { -- The Restless Souls
        description = "Egan próbuje uwolnić ludzi, których śmierć związała z ruinami Stratholme. Skonstruował urządzenie zdolne najpierw wydobyć duszę z upiornej postaci, a potem zerwać jej więź z miastem.",
        tip = "Użyj Egan’s Blaster na duchu, a potem ponownie na uwolnionej duszy.",
    },
    [5341] = { -- Barov Family Fortune
        description = "Alexi Barov, nieumarły spadkobierca rodu, uważa majątek za należny sobie. O losie ziem mają przesądzić cztery akty własności ukryte w Scholomance, których szuka również jego brat Weldon.",
        tip = "Zbierz akty dotyczące Caer Darrow, Brill, Tarren Mill i Southshore, potem wróć do Alexiego.",
    },
    [5343] = { -- Barov Family Fortune
        description = "Weldon Barov żałuje, że oszczędził Alexiego, kiedy zorientował się, że jego brat jest nieumarły. Obaj uważają się za prawowitych spadkobierców. Weldon chce pierwszy zdobyć dokumenty rodu.",
        tip = "Zbierz cztery akty własności w Scholomance i oddaj je Weldonowi w Chillwind Camp.",
    },
    [5382] = { -- Doctor Theolen Krastinov, the Butcher
        description = "Eva Sarkhoff i jej mąż Lucien stali się ofiarami lekarza służącego nekromantom ze Scholomance. Eva chce, żeby Krastinov odpowiedział za śmierć jej rodziny i żeby ich szczątki wreszcie mogły spocząć.",
        tip = "Po walce z Krastinovem spal szczątki obojga Sarkhoffów, a potem wróć do Evy.",
    },
    [5384] = { -- Kirtonos the Herald
        description = "Krew znaleziona w torbie Krastinova była ofiarą przeznaczoną dla jego zwierzchnika. Eva wykorzystuje tę samą słabość Kirtonosa, żeby wywabić go do walki na werandzie Scholomance.",
        tip = "Użyj Blood of Innocents w palenisku na werandzie i pokonaj przyzwanego Kirtonosa.",
    },
    [5463] = { -- Menethil's Gift
        description = "Leonid widział, jak Ras Frostwhisper oddał życie i duszę Królowi Liszowi. Miejsce rytuału zachowało jego ślad. Przyłożenie tam pamiątki związanej z Rasem jest kolejnym krokiem do odebrania mu nieumarłej postaci.",
        tip = "Po walce z Rivendare’em użyj Keepsake of Remembrance na znaku w jego sali i weź dalszy etap.",
    },
    [5466] = { -- The Lich, Ras Frostwhisper
        description = "Ślad dawnego życia Rasa przetrwał w przygotowanej przez Marduke’a pamiątce. Masz jej użyć, żeby na krótko przywrócić liszowi ludzką postać i uderzyć wtedy, gdy jego przemiana przestanie go chronić.",
        tip = "Użyj Soulbound Keepsake podczas walki. Marduke potrzebuje głowy Rasa w ludzkiej postaci.",
    },
    [5515] = { -- Krastinov's Bag of Horrors
        description = "Pokonanie Krastinova nie kończy sprawy Sarkhoffów. Eva chce dotrzeć do Kirtonosa, ale najpierw potrzebuje zawartości torby zarekwirowanej przez Jandice Barov.",
        tip = "Zabierz torbę po walce z Jandice i oddaj ją Evie przed kolejną wyprawą.",
    },
    [5529] = { -- Plagued Hatchlings
        description = "Argent Dawn odkryło, że Plaga próbuje wyhodować własne zakażone stado smoków. Betina chce zdusić projekt wtedy, gdy młode wciąż można zastać w pomieszczeniach Scholomance.",
        tip = "Zabij 20 Plagued Hatchlings i wróć do Betiny w Light’s Hope Chapel.",
    },
    [5531] = { -- Betina Bigglezink
        description = "Zebrane wcześniej jaja służą jako materiał do badań Argent Dawn. Tinkee kieruje cię do Betiny, która może wykorzystać znalezisko w operacji wymierzonej w nekromantów Scholomance.",
        tip = "Zanieś Frozen Eggs Betinie do Light’s Hope Chapel przed runem na Dawn’s Gambit.",
    },
    [5582] = { -- Healthy Dragon Scale
        description = "Znalazłeś łuskę bez widocznych oznak zarazy wśród zakażonych smoków Scholomance. Betina może sprawdzić, co odróżnia tę próbkę od tkanek, które noszą ślady Plagi.",
        tip = "Po Plagued Hatchlings sprawdzaj łup z młodych smoków i użyj znalezionej łuski, żeby rozpocząć quest.",
    },
    [5848] = { -- Of Love and Family
        description = "Renfray namalowała rodzinę Tiriona Fordringa, zanim jego proces rozbił dotychczasowe życie rodu. Ukryła obraz przed ludźmi, którzy mogliby go zniszczyć. Odzyskanie go pozwoli Tirionowi ocalić coś z czasów sprzed wygnania.",
        tip = "W Scarlet Bastion poszukaj obrazu z dwoma księżycami. Portret Fordringów jest za nim.",
    },
    [6163] = { -- Ramstein
        description = "Nathanos pamięta zmasowany atak Plagi na swoje rodzinne gospodarstwo i abominację, która go wtedy dopadła. Teraz chce, żebyś odnalazł Ramsteina w Stratholme i przyniósł dowód, że został zgładzony.",
        tip = "Zabierz głowę Ramsteina na trasie do Barona i oddaj ją Nathanosowi w Marris Stead.",
    },
    [7629] = { -- Imp Delivery
        description = "Gorzeeki potrzebuje pergaminu nasyconego pyłem z Xorothu do rytuału przywołania wierzchowca. Sprzęt do jego przygotowania znajduje się w pracowni Scholomance, więc daje ci pomocnika zamkniętego w słoiku.",
        tip = "Uwolnij impa przy laboratorium alchemicznym w Scholomance, a potem zwróć słoik Gorzeekiemu.",
    },
    [7647] = { -- Judgment and Redemption
        description = "Ostatnia próba paladyna polega na odbiciu duszy wierzchowca uwięzionej przez Darkreavera. W Wielkim Ossuarium odprawisz rytuał, który zmusi jego duchy i samego rycerza do walki.",
        tip = "Użyj Divination Scryer w podziemiu ossuarium, przygotuj się na fale duchów i oddaj duszę oraz rząd wierzchowcowi.",
    },
    [8258] = { -- The Darkreaver Menace (Horde)
        description = "Sagorne obawia się, że Darkreaver wykorzysta duchy Wielkiego Ossuarium do własnych celów. Wspólnie przygotowany przyrząd pozwala sprowadzić na siebie podległe mu duchy i zwabić ich pana.",
        tip = "Użyj Divination Scryer w ossuarium. Głowę Darkreavera zabierz do Sagorne’a w Orgrimmarze.",
    },
    [8945] = { -- Dead Man's Plea
        description = "Anthion szuka pomocy dla Ysida Harmon, swojej żony i członkini Argent Dawn. Baron Rivendare przetrzymuje ją w części miasta zajętej przez Plagę. Grupa musi dotrzeć do niego przed wykonaniem wyroku.",
        tip = "Użyj Extra-Dimensional Ghost Revealer, żeby zobaczyć Anthiona. Na trasie Undead macie 45 minut na uratowanie Ysidy.",
    },
    [8968] = { -- The Left Piece of Lord Valthalak's Amulet (Stratholme)
        description = "Bodley próbuje poskładać amulet, który po śmierci Valthalaka trafił do kilku osób. Na tej ścieżce szukasz lewej części u Jariena i Sothosa. Duchy przybędą, jeśli w miejscu związanym z nimi rozpalisz rytualne palenisko.",
        tip = "Użyj Brazier of Beckoning w Stratholme, pokonaj oboje i wróć do Bodleya z lewym fragmentem.",
    },
    [8969] = { -- The Left Piece of Lord Valthalak's Amulet (Scholomance)
        description = "Bodley kieruje cię do Scholomance po fragment noszony przez Kormoka. Palenisko pozwala nawiązać kontakt z duchem strażnika amuletu i odebrać mu część, której potrzebuje Bodley.",
        tip = "Przyzwij Kormoka za pomocą Brazier of Beckoning i zanieś lewy fragment Bodleyowi.",
    },
    [8991] = { -- The Right Piece of Lord Valthalak's Amulet (Stratholme)
        description = "Złożenie amuletu wymaga jeszcze prawego fragmentu, którego na tej ścieżce strzegą Jarien i Sothos. Dopiero po odzyskaniu tego kawałka Bodley może wykorzystać pamiątkę w rytuale przeciw Valthalakowi.",
        tip = "Przyzwij oboje w Stratholme. Wróć do Bodleya ze złożonym amuletem i paleniskiem.",
    },
    [8992] = { -- The Right Piece of Lord Valthalak's Amulet (Scholomance)
        description = "Kormok przechowuje ostatnią brakującą część amuletu przewidzianą dla tej ścieżki. Jego pokonanie w Scholomance pozwala połączyć fragmenty w przedmiot, którego żąda Bodley.",
        tip = "Przyzwij Kormoka w Scholomance i oddaj Bodleyowi złożony amulet wraz z paleniskiem.",
    },
    [84330] = { -- A Wee Bit O' Necromancy
        description = "Orthas potrzebuje ciała, by na krótko zakotwiczyć własnego ducha i dokończyć sprawę, która nie daje mu odejść. Zgadza się na nekromantyczny rytuał, a potrzebny kamień jest w rękach jednego z uczonych Plagi.",
        tip = "Weź Necrotic Runestone od Malekiego w Stratholme i odszukaj ciało krasnoluda przy Undercroft.",
    },
    [97169] = { -- The Darkreaver Menace (Alliance)
        description = "Eldrun chce powstrzymać rycerza, który zawładnął duchami Wielkiego Ossuarium. Przygotowana wcześniej pomoc rytualna sprowadzi kolejne fale jego sług, aż Darkreaver sam będzie musiał się ujawnić.",
        tip = "Użyj Divination Scryer w ossuarium. Po walce odnieś głowę Eldrunowi w Ironforge.",
    },

    -- Forever dungeons
    -- Alcaz Prison
    [95262] = { -- The Secret Prison
        description = "Dla Sully’ego McCleary’ego Alcaz uchodziło dotąd za nieistotną placówkę opuszczoną po Trzeciej Wojnie. Trop zaginionego króla Stormwind każe mu sprawdzić, co naprawdę kryje się pod dawną twierdzą.",
    },
    [95263] = { -- Somber News
        description = "Śledztwo w podziemiach prowadzi do wniosku, że król zginął przy próbie ucieczki, tuż przed uderzeniem nag. Sully czeka na wieści, których Stormwind obawiało się od początku poszukiwań.",
    },
    [95309] = { -- No Orc Left Behind
        description = "Oddział Kor’kronów wszedł do Alcaz i nie wydostał się w całości. Ulka wysyła cię po dowódcę Folkara. Odnalezienie orka ma też wyjaśnić, co zatrzymało doborową jednostkę Hordy.",
    },
    [95454] = { -- The Honor of the Kor'kron
        description = "Ranny Folkar wyjawia prawdziwy cel wyprawy. Thrall wysłał Kor’kronów po Variana Wrynna, którego mieli zabrać żywego do Orgrimmaru. Po stratach oddziału i pojawieniu się czarnych smoków poszukiwania króla spadają na ciebie.",
    },
    [95483] = { -- Thrall Needs to Know
        description = "Po ustaleniu losu więźnia Folkar zamierza zebrać ocalałych i odnaleźć Ulkę. Zadanie przekazania wieści Thrallowi powierza tobie, bo to wódz rozkazał sprowadzić Variana z Alcaz.",
    },
    [96332] = { -- A Little Payback
        description = "Podczas odwrotu Ulka widział kolejną falę nag oraz czarodziejkę, która nią dowodziła. Uderzenie na ludzi Tidemistress Ca’zass ma pomścić Kor’kronów poległych w pierwszym starciu.",
    },
    [96334] = { -- Blood Red Bandanas
        description = "Ulka rozpoznaje w maskach ludzkich strażników znak kojarzony z Bractwem Defias. W Orgrimmarze Eitrigg może sprawdzić ten trop i pomóc ustalić, dlaczego organizacja z Eastern Kingdoms pilnuje więzienia na Kalimdorze.",
    },
    [96337] = { -- More Valuable Than Gold
        description = "Uwolniony Mason Connery odpłaca za przysługę wskazówką prowadzącą do schowka. Twierdzi, że zawartość ma większą wartość niż złoto, i prosi, by w razie pytań utrzymywać, że zginął od smoczego ognia.",
    },
    [96369] = { -- Bad News for Folkar
        description = "Kor’kroni zapłacili za wyprawę do Alcaz wieloma ofiarami. Wracasz do Folkara z ustaleniem, że więzień zginął podczas próby ucieczki. Horda musi zdecydować, co zrobić z wiadomością mogącą wstrząsnąć Stormwind.",
    },
    [96376] = { -- State Secrets, Horde
        description = "Dokumenty ze schowka Masona mogą mieć wartość dla ludzi Thralla. Jeśli oddasz je Nazgrelowi w Orgrimmarze, wybierasz odbiorcę, który oceni zdobycz z perspektywy Hordy.",
    },
    [96377] = { -- State Secrets, Alliance
        description = "Skrzynkę z dokumentami Masona można zanieść ludziom SI:7. Renzik prowadzi sprawy wywiadu w Stormwind i wie, jak wykorzystać papiery wyniesione z kryjówki związanej z Alcaz.",
    },
    [96379] = { -- State Secrets, Booty Bay
        description = "Wieści z Alcaz mają odbiorców także poza stolicami obu frakcji. Rix Xizzix w Booty Bay jest trzecią drogą rozliczenia skrzynki z dokumentami, którą wskazał ci Mason Connery.",
    },
    [96381] = { -- A Bit of Wet Work
        description = "Sully obserwował wyspę przez lunetę i widział, jak oddziały nag ruszają z brzegu na twierdzę. Chce wykorzystać ich natarcie, by odebrać napastnikom dowódczynię Ca’zass i osłabić siły walczące w więzieniu.",
    },
    [96772] = { -- The Dragon's Journal
        description = "Lan’dalock i Timear próbowali podejrzeć Alcaz na odległość. Siła działającej tam czarodziejki przerwała ich zaklęcie, lecz przedtem dostrzegli dziennik zapisany pismem smoków. Odzyskanie zapisków pozwoli zbadać sprawę bez dalszego wróżenia.",
    },

    -- Blackmaw Hold
    [92065] = { -- Blackmaw Reclamation
        description = "Furbolgi Blackmaw chcą odzyskać swoje nory po inwazji Legashi. Strażnik Rageroar uważa, że dopóki Varrox Bleakhoof szerzy demoniczne skażenie, odbudowa ich siedziby nie ma szans.",
    },
    [92066] = { -- The Twin Bears
        description = "Po ucieczce z Blackmaw Hold Lorekeeper Nok zostawił dwa totemy opowiadające o niedźwiedzich bóstwach, Ursocu i Ursolu. Ich odzyskanie pozwoli ocalić część pamięci furbolgów o własnych przodkach i wierzeniach.",
    },
    [92067] = { -- Feeding Time!
        description = "W głębi Blackmaw Hold rośnie mięsożerna roślina. Karmienie jej skażonym mięsem kończy się zdobyciem strąka. W jednym z takich strąków może kryć się młody lasher.",
        source = "https://www.wowhead.com/forever/quest=92067/feeding-time",
    },
    [92069] = { -- Claws That Rend, Tusks that Gore
        description = "Bonesnout i Withermaw pozostają zagrożeniem na terenie dawnej siedziby Blackmaw. Ogtinc szanuje siłę obu zwierząt. Z ich kłów i pazurów chce wykonać broń upamiętniającą zwierzynę, której dotąd nie potrafili pokonać najlepsi łowcy.",
    },
    [92070] = { -- A Lost Memento
        description = "Zerwany naszyjnik z piór, łupin i kamyków wygląda na robotę dziecka. Ślady pośpiechu, w jakim go porzucono, pasują do losu wysiedlonych Blackmaw. Wśród ocalałych ktoś może wciąż szukać tej pamiątki.",
    },
    [92343] = { -- Get to the Roots of It, Horde
        description = "Pod norami Blackmaw wciąż rosną nowe korzenie Nordrassilu. Nara Wildmane z Thunder Bluff prosi o próbki, bo ich właściwości pozostawały dla druidów zagadką, gdy furbolgi strzegły wejścia do podziemi.",
    },
    [92344] = { -- Get to the Roots of It, Alliance
        description = "Mathrengyl Bearwalker z Darnassus widzi w wyprawie do Blackmaw okazję do zbadania rosnących pod ziemią korzeni Nordrassilu. Zebrane próbki trafią do druidów Kręgu Cenariusa.",
    },
    [96246] = { -- Blackmaw Pouches, repeated turn-in
        description = "Ekkal nadal przyjmuje sakiewki po pierwszym rozliczeniu pomocy. Każda odzyskana porcja rzeczy daje rodzinom Blackmaw kolejne pamiątki po bliskich pozostałych w skażonym podziemiu.",
    },
    [97173] = { -- Blackmaw Magic, Alliance
        description = "Magów interesuje sposób, w jaki demoniczna moc przeniknęła obrzędy Blackmaw. Rytualny totem jednego z najsilniejszych szamanów pozwoli im zbadać przedmiot używany w samym centrum skażenia.",
    },
    [97198] = { -- Blackmaw Magic, Horde
        description = "Skażenie Blackmaw niepokoi tych, którzy obserwują stan okolicznych żywiołów. Totem zabrany potężnemu szamanowi z podziemi może pomóc odróżnić wpływ na furbolgi od zmian, jakie zaszły w całej okolicy.",
    },
    [97327] = { -- Blackmaw Pouches
        description = "Ekkal godzi się z tym, że nie zdoła ocalić wszystkich rodaków pozostawionych w Blackmaw Hold. Prosi o ich osobiste rzeczy, żeby rodziny wysiedlonych furbolgów miały po kimś bliskim materialną pamiątkę.",
    },

    -- City of Dalaran
    [92456] = { -- A Green Sample
        description = "Shylamiir potrzebuje okazu rośliny z ogrodu odbudowywanego Dalaranu. Ziele jest nasycone spaczeniem, a próbka z samego miasta daje jej okazję do zbadania, jak zmieniło ono roślinę.",
    },
    [92457] = { -- Starving Arcane
        description = "Po naruszeniu linii mocy do Dalaranu ściągnęły istoty żywiące się energią arcane. Gdy magowie Kirin Tor podtrzymują bariery i opanowują awarie zaklęć, Modera prosi cię o powstrzymanie żywiołaków, zanim wchłoną jeszcze więcej mocy.",
    },
    [92458] = { -- Heart of Disruption, Alliance
        description = "Modera wskazuje górne sale Violet Citadel jako miejsce, w którym zaczął się kryzys. Kirin Tor utrzymuje ochronę miasta, a tobie magini daje klucz pozwalający dostać się do środka i zbadać źródło zaburzeń.",
    },
    [92489] = { -- Power Overwhelming
        description = "Andromath z Stormwind pamięta, że Kirin Tor był ważnym sprzymierzeńcem Przymierza. Odbudowa miasta zniszczonego przez Archimonde’a stoi pod znakiem zapytania, odkąd żywiołak many zaczął zagrażać jego mieszkańcom.",
    },
    [96984] = { -- Heart of Disruption, Horde
        description = "Katastrofa w Dalaranie mogłaby sięgnąć pobliskiego Undercity. Modera rozumie, dlaczego nawet Horda chce jej zapobiec. Przystosowuje twój klucz do miejskich barier i kieruje cię do cytadeli, gdzie zaczęły się zakłócenia.",
    },
    [96986] = { -- The Grave Knight
        description = "W podziemiach Dalaranu Atrexis gromadzi własnych nieumarłych. Melisara uważa tego nekromantę za zdrajcę Forsaken i wysyła cię, by wymierzyć mu sprawiedliwość w imieniu Mrocznej Pani.",
    },
    [96987] = { -- Opportunistic Education
        description = "Rexxie Copperclutch widzi interes w tym, że większość magów Dalaranu zajęła się ratowaniem miasta. Chce wynieść księgę o jego założeniu z niedostępnych bibliotek i sprzedać ją, dzieląc się z tobą zyskiem.",
    },
    [96988] = { -- Source of Power
        description = "Konstrukty Dalaranu wymknęły się swoim twórcom spod kontroli. Martin Felben z Undercity chce zbadać ich rdzenie jako możliwe źródło zasilania abominacji. Liczy, że taka armia zapewni mu względy Sylvanas.",
    },

    -- The Drowned City
    [95776] = { -- The Only Good Brinescale...
        description = "Po walkach u wybrzeża Kin’weelay podejrzewa, że nagi Brinescale dostały się do wynurzonych ruin I’lalai. Wyprawa przeciw Var’Tace ma powstrzymać je, zanim odnajdą w podwodnym mieście to, czego szukają.",
    },
    [95787] = { -- Take Two With Water
        description = "Dibbs zestawia meldunek zwiadowców z legendami trolli i rozpoznaje w ruinach możliwy ślad zaginionego I’lalai. Odciski tablic dadzą mu materiał do badań bez wywożenia z miasta samych zabytków.",
    },
    [95788] = { -- Magics of the Drowned City
        description = "Fetysze Skullsplitter nie wyjaśniły, co doprowadziło Kurzen do jego stanu. Abra Cadabra podejrzewa, że ich magia może mieć związek z siłą, która wydobyła I’lalai z morza. Do porównania potrzebuje przedmiotów samych I’lalai.",
    },
    [95789] = { -- Shady Saltseers
        description = "Baron Revilgaz skupuje magiczne znaleziska, a wynurzenie I’lalai daje jego ludziom okazję do zdobycia kolejnych. Piraci Saltseer przybyli po te same artefakty i część zdążyli już zabrać z ruin.",
    },
    [95791] = { -- The Saltseer Captain
        description = "Za wyprawą piratów po magiczne przedmioty z I’lalai stoi Captain Dreadrise. Usunięcie go i jego Coronerów ma pozbawić Saltseerów ludzi odpowiedzialnych za pozyskiwanie artefaktów.",
    },
    [96774] = { -- Ancient Gurubashi Idol
        description = "Mazu’kon szuka figurki z truesilver, która starożytnym Gurubashi miała pomagać w kierowaniu magią krwi. Według jego tropu jeden z dawnych kapłanów w ruinach I’lalai wciąż ma przy sobie taki przedmiot.",
    },
    [97130] = { -- Ancient Gurubashi Secrets
        description = "Dla Lan’dalocka i jego współpracowników wynurzenie I’lalai to okazja do poznania dawnej magii Gurubashi. Chcą otrzymać posążek używany w obrzędach zamiast opierać dalsze badania na samych legendach o magii krwi.",
    },

    -- Excavation Site: Wetlands
    [95646] = { -- Horrors in the Highland
        description = "Rethiel the Greenwarden wyczuwa skażenie, które dochodzi do Wetlands z górskiego parowu. Miejscowa przyroda źle znosi tę zmianę. Rdzeń Highland Horror ma pokazać strażnikowi, co przedostaje się do korzeni.",
    },
    [95647] = { -- Lost in the Thicket Things
        description = "Caitlin Grassman martwi się o męża, który wyruszył za ekipą kopaczy w poszukiwaniu olbrzymich traw. Ardin zwykle wraca z wypraw po składniki alchemiczne. Tym razem od dawna nie dał znaku życia.",
    },
    [95663] = { -- Dragonmaw Rumors
        description = "Deathstalkerzy usłyszeli, że klan Dragonmaw znów chce wykorzystać swoją wiedzę o magii wiążącej smoki. Zanim dowództwo podejmie decyzję, jego agentka w Wetlands ma sprawdzić, czego orkowie szukają na wykopaliskach.",
    },
    [95664] = { -- Elder Knowledge
        description = "Znaleziony na wykopaliskach odłamek rozszczepia światło jak pryzmat i nosi ślady pradawnej technologii. Horda kieruje go do uczonych starszych na Elder Rise w Thunder Bluff, którzy mogą pomóc rozpoznać znalezisko.",
    },
    [95682] = { -- Open the Maw
        description = "Dragonmaw próbują odzyskać wpływy dzięki temu, co znaleźli pod ziemią. Agentka Deathstalkerów potrzebuje dostępu do wykopalisk i dowodów, które może przekazać dowództwu po wyparciu oddziałów klanu.",
    },
    [95697] = { -- Changing Tastes
        description = "Zamja przekonała Borstana, że gości Orgrimmaru skusiłaby lepsza wersja kuchni, jaką pamiętają z rodzinnych wiosek. Doniesienie o ogromnych raptorach z Wetlands podsuwa kucharzom składnik nowego dania.",
    },
    [95737] = { -- Seeking Caitlin
        description = "Z Menethil przyszedł list o ekspedycji, która natrafiła na ślady prastarej roślinności. Kolejna wiadomość nigdy nie nadeszła. Wizyta u Caitlin ma wyjaśnić, co przerwało jej korespondencję z innymi zielarzami.",
    },
    [95772] = { -- Songblade Search
        description = "Daewyn Songblade ruszył z ekipą kopaczy z Loch Modan i odtąd milczy. Jego brat Dorin został przy warsztacie w Lakeshire. Wie, że Daewyn zwykle pisze nawet z krótkich wypraw, więc prosi cię, byś zajrzał na wykopaliska.",
    },
    [95795] = { -- Fallen in the Fen
        description = "W Wetlands odnajdujesz ciało Daewyna. Przykrywasz je jego własnym płaszczem, zanim ruszysz do Lakeshire z wiadomością dla Dorina, który wciąż czeka na powrót brata.",
    },
    [95809] = { -- Heartwoven
        description = "Ardin może wrócić drogą oczyszczoną przez twoją drużynę. Zanim zbierze sprzęt i opuści wykopaliska, splata serce z trzcin. Caitlin ma po tym drobiazgu poznać, że to naprawdę wiadomość od niego.",
    },
    [95810] = { -- Lost Relic Carry
        description = "Kamienny automat pozostawił fragment z materiału, którego nie potrafisz rozpoznać. Jego budowa wygląda na część urządzenia. Prospector Whelgar może porównać odłamek ze znaleziskami z tego samego stanowiska.",
    },
    [98815] = { -- Highland Hides
        description = "James Halloran z Menethil dowiedział się o zwierzętach żyjących w górach wokół wykopalisk. Jako garbarza interesują go skóry tamtejszych raptorów, rzadko trafiające do handlarzy z nizin.",
    },
    [98823] = { -- Earthen Echo
        description = "Badanie odłamka nie kończy się na Thunder Bluff. Starsi uznają, że Muln Earthfury i Earthen Ring mogą lepiej odczytać związek zabytku z ruinami i pradawnymi siłami pogrzebanymi pod Wetlands.",
    },
    [98824] = { -- Prehistoric Prism
        description = "Whelgar rozpoznaje na odłamku znaki przypominające inskrypcje tytanów. Chce, żeby High Explorer Magellas przyjął go do zbiorów Ironforge i mógł powiązać znalezisko z historią dawnych budowniczych.",
    },

    -- The Hall of Thanes
    [96393] = { -- Old Ironforge Incursion
        description = "Earthseer Farsen ustala z pozycji i zapisów najeźdźców, że wyprawą Dark Iron do królewskich grobowców najpewniej dowodzi Durgen Dirgehammer. Magni czeka na dowód, że oddział w niższych skarbcach został pokonany.",
    },
    [96394] = { -- The Restless Dead
        description = "Hałasy dobiegające z Hall of Thanes wskazują, że ktoś naruszył królewskie pochówki. W podziemiach przebudziły się duchy. Trzeba przywrócić spokój zmarłym i położyć kres niepokojowi samego Anvilmara.",
    },
    [96395] = { -- An Ancient Grudge
        description = "Duch sługi wciąż troszczy się o Faldrima Anvilmara. Dawna uraza trzyma jego pana w grobowcu także po śmierci. Attendant prosi w jego imieniu o ostatnią przysługę, której sam nie może spełnić.",
    },
    [96403] = { -- Important Heirlooms
        description = "Thom Filch był w skarbcach, gdy maszyny wiertnicze Dark Iron przerwały mu obchód. Prosi o odzyskanie krasnoludzkich pamiątek, choć sposób, w jaki mówi o ich wartości, zdradza zainteresowanie czymś więcej niż katalogiem zabytków.",
    },

    -- Ruins of Lordaeron
    [92401] = { -- A Frightened Request
        description = "Edward Heartweaver regularnie chodził na cmentarz w ruinach, by szukać śladu syna zaginionego po ataku Arthasa. Tym razem nie wrócił. Żona prosi cię o sprawdzenie miejsc, do których sama nie odważy się wejść.",
    },
    [92415] = { -- Remember That I Love You
        description = "Zakrwawiony list z cmentarza przechował imię rodziny Heartweaver i ślad zaginionego dziecka. Opiekunka sierot w Stormwind może wiedzieć, czy wśród uchodźców z Lordaeronu znalazł się ktoś, kto znał jego los.",
    },
    [92421] = { -- Light's Justice
        description = "Morbin Lightbane traktuje walkę z Plagą jako część służby Sylvanas i opieki nad Forsaken. Odzyskane z ruin kończyny mają pomóc naprawić ciała tych, którzy w walce o dawną stolicę odnieśli ciężkie obrażenia.",
    },
    [92422] = { -- The Wrath of Rath'mael
        description = "Nad ulicami i grobami Lordaeronu snuje się mgła kryjąca siły Plagi. Zwiadowcy Forsaken przypisują ją nekromancie Rath’maelowi. Deathguard Kristof chce uderzyć w sprawcę, zanim osłona pozwoli nieumarłym umocnić ich pozycję.",
    },
    [95189] = { -- Crest of Lordaeron, Alliance
        description = "Z ruin wydobywasz zużyty herb noszący godło dawnego królestwa. Lady Dena Kennedy w Stormwind interesuje się przedmiotami po ocalałych i zmarłych mieszkańcach Lordaeronu.",
    },
    [95195] = { -- Bloodied Insignia
        description = "Stare insygnia leżą wśród szczątków po bitwach o Lordaeron. Dla rodzin poległych mogą być ostatnim śladem po bliskich, dlatego zebrane znaki przekazujesz generałowi Marcusowi Jonathanowi w Stormwind.",
    },
    [95204] = { -- Crest of Lordaeron, Horde
        description = "Herb przetrwał upadek królestwa, którego symbol wciąż nosi. W Undercity Oran Snakewrithe może przyjąć tę pamiątkę po mieście, pod którego ruinami Forsaken zbudowali swoją siedzibę.",
    },
    [95216] = { -- The New Plague
        description = "Theodore Griffs słyszał o jadzie Witherfanga, który podobno narusza nawet tkanki nieumarłych. Próbka z ruin trafi do badań w Apothecarium, gdzie Forsaken zbierają podobne toksyny z całego Azeroth.",
    },
    [95250] = { -- Abominable Creatures
        description = "Captain Truman pozostaje przy wejściu do ruin i wysyła cię w głąb dawnej stolicy. Głowa Barona ma być dowodem, że udało się pokonać abominację krążącą po mieście.",
    },
    [97288] = { -- Unending Torment, the head
        description = "Głowa oderwana od abominacji nosi ślady wielu wcześniejszych przyszyć. To nietypowa zdobycz nawet dla Forsaken, więc z ruin trafia wprost do Master Apothecary Faranella w Undercity.",
    },
    [97289] = { -- Unending Torment, Othmar
        description = "Faranell rozpoznaje głowę dawnego marszałka Othmara, którego zabiła Mroczna Pani. Chce przywrócić mu zdolność mówienia, żeby wydobyć z niego informacje. Najpierw każe odłożyć głowę przy przygotowanym ciele.",
    },
    [97291] = { -- Unending Torment, ingredients
        description = "Po połączeniu głowy z ciałem Faranell przygotowuje serum, które ma wymusić posłuszeństwo wskrzeszonego marszałka. Do sporządzenia mikstury wysyła cię po składniki od zielarzy, trucicieli i handlarzy Undercity.",
    },
    [97292] = { -- Unending Torment, serum
        description = "Faranell chce przekonać się, czy serum zmusi Othmara do służby. Podajesz je przez aparaturę wiszącą nad ciałem, kończąc eksperyment rozpoczęty od przyniesienia głowy z ruin.",
    },

    -- The Shaper's Terrace
    [95790] = { -- Digestible Research
        description = "Odnaleziony dziennik terenowy należał do członka Ligi Odkrywców i nosi ślady zębów raptorów. Zebranie rozproszonych kartek pozwoli ocalić zapiski z wyprawy, która nie zdołała opuścić ruin.",
    },
    [95924] = { -- Panic at the Digsite
        description = "Kopacze w Un’Goro otworzyli drogę do ruin, lecz ich obóz zajęły drapieżniki. Uderzenie na ravasaura Venomridge’a i jego stado ma umożliwić badaczom powrót na odkryte stanowisko.",
    },
    [95925] = { -- Mapping the Way Forward
        description = "Pierwsza ekipa opuściła stanowisko przed dokończeniem pomiarów. Liga Odkrywców prosi cię o uzupełnienie mapy wokół bezbarwnego kryształu, wiekowych bram i innych budowli, żeby następna wyprawa wiedziała, dokąd ma iść.",
    },
    [95926] = { -- The Dark Crystal
        description = "Z Shaper’s Terrace przyszła sprzeczna pogłoska o krysztale, który odbiera otoczeniu siłę. Zleceniodawca chce próbki pozwalającej sprawdzić, czy bezbarwny minerał pochłania moc żywiołów, czy też samą esencję życia.",
    },
    [95928] = { -- Crystalline Elements
        description = "Mayena Earthseeker zna niewielkie kryształy z Un’Goro. Z podziemi ma dostać większe okazy o różnych właściwościach. Zebrane razem pomogą jej ustalić, w jakim stopniu minerały skupiają moc poszczególnych żywiołów.",
    },
    [97049] = { -- Essence of Seeping Slimes
        description = "W zbiornikach obok Achromatic Crystal żyją śluzy, które zainteresowały badaczy. Próbki ich esencji mają pokazać, z czym wiąże się życie organizmów w bezpośrednim sąsiedztwie tak niezwykłego kryształu.",
    },
    [99187] = { -- The Reliquary of Tyr
        description = "Duch paladyna nadal czuje się związany przysięgą odzyskania relikwiarza Tyra. Prosi cię, byś dokończył jego wyprawę do Blackmaw Hold i złożył relikwię na jej dawnym miejscu w Tirisfal. Sam będzie mógł odejść dopiero po wypełnieniu tego obowiązku.",
    },

    -- Classic leveling dungeons
    -- Shadowfang Keep
    [1013] = {description = "Mag Ur opisał istoty spoza Azeroth, zanim Arugal sięgnął po jego badania. Keeper Bel’dugur chce odzyskać księgę ze zdobytego przez worgeny zamku.", tip = "Poszukaj The Book of Ur w Shadowfang Keep i zanieś tom do Apothecarium w Undercity."},
    [1014] = {description = "Arugal sprowadził worgeny, by powstrzymać Plagę. Z czasem zgromadził je wokół Shadowfang Keep, skąd zagrażają teraz Forsaken w Silverpine.", tip = "Zabij Arugala w jego komnacie. Zabierz głowę i oddaj ją Dalarowi Dawnweaverowi w The Sepulcher."},
    [1098] = {description = "Hadrec wysłał dwóch Deathstalkerów do zamku Arugala. Adamant i Vincent zniknęli w twierdzy, zanim zdołali złożyć raport.", tip = "Szukaj Deathstalkera Vincenta w Shadowfang Keep. Zadanie kończy się przy nim."},
    -- The Stockade
    [377] = {description = "Dextren Ward trafił do więzienia za zbrodnie popełnione w Duskwood. Bunt w Stockade daje mu szansę ucieczki, więc radny Millstipe żąda dowodu, że więzień już nikomu nie zagrozi.", tip = "Zabierz Hand of Dextren Ward i wróć do Millstipe’a w Darkshire."},
    [378] = {description = "Motley Garmason ściga Kam Deepfury’ego po starciach z Dark Iron w Wetlands. Ten krasnolud przebywa w Stockade, gdzie bunt pozwolił więźniom przejąć korytarze.", tip = "Najpierw ukończ The Dark Iron War. Głowę Kam Deepfury’ego zanieś do Dun Modr."},
    [386] = {description = "Strażnik Berton pamięta pustoszone przez Targorra okolice Lakeshire. Wieść o buncie w więzieniu daje mu powód, by raz jeszcze zająć się osadzonym orkiem.", tip = "Zabij Targorr the Dread w Stockade i zanieś jego głowę Bertonowi do Lakeshire."},
    [387] = {description = "Defias w Stockade opanowali część cel i korytarzy. Thelwater potrzebuje pomocy w odzyskaniu kontroli nad więzieniem, zanim bunt rozleje się na miasto.", tip = "Pokonaj 10 Defias Prisoners, 8 Defias Convicts i 8 Defias Insurgents. Oddaj zadanie przy wejściu do więzienia."},
    [388] = {description = "Dla Nikovy Raskol czerwone chusty są znakiem bractwa, które odebrało jej spokój. Chce, by buntownicy w więzieniu zapłacili za krzywdę wyrządzoną w mieście.", tip = "Zbierz 10 Red Wool Bandanas w Stockade i zanieś je Nikovie w Stormwind."},
    [391] = {description = "List znaleziony przy VanCleefie prowadzi do Bazila Thredda. Thelwater próbuje zatrzymać bunt, a śmierć Bazila otwiera drogę do zbadania powiązań Defias ze Stormwind.", tip = "Ukończ etap Bazil Thredd, potem przynieś jego głowę Thelwaterowi. Sprawdź dalszy ciąg sprawy po oddaniu."},
    -- Wailing Caverns
    [914] = {description = "Naralex chciał przywrócić Barrens żyzność, lecz jego sen uległ skażeniu. Czterech dawnych uczniów opanowało jaskinie i przyjęło miano Druids of the Fang. Nara chce dowodu na pokonanie każdego z nich.", tip = "Zabierz cztery klejnoty od Cobrahn, Anacondry, Pythasa i Serpentisa. Wróć do Nary Wildmane w Thunder Bluff."},
    [959] = {description = "Z portu w Ratchet zniknęła cenna butelka, a Bigglefuzz wskazuje Mad Magglisha jako sprawcę. Złodziej szuka schronienia w korytarzach Wailing Caverns.", tip = "Znajdź Mad Magglisha w jaskiniach przed portalem. Zanieś 99-Year-Old Port Bigglefuzzowi do Ratchet."},
    [962] = {description = "Zamah interesuje się rośliną, która przyjęła się w wilgotnych jaskiniach Naralexa. Chce zbadać próbki z miejsca, gdzie natura pod wpływem snu zaczęła się zmieniać.", tip = "Zbierz 10 Serpentbloom w Wailing Caverns i oddaj Zamah w Thunder Bluff."},
    [1486] = {description = "Nalpak próbuje ustalić, jak głęboko przemiana dotknęła zwierzęta w jaskiniach. Skóry ze stworzeń zwanych Deviates dają mu materiał do porównania.", tip = "Weź zadanie od Nalpaka przy Wailing Caverns. Zbierz 20 Deviate Hides i wróć do niego."},
    [1487] = {description = "Ebru obserwuje stworzenia, które rozrosły się pod wpływem wypaczonego snu. Prosi o ograniczenie czterech grup Deviates w jaskiniach.", tip = "Potrzebujesz po 7 Deviate Ravagers, Vipers, Shamblers i Dreadfangs. Sprawdzaj licznik każdej grupy podczas przejścia."},
    [1489] = {description = "Po zbadaniu zmienionych zwierząt Tonga chce przekazać sprawę najstarszym druidom. Hamuul w Thunder Bluff może wyjaśnić, co ustalenia z Barrens mają wspólnego z wyprawą Naralexa.", tip = "Po Altered Beings porozmawiaj z Hamuulem Runetotemem w Thunder Bluff."},
    [1490] = {description = "Hamuul odsyła cię do Nary Wildmane, która zna sprawę druida śniącego pod Barrens. U niej zaczyna się właściwa wyprawa przeciw Druids of the Fang.", tip = "Odszukaj Narę Wildmane w Thunder Bluff i przyjmij Leaders of the Fang."},
    [1491] = {description = "Mebok testuje pomysł na napój z esencji stworzeń zamieszkujących Wailing Caverns. Jego eksperyment wymaga zebrania kilku porcji w miejscu, gdzie coś zmieniło zwykłe zwierzęta.", tip = "Po Raptor Horns weź Smart Drinks w Ratchet. Zbierz 6 Wailing Essences i wróć do Meboka."},
    [6981] = {description = "Odłamek znaleziony po walce z Mutanusem zachowuje związek z tym, co wydarzyło się we śnie Naralexa. Wiedza goblinów i druidów prowadzi cię do Falla Sagewind.", tip = "Użyj Glowing Shard, porozmawiaj ze Sputtervalve’em w Ratchet i oddaj odłamek Falla Sagewind nad Wailing Caverns."},
    -- Blackfathom Deeps
    [971] = {description = "Gerrig Bonegrip tropi zapiski, które przetrwały w podwodnych ruinach. Szuka rękopisu Lorgalisa, by poznać historię ukrytą w głębi świątyni.", tip = "Podnieś Lorgalis Manuscript w Blackfathom Deeps. Oddaj go w Forlorn Cavern w Ironforge."},
    [1198] = {description = "Argent Guard Thaelrid badał działalność Twilight’s Hammer w dawnej świątyni. U Shaedlass w Darnassus dowiesz się, gdzie zacząć poszukiwania zaginionego zwiadowcy.", tip = "Odszukaj Thaelrida w Blackfathom Deeps. Weź od niego następny etap jeszcze podczas wyprawy."},
    [1199] = {description = "Manados chce osłabić kult, który osiadł w zatopionej świątyni. Medaliony z symbolem Twilight’s Hammer są dla niego dowodem walki z jego członkami.", tip = "Zbierz 10 Twilight Pendants od kultystów w Blackfathom Deeps i zanieś je Manadosowi do Darnassus."},
    [1200] = {description = "Thaelrid odkrył, że obrzędami kultu kieruje Twilight Lord Kelris. Chce przerwać jego działalność i dostarczyć przełożonym pewny dowód jego śmierci.", tip = "Weź zadanie od Thaelrida w środku, zabij Kelrisa i zanieś jego głowę Selgormowi do Darnassus."},
    [1275] = {description = "Gershala bada zmiany u istot z Blackfathom Deeps. Potrzebuje próbek tkanek, żeby zrozumieć, co skażenie robi ze stworzeniami żyjącymi w zalanych korytarzach.", tip = "Zbierz 8 Corrupted Brain Stems i zanieś je Gershali do Auberdine."},
    [6561] = {description = "Thaelrid odnalazł w świątyni siedzibę Kelrisa. W tym wariancie sprawą przywódcy kultu zajmuje się Bashana Runetotem w Thunder Bluff.", tip = "Weź zadanie od Thaelrida w instancji, pokonaj Kelrisa i zanieś jego głowę Bashanie."},
    [6562] = {description = "Tsunaman kieruje cię do Zoram’gar, gdzie badacze Hordy próbują wyjaśnić, co dzieje się pod ruinami. Je’neu Sancrea prowadzi sprawę przy samym wybrzeżu.", tip = "Porozmawiaj z Je’neu Sancreą w Zoram’gar Outpost, by przejść do The Essence of Aku’Mai."},
    [6563] = {description = "Je’neu podejrzewa, że szafiry znalezione wokół świątyni wiążą się z mocą Aku’Mai. Potrzebuje większej partii kamieni do zbadania.", tip = "Zbierz 20 Sapphires of Aku’Mai. Rozglądaj się za nimi także w korytarzach przed portalem."},
    [6564] = {description = "Wilgotna notatka zdradza związek ludzi ze świątyni z kultem dawnych bogów. Je’neu może odczytać z niej, kto pomaga kultystom pod Blackfathom.", tip = "Użyj Damp Note i oddaj ją Je’neu Sancrei w Zoram’gar przed właściwą wyprawą."},
    [6565] = {description = "Notatka pozwala Je’neu wskazać Lorgusa Jetta. Po jej oddaniu zadanie prowadzi z powrotem do Blackfathom Deeps, tym razem po człowieka stojącego za odkrytym tropem.", tip = "Po oddaniu Damp Note przyjmij etap zabicia Lorgusa Jetta. Wróć do Je’neu Sancrei po jego wykonaniu."},
    [6921] = {description = "Pod wodą zachował się rdzeń, którego moc interesuje Je’neu. Badacz chce zabrać go z ruin przed kolejnymi obrzędami Twilight’s Hammer.", tip = "W Moonshrine Ruins zanurkuj przy kamiennym przejściu do komnaty Kelrisa. Podnieś Fathom Core i przynieś go Je’neu w Zoram’gar.", source = "https://www.wowhead.com/forever/quest=6921/amongst-the-ruins"},
    [6922] = {description = "Po spotkaniu z Aquanisem zostaje kula zawierająca jego wodną moc. Je’neu w Zoram’gar może ocenić, co ten żywiołak robił w świątyni.", tip = "Interakcja z Fathom Stone w Moonshrine Ruins przywołuje Aquanisa. Zabierz i użyj jego Strange Water Globe, potem oddaj kulę Je’neu.", source = "https://www.wowhead.com/forever/quest=6922/baron-aquanis"},
    [78916] = {description = "Perła z głębi świątyni jest dowodem dotarcia do serca Blackfathom. Selgorm w Darnassus chce otrzymać ją do zbadania.", tip = "Gdy masz Blackfathom Pearl i dostępny etap, zanieś perłę Selgormowi do Darnassus."},
    [78917] = {description = "Bashana Runetotem przyjmuje perłę z serca Blackfathom, żeby zbadać pozostałości mocy świątyni. To wariant zadania oddawany po stronie Hordy.", tip = "Gdy masz Blackfathom Pearl i dostępny etap, zanieś perłę Bashanie do Thunder Bluff."},
    -- Gnomeregan
    [80324] = {description = "Zapiski Thermaplugga są śladem poczynań dawnego współpracownika Mekkatorque’a. High Tinker chce zobaczyć, nad czym pracował w przejętym Gnomereganie.", tip = "Jeśli zdobędziesz Thermaplugg’s Engineering Notes i aktywujesz zadanie, oddaj notatki Mekkatorque’owi w Tinker Town."},
    [80325] = {description = "Nogg chce poznać konstrukcje, które Thermaplugg pozostawił w Gnomereganie. Z jego punktu widzenia notatki przeciwnika mają wartość niezależnie od losów miasta.", tip = "Jeśli zdobędziesz Thermaplugg’s Engineering Notes i aktywujesz zadanie, oddaj notatki Noggowi w Valley of Honor w Orgrimmarze."},
    -- Razorfen Downs
    [3341] = {description = "Andrew Brownell chce usunąć lisza, który rozgościł się w kurhanach quilboarów. Czaszka Amnennara ma być dowodem, że jego rządy w Razorfen Downs dobiegły końca.", tip = "Pokonaj Amnennara the Coldbringera i zabierz Skull of the Coldbringer dla Brownella."},
    [3636] = {description = "Arcybiskup Benedictus wysyła cię przeciw liszowi Amnennarowi. Rozrastająca się nekromancja w kurhanach zasługuje według niego na interwencję Kościoła Światłości.", tip = "Zabij Amnennara the Coldbringera w Razorfen Downs i wróć do Benedictusa w Stormwind."},
    [6521] = {description = "Notatka z Razorfen Kraul prowadzi Varimathrasa do Ambassadora Malcina. Posłaniec ma związek z układem, który umożliwił kultystom zadomowienie się wśród quilboarów.", tip = "Najpierw oddaj Small Scroll w Undercity. Malcina szukaj w jaskiniach prowadzących do Razorfen Downs i zabierz jego głowę."},
    [6522] = {description = "Zwój znaleziony w Razorfen Kraul sugeruje, że za częścią działań quilboarów stoi umowa z obcym wysłannikiem. Varimathras chce poznać treść korespondencji.", tip = "Użyj Small Scroll po zdobyciu przedmiotu w Razorfen Kraul. Zanieś dokument Varimathrasowi przed wyprawą do Razorfen Downs."},
    [6626] = {description = "Myriam Moonsinger walczy z oddziałami strzegącymi dostępu do kurhanów. Chce przerwać współpracę strażników z kultystami Death’s Head na zewnątrz instancji.", tip = "Przed portalem pokonaj po 8 Razorfen Battleguards, Razorfen Thornweavers i Death’s Head Cultists. Wróć do Myriam."},
    [96773] = {description = "Lan’dalock chce zbadać oko lisza, który podporządkował sobie Razorfen Downs. Znalezisko ma trafić do archmaga w Dalaran.", tip = "Zabierz The Coldbringer’s Eye w Razorfen Downs i oddaj je Lan’dalockowi. Przy aktywnym Bring the End sprawdź też czaszkę."},
    -- Scarlet Monastery
    [1048] = {description = "Varimathras chce rozbić dowództwo Scarlet Crusade w klasztorze. Celów szuka się w kilku skrzydłach, bo krzyżowcy rozdzielili szkolenie, straż i dowodzenie.", tip = "Pokonaj Lokseya w Library, Heroda w Armory oraz Mograine’a i Whitemane w Cathedral. Wróć do Varimathrasa."},
    [1050] = {description = "Mae Paledust szuka zebranych w jednym tomie przekazów o tytanach. Biblioteka krzyżowców przechowuje egzemplarz, którego badaczka nie może pozyskać ze zwykłych zbiorów.", tip = "Odszukaj Mythology of the Titans w Library i zanieś tom Mae Paledust w Ironforge."},
    [1053] = {description = "Raleigh doszedł do wniosku, że Scarlet Crusade wypaczyła sprawę, której rzekomo broni. Po drodze opisanej w Down the Scarlet Path kieruje cię przeciw osobom dowodzącym klasztorem.", tip = "Po Down the Scarlet Path pokonaj Lokseya, Heroda, Mograine’a i Whitemane. Oddaj zadanie Raleighowi w Southshore."},
    [1113] = {description = "Faranell bierze pod lupę fanatyzm Scarlet Crusade i szuka materiału do doświadczeń. Krzyżowcy w klasztorze są źródłem serc, których potrzebuje aptekarz.", tip = "Po Going, Going, Guano! weź zadanie w Undercity. Zbierz 20 Hearts of Zeal od krzyżowców w klasztorze."},
    [96800] = {description = "Olvek pracuje nad rozprawą o runicznych tradycjach Wildhammerów z Grim Batol. Zaginiony tom, którego potrzebuje, przechowują krzyżowcy.", tip = "W Library zajrzyj na stół po prawej stronie sali Arcanist Doana. Weź The Lost Magic of the Runemasters i wróć do Olveka w Dalaran.", source = "https://www.wowhead.com/forever/quest=96800/past-due"},
    -- Zul'Farrak
    [96770] = {description = "Archmage Lan’dalock wysyła cię po dowód śmierci Zum’raha, czarownika z Zul’Farrak, który zajmuje się zmarłymi Sandfury.", tip = "Pokonaj Witch Doctor Zum’raha i zanieś Zum’rah’s Head Lan’dalockowi w Dalaran."},
    -- Sunken Temple
    [1445] = {description = "Doniesienia ze Swamp of Sorrows prowadzą Fel’Zerula do świątyni Atal’ai. Fetysze Hakkara mają pomóc mu ustalić skalę kultu działającego pod bagnami.", tip = "Po Return to Fel’Zerul zbierz 20 Fetishes of Hakkar. Oddaj je w Stonard."},
    [1446] = {description = "Wygnaniec Atal’ai uważa Jammal’ana za sprawcę upadku własnej wspólnoty. Chce śmierci proroka, który prowadzi zwolenników Hakkara w zatopionej świątyni.", tip = "Weź zadanie od Atal’ai Exile w Hinterlands. Pokonaj Jammal’ana i zanieś wygnańcowi jego głowę."},
    [1475] = {description = "Badania Brohanna nad Atal’ai zaczęły się od pogłosek i relacji Rhapsody’ego. Teraz chce zabytków ze świątyni, które pozwolą zestawić opowieści ze śladami pozostawionymi przez kult.", tip = "Po Rhapsody’s Tale zbierz 10 Atal’ai Tablets w Sunken Temple i oddaj je Brohannowi w Stormwind."},
    [3373] = {description = "W leżu Eranikusa została część jego skażonej esencji. Umieszczenie jej w chrzcielnicy pozwala zabrać ze świątyni ślad losu zielonego smoka.", tip = "Po pokonaniu Shade of Eranikus użyj jego Essence of Eranikus. Oddaj pierwszy etap przy Essence Font w tej samej komnacie."},
    [3380] = {description = "Uzer’i kieruje cię do badacza, który może wyjaśnić znaczenie ruin Atal’ai. Marvon Rivetseeker pracuje w Tanaris nad własnym tropem związanym z kamiennym kręgiem.", tip = "Odszukaj Marvona w Tanaris. Przyjmij od niego The Stone Circle, zanim wybierzesz się do świątyni."},
    [3446] = {description = "Kamienny krąg doprowadził Marvona do ołtarza Hakkara. Badacz chce potwierdzenia, że ołtarz nadal znajduje się w zatopionej świątyni.", tip = "Po The Stone Circle odszukaj Altar of Hakkar w Sunken Temple i rozlicz zadanie przy ołtarzu."},
    [3447] = {description = "Marvon podejrzewa, że figury w dolnej części świątyni tworzą zagadkę. Właściwe uruchomienie posągów odsłania posążek ukryty w kręgu.", tip = "Uruchom posągi w odpowiedniej kolejności i odszukaj Idol of Hakkar. Zadanie kończy się przy posążku."},
    [3528] = {description = "Yeh’kinya prowadzi badania nad kultem Hakkara. Jajo zdobyte w Hinterlands ma podczas rytuału wchłonąć moc awatara przywołanego w zatopionej świątyni.", tip = "Po The Ancient Egg zabierz jajo do Sunken Temple. Wykonaj rytuał Hakkara i zanieś Filled Egg of Hakkar Yeh’kinyi w Tanaris."},
    [8733] = {description = "W wątku Berła Ruchomych Piasków Malfurion próbuje pomóc Eranikusowi, który cierpi przez skażenie Szmaragdowego Snu. Jego wysłannik czeka poza Darnassus.", tip = "Ten etap dotyczy łańcucha po The Charge of the Dragonflights. Po spotkaniu z Malfurionem odszukaj Forest Wisp na Teldrassil."},
    -- The Deadmines
    [166] = {description = "Śledztwo w Westfall doprowadziło Gryana do kryjówki Defias. W kopalniach VanCleef zgromadził ludzi i zapasy potrzebne do uderzenia w Stormwind.", tip = "Dokończ wcześniejsze etapy The Defias Brotherhood. Zabij VanCleefa i zanieś jego głowę Gryanowi w Sentinel Hill."},
    [167] = {description = "Wilder Thistlenettle szuka śladu po bracie, który nadzorował prace górników. Odznaka odkrywców noszona przez Foremana może dać rodzinie odpowiedź.", tip = "Pokonaj Foreman Thistlenettle’a w tunelach przed portalem. Zanieś jego odznakę Wilderowi w Stormwind."},
    [168] = {description = "Wilder chce zachować pamięć o górnikach, którzy zginęli w kopalni. Ich karty członkowskie dowodzą, że pod Moonbrook pracowali ludzie mający rodziny i przyjaciół w mieście.", tip = "W tunelach przed portalem zbierz 4 Miners’ Union Cards i zanieś je Wilderowi w Stormwind."},
    [214] = {description = "Riell śledzi Defias po ich czerwonych, jedwabnych chustach. Zebranie chust w głównej kryjówce bractwa pokazuje, jak mocno udało się osłabić jego załogę.", tip = "Po wcześniejszych etapach The Defias Brotherhood weź zadanie w Sentinel Hill. Zbierz 10 Red Silk Bandanas w Deadmines."},
    [2040] = {description = "Shoni chce odzyskać część z urządzeń skrywanych przez ludzi VanCleefa. W podziemiach Defias wykorzystują maszynerię, którą obsługuje Sneed.", tip = "Zabierz Gnoam Sprecklesprocket od Sneeda i oddaj część Shoni the Shilent w Stormwind."},
    [92753] = {description = "Alba podejrzewa, że metalurgiczna kuźnia Defias zatruwa studnie i pola Westfall. Kiedy materiały wybuchowe są gotowe, prosi o dotarcie pod ziemię i założenie ładunku.", tip = "Użyj Extra-Destructive Explosives przy kuźni. Po wyjściu odszukaj Albę w pobliżu Deadmines, by przejść do następnego etapu.", source = "https://www.wowhead.com/forever/quest=92753/destruction-in-deadmines"},
    -- Maraudon
    [7028] = {description = "Willow bada rzeźby wykonane z kryształów powiązanych z mocą Theradras. Zbiera je, by zrozumieć, jak żywioł i skażenie zmieniły podziemia Desolace.", tip = "Zbierz 15 Theradric Crystal Carvings w Maraudon i zanieś je Willow."},
    [7029] = {description = "Vark chce uleczyć rośliny wypaczone przez skażenie podziemi. Woda z kryształowego źródła wydobywa pasożyta, dzięki czemu można oczyścić pnącze.", tip = "Napełnij fiolkę przy pomarańczowym basenie. Użyj jej na pnączach, zabij 8 Noxxious Scions i wróć do Varka w Shadowprey."},
    [7041] = {description = "Talendria szuka sposobu na ocalenie pnączy Maraudon. Za pomocą wody z pomarańczowego źródła można wywabić z roślin istoty, które je wypaczają.", tip = "Napełnij fiolkę przy pomarańczowym basenie. Ulecz 8 pnączy, zabijając wywabione Noxxious Scions, i wróć do Nijel’s Point."},
    [7046] = {description = "Uwolniony Celebras może połączyć części odzyskane w Maraudon i odtworzyć własne berło. Rytuał przywraca drogę do głębszej części podziemi.", tip = "Po Legends of Maraudon porozmawiaj z Celebras the Redeemed. Zostań przy nim do końca rytuału i odbierz berło."},
    [7064] = {description = "Selendra wiąże skażenie Maraudon z księżniczką Theradras, żywiołaczką ukrytą w głębi grobowca. Śmierć Theradras ma przerwać jej wpływ na to miejsce.", tip = "Zabij Princess Theradras i zgłoś się do Selendry w pobliżu Shadowprey Village."},
    [7065] = {description = "Keeper Marandis dostrzega w skażeniu pod Desolace skutek działań Theradras. Zleca zabicie księżniczki w komnacie położonej głęboko w Maraudon.", tip = "Pokonaj Princess Theradras i zdaj sprawę Marandisowi w Nijel’s Point."},
    [7066] = {description = "Po śmierci Theradras duch Zaetara może przekazać nasiono związane ze swym dziedzictwem. Powierza je Remulosowi, drugiemu z synów Cenariusa.", tip = "Przyjmij Seed of Life od ducha Zaetara po walce z Theradras. Oddaj nasiono Remulosowi w Moonglade."},
    [7068] = {description = "Uthel’nay interesuje się odłamkami z ciemnych kryształów rosnących w jaskiniach Maraudon. Oględziny w Orgrimmarze mają pomóc zbadać ich właściwości.", tip = "Zbierz 10 Shadowshard Fragments od żywiołaków w jaskiniach przed portalem. Oddaj je Uthel’nayowi w Orgrimmarze."},
    [7070] = {description = "Tervosh chce próbki kryształów z podziemi centaurów. Odłamki dostarczone do Theramore pozwolą mu zbadać moc, którą zachowują nawet po wydobyciu.", tip = "Zbierz 10 Shadowshard Fragments od żywiołaków przed portalem Maraudon. Wróć do Tervosha w Theramore."},
    -- Ragefire Chasm
    [5722] = {description = "Rahauro wysłał Maura Grimtotema pod Orgrimmar. Zwiadowca zniknął, a Rahauro chce odzyskać pozostawione przy nim ślady jego wyprawy.", tip = "Odszukaj ciało Maura Grimtotema w Ragefire Chasm i sprawdź, co przy nim pozostało."},
    [5723] = {description = "Rahauro chce poznać siłę troggów, które osiadły w pieczarach pod Orgrimmarem. Wyprawa ma osłabić ich wojowników i szamanów.", tip = "Pokonaj 8 Ragefire Troggs i 8 Ragefire Shaman. Wróć do Rahauro w Thunder Bluff."},
    [5724] = {description = "Przy Maurze pozostała jego torba. Rahauro może rozpoznać jej zawartość i dowiedzieć się, co stało się ze zwiadowcą.", tip = "Weź dalszy etap przy ciele Maura. Zanieś Grimtotem Satchel do Rahauro w Thunder Bluff."},
    [5725] = {description = "Varimathras chce poznać zaklęcia sekty działającej pod Orgrimmarem. Dwa jej tomy mogą ujawnić, jak kultyści korzystają z mocy Netheru.", tip = "Zdobądź Spells of Shadow i Incantations from the Nether w Ragefire Chasm. Oddaj oba tomy w Undercity."},
    [5728] = {description = "Śledztwo Thralla prowadzi od Burning Blade do ludzi ukrywających się pod miastem. Bazzalan i Jergosh kierują działaniami sekty w Ragefire Chasm.", tip = "Dokończ wcześniejsze etapy Hidden Enemies. Zabij Bazzalana i Jergosha w instancji, a potem zgłoś się do Thralla."},
    [5761] = {description = "Neeru Fireblade chce usunąć demona Taragamana z podziemi Orgrimmaru. Jako dowodu żąda jego serca.", tip = "Zabij Taragaman the Hungerera w Ragefire Chasm. Podnieś jego serce i zanieś je Neeru."},
    -- Class quests and preparation stages linked from the dungeon guides
    [95140] = {description = "Lumina potrzebuje próby Moonsilver Blade przeciw worgenowi, którego ściga w Silverpine. Odzyskane wcześniej materiały pozwoliły przygotować broń do tej walki.", tip = "Po The Moonsilver Blade znajdź Old Fire-Eye w Silverpine Forest i użyj ostrza podczas starcia."},
    [1654] = {description = "Jordan Stilwell zgodził się wykuć broń na próbę prawości paladyna. Brakuje mu jednak materiałów i narzędzi rozproszonych po kilku miejscach.", tip = "Sprawdź Jordan’s Weapon Notes. Potrzebujesz drewna z Deadmines, młota z Shadowfang Keep, przesyłki z rudą i oczyszczonego Kor Gem."},
    [1740] = {description = "Doan Karhan bada rozbitą kulę związaną z magią Soran’ruka. Jej fragmenty przetrwały w rękach dwóch grup, więc zlecenie prowadzi do Blackfathom Deeps i Shadowfang Keep.", tip = "Zbierz 3 małe odłamki w Blackfathom Deeps i 1 duży w Shadowfang Keep. Oddaj komplet Doanowi w Barrens."},
    [78261] = {description = "Anonimowy zleceniodawca chce, by róg Xelthosa zniknął z zamku Arugala. Wyprawa łotrzyka polega na odzyskaniu klucza do zamkniętej skrzyni w stajni.", tip = "Wejdź do Shadowfang Keep solo. Ukradnij połówki klucza Gemeli i Gefellowi, połącz je w Twin Key i otwórz skrzynię w stajni. Wróć do skrytki przy Pyrewood.", source = "https://www.wowhead.com/forever/quest=78261/the-horn-of-xelthos"},
    [78307] = {description = "Tajemniczy „C” pozostawia zapłatę po dostarczeniu rogu. Pośrednik korzysta z tej samej skrytki przy Pyrewood, w której zostawił zlecenie.", tip = "Po oddaniu rogu sprawdź pocztę w stolicy. Wróć do Dead Drop, gdy otrzymasz wiadomość od „C”.", source = "https://www.wowhead.com/forever/quest=78307/the-horn-of-xelthos"},
    [1951] = {description = "Tabetha potrzebuje tekstu poświęconego rytuałom mocy w dalszym szkoleniu maga. Tirth wskazuje bibliotekę Scarlet Monastery jako miejsce, gdzie można odzyskać egzemplarz.", tip = "Po Get the Scoop zabierz Rituals of Power z półki w skrzydle Library. Oddaj księgę Tabecie w Dustwallow Marsh."},
    [78699] = {description = "Po odzyskaniu Oka Bhossca „C” znów korzysta z martwej skrzynki przy Pyrewood. Ten etap domyka umowę po przekazaniu relikwii.", tip = "Po oddaniu Oka odbierz wiadomość od „C” w stolicy, a potem wróć do Dead Drop po zapłatę.", source = "https://www.wowhead.com/forever/quest=78699/the-eye-of-bhossca"},
    [79946] = {description = "Katherine wyjaśnia, dlaczego Aeonas znalazł się w niebezpieczeństwie. Prosi paladyna o dotarcie do niego w klasztorze.", tip = "Po Orders from the Grand Crusader porozmawiaj z Katherine. Szukaj Aeonasa w Cathedral, w komnacie Whitemane."},
    [79963] = {description = "Aeonas potrzebuje pomocy Światłości, żeby przeżyć rany odniesione w klasztorze. Katherine powierzyła jego los paladynowi.", tip = "Ulecz Aeonasa w komnacie Whitemane i porozmawiaj z nim ponownie, gdy odzyska siły.", source = "https://www.wowhead.com/forever/quest=79963/by-the-lights-grace"},
    [79970] = {description = "Uratowany Aeonas może wrócić do Cathedral of Light i opowiedzieć o losie, który spotkał go w klasztorze. Spotkanie kończy ten etap sprawy prowadzonej przez Katherine.", tip = "Po uratowaniu Aeonasa spotkaj się z nim w Cathedral of Light w Stormwind."},
    [79360] = {description = "Po nauce związanej z żywiołem powietrza szaman dostaje zadanie sprawdzenia planów quilboarów. Charlga Razorflank ma dokument, który pozwoli ocenić ich zamiary.", tip = "Przyjmij odpowiedni etap po Call of Air. Zabierz Tattered Note od Charlgi w Razorfen Kraul i sprawdź w karcie, komu ją oddać."},
    [96264] = {description = "Veyric Thunderhame wysyła szamana do Razorfen Kraul po dowody działalności Charlgi. Jej notatka pozwoli powiązać ataki quilboarów z tym, czego nauczyły cię żywioły.", tip = "Po Call of Air pokonaj Charlgę Razorflank. Zanieś Tattered Note Veyricowi."},
    [1782] = {description = "Furen skończył pancerz zamówiony przez wojownika. Materiały z wcześniejszych prób przydały mu się także do udoskonalenia własnego rzemiosła.", tip = "Po Fire Hardened Mail wróć do Furena Longbearda i odbierz Fire Hardened Hauberk."},
    [1848] = {description = "Thun’grim przetworzył zebrane przez wojownika materiały w wytrzymały napierśnik. To odbiór gotowej części po wykonaniu Brutal Armor.", tip = "Po Brutal Armor porozmawiaj z Thun’grimem Firegaze’em i odbierz Brutal Hauberk."},
    [79442] = {description = "Rau powierza ci Eye of the Tempest, by Bath’rah mógł wykorzystać je w pracy nad bronią szamana. Zleceniem zajmuje się Windwatcher w Alterac.", tip = "Po Heed My Call zabierz Eye of the Tempest do Bath’raha w Alterac Mountains."},
    [96016] = {description = "U Veyrica zaczyna się wyprawa do Bath’raha, który zna wyroby związane z żywiołem powietrza. Ma obejrzeć przyniesione przez szamana Eye of the Tempest.", tip = "Po Heed My Call odbierz Eye of the Tempest od Veyrica i zanieś je Bath’rahowi."},
    [1956] = {description = "Po egzorcyzmie Tabetha potrzebuje trwałego źródła mocy do dalszej pracy maga. Stare konstrukcje w Uldamanie zawierają odpowiedni rdzeń.", tip = "Po The Exorcism zdobądź Obsidian Power Source w Uldamanie i zanieś je Tabecie w Dustwallow Marsh."},
    [80411] = {description = "Fahrad chce przechwycić talizman, którego szuka Caius, zanim trafi on do zleceniodawcy kradzieży. Łotrzyk wchodzi do Zul’Farrak w specjalnej wyprawie bez drużyny.", tip = "Po Fool Me Twice wejdź solo. Połącz Offering of Bone i Offering of Flesh, nasyć Hollow Emblem i otwórz skrzynię przy piramidzie. Wróć do Fahrada.", source = "https://www.wowhead.com/forever/quest=80411/the-talisman-of-kazdor"},
    [82084] = {description = "Bibliotekarz uważa, że mag potrzebuje własnej księgi zaklęć. Do jej wykonania chce pióra, surowca na atrament i arkuszy z Zul’Farrak.", tip = "Zbierz 1 Pristine Owlbeast Quill w Hinterlands, 5 Zukk’ash Resin w Feralas i 8 Farraki Papyrus w Zul’Farrak.", source = "https://www.wowhead.com/forever/quest=82084/a-lesson-in-literacy"},
    [81790] = {description = "Gregory przygotowuje rytuał, do którego potrzebuje czterech składników obdarzonych własną historią. Jeden z tropów prowadzi do miejsca, gdzie zgładzono Zaetara.", tip = "Po Shimmering Grave Dust zajrzyj do sali Theradras w Maraudon. Pozostałe wskazówki Gregory’s Note prowadzą do północnego Felwood, Hillsbrad i Grim Guzzler w BRD.", source = "https://www.wowhead.com/forever/quest=81790/materials-of-significance"},
    [9053] = {description = "Po próbie toksyny Torwa potrzebuje silniejszego składnika. Pnącze strażnika z najniższej części Sunken Temple ma dać mu materiał do dalszych doświadczeń.", tip = "Po Toxic Test zabij Atal’alariona na dnie świątyni. Zabierz Putrid Vine i zanieś je Torwie."},
    [8232] = {description = "Ogtinc kieruje łowcę przeciw Morphazowi, zielonemu smokowi z zatopionej świątyni. Chce jego zęba jako dowodu ukończenia próby.", tip = "Po Wavethrashing pokonaj Morphaza w Sunken Temple i zanieś Tooth of Morphaz Ogtincowi w Azsharze."},
    [8253] = {description = "Xylem potrzebuje magicznego odłamka, który ma zielony smok Morphaz. Poprzednie poszukiwania składników prowadzą maga do próby w Sunken Temple.", tip = "Po The Siren’s Coral zdobądź Arcane Shard od Morphaza i oddaj odłamek Xylemowi."},
    [8418] = {description = "Ashlam Valorfist chce ukończyć Mightstone dla paladyna. Do tego potrzebuje piór z rytuałów Atal’ai, przechowywanych przez obrońców świątyni.", tip = "Po Inert Scourgestones pokonaj sześciu trollowych strażników balkonu i zbierz po 2 pióra każdego koloru."},
    [8257] = {description = "Ogtinc kieruje kapłana do Morphaza po kolejny składnik. Greta Mosshoof wykorzysta krew smoka w ramach pracy rozpoczętej przy substancjach pozyskanych z nieumarłych.", tip = "Po The Ichor of Undeath zabij Morphaza w Sunken Temple i zanieś Blood of Morphaz Grecie w Felwood."},
    [8236] = {description = "Rozszyfrowane fragmenty prowadzą łotrzyka do klucza przechowywanego w zatopionej świątyni. Xylem zleca odzyskanie przedmiotu dla przywódcy Ravenholdt.", tip = "Po Encoded Fragments zabierz Azure Key od Morphaza. Klucz oddaj Lordowi Jorachowi Ravenholdtowi."},
    [8413] = {description = "Bath’rah chce zbadać pióra używane przez trollowych strażników Atal’ai. Dla szamana wyprawa jest kolejnym etapem nauki rozpoczętej przy Spirit Totem.", tip = "Zabij sześciu trollowych strażników na balkonie i zbierz po 2 pióra każdego koloru dla Bath’raha."},
    [8422] = {description = "Impsy zwraca uwagę czarnoksiężnika na pióra rytualne z Sunken Temple. Każdy kolor ma własnych strażników wśród trolli Atal’ai.", tip = "Po The Wrong Stuff zabierz po 2 Amber, Blue i Green Voodoo Feathers z balkonów Sunken Temple."},
    [8425] = {description = "Fallen Hero of the Horde chce jeszcze raz sprawdzić wojownika po starciu ze Shadowsworn. Wysyła go po trofea od elitarnych obrońców świątyni.", tip = "Po War on the Shadowsworn pokonaj sześciu trollowych strażników. Oddaj po 2 Amber, Blue i Green Voodoo Feathers."},
    -- Additional objectives on dungeon-related class routes
    [1701] = {description = "Furen Longbeard chce sprawdzić w kuźni właściwości materiałów odpornych na ogień. Jego zamówienie prowadzi wojownika aż do Rooguga w Razorfen Kraul.", tip = "Zdobądź Vial of Phlogiston od Rooguga i przygotuj pozostałe materiały z karty. Komplet oddaj Furenowi w Stormwind.", source = "https://www.wowhead.com/forever/quest=1701/fire-hardened-mail"},
    [1838] = {description = "Thun’grim przygotowuje pancerz, który ma wytrzymać walkę w pierwszej linii. Oprócz żelaza i azurytu potrzebuje fiolki używanej przez quilboarów do pracy z ogniem.", tip = "Weź zadanie przed wyprawą do Razorfen Kraul, by zdobyć Vial of Phlogiston od Rooguga. Pozostałe materiały oddaj wraz z fiolką Thun’grimowi.", source = "https://www.wowhead.com/forever/quest=1838/brutal-armor"},
    [78676] = {description = "„C” zleca wykradzenie relikwii ze skarbca Scarlet Crusade. Sekret otwarcia relikwiarza jest rozdzielony między Graveyard i Library.", tip = "Wejdź solo z mundurem ze skrytki w stajni. Ukradnij klucz Scryerowi w Graveyard, przeczytaj list w Library, uruchom ławki w Graveyard i wróć z Reliquary Key po Oko do Library.", source = "https://www.wowhead.com/forever/quest=78676/the-eye-of-bhossca"},
    [80526] = {description = "Fahrad chce jeszcze raz przeanalizować polecenia Caiusa. Rozmowa w Ravenholdt ustala cel kolejnego skoku i sposób, w jaki łotrzyk ma przekazać zdobycz.", tip = "W Ravenholdt Manor wysłuchaj Fahrada, a potem przyjmij The Talisman of Kazdor przed wejściem solo do Zul’Farrak."},
    [95036] = {description = "Trevan Rol przygotowuje próbę paladyna Hordy, której owocem będzie nowe ostrze. Do wykucia go potrzebuje drewna, srebra i kamienia oczyszczonego przez Ulrica Frostveila.", tip = "Zdobądź drewno w Deadmines, zabierz sztabkę ze stołu w komnacie Arugala w Shadowfang Keep i ukończ Seeking the Kor Gem u Ulrica przy Blackfathom Deeps.", source = "https://www.wowhead.com/forever/quest=95036/a-moon-kissed-blade"},
    [95111] = {description = "Zebrane materiały trzeba teraz powierzyć osobie, która potrafi z nich wykuć ostrze. Trevan kieruje cię do Otta.", tip = "Po A Moon-Kissed Blade porozmawiaj z Ottem w Tarren Mill o wykuciu broni."},
    [95125] = {description = "Ott może rozpocząć pracę nad bronią, kiedy ma już materiały i zamówienie. Pozostaje zaczekać, aż kowal skończy ostrze.", tip = "Obserwuj pracę Otta i dokończ etap u kowala, kiedy otrzymasz Ott’s Masterwork."},
    [95126] = {description = "Ott skończył ostrze przygotowywane dla paladyna. Trevan Rol oczekuje gotowej broni w Silverpine i ma dla niej kolejne zadanie.", tip = "Zanieś Ott’s Masterwork Trevanowi w Silverpine. Dalej czeka Old Fire-Eye."},
}
