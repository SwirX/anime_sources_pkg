import 'package:beautiful_soup_dart/beautiful_soup.dart';

void main() {
  final soup = BeautifulSoup(
    '<html><body><div class="test" id="main">Hello</div></body></html>',
  );
  final div = soup.find('div', selector: '#main');
  print('Div: ${div?.text}');
  print('Class: ${div?.attributes['class']}');
}
