# Functionele Paradigma Opdracht

Chris van Stuffelen?

Ties Morshuis

29 september 2026

---

## Inhoudsopgave

## Inleiding

## 1 Onderzoek

### 1.1 Functioneel programmeren

### 1.2 Pure functies
Pure functies zijn functies die met dezelfde input altijd dezelfde output geven, zonder side-effects. Een goed voorbeeld hiervan is hashing.
Een variabele wordt door een berekening gehaald, en heeft altijd dezelde output, bijvoorbeeld een array-index of hexadecimale string.
### 1.3 Immutability
In Elixir betekend immutability dat datastructuren zoals lists en maps niet meer kunnen worden aangepast als ze eenmaal zijn aangemaakt. In plaats daarvan wordt er een nieuwe variabele aangemaakt waar de wijziging in is gemaakt. 
### 1.4 Pattern Matching
In Elixir wordt ``=`` gebruikt voor pattern matching, in plaats van variabele toewijzing. Dit houdt in dat  
### 1.5 Recursie
Recursie is het herhalen van een functie tot een bepaald doel behaald is. Omdat elixir immutable is, zijn er geen while- of for-loops aanwezig. Dus moet er door middel van recursie herhalende functies uitgevoerd worden.
### 1.6 Higher-order functies

### 1.7 Anonymous functies

## 2 Opdracht

### 2.1 Uitleg opdracht
Voor deze opdracht heb ik gekozen om een bloom-filter te implementeren. Een bloom filter is handig voor het snel kunnen vergelijken of ingevoerde data (bijvoorbeeld een gebruikersnaam) al bestaat in een grote dataset. 
Aangezien bloom filters vooral worden gebruikt voor gebruikersnamen, houd ik dat voorbeeld aan in dit verslag. 

Een bloom filter is een lange array van bits. Om te beginnen haal je de bestaande data 1 voor 1 door het filter. Een gebruikersnaam gaat dan door een aantal hash-functies (in mijn geval 3) heen, die een index opleveren.
Vervolgens worden de indexen geflipt in het filter, 0 -> 1, 1 -> 1. Als alle data er doorheen is gehaald, heb je een hele lange array van nulletjes en eentjes. Als je vervolgens wilt controleren of een gebruikersnaam al in de dataset voorkomt, kun je deze door de hash-functies halen.
Hier komt het principe van hash-functies gelijk terug, zelfde input = zelfde output. Nu zijn er weer 3 indexen, als je deze nu controleert in de array zijn er 2 mogelijkheden. 
1. Één of meer indexen zijn nul: De gebruikersnaam staat nog niet in de dataset. Dit is een garantie.
2. Alle indexen zijn 1: Het kán zijn dat de gebruikersnaam al in de dataset staat. Aangezien er een kans is op valspositieve resultaten, kan het zijn dat de gebruikersnaam er niet in voorkomt, ookal zijn alle indexen 1.
In dit geval, raadpleeg je de database om te kijken of die gebruikersnaam al bestaat. 

Omdat er een bitarray wordt gebruikt waarin gezocht wordt via de index, kun je met O(1) efficiëntie de resultaten krijgen. 

Het maken van dit filter kan alleen best wel wat tijd kosten, vooral als je grote datasets hebt. Het vullen van het filter is recht afhankelijk van de hoeveelheid namen die je hebt, dus O(N). Alleen wat zo'n filter nou zo handig maakt, is dat een simpele bitarray niet zoveel opslag kost (100.000.000 bits = 12.5MB). Zodra deze eenmaal is aangemaakt, kun je deze opslaan in bijvoorbeeld een NoSQL database, en kun je deze makkelijk ophalen voor gebruik. 

### 2.2 Vals-positief ratio
Voor het filter is er een belangrijke berekening om te maken. Zoals ik eerder al had benoemd is het mogelijk om een vals-positief antwoord te krijgen, het filter zegt dat een gebruikersnaam al bestaat, maar dat is niet zo. Het is belangrijk om deze kans natuurlijk zo klein mogelijk te houden.
Gelukkig is er een formule om dit uit te rekenen. Namelijk:

### $P_{FP} \approx \left(1 -\left(1 - \frac{1}{m}\right)^{kn}\right)^k$

Waar:
- $P_{FP}$ = vals-positief waarschijnlijkheid
- $m$ = aantal bits in de bitarray
- $n$ = aantal gebruikersnamen dat al is toegevoegd aan het filter
- $k$ = aantal hash-functies

Tijdens het implementeren heb ik een woordenlijst van SecLists gebruikt met ~11.000 namen erin, en heb ik een bitarray grootte gebruikt van 100.000.
Als we deze waarden in de formule zetten, komen we dus uit op een vals-positief ratio van: ~0.0256 (2.56%). 

## 3 Implementatie

### 3.1 Setup
Het eerste waar ik aan heb gewerkt is het opzetten van het filter. Ik heb het aangepakt zodat je op 2 manieren kan beginnen.
Je kan je eigen filter al in de /files folder zetten en deze inlezen via de ``File.read`` methode. Zo hoef je niet elke keer de setup met namen in te voeren.
Daarnaast kun je ook een nieuw filter maken. Door aan te geven hoeveel gebruikersnamen je verwacht, en daarna hoe groot de bitarray moet zijn (met de aangeraden hoeveelheid bits). Deze wordt vervolgens aangemaakt door: ``<<0::size(filter_length)>>`` 

