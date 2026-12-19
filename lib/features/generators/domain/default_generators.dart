import 'code_generators.dart';
import 'crypto_generators.dart';
import 'exercise_generator.dart';
import 'practice_generators.dart';
import 'proba_generators.dart';

/// Every generator of the app.
GeneratorRegistry defaultGenerators() => GeneratorRegistry([
  ...cryptoGenerators,
  ...probaGenerators,
  ...codeGenerators,
  ...practiceGenerators,
]);
