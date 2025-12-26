// Simulação de carrinho de compras com:
// - calculateTotal (com imposto opcional)
// - função anônima para filtrar itens abaixo de um limite
// - applyDiscount (função de ordem superior que recebe uma função de desconto)
// - calculateFactorialDiscount (recursiva) aplicada ao total final

import 'dart:io';
void findsum(int nun1, int nun2) {
  final sum = nun1 + nun2;
  print('the sum of $nun1 and $nun2 is $sum');
}

// Calcula o total de uma lista de preços e aplica imposto opcional (percentual).
double calculateTotal(List<double> prices, {double taxPercent = 0.0}) {
  final subtotal = prices.fold(0.0, (acc, p) => acc + p);
  if (taxPercent == 0.0) return subtotal;
  final tax = subtotal * (taxPercent / 100.0);
  return subtotal + tax;
}

// Função de ordem superior: aplica `discountFn` a cada preço da lista
List<double> applyDiscount(
  List<double> prices,
  double Function(double) discountFn,
) {
  return prices.map((p) => discountFn(p)).toList();
}

// Função recursiva para calcular fatorial (inteiro).
int _factorialInt(int n) {
  if (n <= 1) return 1;
  return n * _factorialInt(n - 1);
}

// Calcula desconto especial baseado no fatorial do número de itens (em %).
// Limita o desconto a 100% por segurança.
double calculateFactorialDiscount(int itemCount) {
  // precaução: fatorial cresce rápido; se itemCount for grande, retorna 100%
  if (itemCount <= 1) return 1.0; // 1% para 1 item (ou você pode escolher 0)
  final fact = _factorialInt(itemCount);
  final percent = fact.toDouble();
  return percent > 100.0 ? 100.0 : percent;
}

void main() {
  // Exemplo de carrinho
  final cart = <double>[5.0, 12.5, 3.0, 20.0, 7.5];

  print('Carrinho inicial:');
  for (var i = 0; i < cart.length; i++) {
    print('  Item ${i + 1}: \$${cart[i].toStringAsFixed(2)}');
  }

  // 1) Função anônima para filtrar itens com preço < US$10
  final limit = 10.0;
  final cheapFilter = (double price) =>
      price < limit; // função anônima (lambda)
  final cheapItems = cart.where(cheapFilter).toList();

  print('\nItens com preço < \$${limit.toStringAsFixed(2)}:');
  for (var p in cheapItems) {
    print('  - \$${p.toStringAsFixed(2)}');
  }

  // 2) Aplicar desconto a cada item usando applyDiscount (por exemplo 10% off)
  final percentOff = 10.0; // 10% de desconto
  double discountFn(double price) => price * (1.0 - percentOff / 100.0);
  final discountedCart = applyDiscount(cart, discountFn);

  print(
    '\nApós aplicar desconto de ${percentOff.toStringAsFixed(0)}% em cada item:',
  );
  for (var i = 0; i < discountedCart.length; i++) {
    print('  Item ${i + 1}: \$${discountedCart[i].toStringAsFixed(2)}');
  }

  // 3) Calcular total após desconto e imposto
  final taxPercent = 8.5; // exemplo de imposto em %
  final totalAfterDiscount = calculateTotal(
    discountedCart,
    taxPercent: taxPercent,
  );
  print(
    '\nTotal após desconto e imposto (${taxPercent.toStringAsFixed(1)}%): '
    '\$${totalAfterDiscount.toStringAsFixed(2)}',
  );

  // 4) Calcular desconto especial com fatorial do número de itens e aplicar ao total
  final itemCount = cart.length;
  final specialDiscountPercent = calculateFactorialDiscount(itemCount);
  print(
    '\nDesconto especial (fatorial de $itemCount): '
    '${specialDiscountPercent.toStringAsFixed(1)}%',
  );

  final finalPrice =
      totalAfterDiscount * (1.0 - specialDiscountPercent / 100.0);
  print(
    'Preço final após aplicar desconto especial: '
    '\$${finalPrice.toStringAsFixed(2)}',
  );

  if (specialDiscountPercent >= 100.0) {
    print('\n⚠️ O desconto especial atingiu 100% — preço final = 0.00');
  }

  // Interação opcional para aplicar outro desconto por item
  stdout.write(
    '\nDeseja aplicar outro desconto percentual a cada item? (s/N): ',
  );
  final ans = stdin.readLineSync();
  if (ans != null && ans.toLowerCase().startsWith('s')) {
    stdout.write('Digite o percentual de desconto (ex.: 5 para 5%): ');
    final line = stdin.readLineSync();
    final custom = double.tryParse(line ?? '0') ?? 0.0;
    if (custom > 0) {
      final customDiscounted = applyDiscount(
        cart,
        (p) => p * (1.0 - custom / 100.0),
      );
      final customTotal = calculateTotal(customDiscounted);
      print(
        'Total com ${custom.toStringAsFixed(2)}% de desconto por item: '
        '\$${customTotal.toStringAsFixed(2)}',
      );
    } else {
      print('Desconto inválido fornecido. Encerrando.');
    }
  }
}
