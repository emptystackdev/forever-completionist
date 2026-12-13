local _, KH = ...

-- Short Polish notes for gaps in the Rosetta Stone catalog. Quest IDs, start
-- points and objective names come from QuestieDB Forever.
local notes = {
    [636] = "Odszukaj Shards of Myzrael w Arathi Highlands. Kamień otwiera opowieść o Myzrael i kręgach, które wiążą żywiołaki.",
    [1374] = "Uthek potrzebuje głowy Khana Jehna. Oddaj ją w Gelkis Village, gdy nadal możesz rozmawiać z Gelkisami.",
    [1375] = "Warug chce, byś przyniósł głowę Khana Shaki. Utrzymaj przy tym reputację z Magramami.",
    [1380] = "Uthek chce fragmentu klucza Maraudine. Zdobądź War Horn Mouthpiece i użyj go przy rogu, żeby wyzwać Khana Hrathę.",
    [1381] = "Warug chce fragmentu klucza Maraudine. Zdobądź War Horn Mouthpiece i użyj go przy rogu, żeby wyzwać Khana Hrathę.",
    [1782] = "Wróć do Furena po etapie The Shieldsmith. Ten wariant zadania dotyczy odbioru zbroi.",
    [2358] = "Oddaj Horns of Nez’ra u Arantir’s Shadow w Lakeshire.",
    [2521] = "Kum’isha bada osobliwe kryształy w Blasted Lands. Przynieś mu Flawless Draenethyst Sphere, która może wypaść z miejscowych stworzeń.",
    [2522] = "Przynieś Kum’ishy kolejny Flawless Draenethyst Sphere. To dalsze oddanie po To Serve Kum’isha.",
    [3504] = "Zanieś zapieczętowany list od Belgroma do Ag’tora Bloodfista w Azsharze. To początek śledztwa Betrayed.",
    [3506] = "Zniszcz kryształ powiązany z Magus Rimtori, a potem ją pokonaj. Głowę zanieś Ag’torowi w Azsharze.",
    [3507] = "Po rozprawieniu się z Magus Rimtori wróć do Belgroma Rockmaula w Orgrimmarze.",
    [7838] = "Short John Mithril w Gurubashi Arena zbiera Arena Master. Ten etap jest przeznaczony dla osób, które zdobyły już pierwszy taki przedmiot.",
    [8194] = "Przynieś połów do Jang w Booty Bay podczas zawodów wędkarskich Stranglethorn.",
    [8228] = "Poproś o ulotkę o zawodach wędkarskich. Ten wpis ma w Questie warunek Fishing 175.",
    [8229] = "Poproś o ulotkę o zawodach wędkarskich. Ten wpis ma w Questie warunek Fishing 175.",
    [9378] = "Wpis techniczny związany z rejestracją dostępu do Naxxramas przez Argent Dawn.",
    [8788] = "Otwórz prezent A Gently Shaken Gift w trakcie Winter Veil.",
    [9029] = "Wróć do bulgoczącego kotła po wcześniejszym etapie tej serii świątecznej.",
    [60860] = "Odbierz nagrodę u jednego z karczmarzy wskazanych dla twojej frakcji.",
    [60870] = "Odbierz specjalny prezent od Landro Longshot w Booty Bay.",
    [81944] = "Questie wskazuje jeden punkt przyjęcia i oddania. W bazie brakuje treści celu.",
    [98372] = "Zbadaj ciało strażnika Night Watch w Duskwood. Znalezioną pochodnię można zabrać w dalszą drogę.",
    [98426] = "Wpis techniczny oznaczony przez bazę jako REUSEME.",
    [98338] = "Wpis techniczny między etapami linii szamana w Razorfen Kraul.",
    [98977] = "Odwiedź Mosshearta podczas Lunar Festival i odbierz nagrodę za rozmowę ze starszym.",
    [98983] = "Odwiedź Frostleafa podczas Lunar Festival i odbierz nagrodę za rozmowę ze starszym.",
    [99267] = "Zbadaj ciało strażnika Night Watch w Duskwood. Znalezioną pochodnię można zabrać w dalszą drogę.",
}

local exchanges = {
    {"Oddaj wskazanego wierzchowca u tego samego handlarza, u którego przyjmujesz zadanie. To wymiana za starszy model.", {
        7660, 7661, 7662, 7663, 7664, 7665, 7671, 7672, 7673, 7674, 7675, 7676, 7677, 7678,
    }},
    {"Ten wpis jest oznaczony w bazie jako NYI, czyli zadanie bez potwierdzonej implementacji.", {
        5669, 5670, 5671, 5686, 5687, 5691, 5692, 5693, 5704, 5705, 5706, 5707, 5708, 5709,
    }},
    {"Przy stoisku Darkmoon Faire wymień bilety na wybraną nagrodę. Jej rodzaj i koszt są w nazwie zadania.", {
        7930, 7931, 7932, 7933, 7934, 7935, 7936, 7940, 7981,
    }},
    {"Należy do serii zadań Warsong Gulch związanych z oddawaniem Warsong Gulch Mark of Honor.", {8404, 8406, 8408}},
    {"Wpis wymiany nagród za wcześniejsze zwycięstwa lub udział w polu bitwy. Karta pokazuje przedmiot wymagany przez bazę.", {
        8565, 8566, 8567, 8568, 8569, 8570,
    }},
    {"Zadanie dotyczy odbioru pakietu za reputację w polu bitwy. Warianty pakietu mogą się wzajemnie wykluczać.", {
        8263, 98910, 98911, 98912, 98913, 98914, 98915,
    }},
    {"W trakcie Lunar Festival wymień Coin of Ancestry na nagrodę. Jej rodzaj znajdziesz w nazwie zadania.", {
        8863, 8864, 8865, 8876, 8877, 8878, 8879, 8880, 8881, 8882,
    }},
    {"Po zadaniu otwierającym u Argent Dawn można wymienić Necrotic Rune na nagrodę wskazaną w nazwie.", {
        9094, 9317, 9318, 9320, 9321, 9333, 9334, 9335, 9336, 9337,
    }},
}

for _, group in ipairs(exchanges) do
    for _, id in ipairs(group[2]) do notes[id] = group[1] end
end

KH.QuestNotes = notes