Vervolgens kun je daarna een .txt bestand gebruiken om het filter te vullen. Dit gebeurt door het bestand te openen met ``File.stream()``, daarna wordt ``Stream.map()`` gebruikt om alle gebruikersnamen te strippen van bijvoorbeeld "\n".
Dit was namelijk een probleem waar ik eerder tegen aan liep, omdat de input automatisch "\n" achter de gebruikersnaam toevoegde waardoor: "gebruikersnaam\n" != "gebruikersnaam".

Daarna wordt met de ``Enum.reduce()`` het daadwerkelijke filter opgebouwd. ``Enum.reduce()`` voert iets uit voor elke waarde die het krijgt en retourneert het de uitkomst die de volgende iteratie gebruikt wordt, dus worden de gebruikersnamen regel voor regel door de hash-functions gehaald, en toegevoegd aan het filter. 

### 3.2 Hash-functies
Nu om te controleren of er een gebruikersnaam voeren we deze in, en halen we deze door de hash-functies heen. De 3 functies zijn identiek, afgezien van 1 key-waarde.
Als eerst wordt de gebruikersnaam opgesplitst naar een lijst met de karakters. Deze karakters worden omgezet naar hun ASCII waarden (a = 97, b = 98, etc.).
Vervolgens begint de hash op 0, dit wordt * de key-waarde gedaan (een priemgetal), en vervolgens + de karakter waarde. De eerste zal dus altijd 0 + karakterwaarde zijn, maar vanaf het tweede karakter zal de hash gaan groeien. 
Als alle karakters zijn geweest wordt het als laatste door de ``rem()`` functie gehaald met als parameters de hash en de lengte van de bitarray. ``rem()`` is de Elixir variant voor modulo, aangezien Elixir geen ingebouwde modulo-operator heeft. Dit zorgt ervoor dat het getal altijd binnen de bitarray valt. 


### 3.3 Zoeken en Flippen
#### Zoeken
Als er 3 indexen zijn berekend, kunnen we nu gaan vergelijken met de array. Het lastige aan bitarrays is dat ondanks dat het een array is, het geen simpele ``bitarray[i]`` functie o.i.d heeft. 
Als eerste wordt er berekend in welke byte we moeten zijn. Dit wordt gedaan met een simpele ``div(index, 8)``, een daarna voor de positie in de byte ``rem(index, 8)``.

Vervolgens kan er met ``:binary.at(array, byte_index)`` de byte opgehaald worden.

Via deze functies kunnen we het beste de meest rechter bit ophalen, omdat deze de index heeft van 1 (vandaar de ``&&& 1``). Het systeem om de bits op te halen hier is een beetje verwarrend, het komt erop neer dat de meest rechter bit de ``&&&``-index 1 heeft, de op-één-na heeft ``&&&``-index 2, de op-twéé-na heeft ``&&&``-index 4, etc. Om de juiste bit op te halen, shiften we eerst de bit die we zoeken op naar de meest rechter bit (dit wordt gedaan door de `>>>` operator). Dit gebeurd door de positie in de byte (`bit_index`) af te trekken van 7, dit is namelijk het aantal posities dat de bit op moet schuiven. 
Bijvoorbeeld: 

``bit_index = 5``

Om de bit nu op de laatste index te krijgen (7), doen we 7-5 = 2. Dus schuiven we de bit 2 plekken op naar rechts, zodat de bit die eerst op index 5 stond, nu op index 7 staat. 

Nu komt de ``Enum.all()`` functie mooi van pas, deze vergelijkt namelijk of de uitkomst van een lijst die door een functie is gegaan dezelfde uitkomst heeft. Dus als alle 3 de uitkomst 1 hebben, wordt er true geretourneerd, en als minimaal 1 van de 3 0 is, wordt er false geretourneerd.

#### Flippen
Als laatste hebben we het moeilijkste, het flippen van de bits als er een gebruikersnaam wordt toegevoegd. Het nadeel van Elixir hier is de immutability, omdat er geen variabelen aangepast mogen worden, moeten er een nieuwe bitarray worden aangemaakt waar alleen een specifieke bit is aangepast.

Er wordt weer begonnen met het zoeken van de ``byte_index`` en ``bit_index``, zoals bij het zoeken. vervolgens halen we weer met ``:binary.at(bitarray, index)`` de juiste byte op.

Vervolgens wordt er een mask (lege byte) gemaakt voor de bit die we willen flippen. In plaats van de bit naar rechts te bewegen, bewegen we hem nu op dezelfde manier naar links, om hem op de juiste plek te krijgen. 
Daarna wordt de geëxtraheerde byte vergeleken met de mask door de OR operator ``|||``, dit zorgt ervoor dat bits die al op 1 staan, nog steeds op 1 blijven, en alleen bits die op 0 stonden eventueel worden aangepast naar een 1. Dit wordt opgeslagen in een nieuwe byte ``new_byte``

Nu wordt de array opgesplitst in 3 delen met ``<<before::binary-size(byte_index), _old_byte::8, after_bytes::binary>> = bloom_filter`` 
Door bij ``<<before`` de ``byte_index`` mee te geven, hebben we een variabel op welke plek we de oude byte gaan weghalen, en de nieuwe gaan aanmaken. 

Dus kunnen we als laatste met ``<<before::binary, new_byte::8, after_bytes::binary>>`` de structuur kopiëren, alleen in plaats van de oude byte, plakken we de nieuwe byte erin.  



## 4 Reflectie




## 5 Conclusie