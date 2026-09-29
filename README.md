# Bloom Filter Quick Start Guide

## Programma runnen
Om het programma te runnen moet Elixir zijn geïnstalleerd zijn (en hiervoor is Erlang vereist).

Als Elixir is geïnstalleerd kun je navigeren naar de /BloomFilter-APP folder en hier 
```bash
   mix run 
```

uitvoeren.

## Interactie met het programma
In het begin worden een paar vragen gesteld, er zit geen uitgebreide foutafhandeling in, dus beantwoord de vragen alstublieft gewoon met y/n of plaintext. Verder is het filter niet hoofdletter gevoelig, username == USERNAME. 

## Eigen bestanden gebruiken
Het is mogelijk om je eigen filter te gebruiken, of zelf een bestand toe te voegen waar namen instaan. Zorg dan dat deze in de /files staan, bestandsnaam maakt verder niet uit, want die moet je dan zelf invullen.

Wel belangrijk: Als je een eigen filter wilt gebruiken, zorg ervoor dat dit ook een echt binary file is, met binary inhoud! Een bestand aanmaken met de .bin extensie en die vervolgens invullen met nulletjes en eentjes is geen binary (ondanks dat het er misschien op lijkt)! Dit wordt dan opgeslagen als ASCII-karakters.

