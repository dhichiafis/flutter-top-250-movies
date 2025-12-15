import 'dart:io';

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title:'Movie app',
      home: MyHome(),
    );
  }
}

class MyHome extends StatefulWidget {
  const MyHome({super.key});

  @override
  State<MyHome> createState() => _MyHomeState();
}




class _MyHomeState extends State<MyHome> {
  Future<List<Movie>> fetchTop25O() async {
  final url = "https://imdb236.p.rapidapi.com/api/imdb/top250-movies";
  final response = await http.get(Uri.parse(url), headers: {
    'x-rapidapi-key': 'ede302ded6mshcd9970fe6f33392p167209jsnd4ef1a1bf536',
    'x-rapidapi-host': 'imdb236.p.rapidapi.com',
  });

  // If the response is successful (statusCode 200)
  if (response.statusCode == 200) {
    try {
      // Decode the JSON response
      final List data = json.decode(response.body);
      print(data);  // For debugging purposes
      return data.map((e) => Movie.fromJson(e)).toList();  // Return a list of Movie objects
    } catch (e) {
      print("Error decoding JSON: $e");
      return [];  // Return an empty list in case of JSON parsing error
    }
  } else {
    print('Failed to load movies, status code: ${response.statusCode}');
    return [];  // Return an empty list if the API call fails
  }
}

  void useMovie() async {
    var movie=await fetchTop25O();
    print(movie);
  }
  @override
  Widget build(BuildContext context) {
    useMovie();
    return Scaffold(
      body:Container(
        child: FutureBuilder(
          future: fetchTop25O(), 
          builder:(context,snapshot){
            if(snapshot.connectionState==ConnectionState.waiting){
              return Center(
                child: CircularProgressIndicator(),
              );
            } else if(snapshot.hasData){
              final data=snapshot.data!;
              return ListView.builder(
                itemCount: data.length,
                itemBuilder: (context,index){
                  final movie=data[index];
                  return MovieContainer(movie: movie);
                },
              );
            }else {
              return Text('Movies not found');
            }
           // return CircularProgressIndicator();
          })

        )
    );
  }
}


class MovieContainer extends StatelessWidget{
  final Movie movie;
  MovieContainer({super.key,required this.movie});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: (){
        Navigator.push(context, MaterialPageRoute(builder: (context)=>MovieDetail(movie: movie)));
      },
      child: Container(
        child: Column(
          children: [
            Column(
              children: [
                Text(movie.primaryTitle),
                Text(movie.releaseDate.toString()),
              ],
            ),
            Text(movie.description)
          ],
        ),
      ),
    );

  }
}
class MovieDetail extends StatelessWidget{
  final Movie movie;
  MovieDetail({super.key,required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
        Container(
          height: 350,
          child: Image.network(movie.primaryImage)),
          Text(movie.originalTitle)

      ],),
    );
  }
}

class Movie {
  String id;
  String url;
  String primaryTitle;
  String originalTitle;
  Type type;  // This is where the issue occurs
  String description;
  String primaryImage;
  List<Thumbnail> thumbnails;
  String? trailer;
  ContentRating? contentRating;
  int startYear;
  dynamic endYear;
  DateTime? releaseDate;
  List<String> interests;
  List<String> countriesOfOrigin;
  List<String> externalLinks;
  List<String> spokenLanguages;
  List<String> filmingLocations;
  List<ProductionCompany> productionCompanies;
  int? budget;
  int? grossWorldwide;
  List<Genre> genres;
  bool isAdult;
  int runtimeMinutes;
  double averageRating;
  int numVotes;
  int? metascore;

