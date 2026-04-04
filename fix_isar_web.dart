import 'dart:io';

void main() async {
  final dir = Directory('lib');
  if (!await dir.exists()) {
    print('lib directory not found.');
    return;
  }

  final files = await dir.list(recursive: true).where((f) => f.path.endsWith('.g.dart')).toList();
  
  for (final file in files) {
    if (file is File) {
      String content = await file.readAsString();
      bool modified = false;

      // 1. Remove const from CollectionSchema
      if (content.contains('const CollectionSchema(')) {
        content = content.replaceAll('const CollectionSchema(', 'CollectionSchema(');
        modified = true;
      }
      
      // Also it might be defined as: const MySchema = CollectionSchema( ...
      // So let's look for: const \w+Schema = CollectionSchema
      final schemaRegex = RegExp(r'const\s+(\w+Schema)\s*=\s*CollectionSchema\(');
      if (schemaRegex.hasMatch(content)) {
        content = content.replaceAllMapped(schemaRegex, (match) => 'final ${match.group(1)} = CollectionSchema(');
        modified = true;
      }

      // 2. Replace large integer IDs
      // example: id: -8340744117668150026
      // JS Safe Integer max is 53 bits (~9007199254740991)
      final idRegex = RegExp(r'id:\s*(-?\d{16,})');
      if (idRegex.hasMatch(content)) {
        content = content.replaceAllMapped(idRegex, (match) {
          final numberStr = match.group(1);
          return 'id: BigInt.parse("$numberStr").toInt()';
        });
        modified = true;
      }

      if (modified) {
        await file.writeAsString(content);
        print('Fixed large integers in: ${file.path}');
      }
    }
  }
}
