import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pokephone/screens/navigation_helper.dart';
import 'package:pokephone/screens/pokemon_detials_screen.dart';
import 'package:pokephone/widgets/poke_card.dart';
import 'package:pokephone/widgets/serach_box.dart';

class PokedexScreen extends StatefulWidget {
  const PokedexScreen({super.key});

  @override
  State<PokedexScreen> createState() => _PokedexScreenState();
}

class _PokedexScreenState extends State<PokedexScreen> {
  List allPokemon = [];      // 🔹 Full list
  List pokemonData = [];     // 🔹 Filtered list
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchPokemon();
  }

  void onSearch(String query) {
    final filtered = allPokemon.where((poke) {
      final name = poke['name'].toString().toLowerCase();
      return name.contains(query.toLowerCase());
    }).toList();

    setState(() {
      pokemonData = filtered;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffd11a20),
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Column(
            children: [
              // Header Row
              Row(
                children: [
                  Container(
                    height: 50,
                    width: 50,
                    decoration: const BoxDecoration(
                      color: Color(0xff0101ef),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Container(
                        height: 25,
                        width: 25,
                        decoration: const BoxDecoration(
                          color: Color(0xff7fbedf),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _circleDot(color: Colors.red),
                  const SizedBox(width: 10),
                  _circleDot(color: Colors.yellow),
                  const SizedBox(width: 10),
                  _circleDot(color: Colors.blue),
                ],
              ),

              const SizedBox(height: 20),

              const Text(
                'Pokédex',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 20),

              // 🔍 Search Box (with controller + onChanged)
              SearchBox(
                controller: _searchController,
                onChanged: onSearch,
              ),

              const SizedBox(height: 10),

              // 📋 Pokémon list
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await fetchPokemon();
                  },
                  child: pokemonData.isEmpty
                      ? const Center(
                          child: Text(
                            'No Pokémon found',
                            style: TextStyle(color: Colors.white),
                          ),
                        )
                      : ListView.builder(
                          itemCount: pokemonData.length,
                          itemBuilder: (context, index) {
                            final pokemon = pokemonData[index];
                            return GestureDetector(
                              onTap: () {
                                NavigationHelper.push(
                                  context,
                                  PokemonDetailScreen(pokemon: pokemon),
                                );
                              },
                              child: PokeCard(
                                name: pokemon['name'],
                                imageUrl: pokemon['img'],
                                types: List<String>.from(pokemon['type']),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Small colored dot for header
  Widget _circleDot({required Color color}) {
    return Container(
      height: 25,
      width: 25,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black, width: 1),
      ),
    );
  }

  // Fetch and store Pokémon
  Future<void> fetchPokemon() async {
    final url = Uri.parse(
        'https://raw.githubusercontent.com/Biuni/PokemonGO-Pokedex/master/pokedex.json');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List data = decoded['pokemon'];

        setState(() {
          allPokemon = data;
          pokemonData = data;
        });

          debugPrint('Fetched ${data.length} Pokémon');
      } else {
          debugPrint('Failed to fetch data: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error occurred: $e');
    }
  }
}
