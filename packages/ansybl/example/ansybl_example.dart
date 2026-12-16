import 'package:ansybl/ansybl.dart';

void main() {
  print(
    supportedVersions.isEmpty
        ? 'No Ansybl versions supported yet.'
        : 'Reads Ansybl ${supportedVersions.join(', ')}.',
  );
}
