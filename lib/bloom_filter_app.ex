import Bitwise

defmodule BloomFilterAPP do
  def main do

    # Voor we gebruikersnamen kunnen vergelijken moeten we eerst een filter hebben om hem doorheen te halen
    bloom_filter = bloom_filter_setup()

    # Door een apartie functie ervan te maken, kunnen we dmv recursie een while-loop namaken
    bloom_filter = bloom_filter_main(bloom_filter)

    # Als laatste de optie om het filter op te slaan in een bestand
    save_bloom_filter(bloom_filter)
  end

  def bloom_filter_setup() do # Als eerst moeten we weten of er al een bestaande bloomfilter is, of dat we een nieuwe moeten maken.
    yes_answers = ["yes", "y", "ja"]
    bloom_filter_exists_input =
      IO.gets("Do you already have a bloom filter?(y/n) \n")
      |> String.trim()
      |> String.downcase()

    bloom_filter =
      if bloom_filter_exists_input in yes_answers do
        IO.puts("Please put your .bin file in the /files folder\n") # Als er al een filter is, moet deze als .bin in de /files folder gezet worden om uitgelezen te worden.

        # Bestandsnaam verkijgen
        bloom_filter_file_name =
          IO.gets("What is the filename?\n")
          |> String.trim()

        # Bloomfilter inlezen
        bloom_filter =
          File.read!("files/#{bloom_filter_file_name}")
        bloom_filter
      else
        #Als er geen bestaande bloom filter is, gaan we een nieuwe aanmaken, we gaan er hier vanuit dat de gebruiker altijd ja intypt (anders heeft deze opdracht niet zoveel zin)
        new_bloom_filter =
          IO.gets("Do you want to make a new bloom filter?(y/n) \n")
          |> String.trim()
          |> String.downcase()
        bloom_filter =
          if new_bloom_filter in yes_answers do
            # Het is belangrijk om te weten op welke schaal we moeten zitten qua aantal gebruikersnamen.
            bloom_filter_max_usernames =
              IO.gets("How many usernames are you expecting at max?\n")
              |> String.trim()
              |> String.to_integer()

            # De lengte van de bitarray hangt namelijk af van de hoeveelheid gebruikersnamen, de schatting is ongeveer 10x het aantal gebruikersnamen.
            bloom_filter_array_length =
              IO.gets("How long do you want to make the bitarray? We recommend about 10x the max usernames\n")
              |> String.trim()
              |> String.to_integer()

            # Als we de lengte en max aantal gebruikersnamen hebben kunnen we false-positive-rate berekenen. Dit is bijvoorbeeld belangrijk om als meetbare eis aan stakeholders te geven.
            false_positive_rate = calculate_false_positive_rate(bloom_filter_max_usernames, bloom_filter_array_length)
            IO.puts("
            Max usernames: #{bloom_filter_max_usernames},
            BitArray length: #{bloom_filter_array_length},
            the false positive rate = #{false_positive_rate}%\n
            ")

            # Vervolgens initialiseren we de bitarray met aangegeven lengte
            bloom_filter = <<0::size(bloom_filter_array_length)>>
            IO.inspect(bloom_filter)
            bloom_filter
          else
            bloom_filter_setup()
          end

        # Daarna de belangrijke vraag of er al data in moet worden gestopt, of dat hij leeg moet blijven voor nu
        fill_bloom_filter =
          IO.gets("Do you want to fill the bloom filter with data?(y/n) \n")
          |> String.trim()
          |> String.downcase()

        # Als er data in moet, halen we het .txt bestand met de namen op.
        bloom_filter =
          if fill_bloom_filter in yes_answers do
            IO.puts("Put your .txt file in the folder /files, make sure the usernames are separated with linebreaks\n")
            username_file_name =
              IO.gets("What is the filename?\n")
              |> String.trim()

            # Omdat het bestand ge-lineseparated is, en we de ram niet willen overbelasten met een groot bestand, gebruiken we een stream. Deze loopt 1 voor 1 alle lines in het bestand na, en voegt deze toe aan de bloom filter, die vervolgens weer geretourneerd wordt, en de volgende lijn er aan toe wordt gevoegd.
            bloom_filter = File.stream!("files/#{username_file_name}")
            |> Stream.map(&String.trim/1)
            |> Enum.reduce(bloom_filter, fn username, bloom_filter ->
              bloom_filter = add_username_to_filter(username, bloom_filter)
              bloom_filter
            end)
          else
            bloom_filter
          end
        bloom_filter
      end
    bloom_filter
  end

  #Hier gaan we daadwerkelijk het filter gebruiken
  def bloom_filter_main(bloom_filter) do
    yes_answers = ["yes", "y", "ja"]

    # Als eerste de optie om een username te checken, als dat niet hoeft ga je gelijk door naar het opslaan van het filter.
    user_wants_to_check_username =
      IO.gets("Do you want to check a username?(y/n) \n")
      |> String.trim()
      |> String.downcase()

    if user_wants_to_check_username in yes_answers do
      username =
        IO.gets("Enter username: ")
        |> String.trim()
        |> String.downcase()

      # De controle functie wordt aangeroepen
      username_available = check_if_username_available(username, bloom_filter)

      # Als de gebruikersnaam er niet in voorkomt, krijg je de optie om hem toe te voegen aan het filter.
      if username_available do
        add_username =
          IO.gets("This username is available, do you want to choose it?(y/n) \n")
          |> String.trim()
          |> String.downcase()

        if add_username in yes_answers do
          bloom_filter = add_username_to_filter(username, bloom_filter)
        end
      else
          # Als de gebruikersnaam niet bestaat, krijg je de kans om een nieuwe te kiezen.
          IO.puts("This username is not available")
          bloom_filter_main(bloom_filter)
      end
    else
      bloom_filter
    end
  end

  # Dit zijn de 3 hash functies, de functies zijn in principe hetzelfde, afgezien van het priemgetal wat in de Enum.reduce staat.
  def hash_function_1(username, bloom_filter_length) do
        # Als eerste maken we van de username een lijst met de losse karakters
        characters = String.to_charlist(username)

        # Vervolgens gebruiken we Enum.reduce om de uitkomst op te slaan, en deze bij de volgende iteratie weer te gebruiken. Zo krijgen we makkelijk het totaal.
        hash = Enum.reduce(characters, 0, fn character, hash ->
          hash * 31 + character
        end)

        # Als laatste halen we hem door rem(), de modulo variant van Elixir, hierdoor zorgen we dat de uitkomst altijd binnen de lengte van de array valt.
        index = rem(hash, bloom_filter_length)
        IO.puts(index)
        index
  end

  def hash_function_2(username, bloom_filter_length) do
      characters = String.to_charlist(username)
      hash = Enum.reduce(characters, 0, fn character, hash ->
        hash * 53 + character
      end)
      index = rem(hash, bloom_filter_length)
      IO.puts(index)
      index
  end

  def hash_function_3(username, bloom_filter_length) do
      characters = String.to_charlist(username)
      hash = Enum.reduce(characters, 0, fn character, hash ->
        hash * 101 + character
      end)
      index = rem(hash, bloom_filter_length)
      IO.puts(index)
      index
  end

  # Als we een gebruikersnaam willen toevoegen aan het filter, halen we eerst de lengte van het filter op, en roepen vervolgens de 3x set_bit functie aan, met als parameter de functie die de index bepaalt.
  def add_username_to_filter(username, bloom_filter) do
    bloom_filter_array_length = bit_size(bloom_filter)
    bloom_filter
      |> set_bit(hash_function_1(username, bloom_filter_array_length))
      |> set_bit(hash_function_2(username, bloom_filter_array_length))
      |> set_bit(hash_function_3(username, bloom_filter_array_length))
  end

  # Als we het filter hebben gebruikt en aangepast, willen we hem natuurlijk wel opslaan, dit wordt gedaan door een simpele File.write. Als er geen bestand bestaat, wordt die aangemaakt, anders wordt het bestaande bestand overschreven
  def save_bloom_filter(bloom_filter) do
    yes_answers = ["yes", "y", "j", "ja"]
    save_bloom_filter =
      IO.gets("Do you want to save the bloom_filter?")
      |> String.trim()
      |> String.downcase()

    if save_bloom_filter in yes_answers do
      File.write("files/bloomfilter.bin", bloom_filter)
    end
  end

  # Hier wordt de check gedaan of een gebruikersnaam daadwerkelijk bestaat.
  def check_if_username_available(username, bloom_filter) do
    # Als eerste halen we weer de lengte op van het filter
    bloom_filter_length = bit_size(bloom_filter)

    #Daarna maken we een lijst van de 3 indexes in de bitarray
    indexes = [
      hash_function_1(username, bloom_filter_length),
      hash_function_2(username, bloom_filter_length),
      hash_function_3(username, bloom_filter_length)
    ]
    IO.inspect(indexes)

    # Met Enum.all checken we of alle waarden die uit de functie komen hetzelfde zijn, is alles 1? Dan bestaat de gebruikersnaam al, is 1 van de get_bits 0, wordt false geretourneerd omdat die dan nog niet bestaat.
    result = Enum.all?(indexes, fn index ->
     get_bit(bloom_filter, index) == 1
    end)

    #Ik heb hier het resultaat geflipt omdat dit logischer is, de functie heet if_username_available. Echter geeft de functie true terug als de gebruikersnaam WEL bestaat, Ik zou ook de functie naam kunnen omdraaien naar check if username exists. Maar ik vind dit beter.
    !result
  end

  def calculate_false_positive_rate(max_usernames, bit_array_length) do
    # vals-positief ratio wordt uitgerekend met de formule die in het verslag te vinden is
    false_positive_rate = ((1 - (1 - 1 / bit_array_length) ** (3 * max_usernames)) ** 3) * 100
    false_positive_rate
  end

  # In deze functie halen we de bit op die op de meegegeven index staat. Eerst checken we in welke byte het staat door de index door 8 te delen. Vervolgens gebruiken we weer de modulo functie om te bepalen op welke positie in de byte de index staat.
  def get_bit(bloom_filter, index) do
    byte_index = div(index, 8)
    bit_index = rem(index, 8)

    # Vervolgens slaan we de byte waar de index is op.
    byte = :binary.at(bloom_filter, byte_index)

    # Shift de bit met >>> naar de meest rechter plek (index 1) en haal deze vervolgens op met &&& 1.
    (byte >>> (7 - bit_index)) &&& 1
  end

  def set_bit(bloom_filter, index) do
    # Hier doen we hetzelfde als bij het getten, we zoeken de byte en de bit in die byte die we gaan flippen
    byte_index = div(index, 8)
    bit_index = rem(index, 8)

    # We halen de byte op
    byte = :binary.at(bloom_filter, byte_index)

    #Er wordt een mask aangemaakt en die wordt vergeleken met de oude byte om zo een nieuwe samengestelde te krijgen
    new_byte = byte ||| (1 <<< (7 - bit_index))

    #bitarray wordt opgesplitst in 3 variabelen, before|old_byte|after
    <<before::binary-size(byte_index), _old_byte::8, after_bytes::binary>> = bloom_filter

    #nieuwe bitarray wordt aangemaakt van de oude waarden met de nieuwe byte geinsert.
    <<before::binary, new_byte::8, after_bytes::binary>>
  end


end

BloomFilterAPP.main()