  factory Movie.fromJson(Map<String, dynamic> json) {
  return Movie(
    id: json['id'] as String,
    url: json['url'] ?? '',  // Default to empty string if not present
    primaryTitle: json['primaryTitle'] ?? 'No Title',
    originalTitle: json['originalTitle'] ?? 'No Original Title',
    type: TypeExtension.fromString(json['type']),  // Convert type string to enum
    description: json['description'] ?? 'No Description',
    primaryImage: json['primaryImage'] ?? '',
    thumbnails: (json['thumbnails'] as List?)
        ?.map((thumbnail) => Thumbnail.fromJson(thumbnail))
        .toList() ?? [],  // Default to empty list if no thumbnails
    trailer: json['trailer'] ?? '',
    contentRating: json['contentRating'] != null
        ? ContentRating.values.firstWhere(
            (e) => e.toString() == 'ContentRating.${json['contentRating']}',
            orElse: () => ContentRating.NOT_RATED)
        : ContentRating.NOT_RATED,
    startYear: json['startYear'] ?? 0,  // Default to 0 if not present
    endYear: json['endYear'],
    releaseDate: json['releaseDate'] != null
        ? DateTime.tryParse(json['releaseDate'])  // Try parsing to avoid errors
        : null,
    interests: List<String>.from(json['interests'] ?? []),
    countriesOfOrigin: List<String>.from(json['countriesOfOrigin'] ?? []),
    externalLinks: List<String>.from(json['externalLinks'] ?? []),
    spokenLanguages: List<String>.from(json['spokenLanguages'] ?? []),
    filmingLocations: List<String>.from(json['filmingLocations'] ?? []),
    productionCompanies: (json['productionCompanies'] as List?)
        ?.map((company) => ProductionCompany.fromJson(company))
        .toList() ?? [],
    budget: json['budget'],
    grossWorldwide: json['grossWorldwide'],
    genres: (json['genres'] as List?)
        ?.map((genre) => Genre.values.firstWhere(
              (e) => e.toString() == 'Genre.${genre.toUpperCase()}',
              orElse: () => Genre.DRAMA))  // Default to DRAMA if genre is not found
        .toList() ?? [],
    isAdult: json['isAdult'] ?? false,  // Default to false if not present
    runtimeMinutes: json['runtimeMinutes'] ?? 0,  // Default to 0 if not present
    averageRating: json['averageRating']?.toDouble() ?? 0.0,  // Handle null values
    numVotes: json['numVotes'] ?? 0,  // Default to 0 if not present
    metascore: json['metascore'],
  );
}


  Movie({
    required this.id,
    required this.url,
    required this.primaryTitle,
    required this.originalTitle,
    required this.type,
    required this.description,
    required this.primaryImage,
    required this.thumbnails,
    required this.trailer,
    required this.contentRating,
    required this.startYear,
    required this.endYear,
    required this.releaseDate,
    required this.interests,
    required this.countriesOfOrigin,
    required this.externalLinks,
    required this.spokenLanguages,
    required this.filmingLocations,
    required this.productionCompanies,
    required this.budget,
    required this.grossWorldwide,
    required this.genres,
    required this.isAdult,
    required this.runtimeMinutes,
    required this.averageRating,
    required this.numVotes,
    required this.metascore,
  });
}



enum ContentRating {
    APPROVED,
    G,
    NC_17,
    NOT_RATED,
    PASSED,
    PG,
    PG_13,
    R
}

enum Genre {
    ACTION,
    ADVENTURE,
    ANIMATION,
    BIOGRAPHY,
    COMEDY,
    CRIME,
    DRAMA,
    FAMILY,
    FANTASY,
    FILM_NOIR,
    HISTORY,
    HORROR,
    MUSIC,
    MUSICAL,
    MYSTERY,
    ROMANCE,
    SCI_FI,
    SPORT,
    THRILLER,
    WAR,
    WESTERN
}

enum Type {
    MOVIE
}
extension TypeExtension on Type {
  static Type fromString(String type) {
    switch (type.toLowerCase()) {
      case 'movie':
        return Type.MOVIE;
      default:
        return Type.MOVIE; // Default to MOVIE, or handle unknown types as needed
    }
  }
}

class Thumbnail {
  String url;
  int width;
  int height;

  Thumbnail({
    required this.url,
    required this.width,
    required this.height,
  });

  // Add fromJson method to map the JSON to Thumbnail
  factory Thumbnail.fromJson(Map<String, dynamic> json) {
    return Thumbnail(
      url: json['url'],
      width: json['width'],
      height: json['height'],
    );
  }
}

class ProductionCompany {
  String id;
  String name;

  ProductionCompany({
    required this.id,
    required this.name,
  });

  // Add fromJson method to map the JSON to ProductionCompany
  factory ProductionCompany.fromJson(Map<String, dynamic> json) {
    return ProductionCompany(
      id: json['id'],
      name: json['name'],
    );
  }
}
