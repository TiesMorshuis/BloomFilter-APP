defmodule BloomFilterAPP do
  def main do
    # Voor we gebruikersnamen kunnen vergelijken moeten we eerst een filter hebben om hem doorheen te halen
    {bloom_filter, bloom_filter_max_usernames, bloom_filter_array_length, false_positive_rate} = bloom_filter_setup()


    IO.puts("Bloomfilter: #{bloom_filter}, #{false_positive_rate}, #{bloom_filter_max_usernames}, #{bloom_filter_array_length}")
  end

  def bloom_filter_setup() do # Als eerst moeten we weten of er al een bestaande bloomfilter is, of dat we een nieuwe moeten maken.
    yes_answers = ["yes", "y", "ja"]
    bloom_filter_exists_input =
      IO.gets("Do you already have a bloom filter?\n")
      |> String.trim()
      |> String.downcase()

    {bloom_filter, bloom_filter_max_usernames, bloom_filter_array_length, false_positive_rate} =
      if bloom_filter_exists_input in yes_answers do
        IO.puts("Please put your .bin file in the /files folder\n") # Als er al een filter is, moet deze als .bin in de /files folder gezet worden om uitgelezen te worden.

        # Bestandsnaam verkijgen
        bloom_filter_file_name =
          IO.gets("What is the filename?\n")
          |> String.trim()

        # Bloomfilter inlezen
        bloom_filter =
          File.read!("files/#{bloom_filter_file_name}")

        {bloom_filter, "unknown", bit_size(bloom_filter), "unknown"}

      else
        #Als er geen bestaande bloom filter is, gaan we een nieuwe aanmaken, we gaan er hier vanuit dat de gebruiker altijd ja intypt (anders heeft deze opdracht niet zoveel zin)
        new_bloom_filter =
          IO.gets("Do you want to make a new bloom filter?\n")
          |> String.trim()
          |> String.downcase()
        {bloom_filter, bloom_filter_max_usernames, bloom_filter_array_length, false_positive_rate} =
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
            {bloom_filter, bloom_filter_max_usernames, bloom_filter_array_length, false_positive_rate}
          end

        # Daarna de belangrijke vraag of er al data in moet worden gestopt, of dat hij leeg moet blijven voor nu
        fill_bloom_filter =
          IO.gets("Do you want to fill the bloom filter with data?\n")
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
          end
        {bloom_filter, bloom_filter_max_usernames, bloom_filter_array_length, false_positive_rate}
      end
    {bloom_filter, bloom_filter_max_usernames, bloom_filter_array_length, false_positive_rate}
  end




  def hash_function_1(username, bloom_filter_length) do

  end

  def hash_function_2(username, bloom_filter_length) do

  end

  def hash_function_3(username, bloom_filter_length) do

  end
#
#  def add_username_to_filter(hash_index_1, has_index_2, hash_index_3) do
#
#  end
#
  def add_username_to_filter(username, bloom_filter) do
    bloom_filter_array_length = bit_size(bloom_filter)
    bloom_filter_hash_index_1 = hash_function_1(username, bloom_filter_array_length)
    bloom_filter_hash_index_2 = hash_function_2(username, bloom_filter_array_length)
    bloom_filter_hash_index_3 = hash_function_3(username, bloom_filter_array_length)


  end
#
#  def save_bloom_filter(bloom_filter) do
#
#  end
#
#  def check_if_username_available(username) do
#
#  end

  def calculate_false_positive_rate(max_usernames, bit_array_length) do
    # de valspositiefratio is te berekenen dmv de formule: P = (1-[1-1/m]^kn)^k
    # waarbij m = de lengte van de bitarray, k = aantal hashfunctions (3), en n het maximaal aantal verwachte gebruikersnamen
    false_positive_rate = ((1 - (1 - 1 / bit_array_length) ** (3 * max_usernames)) ** 3) * 100
    false_positive_rate
  end


end

BloomFilterAPP.main()
