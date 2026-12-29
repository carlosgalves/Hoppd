import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hoppd/app/config.dart';

/// The photo of a verified beer, or null without one.
ImageProvider? beerImage(BuildContext context, String? name) {
  if (name == null) return null;
  final String url;
  try {
    url = context.read<Config>().supabaseUrl;
  } on ProviderNotFoundException {
    return null;
  }
  return NetworkImage('$url/storage/v1/object/public/catalog/beers/$name.webp');
}
